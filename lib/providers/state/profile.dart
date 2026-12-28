part of '../state.dart';

@riverpod
ProfilesState profilesState(Ref ref) {
  final currentProfileId = ref.watch(currentProfileIdProvider);
  final profiles = ref.watch(profilesProvider);
  return ProfilesState(profiles: profiles, currentProfileId: currentProfileId);
}

@riverpod
Profile? currentProfile(Ref ref) {
  final profileId = ref.watch(currentProfileIdProvider);
  return ref.watch(
    profilesProvider.select((state) => state.getProfile(profileId)),
  );
}

@riverpod
Profile? profile(Ref ref, int? profileId) {
  return ref.watch(
    profilesProvider.select((state) => state.getProfile(profileId)),
  );
}

@Riverpod(retry: _noRetry)
Future<ProfileSourceSummary> profileSourceSummary(
  Ref ref,
  int profileId,
) async {
  final (type, _) = ref.watch(
    profileProvider(profileId).select((p) => (p?.type, p?.lastUpdateDate)),
  );
  if (type == null || type == ProfileType.custom) {
    return const ProfileSourceSummary();
  }
  final path = await appPath.getProfilePath(profileId.toString());
  return inspectProfileSourceFileTask(path);
}

@Riverpod(retry: _noRetry)
Future<EnhanceResult> profileEnhancedPreview(Ref ref, int profileId) async {
  final type = ref.watch(profileProvider(profileId).select((p) => p?.type));
  final chains = await ref.watch(proxyChainsProvider(profileId).future);
  if (type == ProfileType.custom) {
    final groups = await ref.watch(proxyGroupsProvider(profileId).future);
    final proxies = await ref.watch(customProxiesProvider.future);
    final dialers = await ref.watch(proxyDialersProvider(profileId).future);
    final baseDoc = <String, dynamic>{
      'proxies': appProxiesPayload(proxies, dialers: dialers, groups: groups),
      'proxy-groups': [for (final group in groups) group.definition],
    };
    return applyChainsToDocument(baseDocument: baseDoc, chains: chains);
  }
  final summary = await ref.watch(
    profileSourceSummaryProvider(profileId).future,
  );
  final enhancement = await ref.watch(enhancementProvider(profileId).future);
  final globalProxies = await ref.watch(customProxiesProvider.future);
  return composeEnhancedDocument(
    baseDocument: {
      'proxies': summary.proxies,
      'proxy-groups': summary.proxyGroups,
      'proxy-providers': {
        for (final name in summary.proxyProviderNames) name: const {},
      },
    },
    enhancement: enhancement,
    globalProxies: globalProxies,
    chains: chains,
  );
}

/// Null for a custom profile, whose groups are the app's own; the patch adds no
/// outbound, so the source recipe alone names them.
@Riverpod(retry: _noRetry)
Future<ProfilePreview?> sourcePreview(Ref ref, int profileId) async {
  final (type, scriptId, trust, _) = ref.watch(
    profileProvider(profileId).select(
      (p) => (p?.type, p?.scriptId, p?.trustInbounds, p?.lastUpdateDate),
    ),
  );
  if (type == null || type == ProfileType.custom) {
    return null;
  }
  if (scriptId != null) {
    await ref.watch(
      scriptsProvider.selectAsync(
        (scripts) => scripts.firstWhereOrNull((item) => item.id == scriptId),
      ),
    );
  }
  final coreHandler = ref.read(coreHandlerProvider);
  final enhancementState = ref.watch(enhancementProvider(profileId));
  final chainsState = ref.watch(proxyChainsProvider(profileId));
  final globalProxiesState = ref.watch(customProxiesProvider);
  final fallback =
      (!enhancementState.hasValue ||
          !chainsState.hasValue ||
          !globalProxiesState.hasValue)
      ? await database.readApart(_sourcePreviewReader(profileId))
      : null;
  final enhancement = enhancementState.value ?? fallback?.enhancement;
  final chains = chainsState.value ?? fallback?.proxyChains ?? const [];
  final globalProxies =
      globalProxiesState.value ?? fallback?.appProxies ?? const [];
  return coreHandler.previewProfile(
    await enhancedNormalSourceRecipeOf(
      profileId: profileId,
      type: type,
      trustInbounds: trust ?? false,
      scriptId: scriptId,
      enhancement: enhancement,
      appProxies: globalProxies,
      proxyChains: chains,
    ),
  );
}

