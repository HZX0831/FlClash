part of 'profile_enhance.dart';

const _nonSelectOnlyGroupKeys = {
  'tolerance',
  'strategy',
  'hash-key',
  'policy-priority',
};

void _applyProxyChains({
  required List<Map<String, dynamic>> proxies,
  required List<Map<String, dynamic>> groups,
  required List<ProxyChain> chains,
  required List<EnhanceWarning> warnings,
  required Map<String, List<ChainHop>> activeChainHops,
}) {
  final enabledChains = [
    for (final chain in chains)
      if (chain.enabled && chain.hops.length >= 2) chain,
  ];
  if (enabledChains.isEmpty) {
    return;
  }

  _isolateGeneratedChains(proxies: proxies, groups: groups);

  final originalProxiesByName = {
    for (final proxy in proxies) proxy['name'].toString(): proxy,
  };
  final groupsByName = {
    for (final group in groups) group['name'].toString(): group,
  };
  final usedGeneratedNames = {
    ...originalProxiesByName.keys,
    ...groupsByName.keys,
  };

  for (final chain in enabledChains) {
    final targetGroup = groupsByName[chain.targetGroup];
    if (targetGroup == null) {
      warnings.add(
        EnhanceWarning(
          kind: EnhanceWarningKind.chainTargetMissing,
          subject: chain.generatedName,
          detail: chain.targetGroup,
        ),
      );
      continue;
    }

    var chainName = chain.generatedName;
    if (!usedGeneratedNames.add(chainName)) {
      var idx = 2;
      while (true) {
        final candidate = '$chainName ($idx)';
        if (usedGeneratedNames.add(candidate)) {
          chainName = candidate;
          break;
        }
        idx++;
      }
    }

    final hops = chain.hops;
    final missingHop = _findMissingHop(
      hops: hops,
      targetGroupName: chain.targetGroup,
      proxiesByName: originalProxiesByName,
      groupsByName: groupsByName,
    );

    final loopPath = missingHop == null
        ? _chainDraftCycle(
            hops: hops,
            targetGroupName: chain.targetGroup,
            proxies: proxies,
            groups: groups,
          )
        : null;

    if (missingHop != null || loopPath != null) {
      if (missingHop != null) {
        warnings.add(
          EnhanceWarning(
            kind: EnhanceWarningKind.chainHopMissing,
            subject: chainName,
            detail: missingHop,
          ),
        );
      } else if (loopPath != null) {
        warnings.add(
          EnhanceWarning(
            kind: EnhanceWarningKind.cycleDetected,
            subject: chainName,
            detail: loopPath.join(' → '),
            cyclePath: loopPath,
          ),
        );
      }
      // Fail closed so a broken chain rejects instead of leaking on a bare node.
      proxies.add({'name': chainName, 'type': 'reject'});
    } else {
      var previousName = hops.first.name;
      for (var i = 1; i < hops.length; i++) {
        final isExit = i == hops.length - 1;
        final hopNodeName = isExit ? chainName : '$chainName · $i';
        usedGeneratedNames.add(hopNodeName);
        final cloned = _deepCopyMap(originalProxiesByName[hops[i].name]!);
        cloned['name'] = hopNodeName;
        cloned['dialer-proxy'] = previousName;
        proxies.add(cloned);
        previousName = hopNodeName;
      }
    }

    if (chain.pinGroupAsSelect &&
        targetGroup['type']?.toString().toLowerCase() != 'select') {
      targetGroup['type'] = 'select';
      for (final key in _nonSelectOnlyGroupKeys) {
        targetGroup.remove(key);
      }
    }

    final existingMembers = _extractStringList(targetGroup['proxies']) ?? [];
    targetGroup['proxies'] = _dedupStrings([chainName, ...existingMembers]);
    activeChainHops[chainName] = hops;
  }
}

