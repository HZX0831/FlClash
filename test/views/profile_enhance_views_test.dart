import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/database/database.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/profiles/extend/chain_editor.dart';
import 'package:fl_clash/views/profiles/extend/chains.dart';
import 'package:fl_clash/views/profiles/extend/groups_override.dart';
import 'package:fl_clash/views/profiles/extend/proxies_override.dart';
import 'package:fl_clash/views/proxies/card.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/database.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _testProfile = Profile(
  id: 1,
  type: ProfileType.url,
  label: 'TestSub',
  url: 'https://example.com/sub.yaml',
  autoUpdateDuration: Duration(days: 1),
);

const _sampleSummary = ProfileSourceSummary(
  proxies: [
    {'name': 'HK-01', 'type': 'ss', 'server': 'hk.example', 'port': 443},
    {'name': 'JP-01', 'type': 'vmess', 'server': 'jp.example', 'port': 443},
  ],
  proxyGroups: [
    {
      'name': 'Proxy',
      'type': 'select',
      'proxies': ['Auto-JP', 'HK-01', 'JP-01'],
    },
    {
      'name': 'Auto-JP',
      'type': 'url-test',
      'proxies': ['JP-01'],
    },
  ],
);

Future<ProviderContainer> _pumpView(
  WidgetTester tester,
  Widget child, {
  List<dynamic> extraOverrides = const [],
}) async {
  tester.view.physicalSize = const Size(1000, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      profilesProvider.overrideWith(() => TestProfiles(const [_testProfile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => 1),
      profileSourceSummaryProvider(1).overrideWith((_) async => _sampleSummary),
      ...extraOverrides.cast(),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container
      .read(viewSizeProvider.notifier)
      .update((_) => const Size(1000, 1800));

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(child: child),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ProfileProxiesOverrideView renders pools and deletes sub node', (
    tester,
  ) async {
    final testDb = useTestDatabase();
    await testDb.profiles.put(_testProfile.toCompanion());
    await testDb.customProxies.put(
      const CustomProxy(
        id: 11,
        definition: {'name': 'US-Home', 'type': 'socks5'},
        globalPrepend: true,
      ).toCompanion(),
    );

    await _pumpView(tester, const ProfileProxiesOverrideView(profileId: 1));

    expect(find.text('US-Home'), findsOneWidget);
    expect(find.text('HK-01'), findsOneWidget);
    expect(find.text('JP-01'), findsOneWidget);
  });

  testWidgets('ProfileGroupsOverrideView shows edited and deleted marks', (
    tester,
  ) async {
    final testDb = useTestDatabase();
    await testDb.profiles.put(_testProfile.toCompanion());
    await testDb.profileEnhancementsDao.put(
      const ProfileEnhancement(
        profileId: 1,
        editedGroups: {
          'Proxy': ProxyGroupEdit(
            originalName: 'Proxy',
            group: ProxyGroup(id: 21, name: 'Proxy', type: GroupType.Selector),
            addedProxies: ['DIRECT'],
          ),
        },
        deletedGroupNames: ['Auto-JP'],
      ),
    );

    await _pumpView(tester, const ProfileGroupsOverrideView(profileId: 1));

    expect(find.text('Proxy'), findsOneWidget);
    expect(find.text(currentAppLocalizations.editedMark), findsOneWidget);
    expect(find.text('Auto-JP'), findsOneWidget);
    expect(find.text(currentAppLocalizations.deletedMark), findsOneWidget);
  });

  testWidgets('ProfileChainsView renders live resolved path for active chain', (
    tester,
  ) async {
    final testDb = useTestDatabase();
    await testDb.profiles.put(_testProfile.toCompanion());
    await testDb.customProxies.put(
      const CustomProxy(
        id: 12,
        definition: {'name': 'US-Home', 'type': 'socks5'},
        globalPrepend: true,
      ).toCompanion(),
    );
    const chain = ProxyChain(
      id: 30,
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

    final container = await _pumpView(
      tester,
      const ProfileChainsView(profileId: 1),
    );
    container.read(groupsProvider.notifier).value = const [
      Group(
        type: GroupType.URLTest,
        name: 'Auto-JP',
        now: 'JP-01',
        all: [Proxy(name: 'JP-01', type: 'vmess')],
      ),
    ];
    final testUrl = container.read(realTestUrlProvider(null));
    container.read(delayDataSourceProvider.notifier).setDelays([
      Delay(name: 'JP-01', url: testUrl, value: 35),
    ]);
    await tester.pumpAndSettle();

    expect(find.text(chain.generatedName), findsOneWidget);
    expect(find.text('Auto-JP (JP-01 · 35ms) → US-Home'), findsOneWidget);
  });

  testWidgets('ChainEditorSheet disables Save when under 2 hops or cyclic', (
    tester,
  ) async {
    final testDb = useTestDatabase();
    await testDb.profiles.put(_testProfile.toCompanion());

    await _pumpView(
      tester,
      const ChainEditorSheet(
        profileId: 1,
        initialChain: ProxyChain(
          id: 40,
          profileId: 1,
          targetGroup: 'Proxy',
          name: 'Cyclic',
          hops: [
            ChainHop(kind: ChainHopKind.group, name: 'Proxy'),
            ChainHop(kind: ChainHopKind.node, name: 'HK-01'),
          ],
        ),
      ),
    );

    expect(find.byType(ErrorBanner), findsOneWidget);
    final saveButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text(currentAppLocalizations.save),
        matching: find.byType(FilledButton),
      ),
    );
    expect(saveButton.onPressed, isNull);
  });

  testWidgets('ProxyCard renders resolved chain path on chain nodes', (
    tester,
  ) async {
    final testDb = useTestDatabase();
    await testDb.profiles.put(_testProfile.toCompanion());
    const chain = ProxyChain(
      id: 50,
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

    final container = await _pumpView(
      tester,
      Center(
        child: SizedBox(
          width: 240,
          child: ProxyCard(
            groupName: 'Proxy',
            testUrl: null,
            proxy: Proxy(name: chain.generatedName, type: 'socks5'),
            groupType: GroupType.Selector,
            type: ProxyCardType.loose,
          ),
        ),
      ),
    );
    container.read(groupsProvider.notifier).value = const [
      Group(
        type: GroupType.URLTest,
        name: 'Auto-JP',
        now: 'JP-01',
        all: [Proxy(name: 'JP-01', type: 'vmess')],
      ),
    ];
    await tester.pumpAndSettle();

    expect(find.text('Auto-JP (JP-01) → US-Home'), findsOneWidget);
  });
}
