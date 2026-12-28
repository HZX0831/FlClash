import 'dart:io';

import 'package:fl_clash/common/file.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/recipe.dart';
import 'package:fl_clash/common/snowflake.dart';
import 'package:fl_clash/common/task.dart';
import 'package:fl_clash/common/yaml.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';

part 'profile_chain_compose.dart';

const _builtInOutbounds = {
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'PASS',
  'COMPATIBLE',
};

enum EnhanceWarningKind {
  proxyRenamed,
  chainHopMissing,
  chainTargetMissing,
  cycleDetected,
  emptyGroupFallback,
}

class EnhanceWarning {
  const EnhanceWarning({
    required this.kind,
    required this.subject,
    this.detail = '',
    this.cyclePath = const [],
  });

  final EnhanceWarningKind kind;
  final String subject;
  final String detail;
  final List<String> cyclePath;
}

class ProfileSourceSummary {
  const ProfileSourceSummary({
    this.proxies = const [],
    this.proxyGroups = const [],
    this.proxyProviderNames = const [],
    this.staticDialers = const {},
  });

  final List<Map<String, dynamic>> proxies;
  final List<Map<String, dynamic>> proxyGroups;
  final List<String> proxyProviderNames;
  final Map<String, String> staticDialers;

  List<String> get proxyNames => [
    for (final proxy in proxies)
      if (proxy['name']?.toString().isNotEmpty == true)
        proxy['name']!.toString(),
  ];

  List<String> get groupNames => [
    for (final group in proxyGroups)
      if (group['name']?.toString().isNotEmpty == true)
        group['name']!.toString(),
  ];
}

class EnhanceResult {
  const EnhanceResult({
    required this.document,
    this.warnings = const [],
    this.renamedSubscriptionProxies = const {},
    this.dialerMap = const {},
    this.activeChainHops = const {},
  });

  final Map<String, dynamic> document;
  final List<EnhanceWarning> warnings;
  final Map<String, String> renamedSubscriptionProxies;
  final Map<String, String> dialerMap;
  final Map<String, List<ChainHop>> activeChainHops;

  List<EnhanceWarning> get cycleWarnings => [
    for (final warning in warnings)
      if (warning.kind == EnhanceWarningKind.cycleDetected) warning,
  ];
}

ProfileSourceSummary inspectProfileSourceYaml(String content) {
  if (content.trim().isEmpty) {
    return const ProfileSourceSummary();
  }
  final parsed = loadPlainYaml(content);
  if (parsed is! Map) {
    return const ProfileSourceSummary();
  }
  final proxies = _extractMapList(parsed['proxies']);
  final groups = _extractMapList(parsed['proxy-groups']);
  final providers = _extractStringKeys(parsed['proxy-providers']);
  final staticDialers = <String, String>{};
  for (final proxy in proxies) {
    final name = proxy['name']?.toString() ?? '';
    final dialer = proxy['dialer-proxy']?.toString() ?? '';
    if (name.isNotEmpty && dialer.isNotEmpty) {
      staticDialers[name] = dialer;
    }
  }
  return ProfileSourceSummary(
    proxies: proxies,
    proxyGroups: groups,
    proxyProviderNames: providers,
    staticDialers: staticDialers,
  );
}

Future<ProfileSourceSummary> inspectProfileSourceFileTask(String path) {
  return compute(_inspectProfileSourceFile, path);
}

ProfileSourceSummary _inspectProfileSourceFile(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    return const ProfileSourceSummary();
  }
  try {
    return inspectProfileSourceYaml(file.readAsStringSync());
  } catch (_) {
    return const ProfileSourceSummary();
  }
}

