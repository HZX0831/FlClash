import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/database/database.dart' as db;
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/core_mocks.dart';
import '../helpers/database.dart';
import '../helpers/test_profiles.dart';

ConnectionInfo _conn(int id, List<String> chains) => ConnectionInfo(
  id: id,
  start: 1000,
  network: 'tcp',
  sourceIp: '127.0.0.1',
  sourcePort: 50000 + id,
  destinationPort: 443,
  inboundType: 'mixed',
  chains: chains,
  rule: 'MATCH',
  upload: 0,
  download: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    loadAppLocalizations(const Locale('en'));
  });

  group('resolvedChainInfoProvider and chain selectors', () {
    test('expands entry group leaf and delays reactively', () async {
      final testDb = useTestDatabase();
      const profile = Profile(
        id: 1,
        type: ProfileType.url,
        label: 'Airport',
        url: 'https://example.com/sub.yaml',
        autoUpdateDuration: Duration(days: 1),
      );
      await testDb.profiles.put(profile.toCompanion());
      const chain = ProxyChain(
        id: 10,
        profileId: 1,
        targetGroup: 'Proxy',
        name: 'JP -> US',
        hops: [
          ChainHop(kind: ChainHopKind.group, name: 'Auto-JP'),
          ChainHop(kind: ChainHopKind.node, name: 'US-Home'),
        ],
        enabled: true,
      );
      await testDb.profileProxyChainsDao.put(chain, order: 'a0');

      final container = ProviderContainer(
        overrides: [
          profilesProvider.overrideWith(() => TestProfiles(const [profile])),
          currentProfileIdProvider.overrideWithBuild((_, _) => 1),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(proxyChainsProvider(1), (_, _) {});
      addTearDown(sub.close);
      final testUrl = container.read(realTestUrlProvider(null));

      container.read(groupsProvider.notifier).value = const [
        Group(
          type: GroupType.URLTest,
          name: 'Auto-JP',
          now: 'JP-03',
          all: [Proxy(name: 'JP-03', type: 'ss')],
        ),
      ];
      container.read(delayDataSourceProvider.notifier).setDelays([
        Delay(name: 'JP-03', url: testUrl, value: 42),
        Delay(name: 'US-Home', url: testUrl, value: 120),
      ]);

      await container.read(proxyChainsProvider(1).future);

      expect(container.read(activeChainsCountProvider), 1);
      expect(container.read(groupActiveChainProvider('Proxy'))?.id, 10);
      expect(container.read(resolvedChainInfoProvider('JP-03')), isNull);

      final resolved = container.read(
        resolvedChainInfoProvider(chain.generatedName),
      );
      expect(resolved, isNotNull);
      expect(resolved!.displayPath, 'Auto-JP (JP-03 · 42ms) → US-Home (120ms)');
    });
  });

  group('ConnectionBook and ProxiesAction chain operations', () {
    test('idsUsingOutbound matches connections routed through a chain', () {
      final book = ConnectionBook();
      final chainName = formatProxyChainName(const [
        ChainHop(kind: ChainHopKind.node, name: 'JP-01'),
        ChainHop(kind: ChainHopKind.node, name: 'US-Home'),
      ], customName: 'JP -> US');
      book.apply(
        ConnectionsReset(
          ConnectionSnapshot([
            _conn(1, [chainName, 'Proxy']),
            _conn(2, const ['DIRECT']),
            _conn(3, [chainName, 'Proxy']),
          ]),
        ),
      );
      expect(book.idsUsingOutbound(chainName), [1, 3]);
      expect(book.idsUsingOutbound('Nonexistent'), isEmpty);
    });

    test('closeChainConnections closes only matching connection IDs', () async {
      final mocks = coreMocks();
      final book = ConnectionBook();
      final chainName = formatProxyChainName(const [
        ChainHop(kind: ChainHopKind.node, name: 'JP-01'),
        ChainHop(kind: ChainHopKind.node, name: 'US-Home'),
      ], customName: 'JP -> US');
      book.apply(
        ConnectionsReset(
          ConnectionSnapshot([
            _conn(7, [chainName, 'Proxy']),
            _conn(8, const ['DIRECT']),
          ]),
        ),
      );
      when(
        () => mocks.api.closeConnections(ids: any(named: 'ids')),
      ).thenAnswer((_) async {});

      final container = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(mocks.controller),
          connectionBookProvider.overrideWithValue(book),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(proxiesActionProvider.notifier)
          .closeChainConnections(chainName);

      verify(() => mocks.api.closeConnections(ids: [7])).called(1);
    });

    test('putRenamedProxy cascades proxy renames into saved chains', () async {
      final testDb = useTestDatabase();
      const profile = Profile(
        id: 2,
        type: ProfileType.url,
        label: 'Sub',
        url: 'https://example.com/sub.yaml',
        autoUpdateDuration: Duration(days: 1),
      );
      await testDb.profiles.put(profile.toCompanion());
      const proxy = CustomProxy(
        id: 50,
        definition: {'name': 'Old-Exit', 'type': 'socks5'},
        globalPrepend: true,
      );
      await testDb.customProxies.put(proxy.toCompanion());
      const chain = ProxyChain(
        id: 51,
        profileId: 2,
        targetGroup: 'Proxy',
        name: '',
        hops: [
          ChainHop(kind: ChainHopKind.group, name: 'Auto-JP'),
          ChainHop(kind: ChainHopKind.node, name: 'Old-Exit'),
        ],
      );
      await testDb.profileProxyChainsDao.put(chain, order: 'a0');

      await testDb.putRenamedProxy(
        proxy.copyWith(
          definition: const {'name': 'New-Exit', 'type': 'socks5'},
        ),
        'Old-Exit',
      );

      final updated = await testDb.profileProxyChainsDao.query(2).get();
      expect(updated.single.hops[1].name, 'New-Exit');
      final proxies = await testDb.customProxiesDao.query().get();
      expect(proxies.single.name, 'New-Exit');
    });

    test(
      'toggleProxyChain, disconnectAllChains, and clearUnusedChains update DB',
      () async {
        final testDb = useTestDatabase();
        final mocks = coreMocks();
        const profile = Profile(
          id: 3,
          type: ProfileType.url,
          label: 'Other',
          url: 'https://example.com/other.yaml',
          autoUpdateDuration: Duration(days: 1),
        );
        await testDb.profiles.put(profile.toCompanion());

        final container = ProviderContainer(
          overrides: [
            coreHandlerProvider.overrideWithValue(mocks.controller),
            profilesProvider.overrideWith(() => TestProfiles(const [profile])),
            currentProfileIdProvider.overrideWithBuild((_, _) => null),
          ],
        );
        addTearDown(container.dispose);

        const chain = ProxyChain(
          id: 70,
          profileId: 3,
          targetGroup: 'Proxy',
          name: 'Test Chain',
          hops: [
            ChainHop(kind: ChainHopKind.node, name: 'JP-01'),
            ChainHop(kind: ChainHopKind.node, name: 'US-Home'),
          ],
          enabled: true,
        );
        final action = container.read(proxiesActionProvider.notifier);
        await action.saveAndApplyProxyChain(chain);

        var stored = await testDb.profileProxyChainsDao.query(3).get();
        expect(stored, hasLength(1));
        expect(stored.single.enabled, isTrue);

        await action.toggleProxyChain(stored.single, enabled: false);
        stored = await testDb.profileProxyChainsDao.query(3).get();
        expect(stored.single.enabled, isFalse);

        await action.toggleProxyChain(stored.single, enabled: true);
        await action.disconnectAllChains(3);
        stored = await testDb.profileProxyChainsDao.query(3).get();
        expect(stored.single.enabled, isFalse);

        await action.clearUnusedChains(3);
        stored = await testDb.profileProxyChainsDao.query(3).get();
        expect(stored, isEmpty);
      },
    );
  });
}