void _isolateGeneratedChains({
  required List<Map<String, dynamic>> proxies,
  required List<Map<String, dynamic>> groups,
}) {
  final hasGlobal = groups.any((g) => g['name']?.toString() == 'GLOBAL');
  if (!hasGlobal) {
    groups.add({
      'name': 'GLOBAL',
      'type': 'select',
      'proxies': [
        'DIRECT',
        'REJECT',
        for (final proxy in proxies)
          if (proxy['name']?.toString().isNotEmpty == true)
            proxy['name'].toString(),
        for (final group in groups)
          if (group['name']?.toString().isNotEmpty == true)
            group['name'].toString(),
      ],
    });
  }

  final escapedPrefix = RegExp.escape(proxyChainPrefix);
  final exclusion = '^(?!$escapedPrefix)';
  for (final group in groups) {
    final includesAll =
        group['include-all'] == true || group['include-all-proxies'] == true;
    if (!includesAll) {
      continue;
    }
    final rawFilter = group['filter']?.toString() ?? '';
    if (rawFilter.isEmpty) {
      group['filter'] = '$exclusion.*';
      continue;
    }
    final segments = rawFilter.split('`');
    group['filter'] = [
      for (final segment in segments)
        if (segment.startsWith(exclusion))
          segment
        else
          '$exclusion.*(?:$segment)',
    ].join('`');
  }
}

String? _findMissingHop({
  required List<ChainHop> hops,
  required String targetGroupName,
  required Map<String, Map<String, dynamic>> proxiesByName,
  required Map<String, Map<String, dynamic>> groupsByName,
}) {
  if (hops.length < 2) {
    return 'hops<2';
  }
  final entry = hops.first;
  if (entry.kind == ChainHopKind.group) {
    if (!groupsByName.containsKey(entry.name) ||
        entry.name == targetGroupName) {
      return entry.name;
    }
  } else {
    if (isProxyChainName(entry.name) ||
        !proxiesByName.containsKey(entry.name)) {
      return entry.name;
    }
  }
  final seenNodes = <String>{if (entry.kind == ChainHopKind.node) entry.name};
  for (var i = 1; i < hops.length; i++) {
    final hop = hops[i];
    if (hop.kind != ChainHopKind.node ||
        isProxyChainName(hop.name) ||
        !proxiesByName.containsKey(hop.name) ||
        !seenNodes.add(hop.name)) {
      return hop.name;
    }
  }
  return null;
}

List<String>? validateChainDraft({
  required List<ChainHop> hops,
  required String targetGroupName,
  required List<Map<String, dynamic>> proxies,
  required List<Map<String, dynamic>> groups,
}) {
  return _chainDraftCycle(
    hops: hops,
    targetGroupName: targetGroupName,
    proxies: proxies,
    groups: groups,
  );
}

List<String>? _chainDraftCycle({
  required List<ChainHop> hops,
  required String targetGroupName,
  required List<Map<String, dynamic>> proxies,
  required List<Map<String, dynamic>> groups,
}) {
  if (hops.length < 2) {
    return null;
  }
  final entry = hops.first;
  if (entry.kind == ChainHopKind.group && entry.name == targetGroupName) {
    return [targetGroupName, entry.name];
  }
  const tempChainName = '${proxyChainPrefix}__draft__';
  final tempProxies = [
    ...proxies,
    for (var i = 1; i < hops.length; i++)
      {
        'name': i == hops.length - 1 ? tempChainName : '$tempChainName · $i',
        'dialer-proxy': i == 1 ? entry.name : '$tempChainName · ${i - 1}',
      },
  ];
  final tempGroups = [
    for (final group in groups)
      if (group['name']?.toString() == targetGroupName)
        {
          ...group,
          'proxies': [tempChainName, ...?_extractStringList(group['proxies'])],
        }
      else
        group,
  ];
  final cycles = detectDocumentCycles(proxies: tempProxies, groups: tempGroups);
  if (cycles.isEmpty) {
    return null;
  }
  for (final cycle in cycles) {
    if (cycle.any(
      (node) => node.startsWith(tempChainName) || node == targetGroupName,
    )) {
      return [
        for (final node in cycle)
          node.startsWith(tempChainName) ? hops.last.name : node,
      ];
    }
  }
  return null;
}

