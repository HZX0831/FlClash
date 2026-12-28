import 'dart:async';

import 'package:collection/collection.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'added_rules.dart';
import 'chains.dart';
import 'groups_override.dart';
import 'proxies_override.dart';
import 'script.dart';

/// Long enough that a quick apply still reads as one, not as a flicker.
const _minApplyingDuration = Duration(milliseconds: 600);

class ExtendView extends ConsumerStatefulWidget {
  final int profileId;

  const ExtendView({super.key, required this.profileId});

  @override
  ConsumerState<ExtendView> createState() => _ExtendViewState();
}

class _ExtendViewState extends ConsumerState<ExtendView> {
  late SetupAction _setupAction;
  List<Object?>? _applied;
  ProfileEnhancement? _appliedEnhancement;
  List<ProxyChain>? _appliedChains;
  List<CustomProxy>? _appliedGlobals;
  var _unappliedOnOpen = false;
  var _applying = false;

  @override
  void initState() {
    super.initState();
    _setupAction = ref.read(setupActionProvider.notifier);
    ref.listenManual(clashConfigProvider(widget.profileId), (_, _) {});
    if (ref.read(currentProfileIdProvider) == widget.profileId) {
      unawaited(_checkUnappliedOnOpen());
    }
  }

  Future<void> _checkUnappliedOnOpen() async {
    final applied = await _setupAction.inputsApplied();
    if (!applied && mounted) {
      setState(() {
        _unappliedOnOpen = true;
      });
    }
  }

  List<Object?>? _watchInputs() {
    final profileId = widget.profileId;
    final profile = ref.watch(
      profileProvider(
        profileId,
      ).select((state) => (state?.scriptId, state?.exitTargets)),
    );
    final rules = ref.watch(profileRulesProvider(profileId)).value;
    final disabledRuleIds = ref
        .watch(profileDisabledRuleIdsProvider(profileId))
        .value;
    final enhancement = ref.watch(enhancementProvider(profileId)).value;
    final chains = ref.watch(proxyChainsProvider(profileId)).value;
    final globalProxies = ref.watch(
      customProxiesProvider.select(
        (state) => state.value?.where((p) => p.globalPrepend).toList(),
      ),
    );
    if (enhancement != null) {
      _appliedEnhancement ??= enhancement;
    }
    if (chains != null) {
      _appliedChains ??= chains;
    }
    if (globalProxies != null) {
      _appliedGlobals ??= globalProxies;
    }
    if (rules == null || disabledRuleIds == null) {
      return null;
    }
    return [profile, rules, disabledRuleIds];
  }

  bool _enhancementChanged() {
    final profileId = widget.profileId;
    const eq = DeepCollectionEquality();
    final enhancement = ref.read(enhancementProvider(profileId)).value;
    final chains = ref.read(proxyChainsProvider(profileId)).value;
    final globals = ref
        .read(customProxiesProvider)
        .value
        ?.where((p) => p.globalPrepend)
        .toList();
    return (enhancement != null &&
            _appliedEnhancement != null &&
            !eq.equals(_appliedEnhancement, enhancement)) ||
        (chains != null &&
            _appliedChains != null &&
            !eq.equals(_appliedChains, chains)) ||
        (globals != null &&
            _appliedGlobals != null &&
            !eq.equals(_appliedGlobals, globals));
  }