ProxyGroup proxyGroupFromYamlMap(Map<String, dynamic> map, {int? profileId}) {
  final rawType = map['type']?.toString() ?? GroupType.Selector.value;
  final type =
      GroupType.values
          .where((item) => item.value.toLowerCase() == rawType.toLowerCase())
          .firstOrNull ??
      GroupType.Selector;
  final normalized = <String, Object?>{
    ...map,
    'id': Snowflake.buildId(null),
    'profileId': profileId,
    'name': map['name']?.toString() ?? '',
    'type': type.value,
    if (map['proxies'] is List)
      'proxies': [for (final item in map['proxies'] as List) item.toString()],
    if (map['use'] is List)
      'use': [for (final item in map['use'] as List) item.toString()],
    if (map.containsKey('use-position'))
      'use-position': usePositionOf(map['use-position']),
  };
  for (final key in proxyGroupTextKeys) {
    final value = normalized[key];
    if (value != null && value is! String) {
      normalized[key] = value.toString();
    }
  }
  return ProxyGroup.fromJson(normalized);
}

Future<String> composeEnhancedSourceYamlTask({
  required String baseYaml,
  ProfileEnhancement? enhancement,
  List<CustomProxy> globalProxies = const [],
  List<ProxyChain> chains = const [],
}) {
  return compute(_composeEnhancedSourceYaml, (
    baseYaml: baseYaml,
    enhancement: enhancement,
    globalProxies: globalProxies,
    chains: chains,
  ));
}

String _composeEnhancedSourceYaml(
  ({
    String baseYaml,
    ProfileEnhancement? enhancement,
    List<CustomProxy> globalProxies,
    List<ProxyChain> chains,
  })
  args,
) {
  final parsed = loadPlainYaml(args.baseYaml);
  final baseDocument = parsed is Map
      ? _deepCopyMap(parsed)
      : <String, dynamic>{};
  final result = composeEnhancedDocument(
    baseDocument: baseDocument,
    enhancement: args.enhancement,
    globalProxies: args.globalProxies,
    chains: args.chains,
  );
  return yaml.encode(result.document);
}

bool hasNormalEnhancements({
  required ProfileEnhancement? enhancement,
  required List<CustomProxy> appProxies,
  required List<ProxyChain> proxyChains,
}) {
  if (proxyChains.any((chain) => chain.enabled && chain.hops.length >= 2)) {
    return true;
  }
  if (enhancement != null) {
    return enhancement.isEffective(appProxies);
  }
  return appProxies.any((proxy) => proxy.globalPrepend);
}

Future<Recipe> enhancedNormalSourceRecipeOf({
  required int profileId,
  required ProfileType type,
  required bool trustInbounds,
  required int? scriptId,
  required ProfileEnhancement? enhancement,
  required List<CustomProxy> appProxies,
  required List<ProxyChain> proxyChains,
  Future<void> Function(Future<void> Function() write)? serializeWrite,
}) async {
  if (!hasNormalEnhancements(
    enhancement: enhancement,
    appProxies: appProxies,
    proxyChains: proxyChains,
  )) {
    return sourceRecipeOf(
      profileId: profileId,
      type: type,
      trustInbounds: trustInbounds,
      scriptId: scriptId,
    );
  }
  final rawPath = await appPath.getProfilePath(profileId.toString());
  final baseYaml = await readTextFileTask(rawPath) ?? '';
  final composedYaml = await composeEnhancedSourceYamlTask(
    baseYaml: baseYaml,
    enhancement: enhancement,
    globalProxies: appProxies,
    chains: proxyChains,
  );
  final outPath = await appPath.getProfileSourcePath(profileId.toString());
  Future<void> writeFile() async {
    final file = File(outPath);
    if (await file.exists() && await file.readAsString() == composedYaml) {
      return;
    }
    await file.writeAsStringAtomically(composedYaml);
  }

  if (serializeWrite != null) {
    await serializeWrite(writeFile);
  } else {
    await writeFile();
  }
  final script = scriptId == null
      ? null
      : await appPath.getScriptPath('$scriptId');
  return Recipe(
    source: outPath,
    inbounds: type != ProfileType.url || trustInbounds,
    system: type != ProfileType.url,
    script: script == null || await readTextFileTask(script) == ''
        ? null
        : script,
    providers: await appPath.getProfileProvidersPath(profileId),
  );
}