/// Detects all directed cycles across `proxies[*].dialer-proxy` and
/// `proxy-groups[*].proxies` using three-color DFS.
List<List<String>> detectDocumentCycles({
  required List<Map<String, dynamic>> proxies,
  required List<Map<String, dynamic>> groups,
}) {
  final adjacency = <String, List<String>>{};
  final allProxyNames = <String>[];
  for (final proxy in proxies) {
    final name = proxy['name']?.toString() ?? '';
    if (name.isEmpty) {
      continue;
    }
    allProxyNames.add(name);
    final dialer = proxy['dialer-proxy']?.toString() ?? '';
    if (dialer.isNotEmpty) {
      adjacency.putIfAbsent(name, () => []).add(dialer);
    }
  }
  for (final group in groups) {
    final name = group['name']?.toString() ?? '';
    if (name.isEmpty) {
      continue;
    }
    final members = <String>[...?_extractStringList(group['proxies'])];
    final unfilteredIncludeAll =
        (group['include-all'] == true ||
            group['include-all-proxies'] == true) &&
        (group['filter']?.toString().isEmpty ?? true) &&
        (group['exclude-filter']?.toString().isEmpty ?? true) &&
        (group['exclude-type']?.toString().isEmpty ?? true);
    if (unfilteredIncludeAll) {
      for (final proxyName in allProxyNames) {
        if (!isProxyChainName(proxyName)) {
          members.add(proxyName);
        }
      }
    }
    adjacency[name] = _dedupStrings(members);
  }

  final color = <String, int>{};
  final stack = <String>[];
  final stackIndex = <String, int>{};
  final seenSignatures = <String>{};
  final cycles = <List<String>>[];

  void dfs(String node) {
    color[node] = 1;
    stackIndex[node] = stack.length;
    stack.add(node);
    for (final next in adjacency[node] ?? const <String>[]) {
      final state = color[next] ?? 0;
      if (state == 1) {
        final start = stackIndex[next]!;
        final cycle = [...stack.sublist(start), next];
        final signature = cycle.join('->');
        if (seenSignatures.add(signature)) {
          cycles.add(cycle);
        }
      } else if (state == 0 && adjacency.containsKey(next)) {
        dfs(next);
      }
    }
    stack.removeLast();
    stackIndex.remove(node);
    color[node] = 2;
  }

  for (final node in adjacency.keys) {
    if ((color[node] ?? 0) == 0) {
      dfs(node);
    }
  }
  return cycles;
}

List<Map<String, dynamic>> _extractMapList(Object? raw) {
  if (raw is! List) {
    return [];
  }
  return [
    for (final item in raw)
      if (item is Map) _deepCopyMap(item),
  ];
}

List<String>? _extractStringList(Object? raw) {
  if (raw is! List) {
    return null;
  }
  return [for (final item in raw) item.toString()];
}

List<String> _extractStringKeys(Object? raw) {
  if (raw is! Map) {
    return const [];
  }
  return [for (final key in raw.keys) key.toString()];
}

List<String> _dedupStrings(Iterable<String> items) {
  final seen = <String>{};
  return [
    for (final item in items)
      if (seen.add(item)) item,
  ];
}

Map<String, dynamic> _deepCopyMap(Map raw) {
  return {
    for (final MapEntry(:key, :value) in raw.entries)
      key.toString(): _deepCopyValue(value),
  };
}

Object? _deepCopyValue(Object? value) => switch (value) {
  Map() => _deepCopyMap(value),
  List() => [for (final item in value) _deepCopyValue(item)],
  _ => value,
};
