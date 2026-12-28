import 'dart:io';

import 'package:drift/native.dart';
import 'package:fl_clash/database/database.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sql;

void main() {
  test(
    'schema v28 persists enhancements, chains, cascades, and backups',
    () async {
      final db = Database(NativeDatabase.memory());
      addTearDown(db.close);

      const profile = Profile(
        id: 1001,
        type: ProfileType.url,
        label: 'Airport',
        url: 'https://example.com/sub.yaml',
        autoUpdateDuration: Duration(days: 1),
      );
      await db.profiles.put(profile.toCompanion());

      const globalProxy = CustomProxy(
        id: 2001,
        definition: {
          'name': 'US-Home',
          'type': 'socks5',
          'server': '198.51.100.1',
          'port': 1080,
        },
        globalPrepend: true,
        defaultGroups: ['Proxy'],
      );
      await db.customProxies.put(globalProxy.toCompanion());

      const enhancement = ProfileEnhancement(
        profileId: 1001,
        prependProxies: [
          ExtraProxyEntry(
            id: 'ep-1',
            definition: {'name': 'Self-Node', 'type': 'trojan'},
            attachGroups: ['Proxy'],
          ),
        ],
        deletedProxyNames: ['Bad-Node'],
      );
      await db.profileEnhancementsDao.put(enhancement);

      const chain = ProxyChain(
        id: 3001,
        profileId: 1001,
        targetGroup: 'Proxy',
        name: 'JP -> US',
        hops: [
          ChainHop(kind: ChainHopKind.group, name: 'Auto-JP'),
          ChainHop(kind: ChainHopKind.node, name: 'US-Home'),
        ],
        enabled: true,
      );
      await db.profileProxyChainsDao.put(chain, order: 'a0');

      final loadedGlobal = await db.customProxiesDao.query().get();
      expect(loadedGlobal.single.globalPrepend, isTrue);
      expect(loadedGlobal.single.defaultGroups, ['Proxy']);

      final loadedEnhancement = await db.profileEnhancementsDao.getByProfile(
        profile.id,
      );
      expect(loadedEnhancement, enhancement);

      final loadedChains = await db.profileProxyChainsDao
          .query(profile.id)
          .get();
      expect(loadedChains.single.hops, chain.hops);

      final snapshot = await db.readSnapshot(includeIconSets: false);
      expect(snapshot.profileEnhancements, [enhancement]);
      expect(snapshot.proxyChains, hasLength(1));

      await db.deleteProfile(profile.id);
      expect(await db.profileEnhancementsDao.getByProfile(profile.id), isNull);
      expect(await db.profileProxyChainsDao.query(profile.id).get(), isEmpty);

      await db.restore(snapshot, isOverride: true);
      expect(
        await db.profileEnhancementsDao.getByProfile(profile.id),
        enhancement,
      );
      expect(
        await db.profileProxyChainsDao.query(profile.id).get(),
        hasLength(1),
      );
    },
  );

  test('upgrades a v27 SQLite database idempotently to v28', () async {
    final dir = await Directory.systemTemp.createTemp('flclash_v27_test_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File(p.join(dir.path, 'db.sqlite'));

    final seedDb = Database.onFile(file);
    await seedDb.doWhenOpened((_) {});
    await seedDb.close();

    final raw = sql.sqlite3.open(file.path);
    try {
      raw.execute('DROP TABLE IF EXISTS profile_enhancements');
      raw.execute('DROP TABLE IF EXISTS profile_proxy_chains');
      raw.execute('ALTER TABLE custom_proxies RENAME TO custom_proxies_old');
      raw.execute('''
        CREATE TABLE custom_proxies (
          id INTEGER NOT NULL PRIMARY KEY,
          definition TEXT NOT NULL,
          "order" TEXT NULL,
          empty_options TEXT NULL
        )
      ''');
      raw.execute(
        '''INSERT INTO custom_proxies (id, definition) VALUES (1, '{"name":"Old","type":"socks5"}')''',
      );
      raw.execute('DROP TABLE custom_proxies_old');
      raw.execute('PRAGMA user_version = 27');
    } finally {
      raw.close();
    }

    final upgraded = Database.onFile(file);
    addTearDown(upgraded.close);

    final proxies = await upgraded.customProxiesDao.query().get();
    expect(proxies, hasLength(1));
    expect(proxies.single.name, 'Old');
    expect(proxies.single.globalPrepend, isFalse);
    expect(proxies.single.defaultGroups, isEmpty);

    expect(await upgraded.profileEnhancementsDao.queryAll().get(), isEmpty);
    expect(await upgraded.profileProxyChainsDao.queryAll().get(), isEmpty);
  });
}