typedef _ProxyMergeResult = ({
  List<Map<String, dynamic>> proxies,
  Map<String, String> renamedSubProxies,
  List<String> unattachedProxyNames,
  Map<String, List<String>> groupAttachments,
});

String _claimUniqueProxyName(
  String rawName,
  Set<String> usedProxyNames,
  List<EnhanceWarning> warnings, {
  required bool isSubscription,
}) {
  if (usedProxyNames.add(rawName)) {
    return rawName;
  }
  var index = isSubscription ? 1 : 2;
  while (true) {
    final candidate = isSubscription
        ? (index == 1 ? '$rawName [sub]' : '$rawName [sub $index]')
        : '$rawName [$index]';
    if (usedProxyNames.add(candidate)) {
      warnings.add(
        EnhanceWarning(
          kind: EnhanceWarningKind.proxyRenamed,
          subject: rawName,
          detail: candidate,
        ),
      );
      return candidate;
    }
    index++;
  }
}

_ProxyMergeResult _mergeProxies({
  required List<Map<String, dynamic>> baseProxies,
  required ProfileEnhancement? enhancement,
  required List<CustomProxy> globalProxies,
  required List<EnhanceWarning> warnings,
}) {
  final activeGlobal = enhancement != null
      ? enhancement.activeGlobalProxies(globalProxies)
      : [
          for (final proxy in globalProxies)
            if (proxy.globalPrepend) proxy,
        ];
  final deletedProxyNames = (enhancement?.deletedProxyNames ?? const [])
      .toSet();
  final usedProxyNames = <String>{};
  final renamedSubProxies = <String, String>{};
  final unattachedProxyNames = <String>[];
  final groupAttachments = <String, List<String>>{};

  void collectExtra(
    Map<String, dynamic> definition,
    List<String> attachGroups,
    List<Map<String, dynamic>> target,
  ) {
    final copy = _deepCopyMap(definition);
    final rawName = copy['name']?.toString().trim() ?? '';
    if (rawName.isEmpty) {
      return;
    }
    final finalName = _claimUniqueProxyName(
      rawName,
      usedProxyNames,
      warnings,
      isSubscription: false,
    );
    copy['name'] = finalName;
    target.add(copy);
    final targets = [
      for (final group in attachGroups)
        if (group.trim().isNotEmpty) group.trim(),
    ];
    if (targets.isEmpty) {
      unattachedProxyNames.add(finalName);
    } else {
      for (final group in targets) {
        groupAttachments.putIfAbsent(group, () => []).add(finalName);
      }
    }
  }

  final globalList = <Map<String, dynamic>>[];
  for (final proxy in activeGlobal) {
    collectExtra(proxy.definition, proxy.defaultGroups, globalList);
  }
  final prependList = <Map<String, dynamic>>[];
  for (final entry
      in enhancement?.prependProxies ?? const <ExtraProxyEntry>[]) {
    collectExtra(entry.definition, entry.attachGroups, prependList);
  }

  final keptBaseProxies = <Map<String, dynamic>>[];
  for (final proxy in baseProxies) {
    final rawName = proxy['name']?.toString() ?? '';
    if (rawName.isEmpty || deletedProxyNames.contains(rawName)) {
      continue;
    }
    final finalName = _claimUniqueProxyName(
      rawName,
      usedProxyNames,
      warnings,
      isSubscription: true,
    );
    if (finalName != rawName) {
      proxy['name'] = finalName;
      renamedSubProxies[rawName] = finalName;
    }
    keptBaseProxies.add(proxy);
  }

  final appendList = <Map<String, dynamic>>[];
  for (final entry in enhancement?.appendProxies ?? const <ExtraProxyEntry>[]) {
    collectExtra(entry.definition, entry.attachGroups, appendList);
  }

  for (final proxy in keptBaseProxies) {
    final dialer = proxy['dialer-proxy']?.toString();
    if (dialer != null && renamedSubProxies.containsKey(dialer)) {
      proxy['dialer-proxy'] = renamedSubProxies[dialer];
    }
  }

  return (
    proxies: [...globalList, ...prependList, ...keptBaseProxies, ...appendList],
    renamedSubProxies: renamedSubProxies,
    unattachedProxyNames: unattachedProxyNames,
    groupAttachments: groupAttachments,
  );
}

