import 'package:fl_clash/common/common.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'clash_config.dart';

part 'generated/profile_enhancement.freezed.dart';
part 'generated/profile_enhancement.g.dart';

const proxyChainPrefix = '🔗\u{2009}';

bool isProxyChainName(String name) => name.startsWith(proxyChainPrefix);

String formatProxyChainName(List<ChainHop> hops, {String? customName}) {
  final trimmed = customName?.trim() ?? '';
  if (trimmed.isNotEmpty) {
    return isProxyChainName(trimmed) ? trimmed : '$proxyChainPrefix$trimmed';
  }
  if (hops.isEmpty) {
    return proxyChainPrefix;
  }
  final joined = [for (final hop in hops) hop.name].join(' → ');
  return '$proxyChainPrefix$joined';
}

enum ChainHopKind { node, group }

@freezed
abstract class ChainHop with _$ChainHop {
  const factory ChainHop({required ChainHopKind kind, required String name}) =
      _ChainHop;

  factory ChainHop.fromJson(Map<String, Object?> json) =>
      _$ChainHopFromJson(json);
}

@freezed
abstract class ExtraProxyEntry with _$ExtraProxyEntry {
  const factory ExtraProxyEntry({
    required String id,
    @Default({}) Map<String, dynamic> definition,
    @Default([]) List<String> attachGroups,
  }) = _ExtraProxyEntry;

  factory ExtraProxyEntry.fromJson(Map<String, Object?> json) =>
      _$ExtraProxyEntryFromJson(json);
}

extension ExtraProxyEntryExt on ExtraProxyEntry {
  String get name => definition['name']?.toString() ?? '';

  String get type => definition['type']?.toString() ?? '';

  String? get server => definition['server']?.toString();

  int? get port => switch (definition['port']) {
    final int port => port,
    final Object port => int.tryParse(port.toString()),
    null => null,
  };

  String? get address {
    final host = server;
    if (host == null || host.isEmpty) {
      return null;
    }
    final port = this.port;
    return port == null ? host : '$host:$port';
  }
}

@freezed
abstract class ProxyGroupEdit with _$ProxyGroupEdit {
  const factory ProxyGroupEdit({
    required String originalName,
    required ProxyGroup group,
    @Default([]) List<String> addedProxies,
    @Default([]) List<String> removedProxies,
    @Default(false) bool replaceProxies,
  }) = _ProxyGroupEdit;

  factory ProxyGroupEdit.fromJson(Map<String, Object?> json) =>
      _$ProxyGroupEditFromJson(json);
}

@freezed
abstract class ProfileEnhancement with _$ProfileEnhancement {
  const factory ProfileEnhancement({
    required int profileId,
    @Default(true) bool enableGlobalProxies,
    @Default([]) List<int> excludedGlobalProxyIds,
    @Default([]) List<ExtraProxyEntry> prependProxies,
    @Default([]) List<ExtraProxyEntry> appendProxies,
    @Default([]) List<String> deletedProxyNames,
    @Default(true) bool autoAttachFirstSelect,
    @Default([]) List<ProxyGroup> prependGroups,
    @Default([]) List<ProxyGroup> appendGroups,
    @Default({}) Map<String, ProxyGroupEdit> editedGroups,
    @Default([]) List<String> deletedGroupNames,
    List<String>? groupOrder,
  }) = _ProfileEnhancement;

  factory ProfileEnhancement.fromJson(Map<String, Object?> json) =>
      _$ProfileEnhancementFromJson(json);
}

extension ProfileEnhancementExt on ProfileEnhancement {
  bool get hasLocalOverrides =>
      prependProxies.isNotEmpty ||
      appendProxies.isNotEmpty ||
      deletedProxyNames.isNotEmpty ||
      prependGroups.isNotEmpty ||
      appendGroups.isNotEmpty ||
      editedGroups.isNotEmpty ||
      deletedGroupNames.isNotEmpty ||
      (groupOrder?.isNotEmpty == true);

  List<CustomProxy> activeGlobalProxies(Iterable<CustomProxy> allProxies) {
    if (!enableGlobalProxies) {
      return const [];
    }
    final excluded = excludedGlobalProxyIds.toSet();
    return [
      for (final proxy in allProxies)
        if (proxy.globalPrepend && !excluded.contains(proxy.id)) proxy,
    ];
  }

  bool isEffective(Iterable<CustomProxy> allProxies) =>
      hasLocalOverrides || activeGlobalProxies(allProxies).isNotEmpty;
}

@freezed
abstract class ProxyChain with _$ProxyChain {
  const factory ProxyChain({
    @JsonKey(fromJson: Snowflake.buildId) required int id,
    required int profileId,
    required String targetGroup,
    required String name,
    @Default([]) List<ChainHop> hops,
    @Default(true) bool enabled,
    @Default(true) bool pinGroupAsSelect,
    String? previousSelection,
    String? order,
  }) = _ProxyChain;

  factory ProxyChain.fromJson(Map<String, Object?> json) =>
      _$ProxyChainFromJson(json);
}

extension ProxyChainExt on ProxyChain {
  String get generatedName => formatProxyChainName(hops, customName: name);
}
