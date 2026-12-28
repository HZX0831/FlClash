import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'group_member_picker.dart';
import 'group_override_editor.dart';

class ProfileGroupsOverrideView extends ConsumerStatefulWidget {
  final int profileId;

  const ProfileGroupsOverrideView({super.key, required this.profileId});

  @override
  ConsumerState<ProfileGroupsOverrideView> createState() =>
      _ProfileGroupsOverrideViewState();
}

class _ProfileGroupsOverrideViewState
    extends ConsumerState<ProfileGroupsOverrideView> {
  var _query = SearchQuery('');
  var _sorting = false;

  void _handleSearch(String query) {
    setState(() {
      _query = SearchQuery(query);
      if (_query.isNotEmpty && _sorting) {
        _sorting = false;
      }
    });
  }

  void _toggleSorting() {
    setState(() => _sorting = !_sorting);
  }

  Future<void> _update(
    ProfileEnhancement Function(ProfileEnhancement current) transform,
  ) {
    return ref
        .read(enhancementProvider(widget.profileId).notifier)
        .updateState(transform);
  }

  GroupEditorContext _buildEditorContext(
    ProfileEnhancement enhancement,
    ProfileSourceSummary summary,
    List<CustomProxy> allLocals,
  ) {
    final deletedProxies = enhancement.deletedProxyNames.toSet();
    final customNodeNames = <String>[];
    final seenCustom = <String>{};
    void addCustom(String name) {
      if (name.isNotEmpty && seenCustom.add(name)) {
        customNodeNames.add(name);
      }
    }

    for (final proxy in enhancement.activeGlobalProxies(allLocals)) {
      addCustom(proxy.name);
    }
    for (final entry in enhancement.prependProxies) {
      addCustom(entry.name);
    }
    for (final entry in enhancement.appendProxies) {
      addCustom(entry.name);
    }

    final subscriptionNodeNames = <String>[];
    final seenSub = <String>{};
    for (final proxy in summary.proxies) {
      final name = proxy['name']?.toString() ?? '';
      if (name.isNotEmpty &&
          !deletedProxies.contains(name) &&
          !seenCustom.contains(name) &&
          seenSub.add(name)) {
        subscriptionNodeNames.add(name);
      }
    }

    final preview = ref
        .read(profileEnhancedPreviewProvider(widget.profileId))
        .value;
    final previewProxies = preview != null
        ? [
            for (final item
                in (preview.document['proxies'] as List? ?? const []))
              if (item is Map) Map<String, dynamic>.from(item),
          ]
        : summary.proxies;
    final previewGroups = preview != null
        ? [
            for (final item
                in (preview.document['proxy-groups'] as List? ?? const []))
              if (item is Map) Map<String, dynamic>.from(item),
          ]
        : summary.proxyGroups;

    return GroupEditorContext(
      customNodeNames: customNodeNames,
      subscriptionNodeNames: subscriptionNodeNames,
      allGroupNames: [
        for (final g in previewGroups)
          if (g['name']?.toString().isNotEmpty == true) g['name'].toString(),
      ],
      effectiveProxies: previewProxies,
      effectiveGroups: previewGroups,
    );
  }

  Future<void> _handleAddGroup(
    ProfileEnhancement enhancement,
    ProfileSourceSummary summary,
    List<CustomProxy> allLocals,
  ) async {
    final editorCtx = _buildEditorContext(enhancement, summary, allLocals);
    final result = await showNestedSheet<GroupEditorResult>(
      context,
      builder: (_) => OverrideGroupEditorSheet(
        editorContext: editorCtx,
        initialPrepend: true,
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    await _update((current) {
      final nextOrder = current.groupOrder == null
          ? null
          : (result.prepend
                ? [result.group.name, ...current.groupOrder!]
                : [...current.groupOrder!, result.group.name]);
      return result.prepend
          ? current.copyWith(
              prependGroups: [result.group, ...current.prependGroups],
              groupOrder: nextOrder,
            )
          : current.copyWith(
              appendGroups: [...current.appendGroups, result.group],
              groupOrder: nextOrder,
            );
    });
  }

  Future<void> _handleEditAddedGroup(
    ProxyGroup group, {
    required bool isPrepend,
    required ProfileEnhancement enhancement,
    required ProfileSourceSummary summary,
    required List<CustomProxy> allLocals,
  }) async {
    final editorCtx = _buildEditorContext(enhancement, summary, allLocals);
    final result = await showNestedSheet<GroupEditorResult>(
      context,
      builder: (_) => OverrideGroupEditorSheet(
        editorContext: editorCtx,
        initialGroup: group,
        initialPrepend: isPrepend,
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    await _update((current) {
      final oldName = group.name;
      final newName = result.group.name;
      final nextOrder = current.groupOrder
          ?.map((n) => n == oldName ? newName : n)
          .toList();
      if (isPrepend) {
        return current.copyWith(
          prependGroups: [
            for (final item in current.prependGroups)
              item.id == group.id ? result.group : item,
          ],
          groupOrder: nextOrder,
        );
      }
      return current.copyWith(
        appendGroups: [
          for (final item in current.appendGroups)
            item.id == group.id ? result.group : item,
        ],
        groupOrder: nextOrder,
      );
    });
  }

  Future<void> _handleEditSubscriptionGroup(
    Map<String, dynamic> rawGroup,
    ProfileEnhancement enhancement,
    ProfileSourceSummary summary,
    List<CustomProxy> allLocals,
  ) async {
    final originalName = rawGroup['name']?.toString() ?? '';
    if (originalName.isEmpty) {
      return;
    }
    final editorCtx = _buildEditorContext(enhancement, summary, allLocals);
    final existingEdit = enhancement.editedGroups[originalName];
    final result = await showNestedSheet<GroupEditorResult>(
      context,
      builder: (_) => OverrideGroupEditorSheet(
        editorContext: editorCtx,
        baseSubscriptionGroup: rawGroup,
        initialEdit: existingEdit,
      ),
    );
    if (result == null || result.edit == null || !mounted) {
      return;
    }
    await _update((current) {
      final nextEdits = Map<String, ProxyGroupEdit>.from(current.editedGroups);
      nextEdits[originalName] = result.edit!;
      final prevEffectiveName = existingEdit?.group.name ?? originalName;
      final nextEffectiveName = result.edit!.group.name;
      final nextOrder = current.groupOrder
          ?.map((n) => n == prevEffectiveName ? nextEffectiveName : n)
          .toList();
      return current.copyWith(
        editedGroups: nextEdits,
        deletedGroupNames: [
          for (final n in current.deletedGroupNames)
            if (n != originalName) n,
        ],
        groupOrder: nextOrder,
      );
    });
  }

  Future<void> _handleAdvancedYaml(ProfileEnhancement enhancement) async {
    final appLocalizations = context.appLocalizations;
    final currentYaml = yaml.encode({
      'prepend': [for (final g in enhancement.prependGroups) g.definition],
      'append': [for (final g in enhancement.appendGroups) g.definition],
      'delete': enhancement.deletedGroupNames,
    });
    await showQuickEdit(
      context,
      title: appLocalizations.proxyGroup,
      content: currentYaml,
      invalidMessage: appLocalizations.definitionNotMap,
      apply: (content) async {
        final parsed = loadPlainYaml(content);
        if (parsed is! Map) {
          throw MessageException(appLocalizations.definitionNotMap);
        }
        List<ProxyGroup> decodeList(Object? raw) {
          if (raw is! List) return const [];
          return [
            for (final item in raw)
              if (item is Map &&
                  item['name']?.toString().trim().isNotEmpty == true)
                proxyGroupFromYamlMap(
                  Map<String, dynamic>.from(item),
                  profileId: widget.profileId,
                ),
          ];
        }

        await _update(
          (current) => current.copyWith(
            prependGroups: decodeList(parsed['prepend']),
            appendGroups: decodeList(parsed['append']),
            deletedGroupNames: parsed['delete'] is List
                ? [for (final d in parsed['delete'] as List) d.toString()]
                : const <String>[],
          ),
        );
      },
    );
  }

  List<_GroupRow> _effectiveOrderedGroups(
    ProfileEnhancement enhancement,
    ProfileSourceSummary summary,
  ) {
    final deleted = enhancement.deletedGroupNames.toSet();
    final combined = <_GroupRow>[];
    final seen = <String>{};
    void add(String name, String type, int count) {
      if (name.isNotEmpty && seen.add(name)) {
        combined.add((name: name, type: type, count: count));
      }
    }

    for (final g in enhancement.prependGroups) {
      add(g.name, g.type.value, g.proxies?.length ?? 0);
    }
    for (final raw in summary.proxyGroups) {
      final originalName = raw['name']?.toString() ?? '';
      if (originalName.isEmpty || deleted.contains(originalName)) continue;
      final edit = enhancement.editedGroups[originalName];
      final rawCount = raw['proxies'] is List
          ? (raw['proxies'] as List).length
          : 0;
      if (edit != null) {
        final count = edit.replaceProxies
            ? (edit.group.proxies?.length ?? 0)
            : (rawCount + edit.addedProxies.length - edit.removedProxies.length)
                  .clamp(0, 99999);
        add(edit.group.name, edit.group.type.value, count);
      } else {
        add(originalName, raw['type']?.toString() ?? '', rawCount);
      }
    }
    for (final g in enhancement.appendGroups) {
      add(g.name, g.type.value, g.proxies?.length ?? 0);
    }

    final customOrder = enhancement.groupOrder;
    if (customOrder == null || customOrder.isEmpty) return combined;
    final byName = {for (final item in combined) item.name: item};
    final placed = <String>{};
    return [
      for (final name in customOrder)
        if (byName[name] != null && placed.add(name)) byName[name]!,
      for (final item in combined)
        if (placed.add(item.name)) item,
    ];
  }

  void _handleReorderEffective(
    List<_GroupRow> current,
    int oldIndex,
    int newIndex,
  ) {
    final reordered = current.copyAndReorder(oldIndex, newIndex);
    unawaited(
      _update(
        (state) => state.copyWith(
          groupOrder: [for (final item in reordered) item.name],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title, {
    required double topPadding,
    bool primary = false,
  }) {
    final colorScheme = context.colorScheme;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(28, topPadding, 28, 6),
      sliver: SliverToBoxAdapter(
        child: Text(
          title,
          style: AppTextStyle.footnote
              .of(context)
              .copyWith(
                color: primary
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }

  Widget _buildSortingRow(List<_GroupRow> groups, int index) {
    final item = groups[index];
    return ItemPositionProvider(
      position: ItemPosition.get(index, groups.length),
      child: DecorationListItem(
        title: EmojiText(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${item.type} · ${item.count}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: SortHandle(index: index),
      ),
    );
  }

  Widget _buildSortingSliver(
    BuildContext context,
    List<_GroupRow> effectiveGroups,
    bool hasCycleWarning,
  ) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        16,
        hasCycleWarning ? 12 : context.contentTopPadding,
        16,
        0,
      ),
      sliver: SliverPrismReorderableList(
        itemCount: effectiveGroups.length,
        proxyDecorator: (child, index, animation) => commonProxyDecorator(
          _buildSortingRow(effectiveGroups, index),
          index,
          animation,
        ),
        onReorderItem: (oldIndex, newIndex) =>
            _handleReorderEffective(effectiveGroups, oldIndex, newIndex),
        itemBuilder: (_, index) => SortableItem(
          key: ValueKey('order_${effectiveGroups[index].name}'),
          index: index,
          child: _buildSortingRow(effectiveGroups, index),
        ),
      ),
    );
  }

  List<Widget> _buildAddedGroupSlivers(
    BuildContext context, {
    required String title,
    required List<ProxyGroup> groups,
    required bool isPrepend,
    required double topPadding,
    required ProfileEnhancement enhancement,
    required ProfileSourceSummary summary,
    required List<CustomProxy> allLocals,
  }) {
    final appLocalizations = context.appLocalizations;
    return [
      _buildSectionHeader(
        context,
        title,
        topPadding: topPadding,
        primary: true,
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverPrismList(
          itemCount: groups.length,
          itemBuilder: (_, index) {
            final group = groups[index];
            return ItemPositionProvider(
              position: ItemPosition.get(index, groups.length),
              child: DecorationListItem(
                onPressed: () => _handleEditAddedGroup(
                  group,
                  isPrepend: isPrepend,
                  enhancement: enhancement,
                  summary: summary,
                  allLocals: allLocals,
                ),
                title: EmojiText(
                  group.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${group.type.value} · ${group.proxies?.length ?? 0}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const GlyphIcon(AppGlyphs.delete),
                  tooltip: appLocalizations.delete,
                  onPressed: () => _update(
                    (current) => isPrepend
                        ? current.copyWith(
                            prependGroups: [
                              for (final item in current.prependGroups)
                                if (item.id != group.id) item,
                            ],
                          )
                        : current.copyWith(
                            appendGroups: [
                              for (final item in current.appendGroups)
                                if (item.id != group.id) item,
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  Widget _buildSubscriptionRow(
    BuildContext context, {
    required Map<String, dynamic> raw,
    required ItemPosition position,
    required ProfileEnhancement enhancement,
    required ProfileSourceSummary summary,
    required List<CustomProxy> allLocals,
    required bool isDeleted,
  }) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final originalName = raw['name']?.toString() ?? '';
    final edit = enhancement.editedGroups[originalName];
    final displayName = edit?.group.name ?? originalName;
    final displayType = edit?.group.type.value ?? raw['type']?.toString() ?? '';
    final baseCount = raw['proxies'] is List
        ? (raw['proxies'] as List).length
        : 0;
    final memberCount = edit == null
        ? baseCount
        : edit.replaceProxies
        ? (edit.group.proxies?.length ?? 0)
        : (baseCount + edit.addedProxies.length - edit.removedProxies.length)
              .clamp(0, 99999);
    return ItemPositionProvider(
      position: position,
      child: DecorationListItem(
        invalid: isDeleted,
        onPressed: isDeleted
            ? null
            : () => _handleEditSubscriptionGroup(
                raw,
                enhancement,
                summary,
                allLocals,
              ),
        title: Row(
          spacing: 6,
          children: [
            Flexible(
              child: EmojiText(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isDeleted
                    ? AppTextStyle.body
                          .of(context)
                          .copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: colorScheme.onSurfaceVariant,
                          )
                    : null,
              ),
            ),
            if (isDeleted)
              TonalChip(
                label: appLocalizations.deletedMark,
                color: colorScheme.error.opacity15,
                foregroundColor: colorScheme.error,
              )
            else if (edit != null)
              TonalChip(
                label: appLocalizations.editedMark,
                color: colorScheme.primary.opacity15,
                foregroundColor: colorScheme.primary,
              ),
          ],
        ),
        subtitle: Text(
          '$displayType · $memberCount',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (edit != null && !isDeleted)
              IconButton(
                icon: const GlyphIcon(AppGlyphs.undo),
                tooltip: appLocalizations.restoreItem,
                onPressed: () => _update((current) {
                  final next = Map<String, ProxyGroupEdit>.from(
                    current.editedGroups,
                  )..remove(originalName);
                  return current.copyWith(editedGroups: next);
                }),
              ),
            IconButton(
              icon: GlyphIcon(isDeleted ? AppGlyphs.undo : AppGlyphs.delete),
              tooltip: isDeleted
                  ? appLocalizations.restoreItem
                  : appLocalizations.delete,
              onPressed: () => _update((current) {
                final next = Set<String>.from(current.deletedGroupNames);
                if (isDeleted) {
                  next.remove(originalName);
                } else {
                  next.add(originalName);
                }
                return current.copyWith(deletedGroupNames: next.toList());
              }),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildNormalSlivers(
    BuildContext context, {
    required ProfileEnhancement enhancement,
    required ProfileSourceSummary summary,
    required List<CustomProxy> allLocals,
    required bool hasCycleWarning,
  }) {
    final appLocalizations = context.appLocalizations;
    bool matches(String name, String type) =>
        _query.isEmpty || _query.matches([name, type]);

    final visiblePrepend = [
      for (final g in enhancement.prependGroups)
        if (matches(g.name, g.type.value)) g,
    ];
    final visibleAppend = [
      for (final g in enhancement.appendGroups)
        if (matches(g.name, g.type.value)) g,
    ];
    final visibleBase = [
      for (final g in summary.proxyGroups)
        if (matches(
          enhancement.editedGroups[g['name']?.toString() ?? '']?.group.name ??
              g['name']?.toString() ??
              '',
          enhancement
                  .editedGroups[g['name']?.toString() ?? '']
                  ?.group
                  .type
                  .value ??
              g['type']?.toString() ??
              '',
        ))
          g,
    ];
    final deletedSet = enhancement.deletedGroupNames.toSet();
    return [
      if (visiblePrepend.isNotEmpty)
        ..._buildAddedGroupSlivers(
          context,
          title: appLocalizations.prependGroups,
          groups: visiblePrepend,
          isPrepend: true,
          topPadding: hasCycleWarning ? 16 : context.contentTopPadding,
          enhancement: enhancement,
          summary: summary,
          allLocals: allLocals,
        ),
      _buildSectionHeader(
        context,
        '${appLocalizations.subscriptionGroups} (${visibleBase.length})',
        topPadding: visiblePrepend.isEmpty && !hasCycleWarning
            ? context.contentTopPadding
            : 16,
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverPrismList(
          itemCount: visibleBase.length,
          itemBuilder: (_, index) {
            final raw = visibleBase[index];
            return _buildSubscriptionRow(
              context,
              raw: raw,
              position: ItemPosition.get(index, visibleBase.length),
              enhancement: enhancement,
              summary: summary,
              allLocals: allLocals,
              isDeleted: deletedSet.contains(raw['name']?.toString() ?? ''),
            );
          },
        ),
      ),
      if (visibleAppend.isNotEmpty)
        ..._buildAddedGroupSlivers(
          context,
          title: appLocalizations.appendGroups,
          groups: visibleAppend,
          isPrepend: false,
          topPadding: 16,
          enhancement: enhancement,
          summary: summary,
          allLocals: allLocals,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final enhancement =
        ref.watch(enhancementProvider(widget.profileId)).value ??
        ProfileEnhancement(profileId: widget.profileId);
    final summary =
        ref.watch(profileSourceSummaryProvider(widget.profileId)).value ??
        const ProfileSourceSummary();
    final preview = ref
        .watch(profileEnhancedPreviewProvider(widget.profileId))
        .value;
    final allLocals = ref.watch(customProxiesProvider).value ?? const [];
    final cycleWarnings = preview?.cycleWarnings ?? const [];
    final effectiveGroups = _effectiveOrderedGroups(enhancement, summary);

    return Scaffold(
      title: appLocalizations.proxyGroup,
      searchState: _sorting ? null : AppBarSearchState(onSearch: _handleSearch),
      iconActions: [
        if (_query.isEmpty && (_sorting || effectiveGroups.length > 1))
          sortModeAction(context, sorting: _sorting, onPressed: _toggleSorting),
        if (!_sorting)
          IconButtonData(
            glyph: AppGlyphs.code,
            tooltip: appLocalizations.quickEdit,
            onPressed: () => _handleAdvancedYaml(enhancement),
          ),
        if (!_sorting)
          IconButtonData(
            glyph: AppGlyphs.addCircle,
            tooltip: appLocalizations.add,
            onPressed: () => _handleAddGroup(enhancement, summary, allLocals),
          ),
      ],
      body: Builder(
        builder: (context) => SortModeScope(
          sorting: _sorting,
          child: CustomScrollView(
            slivers: [
              if (cycleWarnings.isNotEmpty)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    context.contentTopPadding,
                    16,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: ErrorBanner(
                      message: appLocalizations.chainCycleWarning(
                        cycleWarnings.first.detail,
                      ),
                    ),
                  ),
                ),
              if (_sorting)
                _buildSortingSliver(
                  context,
                  effectiveGroups,
                  cycleWarnings.isNotEmpty,
                )
              else
                ..._buildNormalSlivers(
                  context,
                  enhancement: enhancement,
                  summary: summary,
                  allLocals: allLocals,
                  hasCycleWarning: cycleWarnings.isNotEmpty,
                ),
              SliverToBoxAdapter(
                child: SizedBox(height: 24 + context.bottomInset),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _GroupRow = ({String name, String type, int count});