EnhanceResult composeEnhancedDocument({
  required Map<String, dynamic> baseDocument,
  ProfileEnhancement? enhancement,
  List<CustomProxy> globalProxies = const [],
  List<ProxyChain> chains = const [],
}) {
  final doc = _deepCopyMap(baseDocument);
  final warnings = <EnhanceWarning>[];
  final baseProxies = _extractMapList(doc['proxies']);
  final baseGroups = _extractMapList(doc['proxy-groups']);
  final providerNames = _extractStringKeys(doc['proxy-providers']).toSet();
  final deletedProxyNames = (enhancement?.deletedProxyNames ?? const [])
      .toSet();

  final proxyMerge = _mergeProxies(
    baseProxies: baseProxies,
    enhancement: enhancement,
    globalProxies: globalProxies,
    warnings: warnings,
  );
  final mergedProxies = proxyMerge.proxies;

  for (final group in baseGroups) {
    final members = _extractStringList(group['proxies']);
    if (members != null) {
      group['proxies'] = _dedupStrings([
        for (final member in members)
          if (!deletedProxyNames.contains(member))
            proxyMerge.renamedSubProxies[member] ?? member,
      ]);
    }
  }

  final mergedGroups = _mergeProxyGroups(
    baseGroups: baseGroups,
    enhancement: enhancement,
    unattachedProxyNames: proxyMerge.unattachedProxyNames,
    groupAttachments: proxyMerge.groupAttachments,
    proxyNames: {for (final p in mergedProxies) p['name'].toString()},
    providerNames: providerNames,
    warnings: warnings,
  );

  final activeChainHops = <String, List<ChainHop>>{};
  _applyProxyChains(
    proxies: mergedProxies,
    groups: mergedGroups,
    chains: chains,
    warnings: warnings,
    activeChainHops: activeChainHops,
  );

  final dialerMap = {
    for (final proxy in mergedProxies)
      if ((proxy['name']?.toString().isNotEmpty ?? false) &&
          (proxy['dialer-proxy']?.toString().isNotEmpty ?? false))
        proxy['name'].toString(): proxy['dialer-proxy'].toString(),
  };

  for (final cycle in detectDocumentCycles(
    proxies: mergedProxies,
    groups: mergedGroups,
  )) {
    warnings.add(
      EnhanceWarning(
        kind: EnhanceWarningKind.cycleDetected,
        subject: cycle.first,
        detail: cycle.join(' → '),
        cyclePath: cycle,
      ),
    );
  }

  doc['proxies'] = mergedProxies;
  if (mergedGroups.isNotEmpty || doc.containsKey('proxy-groups')) {
    doc['proxy-groups'] = mergedGroups;
  }

  return EnhanceResult(
    document: doc,
    warnings: warnings,
    renamedSubscriptionProxies: proxyMerge.renamedSubProxies,
    dialerMap: dialerMap,
    activeChainHops: activeChainHops,
  );
}

EnhanceResult applyChainsToDocument({
  required Map<String, dynamic> baseDocument,
  required List<ProxyChain> chains,
}) {
  final doc = _deepCopyMap(baseDocument);
  final proxies = _extractMapList(doc['proxies']);
  final groups = _extractMapList(doc['proxy-groups']);
  final warnings = <EnhanceWarning>[];
  final activeChainHops = <String, List<ChainHop>>{};
  _applyProxyChains(
    proxies: proxies,
    groups: groups,
    chains: chains,
    warnings: warnings,
    activeChainHops: activeChainHops,
  );
  doc['proxies'] = proxies;
  if (groups.isNotEmpty || doc.containsKey('proxy-groups')) {
    doc['proxy-groups'] = groups;
  }
  return EnhanceResult(
    document: doc,
    warnings: warnings,
    activeChainHops: activeChainHops,
  );
}