Map<String, Object?> _outboundsOf(ProfilePreview preview) => {
  'proxies': [
    for (final item in preview.proxies) {'name': item.name, 'type': item.type},
  ],
  'proxy-groups': [
    for (final item in preview.proxyGroups)
      {'name': item.name, 'type': item.type},
  ],
};

@Riverpod(retry: _noRetry)
Future<ClashConfig> clashConfig(Ref ref, int profileId) async {
  final preview = await ref.watch(sourcePreviewProvider(profileId).future);
  if (preview == null) {
    return const ClashConfig();
  }
  return clashConfigTask({
    ..._outboundsOf(preview),
    'rules': preview.matchRules,
  });
}

@Riverpod(retry: _noRetry)
Future<TailnetProxies> tailnetTargets(Ref ref, int id) async {
  final type = ref.watch(profileProvider(id).select((p) => p?.type));
  if (type == ProfileType.custom) {
    final groups = ref.watch(proxyGroupsProvider(id)).requireValue;
    final proxies = ref.watch(customProxiesProvider).requireValue;
    final names = {for (final group in groups) ...?group.proxies};
    return tailnetProxiesOf({
      'proxy-groups': [
        for (final g in groups) {'name': g.name, 'type': g.type.name},
      ],
      'proxies': [
        for (final p in proxies)
          if (names.contains(p.name)) p.definition,
      ],
    });
  }
  final preview = await ref.watch(sourcePreviewProvider(id).future);
  return tailnetProxiesOf(preview == null ? const {} : _outboundsOf(preview));
}

@Riverpod(retry: _noRetry)
Future<String?> profileMatchTarget(Ref ref, int profileId) async {
  final preview = await ref.watch(sourcePreviewProvider(profileId).future);
  return preview == null ? null : lastMatchTarget(preview.matchRules);
}

/// What the user set over the profile: a custom profile's own settings over
/// the app's TUN overrides, or the app's overrides for any other profile.
@riverpod
ProfileOverrides profileOverrides(Ref ref, int? profileId) {
  final profile = ref.watch(profileProvider(profileId));
  return profile?.type == ProfileType.custom
      ? ref.watch(
          patchClashConfigProvider.select(
            (state) => profile!.overrides.overAppTun(
              state.tunOverride,
              state.tunOverrideKeys,
            ),
          ),
        )
      : ref.watch(
          patchClashConfigProvider.select(
            (state) => ProfileOverrides(
              tailscaleDialerProxy: profile?.overrides.tailscaleDialerProxy,
              dns: state.dns,
              dnsOverrideKeys: state.dnsOverrideKeys.intersection(
                DnsOverrideKey.normalProfileKeys,
              ),
              tun: state.tunOverride,
              tunOverrideKeys: state.tunOverrideKeys,
            ),
          ),
        );
}

@riverpod
Future<SetupState> setupState(Ref ref, int? profileId) async {
  final profile = ref.watch(profileProvider(profileId));
  final scriptId = profile?.scriptId;
  final profileLastUpdateDate = profile?.lastUpdateDate?.millisecondsSinceEpoch;
  final profileType = profile?.type ?? ProfileType.file;
  final overrides = ref.watch(profileOverridesProvider(profileId));
  final allProfileProviders = ref.watch(profileProvidersProvider);
  final mitmOn = ref.watch(
    patchClashConfigProvider.select((state) => state.mitm.enable),
  );
  final installedMitmModules = mitmOn
      ? ref.watch(mitmModulesProvider.future)
      : null;
  final mitmModules = ref.watch(enabledMitmModulesProvider.future);
  List<ProxyGroup> proxyGroups = [];
  List<Rule> rules = [];
  List<Rule> addedRules = [];
  List<ClashProvider> clashProviders = [];
  Map<String, int> profileProviders = const {};
  List<CustomProxy> appProxies = [];
  Map<int, String> proxyDialers = const {};
  ProfileEnhancement? enhancement;
  List<ProxyChain> proxyChains = const [];
  Script? script;
  if (profileId != null) {
    if (profileType == ProfileType.custom) {
      final custom = await database.readApart(_customSetupReader(profileId));
      rules = custom.rules;
      proxyGroups = custom.proxyGroups;
      clashProviders = custom.clashProviders;
      profileProviders = allProfileProviders;
      appProxies = custom.appProxies;
      proxyDialers = custom.proxyDialers;
      proxyChains = custom.proxyChains;
    } else {
      final normal = await database.readApart(
        _normalSetupReader(profileId, scriptId),
      );
      addedRules = normal.addedRules;
      script = normal.script;
      appProxies = normal.appProxies;
      enhancement = normal.enhancement;
      proxyChains = normal.proxyChains;
    }
  }
  return SetupState(
    mitmModules: mitmModuleSourcesOf(
      await installedMitmModules ?? const [],
      await mitmModules,
    ),
    clashProviders: clashProviders,
    profileProviders: profileProviders,
    appProxies: appProxies,
    proxyDialers: proxyDialers,
    enhancement: enhancement,
    proxyChains: proxyChains,
    rules: rules,
    proxyGroups: proxyGroups,
    profileId: profileId,
    profileLastUpdateDate: profileLastUpdateDate,
    profileType: profileType,
    trustInbounds: profile?.trustInbounds ?? false,
    addedRules: addedRules,
    script: script,
    overrides: overrides,
    exitTargets: profile?.exitTargets ?? const {},
  );
}

