import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chain_editor.dart';

Future<void> showProfileChainsSheet(BuildContext context, int profileId) {
  return showNestedSheet<void>(
    context,
    builder: (_) => ProfileChainsView(profileId: profileId),
  );
}

class ProfileChainsView extends ConsumerWidget {
  const ProfileChainsView({super.key, required this.profileId});

  final int profileId;

  Future<void> _openEditor(BuildContext context, {ProxyChain? chain}) {
    return showNestedSheet<ProxyChain>(
      context,
      builder: (_) =>
          ChainEditorSheet(profileId: profileId, initialChain: chain),
    );
  }

  Future<void> _handleCloseConnections(
    BuildContext context,
    WidgetRef ref,
    ProxyChain chain,
  ) async {
    await ref
        .read(proxiesActionProvider.notifier)
        .closeChainConnections(chain.generatedName);
    if (context.mounted) {
      dialogs.showBanner(
        context.appLocalizations.chainConnectionsClosed,
        level: BannerLevel.success,
      );
    }
  }

  List<Widget> _buildSectionSlivers(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required List<ProxyChain> items,
    required double topPadding,
    required bool accent,
    required Map<String, EnhanceWarning> warningsByChain,
    required bool isCurrentProfile,
  }) {
    final colorScheme = context.colorScheme;
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(28, topPadding, 28, 6),
        sliver: SliverToBoxAdapter(
          child: Text(
            '$title (${items.length})',
            style: AppTextStyle.footnote
                .of(context)
                .copyWith(
                  color: accent
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverPrismList(
          itemCount: items.length,
          itemBuilder: (_, index) {
            final chain = items[index];
            return _ChainRow(
              chain: chain,
              position: ItemPosition.get(index, items.length),
              warning: warningsByChain[chain.generatedName],
              isCurrentProfile: isCurrentProfile,
              onEdit: () => _openEditor(context, chain: chain),
              onCloseConnections: () =>
                  _handleCloseConnections(context, ref, chain),
            );
          },
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final chainsAsync = ref.watch(proxyChainsProvider(profileId));
    final chains = chainsAsync.value ?? const <ProxyChain>[];
    final preview = ref.watch(profileEnhancedPreviewProvider(profileId)).value;
    final isCurrentProfile = ref.watch(currentProfileIdProvider) == profileId;

    final activeChains = [
      for (final chain in chains)
        if (chain.enabled) chain,
    ];
    final savedChains = [
      for (final chain in chains)
        if (!chain.enabled) chain,
    ];
    final warningsByChain = <String, EnhanceWarning>{
      for (final warning in preview?.warnings ?? const <EnhanceWarning>[])
        if (warning.kind == EnhanceWarningKind.chainHopMissing ||
            warning.kind == EnhanceWarningKind.chainTargetMissing ||
            warning.kind == EnhanceWarningKind.cycleDetected)
          warning.subject: warning,
    };

    return Scaffold(
      title: appLocalizations.proxyChains,
      iconActions: [
        IconButtonData(
          glyph: AppGlyphs.addCircle,
          tooltip: appLocalizations.add,
          onPressed: () => _openEditor(context),
        ),
      ],
      menuItems: [
        if (activeChains.isNotEmpty)
          PopupMenuItem(
            glyph: AppGlyphs.undo,
            label: appLocalizations.chainDisconnectAll,
            onPressed: () => ref
                .read(proxiesActionProvider.notifier)
                .disconnectAllChains(profileId),
          ),
        if (savedChains.isNotEmpty)
          PopupMenuItem(
            glyph: AppGlyphs.delete,
            label: appLocalizations.chainClearUnused,
            danger: true,
            onPressed: () => ref
                .read(proxiesActionProvider.notifier)
                .clearUnusedChains(profileId),
          ),
      ],
      body: NullStatusSwitcher(
        isLoading: chainsAsync.isLoading && !chainsAsync.hasValue,
        isEmpty: chains.isEmpty,
        nullStatus: NullStatus(
          label: appLocalizations.chainEmptyTip,
          description: appLocalizations.chainEntryTip,
          illustration: NullStatusIllustration.data,
          action: TonalButton(
            size: TonalButtonSize.bar,
            glyph: AppGlyphs.addCircle,
            label: appLocalizations.add,
            onPressed: () => _openEditor(context),
          ),
        ),
        child: CustomScrollView(
          slivers: [
            if (activeChains.isNotEmpty)
              ..._buildSectionSlivers(
                context,
                ref,
                title: appLocalizations.chainActiveSection,
                items: activeChains,
                topPadding: context.contentTopPadding,
                accent: true,
                warningsByChain: warningsByChain,
                isCurrentProfile: isCurrentProfile,
              ),
            if (savedChains.isNotEmpty)
              ..._buildSectionSlivers(
                context,
                ref,
                title: appLocalizations.chainSavedSection,
                items: savedChains,
                topPadding: activeChains.isEmpty
                    ? context.contentTopPadding
                    : 16,
                accent: false,
                warningsByChain: warningsByChain,
                isCurrentProfile: isCurrentProfile,
              ),
            SliverToBoxAdapter(
              child: SizedBox(height: 24 + context.bottomInset),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChainRow extends ConsumerWidget {
  const _ChainRow({
    required this.chain,
    required this.position,
    required this.warning,
    required this.isCurrentProfile,
    required this.onEdit,
    required this.onCloseConnections,
  });

  final ProxyChain chain;
  final ItemPosition position;
  final EnhanceWarning? warning;
  final bool isCurrentProfile;
  final VoidCallback onEdit;
  final VoidCallback onCloseConnections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final resolved = isCurrentProfile && chain.enabled
        ? ref.watch(resolvedChainInfoProvider(chain.generatedName))
        : null;
    final staticPath = [for (final hop in chain.hops) hop.name].join(' → ');
    final warningText = switch (warning?.kind) {
      EnhanceWarningKind.chainHopMissing =>
        appLocalizations.chainHopMissingWarning(warning!.detail),
      EnhanceWarningKind.cycleDetected => appLocalizations.chainCycleWarning(
        warning!.detail,
      ),
      EnhanceWarningKind.chainTargetMissing =>
        appLocalizations.chainHopMissingWarning(chain.targetGroup),
      _ => null,
    };

    return ContextMenuRegion(
      menuItems: [
        PopupMenuItem(
          glyph: AppGlyphs.edit,
          label: appLocalizations.edit,
          onPressed: onEdit,
        ),
        if (isCurrentProfile && chain.enabled)
          PopupMenuItem(
            glyph: AppGlyphs.connections,
            label: appLocalizations.chainCloseConnections,
            onPressed: onCloseConnections,
          ),
        PopupMenuItem(
          glyph: AppGlyphs.delete,
          label: appLocalizations.delete,
          danger: true,
          onPressed: () =>
              ref.read(proxiesActionProvider.notifier).deleteProxyChain(chain),
        ),
      ],
      child: ItemPositionProvider(
        position: position,
        child: DecorationListItem(
          invalid: warningText != null,
          onPressed: onEdit,
          title: Row(
            spacing: 6,
            children: [
              Flexible(
                child: EmojiText(
                  chain.generatedName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TonalChip(
                label: chain.targetGroup,
                color: colorScheme.primary.opacity15,
                foregroundColor: colorScheme.primary,
              ),
            ],
          ),
          subtitle: EmojiText(
            warningText ?? resolved?.displayPath ?? staticPath,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: warningText != null
                ? AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: colorScheme.error)
                : null,
          ),
          trailing: Switch(
            value: chain.enabled,
            onChanged: (value) => ref
                .read(proxiesActionProvider.notifier)
                .toggleProxyChain(chain, enabled: value),
          ),
        ),
      ),
    );
  }
}
