import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _baseDoc() => {
  'proxies': [
    {'name': 'HK-01', 'type': 'ss', 'server': 'hk1.example.com', 'port': 443},
    {'name': 'JP-01', 'type': 'ss', 'server': 'jp1.example.com', 'port': 443},
    {'name': 'SG-01', 'type': 'ss', 'server': 'sg1.example.com', 'port': 443},
  ],
  'proxy-groups': [
    {
      'name': 'Proxy',
      'type': 'select',
      'proxies': ['Auto-JP', 'HK-01', 'JP-01', 'SG-01'],
    },
    {
      'name': 'Auto-JP',
      'type': 'url-test',
      'url': 'https://www.gstatic.com/generate_204',
      'interval': 300,
      'tolerance': 50,
      'proxies': ['JP-01'],
    },
    {
      'name': 'All-Nodes',
      'type': 'select',
      'include-all-proxies': true,
      'filter': 'HK|JP`SG',
    },
  ],
};

void main() {
  group('composeEnhancedDocument proxies', () {
    test('merges global, prepend, base, append in strict order with dedup', () {
      const global = [
        CustomProxy(
          id: 1,
          globalPrepend: true,
          definition: {
            'name': 'US-Residential',
            'type': 'socks5',
            'server': '198.51.100.1',
            'port': 1080,
          },
        ),
        CustomProxy(
          id: 2,
          globalPrepend: true,
          definition: {
            'name': 'HK-01',
            'type': 'vless',
            'server': 'self.example.com',
            'port': 443,
          },
        ),
        CustomProxy(
          id: 3,
          globalPrepend: false,
          definition: {'name': 'Disabled-Global', 'type': 'socks5'},
        ),
      ];

      const enhancement = ProfileEnhancement(
        profileId: 10,
        prependProxies: [
          ExtraProxyEntry(
            id: 'p1',
            definition: {
              'name': 'Self-Relay',
              'type': 'trojan',
              'server': 'relay.example.com',
              'port': 443,
            },
            attachGroups: ['Auto-JP'],
          ),
        ],
        appendProxies: [
          ExtraProxyEntry(
            id: 'a1',
            definition: {
              'name': 'Tail-Exit',
              'type': 'http',
              'server': 'exit.example.com',
              'port': 8080,
            },
          ),
        ],
        deletedProxyNames: ['SG-01'],
      );

      final result = composeEnhancedDocument(
        baseDocument: _baseDoc(),
        enhancement: enhancement,
        globalProxies: global,
      );

      final proxies = (result.document['proxies'] as List)
          .cast<Map<String, dynamic>>();
      final names = [for (final p in proxies) p['name']];
      expect(names, [
        'US-Residential',
        'HK-01',
        'Self-Relay',
        'HK-01 [sub]',
        'JP-01',
        'Tail-Exit',
      ]);
      expect(result.renamedSubscriptionProxies, {'HK-01': 'HK-01 [sub]'});
      expect(
        result.warnings.any(
          (w) =>
              w.kind == EnhanceWarningKind.proxyRenamed && w.subject == 'HK-01',
        ),
        isTrue,
      );

      final groups = (result.document['proxy-groups'] as List)
          .cast<Map<String, dynamic>>();
      final proxyGroup = groups.firstWhere((g) => g['name'] == 'Proxy');
      expect(proxyGroup['proxies'], [
        'US-Residential',
        'HK-01',
        'Tail-Exit',
        'Auto-JP',
        'HK-01 [sub]',
        'JP-01',
      ]);
      final autoJp = groups.firstWhere((g) => g['name'] == 'Auto-JP');
      expect(autoJp['proxies'], ['Self-Relay', 'JP-01']);
    });

    test('respects enableGlobalProxies=false and excludedGlobalProxyIds', () {
      const global = [
        CustomProxy(
          id: 1,
          globalPrepend: true,
          definition: {'name': 'G1', 'type': 'socks5'},
        ),
        CustomProxy(
          id: 2,
          globalPrepend: true,
          definition: {'name': 'G2', 'type': 'socks5'},
        ),
      ];

      final disabled = composeEnhancedDocument(
        baseDocument: _baseDoc(),
        enhancement: const ProfileEnhancement(
          profileId: 10,
          enableGlobalProxies: false,
        ),
        globalProxies: global,
      );
      final disabledNames = [
        for (final p in disabled.document['proxies'] as List)
          (p as Map)['name'],
      ];
      expect(disabledNames, ['HK-01', 'JP-01', 'SG-01']);

      final excluded = composeEnhancedDocument(
        baseDocument: _baseDoc(),
        enhancement: const ProfileEnhancement(
          profileId: 10,
          excludedGlobalProxyIds: [1],
        ),
        globalProxies: global,
      );
      final excludedNames = [
        for (final p in excluded.document['proxies'] as List)
          (p as Map)['name'],
      ];
      expect(excludedNames, ['G2', 'HK-01', 'JP-01', 'SG-01']);
    });
  });

  group('composeEnhancedDocument proxy groups', () {
    test(
      'supports prepend, append, delete, delta edit, and subscription refresh',
      () {
        const enhancement = ProfileEnhancement(
          profileId: 10,
          prependGroups: [
            ProxyGroup(
              id: 101,
              name: 'Custom-Top',
              type: GroupType.Selector,
              proxies: ['HK-01', 'DIRECT'],
            ),
          ],
          appendGroups: [
            ProxyGroup(
              id: 102,
              name: 'Custom-Tail',
              type: GroupType.Fallback,
              proxies: ['JP-01', 'Ghost-Node'],
            ),
          ],
          editedGroups: {
            'Proxy': ProxyGroupEdit(
              originalName: 'Proxy',
              group: ProxyGroup(
                id: 103,
                name: 'Proxy',
                type: GroupType.Selector,
                icon: 'https://example.com/icon.png',
              ),
              addedProxies: ['DIRECT'],
              removedProxies: ['SG-01'],
              replaceProxies: false,
            ),
          },
          deletedGroupNames: ['All-Nodes'],
          groupOrder: ['Proxy', 'Custom-Top'],
        );

        final refreshedBase = _baseDoc();
        (refreshedBase['proxies'] as List).add({
          'name': 'TW-New',
          'type': 'ss',
          'server': 'tw.example.com',
          'port': 443,
        });
        ((refreshedBase['proxy-groups'] as List).first as Map)['proxies'] = [
          'Auto-JP',
          'HK-01',
          'JP-01',
          'SG-01',
          'TW-New',
        ];

        final result = composeEnhancedDocument(
          baseDocument: refreshedBase,
          enhancement: enhancement,
        );

        final groups = (result.document['proxy-groups'] as List)
            .cast<Map<String, dynamic>>();
        expect(
          [for (final g in groups) g['name']],
          ['Proxy', 'Custom-Top', 'Auto-JP', 'Custom-Tail'],
        );

        final proxyGroup = groups.firstWhere((g) => g['name'] == 'Proxy');
        expect(proxyGroup['icon'], 'https://example.com/icon.png');
        expect(proxyGroup['proxies'], [
          'DIRECT',
          'Auto-JP',
          'HK-01',
          'JP-01',
          'TW-New',
        ]);

        final tailGroup = groups.firstWhere((g) => g['name'] == 'Custom-Tail');
        expect(tailGroup['proxies'], ['JP-01']);
      },
    );
  });

  group('composeEnhancedDocument proxy chains', () {
    test(
      'builds multi-hop chains with group entry, cloning, and isolation',
      () {
        const global = [
          CustomProxy(
            id: 1,
            globalPrepend: true,
            definition: {
              'name': 'US-Residential',
              'type': 'socks5',
              'server': '198.51.100.1',
              'port': 1080,
            },
          ),
        ];

        final chains = [
          const ProxyChain(
            id: 201,
            profileId: 10,
            targetGroup: 'Proxy',
            name: 'JP Auto -> US Res',
            hops: [
              ChainHop(kind: ChainHopKind.group, name: 'Auto-JP'),
              ChainHop(kind: ChainHopKind.node, name: 'SG-01'),
              ChainHop(kind: ChainHopKind.node, name: 'US-Residential'),
            ],
            enabled: true,
          ),
          const ProxyChain(
            id: 202,
            profileId: 10,
            targetGroup: 'Auto-JP',
            name: 'HK -> US Res',
            hops: [
              ChainHop(kind: ChainHopKind.node, name: 'HK-01'),
              ChainHop(kind: ChainHopKind.node, name: 'US-Residential'),
            ],
            enabled: true,
            pinGroupAsSelect: true,
          ),
          const ProxyChain(
            id: 203,
            profileId: 10,
            targetGroup: 'Proxy',
            name: 'Idle Saved Chain',
            hops: [
              ChainHop(kind: ChainHopKind.node, name: 'HK-01'),
              ChainHop(kind: ChainHopKind.node, name: 'JP-01'),
            ],
            enabled: false,
          ),
        ];

        final result = composeEnhancedDocument(
          baseDocument: _baseDoc(),
          globalProxies: global,
          chains: chains,
        );

        final proxies = (result.document['proxies'] as List)
            .cast<Map<String, dynamic>>();
        final byName = {for (final p in proxies) p['name'].toString(): p};

        const chain1Name = '${proxyChainPrefix}JP Auto -> US Res';
        const chain1Hop1 = '$chain1Name · 1';
        const chain2Name = '${proxyChainPrefix}HK -> US Res';

        expect(byName[chain1Hop1]?['dialer-proxy'], 'Auto-JP');
        expect(byName[chain1Hop1]?['server'], 'sg1.example.com');
        expect(byName[chain1Name]?['dialer-proxy'], chain1Hop1);
        expect(byName[chain1Name]?['server'], '198.51.100.1');

        expect(byName[chain2Name]?['dialer-proxy'], 'HK-01');
        expect(byName[chain2Name]?['server'], '198.51.100.1');

        expect(
          byName.containsKey('${proxyChainPrefix}Idle Saved Chain'),
          isFalse,
        );
        expect(byName['US-Residential']?['dialer-proxy'], isNull);

        final groups = (result.document['proxy-groups'] as List)
            .cast<Map<String, dynamic>>();
        final groupsByName = {for (final g in groups) g['name'].toString(): g};

        expect((groupsByName['Proxy']!['proxies'] as List).first, chain1Name);
        expect(groupsByName['Auto-JP']!['type'], 'select');
        expect(groupsByName['Auto-JP']!.containsKey('tolerance'), isFalse);
        expect((groupsByName['Auto-JP']!['proxies'] as List).first, chain2Name);

        expect(groupsByName.containsKey('GLOBAL'), isTrue);
        expect(groupsByName['GLOBAL']!['proxies'], isNot(contains(chain1Name)));

        final allNodesFilter = groupsByName['All-Nodes']!['filter'] as String;
        expect(allNodesFilter, contains('^(?!$proxyChainPrefix)'));
        expect(allNodesFilter.split('`'), hasLength(2));
        expect(result.cycleWarnings, isEmpty);
      },
    );

    test('fails closed to reject when a hop disappears after refresh', () {
      const broken = ProxyChain(
        id: 204,
        profileId: 10,
        targetGroup: 'Proxy',
        name: 'Broken Chain',
        hops: [
          ChainHop(kind: ChainHopKind.node, name: 'Deleted-Airport-Node'),
          ChainHop(kind: ChainHopKind.node, name: 'HK-01'),
        ],
        enabled: true,
      );

      final result = composeEnhancedDocument(
        baseDocument: _baseDoc(),
        chains: const [broken],
      );

      const expectedName = '${proxyChainPrefix}Broken Chain';
      final proxies = (result.document['proxies'] as List)
          .cast<Map<String, dynamic>>();
      final rejectNode = proxies.firstWhere((p) => p['name'] == expectedName);
      expect(rejectNode['type'], 'reject');
      expect(
        result.warnings.any(
          (w) => w.kind == EnhanceWarningKind.chainHopMissing,
        ),
        isTrue,
      );
    });
  });

  group('DAG cycle detection', () {
    test('detects proxy-to-proxy, group-to-group, and mixed cycles', () {
      final cycles = detectDocumentCycles(
        proxies: [
          {'name': 'A', 'type': 'ss', 'dialer-proxy': 'B'},
          {'name': 'B', 'type': 'ss', 'dialer-proxy': 'A'},
          {'name': 'Home', 'type': 'socks5', 'dialer-proxy': 'Transit'},
        ],
        groups: [
          {
            'name': 'Transit',
            'type': 'select',
            'proxies': ['Home'],
          },
          {
            'name': 'G1',
            'type': 'select',
            'proxies': ['G2'],
          },
          {
            'name': 'G2',
            'type': 'select',
            'proxies': ['G1'],
          },
        ],
      );

      expect(cycles.length, greaterThanOrEqualTo(3));
      expect(cycles.any((c) => c.contains('A') && c.contains('B')), isTrue);
      expect(
        cycles.any((c) => c.contains('Home') && c.contains('Transit')),
        isTrue,
      );
      expect(cycles.any((c) => c.contains('G1') && c.contains('G2')), isTrue);
    });

    test(
      'validateChainDraft flags cyclic group entry and passes clean chain',
      () {
        final groups = [
          {
            'name': 'Proxy',
            'type': 'select',
            'proxies': ['HK-01'],
          },
          {
            'name': 'RelayGroup',
            'type': 'select',
            'proxies': ['Proxy'],
          },
        ];
        final proxies = [
          {'name': 'HK-01', 'type': 'ss'},
          {'name': 'US-01', 'type': 'socks5'},
        ];

        final cyclic = validateChainDraft(
          hops: const [
            ChainHop(kind: ChainHopKind.group, name: 'RelayGroup'),
            ChainHop(kind: ChainHopKind.node, name: 'US-01'),
          ],
          targetGroupName: 'Proxy',
          proxies: proxies,
          groups: groups,
        );
        expect(cyclic, isNotNull);
        expect(cyclic, contains('RelayGroup'));

        final clean = validateChainDraft(
          hops: const [
            ChainHop(kind: ChainHopKind.node, name: 'HK-01'),
            ChainHop(kind: ChainHopKind.node, name: 'US-01'),
          ],
          targetGroupName: 'Proxy',
          proxies: proxies,
          groups: groups,
        );
        expect(clean, isNull);
      },
    );
  });

  group('YAML inspect and compose task', () {
    test('round-trips YAML with emoji names and merge anchors', () async {
      const rawYaml = '''
base: &base
  type: ss
  cipher: aes-128-gcm
  password: "secret"
proxies:
  - <<: *base
    name: "🇭🇰 香港 01"
    server: hk.example.com
    port: 443
proxy-groups:
  - name: "🚀 节点选择"
    type: select
    proxies:
      - "🇭🇰 香港 01"
''';
      final summary = inspectProfileSourceYaml(rawYaml);
      expect(summary.proxyNames, ['🇭🇰 香港 01']);
      expect(summary.groupNames, ['🚀 节点选择']);

      final composedYaml = await composeEnhancedSourceYamlTask(
        baseYaml: rawYaml,
        globalProxies: const [
          CustomProxy(
            id: 9,
            globalPrepend: true,
            definition: {
              'name': '🏠 家宽落地',
              'type': 'socks5',
              'server': '198.51.100.9',
              'port': 1080,
            },
          ),
        ],
        chains: const [
          ProxyChain(
            id: 90,
            profileId: 1,
            targetGroup: '🚀 节点选择',
            name: '香港 -> 家宽',
            hops: [
              ChainHop(kind: ChainHopKind.node, name: '🇭🇰 香港 01'),
              ChainHop(kind: ChainHopKind.node, name: '🏠 家宽落地'),
            ],
            enabled: true,
          ),
        ],
      );

      final reParsed = inspectProfileSourceYaml(composedYaml);
      expect(reParsed.proxyNames, contains('🏠 家宽落地'));
      expect(reParsed.proxyNames, contains('$proxyChainPrefix香港 -> 家宽'));
      expect(reParsed.staticDialers['$proxyChainPrefix香港 -> 家宽'], '🇭🇰 香港 01');
    });
  });
}