/// Every installed module, so that the Core keeps the files of those off.
List<MitmModuleSource> mitmModuleSourcesOf(
  List<MitmModule> installed,
  List<({MitmModule module, MitmModuleDetails details})> read,
) {
  final reads = {for (final (:module, :details) in read) module.id: details};
  return [
    for (final module in installed)
      mitmModuleSourceOf(module, reads[module.id]),
  ];
}

MitmModuleSource mitmModuleSourceOf(
  MitmModule module,
  MitmModuleDetails? details,
) {
  final read = details?.read;
  return MitmModuleSource(
    name: '${module.id}',
    path: '$mitmModulesDirectoryName/${module.fileName}',
    text: details?.source,
    arguments: module.arguments,
    attachments: mitmAttachments(module),
    policies: read?.namedPolicies ?? const {},
    network: read?.network ?? const {},
  );
}

typedef _CustomSetupRead = ({
  List<Rule> rules,
  List<ProxyGroup> proxyGroups,
  List<ClashProvider> clashProviders,
  List<CustomProxy> appProxies,
  Map<int, String> proxyDialers,
  List<ProxyChain> proxyChains,
});

Future<_CustomSetupRead> Function(Database) _customSetupReader(int profileId) =>
    (db) async => (
      rules: await db.rulesDao.queryProfileRules(profileId).get(),
      proxyGroups: await db.proxyGroupsDao.query(profileId).get(),
      clashProviders: await db.clashProvidersDao.query().get(),
      appProxies: await db.customProxiesDao.query().get(),
      proxyDialers: {
        for (final dialer in await db.proxyDialersDao.query(profileId).get())
          dialer.proxyId: dialer.target,
      },
      proxyChains: await db.profileProxyChainsDao.query(profileId).get(),
    );

typedef _NormalSetupRead = ({
  List<Rule> addedRules,
  Script? script,
  List<CustomProxy> appProxies,
  ProfileEnhancement? enhancement,
  List<ProxyChain> proxyChains,
});

Future<_NormalSetupRead> Function(Database) _normalSetupReader(
  int profileId,
  int? scriptId,
) =>
    (db) async => (
      addedRules: await db.rulesDao.queryAddedRules(profileId).get(),
      script: scriptId == null
          ? null
          : await db.scriptsDao.get(scriptId).getSingleOrNull(),
      appProxies: await db.customProxiesDao.query().get(),
      enhancement: await db.profileEnhancementsDao.getByProfile(profileId),
      proxyChains: await db.profileProxyChainsDao.query(profileId).get(),
    );

typedef _SourcePreviewRead = ({
  List<CustomProxy> appProxies,
  ProfileEnhancement? enhancement,
  List<ProxyChain> proxyChains,
});

Future<_SourcePreviewRead> Function(Database) _sourcePreviewReader(
  int profileId,
) =>
    (db) async => (
      appProxies: await db.customProxiesDao.query().get(),
      enhancement: await db.profileEnhancementsDao.getByProfile(profileId),
      proxyChains: await db.profileProxyChainsDao.query(profileId).get(),
    );

/// Subscription profiles double as proxy providers for custom profiles.
@riverpod
Map<String, int> profileProviders(Ref ref) {
  final profiles = ref.watch(profilesProvider);
  return {
    for (final profile in profiles)
      if (profile.type != ProfileType.custom) profile.realLabel: profile.id,
  };
}
