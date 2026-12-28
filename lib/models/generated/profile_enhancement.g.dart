// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../profile_enhancement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChainHop _$ChainHopFromJson(Map<String, dynamic> json) => _ChainHop(
  kind: $enumDecode(_$ChainHopKindEnumMap, json['kind']),
  name: json['name'] as String,
);

Map<String, dynamic> _$ChainHopToJson(_ChainHop instance) => <String, dynamic>{
  'kind': _$ChainHopKindEnumMap[instance.kind]!,
  'name': instance.name,
};

const _$ChainHopKindEnumMap = {
  ChainHopKind.node: 'node',
  ChainHopKind.group: 'group',
};

_ExtraProxyEntry _$ExtraProxyEntryFromJson(Map<String, dynamic> json) =>
    _ExtraProxyEntry(
      id: json['id'] as String,
      definition: json['definition'] as Map<String, dynamic>? ?? const {},
      attachGroups:
          (json['attachGroups'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ExtraProxyEntryToJson(_ExtraProxyEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'definition': instance.definition,
      'attachGroups': instance.attachGroups,
    };

_ProxyGroupEdit _$ProxyGroupEditFromJson(Map<String, dynamic> json) =>
    _ProxyGroupEdit(
      originalName: json['originalName'] as String,
      group: ProxyGroup.fromJson(json['group'] as Map<String, dynamic>),
      addedProxies:
          (json['addedProxies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      removedProxies:
          (json['removedProxies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      replaceProxies: json['replaceProxies'] as bool? ?? false,
    );

Map<String, dynamic> _$ProxyGroupEditToJson(_ProxyGroupEdit instance) =>
    <String, dynamic>{
      'originalName': instance.originalName,
      'group': instance.group,
      'addedProxies': instance.addedProxies,
      'removedProxies': instance.removedProxies,
      'replaceProxies': instance.replaceProxies,
    };

_ProfileEnhancement _$ProfileEnhancementFromJson(Map<String, dynamic> json) =>
    _ProfileEnhancement(
      profileId: (json['profileId'] as num).toInt(),
      enableGlobalProxies: json['enableGlobalProxies'] as bool? ?? true,
      excludedGlobalProxyIds:
          (json['excludedGlobalProxyIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      prependProxies:
          (json['prependProxies'] as List<dynamic>?)
              ?.map((e) => ExtraProxyEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      appendProxies:
          (json['appendProxies'] as List<dynamic>?)
              ?.map((e) => ExtraProxyEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      deletedProxyNames:
          (json['deletedProxyNames'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      autoAttachFirstSelect: json['autoAttachFirstSelect'] as bool? ?? true,
      prependGroups:
          (json['prependGroups'] as List<dynamic>?)
              ?.map((e) => ProxyGroup.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      appendGroups:
          (json['appendGroups'] as List<dynamic>?)
              ?.map((e) => ProxyGroup.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      editedGroups:
          (json['editedGroups'] as Map<String, dynamic>?)?.map(
            (k, e) =>
                MapEntry(k, ProxyGroupEdit.fromJson(e as Map<String, dynamic>)),
          ) ??
          const {},
      deletedGroupNames:
          (json['deletedGroupNames'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      groupOrder: (json['groupOrder'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$ProfileEnhancementToJson(_ProfileEnhancement instance) =>
    <String, dynamic>{
      'profileId': instance.profileId,
      'enableGlobalProxies': instance.enableGlobalProxies,
      'excludedGlobalProxyIds': instance.excludedGlobalProxyIds,
      'prependProxies': instance.prependProxies,
      'appendProxies': instance.appendProxies,
      'deletedProxyNames': instance.deletedProxyNames,
      'autoAttachFirstSelect': instance.autoAttachFirstSelect,
      'prependGroups': instance.prependGroups,
      'appendGroups': instance.appendGroups,
      'editedGroups': instance.editedGroups,
      'deletedGroupNames': instance.deletedGroupNames,
      'groupOrder': instance.groupOrder,
    };

_ProxyChain _$ProxyChainFromJson(Map<String, dynamic> json) => _ProxyChain(
  id: Snowflake.buildId((json['id'] as num?)?.toInt()),
  profileId: (json['profileId'] as num).toInt(),
  targetGroup: json['targetGroup'] as String,
  name: json['name'] as String,
  hops:
      (json['hops'] as List<dynamic>?)
          ?.map((e) => ChainHop.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  enabled: json['enabled'] as bool? ?? true,
  pinGroupAsSelect: json['pinGroupAsSelect'] as bool? ?? true,
  previousSelection: json['previousSelection'] as String?,
  order: json['order'] as String?,
);

Map<String, dynamic> _$ProxyChainToJson(_ProxyChain instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profileId': instance.profileId,
      'targetGroup': instance.targetGroup,
      'name': instance.name,
      'hops': instance.hops,
      'enabled': instance.enabled,
      'pinGroupAsSelect': instance.pinGroupAsSelect,
      'previousSelection': instance.previousSelection,
      'order': instance.order,
    };