  Future<void> _handleApplyNow(List<Object?> inputs) async {
    final appLocalizations = context.appLocalizations;
    setState(() {
      _applying = true;
    });
    try {
      final (applied, _) = await (
        globalState.safeRun(_setupAction.applyProfile),
        Future<void>.delayed(_minApplyingDuration),
      ).wait;
      if (applied != true || !mounted) {
        return;
      }
      _applied = inputs;
      _appliedEnhancement = ref
          .read(enhancementProvider(widget.profileId))
          .value;
      _appliedChains = ref.read(proxyChainsProvider(widget.profileId)).value;
      _appliedGlobals = ref
          .read(customProxiesProvider)
          .value
          ?.where((p) => p.globalPrepend)
          .toList();
      _unappliedOnOpen = false;
      dialogs.showBanner(appLocalizations.applied, level: BannerLevel.success);
    } finally {
      if (mounted) {
        setState(() {
          _applying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final inputs = _watchInputs();
    if (inputs != null) {
      _applied ??= inputs;
    }
    final isCurrent = ref.watch(currentProfileIdProvider) == widget.profileId;
    final hasChanges =
        isCurrent &&
        inputs != null &&
        (_unappliedOnOpen ||
            !const DeepCollectionEquality().equals(_applied, inputs) ||
            _enhancementChanged());
    return ProfileIdProvider(
      profileId: widget.profileId,
      child: Scaffold(
        title: appLocalizations.extend,
        isLoading: _applying,
        actions: [
          if (hasChanges || _applying)
            FilledButton(
              onPressed: _applying || inputs == null
                  ? null
                  : () => _handleApplyNow(inputs),
              child: Text(appLocalizations.applyNow),
            ),
        ],
        body: NullStatusSwitcher(
          isLoading: inputs == null,
          child: ScrollConfiguration(
            behavior: const ShowBarScrollBehavior(),
            child: CustomScrollView(
              slivers: [
                const SliverSections(
                  padded: false,
                  slivers: [
                    _EnhancementSections(),
                    ScriptContent(),
                    AddedRulesContent(),
                  ],
                ),
                SliverToBoxAdapter(
                  child: SizedBox(height: context.bottomInset),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _setupAction.autoApplyProfile();
    super.dispose();
  }
}

class _EnhancementSections extends ConsumerWidget {
  const _EnhancementSections();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final profileId = ProfileIdProvider.of(context)!.profileId;
    final enhancement =
        ref.watch(enhancementProvider(profileId)).value ??
        ProfileEnhancement(profileId: profileId);
    final allLocals = ref.watch(customProxiesProvider).value ?? const [];
    final chains = ref.watch(proxyChainsProvider(profileId)).value ?? const [];
    final preview = ref.watch(profileEnhancedPreviewProvider(profileId)).value;

    final activeGlobals = enhancement.activeGlobalProxies(allLocals).length;
    final proxyChanges =
        activeGlobals +
        enhancement.prependProxies.length +
        enhancement.appendProxies.length +
        enhancement.deletedProxyNames.length;
    final groupChanges =
        enhancement.prependGroups.length +
        enhancement.appendGroups.length +
        enhancement.editedGroups.length +
        enhancement.deletedGroupNames.length;
    final activeChains = chains.where((c) => c.enabled).length;
    final hasCycle = preview?.cycleWarnings.isNotEmpty == true;

    Widget? countText(String? text, {bool error = false, bool active = false}) {
      if (text == null) {
        return null;
      }
      return Text(
        text,
        style: AppTextStyle.subheadline
            .of(context)
            .copyWith(
              color: error
                  ? colorScheme.error
                  : active
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
      );
    }

    return SliverPadding(
      padding: context.listInsets.page(),
      sliver: SliverToBoxAdapter(
        child: generateSection(
          title: appLocalizations.extend,
          items: [
            ListItem.open(
              leading: const GlyphIcon(AppGlyphs.proxies),
              title: Text(appLocalizations.extraProxies),
              trailing: countText(
                proxyChanges > 0 ? '$proxyChanges' : null,
                active: proxyChanges > 0,
              ),
              widget: ProfileProxiesOverrideView(profileId: profileId),
            ),
            ListItem.open(
              leading: const GlyphIcon(AppGlyphs.appsList),
              title: Text(appLocalizations.proxyGroup),
              trailing: countText(
                groupChanges > 0 ? '$groupChanges' : null,
                error: hasCycle,
                active: groupChanges > 0,
              ),
              widget: ProfileGroupsOverrideView(profileId: profileId),
            ),
            ListItem.open(
              leading: const GlyphIcon(AppGlyphs.link),
              title: Text(appLocalizations.proxyChains),
              trailing: countText(
                chains.isNotEmpty ? '$activeChains / ${chains.length}' : null,
                error: hasCycle,
                active: activeChains > 0,
              ),
              widget: ProfileChainsView(profileId: profileId),
            ),
          ],
        ),
      ),
    );
  }
}