List<Map<String, dynamic>> _mergeProxyGroups({
  required List<Map<String, dynamic>> baseGroups,
  required ProfileEnhancement? enhancement,
  required List<String> unattachedProxyNames,
  required Map<String, List<String>> groupAttachments,
  required Set<String> proxyNames,
  required Set<String> providerNames,
  required List<EnhanceWarning> warnings,
}) {
  final deletedGroupNames = (enhancement?.deletedGroupNames ?? const [])
      .toSet();
  final editedGroups = enhancement?.editedGroups ?? const {};
  final renamedGroups = <String, String>{};

  final processedBase = <Map<String, dynamic>>[];
  for (final group in baseGroups) {
    final originalName = group['name']?.toString() ?? '';
    if (originalName.isEmpty || deletedGroupNames.contains(originalName)) {
      continue;
    }
    final edit = editedGroups[originalName];
    if (edit == null) {
      processedBase.add(group);
      continue;
    }
    final merged = _applyGroupEdit(group, edit);
    final newName = merged['name']?.toString() ?? originalName;
    if (newName != originalName) {
      renamedGroups[originalName] = newName;
    }
    processedBase.add(merged);
  }

  if (renamedGroups.isNotEmpty) {
    for (final group in processedBase) {
      final members = _extractStringList(group['proxies']);
      if (members != null) {
        group['proxies'] = _dedupStrings([
          for (final member in members) renamedGroups[member] ?? member,
        ]);
      }
    }
  }

  final seenNames = <String>{};
  final combined = <Map<String, dynamic>>[];

  void addGroup(Map<String, dynamic> map) {
    final name = map['name']?.toString().trim() ?? '';
    if (name.isEmpty || !seenNames.add(name)) {
      return;
    }
    combined.add(map);
  }

  for (final group in enhancement?.prependGroups ?? const <ProxyGroup>[]) {
    addGroup(_deepCopyMap(group.definition));
  }
  for (final group in processedBase) {
    addGroup(group);
  }
  for (final group in enhancement?.appendGroups ?? const <ProxyGroup>[]) {
    addGroup(_deepCopyMap(group.definition));
  }

  final customOrder = enhancement?.groupOrder;
  final ordered = customOrder != null && customOrder.isNotEmpty
      ? _reorderGroups(combined, customOrder)
      : combined;

  final autoAttach = enhancement?.autoAttachFirstSelect ?? true;
  if (groupAttachments.isNotEmpty) {
    for (final group in ordered) {
      final name = group['name']?.toString() ?? '';
      final attached = groupAttachments[name];
      if (attached == null || attached.isEmpty) {
        continue;
      }
      final existing = _extractStringList(group['proxies']) ?? const <String>[];
      group['proxies'] = _dedupStrings([...attached, ...existing]);
    }
  }

  if (autoAttach && unattachedProxyNames.isNotEmpty) {
    bool isSelect(Map<String, dynamic> g) {
      final type = g['type']?.toString().toLowerCase();
      return type == 'select' || type == 'selector';
    }

    final firstSelect = ordered.firstWhere(
      (g) => isSelect(g) && g['name']?.toString() != 'GLOBAL',
      orElse: () =>
          ordered.firstWhere(isSelect, orElse: () => const <String, dynamic>{}),
    );
    if (firstSelect.isNotEmpty) {
      final existing =
          _extractStringList(firstSelect['proxies']) ?? const <String>[];
      firstSelect['proxies'] = _dedupStrings([
        ...unattachedProxyNames,
        ...existing,
      ]);
    }
  }

  _cleanupProxyGroups(
    groups: ordered,
    proxyNames: proxyNames,
    providerNames: providerNames,
    warnings: warnings,
  );
  return ordered;
}

