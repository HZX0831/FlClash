import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../helpers/core_compose.dart';

void main() {
  composedTest(
    'Concord validates enhanced subscription with chains and runs JS script after overrides',
    () async {
      final baseDoc = <String, dynamic>{
        'proxies': [
          {
            'name': 'JP-01',
            'type': 'socks5',
            'server': '198.51.100.20',
            'port': 1080,
          },
          {
            'name': 'HK-01',
            'type': 'socks5',
            'server': '198.51.100.21',
            'port': 1080,
          },
        ],
        'proxy-groups': [
          {
            'name': 'Proxy',
            'type': 'select',
            'proxies': ['Auto-JP', 'HK-01'],
          },
          {
            'name': 'Auto-JP',
            'type': 'url-test',
            'url': 'http://www.gstatic.com/generate_204',
            'interval': 300,
            'proxies': ['JP-01'],
          },
          {'name': 'All-Nodes', 'type': 'select', 'include-all-proxies': true},
        ],
        'rules': ['MATCH,Proxy'],
      };

      const globals = [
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

      const enhancement = ProfileEnhancement(
        profileId: 1,
        prependProxies: [
          ExtraProxyEntry(
            id: 'p1',
            definition: {
              'name': 'Relay-01',
              'type': 'socks5',
              'server': '198.51.100.2',
              'port': 1080,
            },
            attachGroups: ['Auto-JP'],
          ),
        ],
        editedGroups: {
          'Proxy': ProxyGroupEdit(
            originalName: 'Proxy',
            group: ProxyGroup(id: 10, name: 'Proxy', type: GroupType.Selector),
            addedProxies: ['DIRECT'],
          ),
        },
      );

      const chains = [
        ProxyChain(
          id: 100,
          profileId: 1,
          targetGroup: 'Proxy',
          name: 'JP -> US',
          hops: [
            ChainHop(kind: ChainHopKind.group, name: 'Auto-JP'),
            ChainHop(kind: ChainHopKind.node, name: 'US-Residential'),
          ],
          enabled: true,
        ),
      ];

      final enhanced = composeEnhancedDocument(
        baseDocument: baseDoc,
        enhancement: enhancement,
        globalProxies: globals,
        chains: chains,
      );
      expect(enhanced.warnings, isEmpty);

      final dir = await Directory.systemTemp.createTemp(
        'flclash_enhance_core_',
      );
      addTearDown(() => dir.delete(recursive: true));

      final sourceFile = File(p.join(dir.path, 'source.yaml'));
      await sourceFile.writeAsString(yaml.encode(enhanced.document));

      final scriptFile = File(p.join(dir.path, 'script.js'));
      await scriptFile.writeAsString('''
function main(config) {
  const names = (config.proxies || []).map(p => p.name);
  if (!names.includes('US-Residential') || !names.includes('Relay-01')) {
    throw new Error('Missing enhanced proxies before script stage');
  }
  const hasChain = names.some(n => n.startsWith('${proxyChainPrefix}JP -> US'));
  if (!hasChain) {
    throw new Error('Missing generated chain proxy before script stage');
  }
  config['rules'] = ['DOMAIN,script-saw-overrides.example,Proxy', ...(config['rules'] || [])];
  return config;
}
''');

      const recipe = Recipe(
        source: 'source.yaml',
        script: 'script.js',
        inbounds: false,
        system: false,
      );
      final recipeFile = File(p.join(dir.path, 'recipe.yaml'));
      await recipeFile.writeAsString(json.encode({'compose': recipe.toJson()}));

      final proc = await Process.run(concordBinary!, [
        '-t',
        '-c',
        recipeFile.path,
        '--document',
      ]);
      final report = json.decode(proc.stdout as String) as Map;
      expect(report['error'], isNull, reason: proc.stdout as String);

      final composed =
          json.decode(json.encode(loadYaml(report['document'] as String)))
              as Map<String, dynamic>;
      final rules = (composed['rules'] as List).cast<String>();
      expect(rules.first, 'DOMAIN,script-saw-overrides.example,Proxy');

      final proxies = (composed['proxies'] as List)
          .cast<Map<String, dynamic>>();
      final chainProxy = proxies.firstWhere(
        (p) => p['name'] == '${proxyChainPrefix}JP -> US',
      );
      expect(chainProxy['dialer-proxy'], 'Auto-JP');
    },
  );
}
