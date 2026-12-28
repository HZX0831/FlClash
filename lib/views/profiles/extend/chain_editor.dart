import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChainEditorSheet extends ConsumerStatefulWidget {
  const ChainEditorSheet({
    super.key,
    required this.profileId,
    this.initialChain,
    this.initialTargetGroup,
  });

  final int profileId;
  final ProxyChain? initialChain;
  final String? initialTargetGroup;

  @override
  ConsumerState<ChainEditorSheet> createState() => _ChainEditorSheetState();
}

class _ChainEditorSheetState extends ConsumerState<ChainEditorSheet> {
  late final TextEditingController _nameController;
  late String _targetGroup;
  late List<ChainHop> _hops;
  late bool _pinGroupAsSelect;
  late bool _enabled;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialChain;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _targetGroup = initial?.targetGroup ?? widget.initialTargetGroup ?? '';
    _hops = List<ChainHop>.from(initial?.hops ?? const []);
    _pinGroupAsSelect = initial?.pinGroupAsSelect ?? true;
    _enabled = initial?.enabled ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  _ChainCandidates _collectCandidates(WidgetRef ref) {
    final profile = ref.watch(profileProvider(widget.profileId));
    final allLocals = ref.watch(customProxiesProvider).value ?? const [];
    final preview = ref
        .watch(profileEnhancedPreviewProvider(widget.profileId))
        .value;

    final proxies = <Map<String, dynamic>>[];
    final groups = <Map<String, dynamic>>[];
    if (preview != null) {
      for (final item in (preview.document['proxies'] as List? ?? const [])) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          final name = map['name']?.toString() ?? '';
          if (name.isNotEmpty && !isProxyChainName(name)) {
            proxies.add(map);
          }
        }
      }
      for (final item
          in (preview.document['proxy-groups'] as List? ?? const [])) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          if (map['name']?.toString().isNotEmpty == true) {
            groups.add(map);
          }
        }
      }
    }

    final customNodeNames = <String>{};
    if (profile?.type == ProfileType.custom) {
      for (final proxy in allLocals) {
        customNodeNames.add(proxy.name);
      }
    } else {
      final enhancement =
          ref.watch(enhancementProvider(widget.profileId)).value ??
          ProfileEnhancement(profileId: widget.profileId);
      for (final proxy in enhancement.activeGlobalProxies(allLocals)) {
        customNodeNames.add(proxy.name);
      }
      for (final entry in enhancement.prependProxies) {
        customNodeNames.add(entry.name);
      }
      for (final entry in enhancement.appendProxies) {
        customNodeNames.add(entry.name);
      }
    }

    final customNodes = <({String name, String type})>[];
    final subNodes = <({String name, String type})>[];
    final seenNodes = <String>{};
    for (final proxy in proxies) {
      final name = proxy['name']?.toString() ?? '';
      final type = proxy['type']?.toString() ?? '';
      if (name.isEmpty || isProxyChainName(name) || !seenNodes.add(name)) {
        continue;
      }
      if (customNodeNames.contains(name)) {
        customNodes.add((name: name, type: type));
      } else {
        subNodes.add((name: name, type: type));
      }
    }

    final groupEntries = <({String name, String type})>[];
    final seenGroups = <String>{};
    for (final group in groups) {
      final name = group['name']?.toString() ?? '';
      final type = group['type']?.toString() ?? '';
      if (name.isNotEmpty && seenGroups.add(name)) {
        groupEntries.add((name: name, type: type));
      }
    }
    if (!seenGroups.contains('GLOBAL')) {
      groupEntries.add((name: 'GLOBAL', type: 'select'));
    }

    return _ChainCandidates(
      customNodes: customNodes,
      subscriptionNodes: subNodes,
      groups: groupEntries,
      proxiesDoc: proxies,
      groupsDoc: groups,
    );
  }

  String _effectiveTargetGroup(_ChainCandidates candidates) {
    if (_targetGroup.isNotEmpty) {
      return _targetGroup;
    }
    final firstNonGlobal = candidates.groups
        .where((g) => g.name != 'GLOBAL')
        .firstOrNull;
    return firstNonGlobal?.name ??
        candidates.groups.firstOrNull?.name ??
        'GLOBAL';
  }

  Future<void> _handlePickTargetGroup(_ChainCandidates candidates) async {
    final current = _effectiveTargetGroup(candidates);
    final picked = await showNestedSheet<String>(
      context,
      builder: (_) => SelectionSheet<String>(
        title: context.appLocalizations.chainTargetGroup,
        sections: [
          SelectionSection(
            items: [for (final g in candidates.groups) g.name],
            subtitleBuilder: (_, name) => candidates.groups
                .where((g) => g.name == name)
                .firstOrNull
                ?.type,
          ),
        ],
        labelBuilder: (item) => item,
        selectedOf: (_) => current,
        onSelected: (item) => Navigator.of(context).pop(item),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _targetGroup = picked);
    }
  }

  Future<void> _handlePickHop(
    _ChainCandidates candidates, {
    int? replaceIndex,
  }) async {
    final isEntry =
        replaceIndex == 0 || (replaceIndex == null && _hops.isEmpty);
    final targetGroup = _effectiveTargetGroup(candidates);
    final usedNodeNames = <String>{
      for (final (i, hop) in _hops.indexed)
        if (i != replaceIndex && hop.kind == ChainHopKind.node) hop.name,
    };
    final picked = await showNestedSheet<ChainHop>(
      context,
      builder: (_) => _HopPickerSheet(
        candidates: candidates,
        allowGroups: isEntry,
        excludedGroup: targetGroup,
        excludedNodes: usedNodeNames,
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (replaceIndex != null) {
        final next = List<ChainHop>.from(_hops);
        next[replaceIndex] = picked;
        _hops = next;
      } else {
        _hops = [..._hops, picked];
      }
    });
  }

  void _handleReorderHop(int oldIndex, int newIndex) {
    final next = _hops.copyAndReorder(oldIndex, newIndex);
    final invalidGroupPosition = next
        .skip(1)
        .any((hop) => hop.kind == ChainHopKind.group);
    if (invalidGroupPosition) {
      dialogs.showBanner(
        context.appLocalizations.chainEntryTip,
        level: BannerLevel.warning,
      );
      return;
    }
    setState(() => _hops = next);
  }

  void _handleRemoveHop(int index) {
    setState(() {
      _hops = [
        for (final (i, hop) in _hops.indexed)
          if (i != index) hop,
      ];
    });
  }

  String? _findMissingHopName(_ChainCandidates candidates, String targetGroup) {
    final nodeNames = {
      for (final n in candidates.customNodes) n.name,
      for (final n in candidates.subscriptionNodes) n.name,
    };
    final groupNames = {for (final g in candidates.groups) g.name};
    for (final (index, hop) in _hops.indexed) {
      if (hop.kind == ChainHopKind.group) {
        if (index != 0 ||
            !groupNames.contains(hop.name) ||
            hop.name == targetGroup) {
          return hop.name;
        }
      } else if (!nodeNames.contains(hop.name)) {
        return hop.name;
      }
    }
    return null;
  }

  Future<void> _handleSave(String targetGroup) async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      final chain = ProxyChain(
        id: widget.initialChain?.id ?? snowflake.id,
        profileId: widget.profileId,
        targetGroup: targetGroup,
        name: _nameController.text.trim(),
        hops: _hops,
        enabled: _enabled,
        pinGroupAsSelect: _pinGroupAsSelect,
        previousSelection: widget.initialChain?.previousSelection,
        order: widget.initialChain?.order,
      );
      await ref
          .read(proxiesActionProvider.notifier)
          .saveAndApplyProxyChain(chain);
      if (mounted) {
        Navigator.of(context).pop(chain);
      }
    } catch (error) {
      if (mounted) {
        dialogs.showBanner(compactError(error), level: BannerLevel.error);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String _roleLabel(BuildContext context, int index, int total) {
    final appLocalizations = context.appLocalizations;
    if (index == 0) return appLocalizations.chainEntry;
    if (index == total - 1) return appLocalizations.chainExit;
    return appLocalizations.chainRelay;
  }

  Widget _buildSettingsSliver(
    BuildContext context,
    _ChainCandidates candidates,
    String targetGroup,
    String previewName,
    bool hasError,
  ) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        16,
        hasError ? 12 : context.contentTopPadding,
        16,
        0,
      ),
      sliver: SliverList.list(
        children: [
          generateSection(
            items: [
              ListItem(
                title: Text(appLocalizations.chainTargetGroup),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    EmojiText(
                      targetGroup,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const GlyphIcon(AppGlyphs.chevronForward),
                  ],
                ),
                onTap: () => _handlePickTargetGroup(candidates),
              ),
              FormRow(
                title: appLocalizations.name,
                trailing: FormRowTextField(
                  controller: _nameController,
                  hintText: previewName.isEmpty
                      ? appLocalizations.optional
                      : previewName,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              ListItem.toggle(
                title: Text(appLocalizations.chainPinAsSelect),
                value: _pinGroupAsSelect,
                onChanged: (v) => setState(() => _pinGroupAsSelect = v),
              ),
              ListItem.toggle(
                title: Text(appLocalizations.enabled),
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              appLocalizations.chainEntryTip,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildHopTile(
    BuildContext context,
    _ChainCandidates candidates,
    int index,
  ) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final hop = _hops[index];
    final role = _roleLabel(context, index, _hops.length);
    final isGroup = hop.kind == ChainHopKind.group;
    final isLast = index == _hops.length - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ItemPositionProvider(
          position: ItemPosition.startAndEnd,
          child: DecorationListItem(
            onPressed: () => _handlePickHop(candidates, replaceIndex: index),
            leading: TonalChip(
              label: role,
              color: index == 0
                  ? colorScheme.primary.opacity15
                  : isLast
                  ? colorScheme.tertiary.opacity15
                  : colorScheme.secondary.opacity15,
              foregroundColor: index == 0
                  ? colorScheme.primary
                  : isLast
                  ? colorScheme.tertiary
                  : colorScheme.secondary,
            ),
            title: EmojiText(
              hop.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              isGroup ? appLocalizations.proxyGroup : appLocalizations.proxies,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const GlyphIcon(AppGlyphs.delete),
                  tooltip: appLocalizations.delete,
                  onPressed: () => _handleRemoveHop(index),
                ),
                SortHandle(index: index),
              ],
            ),
          ),
        ),
        if (!isLast)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: GlyphIcon(
              AppGlyphs.arrowDown,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final candidates = _collectCandidates(ref);
    final targetGroup = _effectiveTargetGroup(candidates);
    final missingHop = _findMissingHopName(candidates, targetGroup);
    final cyclePath = _hops.length >= 2 && missingHop == null
        ? validateChainDraft(
            hops: _hops,
            targetGroupName: targetGroup,
            proxies: candidates.proxiesDoc,
            groups: candidates.groupsDoc,
          )
        : null;
    final previewName = _hops.isEmpty
        ? ''
        : formatProxyChainName(_hops, customName: _nameController.text);

    String? validationError;
    if (missingHop != null) {
      validationError = appLocalizations.chainHopMissingWarning(missingHop);
    } else if (cyclePath != null) {
      validationError = appLocalizations.chainCycleWarning(
        cyclePath.join(' → '),
      );
    }
    final canSave =
        !_saving &&
        _hops.length >= 2 &&
        targetGroup.isNotEmpty &&
        validationError == null;

    return Scaffold(
      title: appLocalizations.proxyChains,
      isLoading: _saving,
      actions: [
        FilledButton(
          onPressed: canSave ? () => _handleSave(targetGroup) : null,
          child: Text(appLocalizations.save),
        ),
      ],
      body: CustomScrollView(
        slivers: [
          if (validationError != null)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                context.contentTopPadding,
                16,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: ErrorBanner(message: validationError),
              ),
            ),
          _buildSettingsSliver(
            context,
            candidates,
            targetGroup,
            previewName,
            validationError != null,
          ),
          if (_hops.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverPrismReorderableList(
                itemCount: _hops.length,
                proxyDecorator: (child, index, animation) =>
                    commonProxyDecorator(
                      _buildHopTile(context, candidates, index),
                      index,
                      animation,
                    ),
                onReorderItem: _handleReorderHop,
                itemBuilder: (_, index) => ReorderDragStartListener(
                  key: ValueKey(
                    'hop_${index}_${_hops[index].kind.name}_${_hops[index].name}',
                  ),
                  index: index,
                  child: _buildHopTile(context, candidates, index),
                ),
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + context.bottomInset),
            sliver: SliverList.list(
              children: [
                TonalButton(
                  size: TonalButtonSize.bar,
                  glyph: AppGlyphs.addCircle,
                  label: appLocalizations.chainAddHop,
                  onPressed: () => _handlePickHop(candidates),
                ),
                if (_hops.length < 2)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      appLocalizations.chainNeedTwoHops,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.footnote
                          .of(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChainCandidates {
  const _ChainCandidates({
    required this.customNodes,
    required this.subscriptionNodes,
    required this.groups,
    required this.proxiesDoc,
    required this.groupsDoc,
  });

  final List<({String name, String type})> customNodes;
  final List<({String name, String type})> subscriptionNodes;
  final List<({String name, String type})> groups;
  final List<Map<String, dynamic>> proxiesDoc;
  final List<Map<String, dynamic>> groupsDoc;
}

class _HopPickerSheet extends StatefulWidget {
  const _HopPickerSheet({
    required this.candidates,
    required this.allowGroups,
    required this.excludedGroup,
    required this.excludedNodes,
  });

  final _ChainCandidates candidates;
  final bool allowGroups;
  final String excludedGroup;
  final Set<String> excludedNodes;

  @override
  State<_HopPickerSheet> createState() => _HopPickerSheetState();
}

class _HopPickerSheetState extends State<_HopPickerSheet> {
  var _query = SearchQuery('');

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    bool matches(String name, String type) =>
        _query.isEmpty || _query.matches([name, type]);

    final customNodes = [
      for (final n in widget.candidates.customNodes)
        if (!widget.excludedNodes.contains(n.name) && matches(n.name, n.type))
          (
            hop: ChainHop(kind: ChainHopKind.node, name: n.name),
            subtitle: n.type,
          ),
    ];
    final groups = widget.allowGroups
        ? [
            for (final g in widget.candidates.groups)
              if (g.name != widget.excludedGroup &&
                  g.name != 'GLOBAL' &&
                  matches(g.name, g.type))
                (
                  hop: ChainHop(kind: ChainHopKind.group, name: g.name),
                  subtitle: g.type,
                ),
          ]
        : const <({ChainHop hop, String subtitle})>[];
    final subNodes = [
      for (final n in widget.candidates.subscriptionNodes)
        if (!widget.excludedNodes.contains(n.name) && matches(n.name, n.type))
          (
            hop: ChainHop(kind: ChainHopKind.node, name: n.name),
            subtitle: n.type,
          ),
    ];

    final sections = [
      if (customNodes.isNotEmpty)
        (
          label: appLocalizations.customNodesFirst,
          items: customNodes,
          expanded: true,
        ),
      if (groups.isNotEmpty)
        (label: appLocalizations.proxyGroup, items: groups, expanded: true),
      if (subNodes.isNotEmpty)
        (
          label: appLocalizations.subscriptionProxies,
          items: subNodes,
          expanded: customNodes.isEmpty && groups.isEmpty,
        ),
    ];

    return Scaffold(
      title: appLocalizations.chainAddHop,
      searchState: AppBarSearchState(
        onSearch: (q) => setState(() => _query = SearchQuery(q)),
      ),
      body: Builder(
        builder: (context) => NullStatusSwitcher(
          isEmpty: sections.isEmpty,
          isSearching: _query.isNotEmpty,
          nullStatus: NullStatus(
            label: appLocalizations.noData,
            illustration: NullStatusIllustration.data,
          ),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  context.contentTopPadding,
                  16,
                  24 + context.bottomInset,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    for (final section in sections)
                      SliverCollapsibleSection(
                        key: ValueKey(section.label),
                        label: section.label,
                        collapsible: _query.isEmpty,
                        initiallyExpanded: section.expanded,
                        itemCount: section.items.length,
                        itemBuilder: (_, index) {
                          final item = section.items[index];
                          return DecorationListItem(
                            title: EmojiText(
                              item.hop.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              item.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onPressed: () =>
                                Navigator.of(context).pop(item.hop),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