Map<String, dynamic> _applyGroupEdit(
  Map<String, dynamic> baseGroup,
  ProxyGroupEdit edit,
) {
  final result = _deepCopyMap(baseGroup);
  final def = _deepCopyMap(edit.group.definition);

  const managedOptionalKeys = {
    'proxies',
    'use',
    'use-position',
    'url',
    'interval',
    'timeout',
    'max-failed-times',
    'empty-fallback',
    'lazy',
    'disable-udp',
    'filter',
    'exclude-filter',
    'exclude-type',
    'expected-status',
    'include-all',
    'include-all-proxies',
    'include-all-providers',
    'hidden',
    'icon',
    'tolerance',
    'policy-priority',
    'default-selected',
    'strategy',
    'hash-key',
  };

  for (final key in managedOptionalKeys) {
    if (!def.containsKey(key)) {
      result.remove(key);
    }
  }
  result.addAll(def);

  if (!edit.replaceProxies) {
    final baseMembers = _extractStringList(baseGroup['proxies']) ?? const [];
    final removed = edit.removedProxies.toSet();
    final mergedMembers = _dedupStrings([
      ...edit.addedProxies,
      for (final member in baseMembers)
        if (!removed.contains(member)) member,
    ]);
    if (mergedMembers.isNotEmpty) {
      result['proxies'] = mergedMembers;
    } else {
      result.remove('proxies');
    }
  }

  return result;
}

List<Map<String, dynamic>> _reorderGroups(
  List<Map<String, dynamic>> groups,
  List<String> order,
) {
  final byName = {for (final group in groups) group['name'].toString(): group};
  final result = <Map<String, dynamic>>[];
  final placed = <String>{};
  for (final name in order) {
    final group = byName[name];
    if (group != null && placed.add(name)) {
      result.add(group);
    }
  }
  for (final group in groups) {
    final name = group['name'].toString();
    if (placed.add(name)) {
      result.add(group);
    }
  }
  return result;
}

void _cleanupProxyGroups({
  required List<Map<String, dynamic>> groups,
  required Set<String> proxyNames,
  required Set<String> providerNames,
  required List<EnhanceWarning> warnings,
}) {
  final groupNames = {for (final g in groups) g['name'].toString()};
  final validOutbounds = {..._builtInOutbounds, ...proxyNames, ...groupNames};

  for (final group in groups) {
    final rawUse = _extractStringList(group['use']);
    List<String> validUse = const [];
    if (rawUse != null) {
      validUse = [
        for (final item in rawUse)
          if (providerNames.contains(item)) item,
      ];
      if (validUse.isNotEmpty) {
        group['use'] = validUse;
      } else {
        group.remove('use');
        group.remove('use-position');
      }
    }

    final rawProxies = _extractStringList(group['proxies']);
    if (rawProxies != null) {
      final filtered = validUse.isNotEmpty
          ? _dedupStrings(rawProxies)
          : _dedupStrings([
              for (final item in rawProxies)
                if (validOutbounds.contains(item)) item,
            ]);
      if (filtered.isNotEmpty) {
        group['proxies'] = filtered;
      } else {
        group.remove('proxies');
      }
    }

    final hasIncludeAll =
        group['include-all'] == true ||
        group['include-all-proxies'] == true ||
        group['include-all-providers'] == true;
    final hasMembers =
        (_extractStringList(group['proxies']) ?? const []).isNotEmpty;
    if (!hasIncludeAll && validUse.isEmpty && !hasMembers) {
      group['proxies'] = ['DIRECT'];
      warnings.add(
        EnhanceWarning(
          kind: EnhanceWarningKind.emptyGroupFallback,
          subject: group['name']?.toString() ?? '',
        ),
      );
    }
  }
}
