import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/custom/custom_proxies.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'proxies_override_sheets.dart';

class ProfileProxiesOverrideView extends ConsumerStatefulWidget {
  final int profileId;

  const ProfileProxiesOverrideView({super.key, required this.profileId});

  @override
  ConsumerState<ProfileProxiesOverrideView> createState() =>
      _ProfileProxiesOverrideViewState();
}

class _ProfileProxiesOverrideViewState
    extends ConsumerState<ProfileProxiesOverrideView> {
  var _query = SearchQuery('');

  void _handleSearch(String query) {
    setState(() => _query = SearchQuery(query));
  }

  Future<void> _update(
    ProfileEnhancement Function(ProfileEnhancement current) transform,
  ) {
    return ref
        .read(enhancementProvider(widget.profileId).notifier)
        .updateState(transform);
  }

  List<String> _availableGroupNames() {
    final preview = ref
        .read(profileEnhancedPreviewProvider(widget.profileId))
        .value;
    if (preview != null) {
      final groups = preview.document['proxy-groups'];
      if (groups is List) {
        return [
          for (final g in groups)
            if (g is Map && g['name']?.toString().isNotEmpty == true)
              g['name'].toString(),
        ];
      }
    }
    final summary = ref
        .read(profileSourceSummaryProvider(widget.profileId))
        .value;
    return summary?.groupNames ?? const [];
  }

  Future<void> _handleQuickResidential({
    bool prepend = true,
    ExtraProxyEntry? editing,
  }) async {
    final groups = _availableGroupNames();
    final result = await showNestedSheet<ResidentialFormResult>(
      context,
      builder: (_) => QuickResidentialFormSheet(
        availableGroups: groups,
        initialEntry: editing,
        initialPrepend: prepend,
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    if (result.saveToGlobal) {
      ref
          .read(customProxiesProvider.notifier)
          .put(
            CustomProxy(
              id: snowflake.id,
              definition: result.entry.definition,
              globalPrepend: true,
              defaultGroups: result.entry.attachGroups,
            ),
          );
      return;
    }
    await _update((current) {
      if (editing != null) {
        return current.copyWith(
          prependProxies: [
            for (final item in current.prependProxies)
              item.id == editing.id ? result.entry : item,
          ],
          appendProxies: [
            for (final item in current.appendProxies)
              item.id == editing.id ? result.entry : item,
          ],
        );
      }
      return result.prepend
          ? current.copyWith(
              prependProxies: [result.entry, ...current.prependProxies],
            )
          : current.copyWith(
              appendProxies: [...current.appendProxies, result.entry],
            );
    });
  }

  Future<void> _handleImportShareLinks() async {
    final groups = _availableGroupNames();
    final result = await showNestedSheet<BulkImportResult>(
      context,
      builder: (_) => ImportShareLinksSheet(availableGroups: groups),
    );
    if (result == null || result.entries.isEmpty || !mounted) {
      return;
    }
    await _update(
      (current) => result.prepend
          ? current.copyWith(
              prependProxies: [...result.entries, ...current.prependProxies],
            )
          : current.copyWith(
              appendProxies: [...current.appendProxies, ...result.entries],
            ),
    );
  }

  Future<void> _handlePickLocalProxies() async {
    final appLocalizations = context.appLocalizations;
    final locals = ref.read(customProxiesProvider).value ?? const [];
    if (locals.isEmpty) {
      dialogs.showBanner(
        appLocalizations.nullTip(appLocalizations.localProxies),
        level: BannerLevel.info,
      );
      return;
    }
    final picked = await showNestedSheet<CustomProxy>(
      context,
      builder: (_) => SelectionSheet<CustomProxy>(
        title: appLocalizations.pickFromLocalProxies,
        sections: [
          SelectionSection(
            items: locals,
            subtitleBuilder: (_, item) => item.type,
          ),
        ],
        labelBuilder: (item) => item.name,
        selectedOf: (_) => null,
        onSelected: (item) => Navigator.of(context).pop(item),
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    final entry = ExtraProxyEntry(
      id: '${snowflake.id}',
      definition: Map<String, dynamic>.from(picked.definition),
      attachGroups: picked.defaultGroups,
    );
    await _update(
      (current) =>
          current.copyWith(prependProxies: [entry, ...current.prependProxies]),
    );
  }

  Future<void> _handleImportYaml() async {
    final appLocalizations = context.appLocalizations;
    await showQuickEdit(
      context,
      title: appLocalizations.importYamlProxies,
      content: 'prepend:\n  []\nappend:\n  []\ndelete:\n  []\n',
      invalidMessage: appLocalizations.shareLinksInvalid,
      apply: (content) async {
        final parsed = loadPlainYaml(content);
        if (parsed is Map) {
          if (parsed.containsKey('prepend') ||
              parsed.containsKey('append') ||
              parsed.containsKey('delete')) {
            final prepend = _entriesFromRaw(parsed['prepend']);
            final append = _entriesFromRaw(parsed['append']);
            final deleted = parsed['delete'] is List
                ? [for (final d in parsed['delete'] as List) d.toString()]
                : const <String>[];
            await _update(
              (current) => current.copyWith(
                prependProxies: [...prepend, ...current.prependProxies],
                appendProxies: [...current.appendProxies, ...append],
                deletedProxyNames: {
                  ...current.deletedProxyNames,
                  ...deleted,
                }.toList(),
              ),
            );
            return;
          }
          if (parsed['proxies'] is List) {
            final entries = _entriesFromRaw(parsed['proxies']);
            if (entries.isEmpty) {
              throw MessageException(appLocalizations.shareLinksInvalid);
            }
            await _update(
              (current) => current.copyWith(
                prependProxies: [...entries, ...current.prependProxies],
              ),
            );
            return;
          }
          if (parsed['name'] != null && parsed['type'] != null) {
            final entry = ExtraProxyEntry(
              id: '${snowflake.id}',
              definition: Map<String, dynamic>.from(parsed),
            );
            await _update(
              (current) => current.copyWith(
                prependProxies: [entry, ...current.prependProxies],
              ),
            );
            return;
          }
        } else if (parsed is List) {
          final entries = _entriesFromRaw(parsed);
          if (entries.isNotEmpty) {
            await _update(
              (current) => current.copyWith(
                prependProxies: [...entries, ...current.prependProxies],
              ),
            );
            return;
          }
        }
        throw MessageException(appLocalizations.shareLinksInvalid);
      },
    );
  }

  Future<void> _handleAdvancedYaml(ProfileEnhancement enhancement) async {
    final appLocalizations = context.appLocalizations;
    final currentYaml = yaml.encode({
      'prepend': [for (final e in enhancement.prependProxies) e.definition],
      'append': [for (final e in enhancement.appendProxies) e.definition],
      'delete': enhancement.deletedProxyNames,
    });
    await showQuickEdit(
      context,
      title: appLocalizations.extraProxies,
      content: currentYaml,
      apply: (content) async {
        final parsed = loadPlainYaml(content);
        if (parsed is! Map) {
          throw MessageException(appLocalizations.shareLinksInvalid);
        }
        final prepend = _entriesFromRaw(parsed['prepend']);
        final append = _entriesFromRaw(parsed['append']);
        final deleted = parsed['delete'] is List
            ? [for (final d in parsed['delete'] as List) d.toString()]
            : const <String>[];
        await _update(
          (current) => current.copyWith(
            prependProxies: prepend,
            appendProxies: append,
            deletedProxyNames: deleted,
          ),
        );
      },
    );
  }

  List<ExtraProxyEntry> _entriesFromRaw(Object? raw) {
    if (raw is! List) {
      return const [];
    }
    return [
      for (final item in raw)
        if (item is Map &&
            item['name']?.toString().trim().isNotEmpty == true &&
            item['type']?.toString().trim().isNotEmpty == true)
          ExtraProxyEntry(
            id: '${snowflake.id}',
            definition: Map<String, dynamic>.from(item),
          ),
    ];
  }

  Future<void> _handleEditAttachGroups(ExtraProxyEntry entry) async {
    final groups = _availableGroupNames();
    final picked = await showNestedSheet<List<String>>(
      context,
      builder: (_) => AttachGroupsSheet(
        availableGroups: groups,
        selected: entry.attachGroups,
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    final nextEntry = entry.copyWith(attachGroups: picked);
    await _update(
      (current) => current.copyWith(
        prependProxies: [
          for (final item in current.prependProxies)
            item.id == entry.id ? nextEntry : item,
        ],
        appendProxies: [
          for (final item in current.appendProxies)
            item.id == entry.id ? nextEntry : item,
        ],
      ),
    );
  }

  void _handleReorderExtra({
    required bool prepend,
    required int oldIndex,
    required int newIndex,
  }) {
    unawaited(
      _update(
        (current) => prepend
            ? current.copyWith(
                prependProxies: current.prependProxies.copyAndReorder(
                  oldIndex,
                  newIndex,
                ),
              )
            : current.copyWith(
                appendProxies: current.appendProxies.copyAndReorder(
                  oldIndex,
                  newIndex,
                ),
              ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    String text, {
    bool primary = false,
  }) {
    final colorScheme = context.colorScheme;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 6),
      sliver: SliverToBoxAdapter(
        child: Text(
          text,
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

  Widget _buildSettingsSliver(
    BuildContext context,
    ProfileEnhancement enhancement,
    int globalPoolCount,
  ) {
    final appLocalizations = context.appLocalizations;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, context.contentTopPadding, 16, 0),
      sliver: SliverToBoxAdapter(
        child: generateSection(
          items: [
            ListItem.toggle(
              title: Text(appLocalizations.globalPrependPool),
              subtitle: Text(appLocalizations.globalPrependDesc),
              value: enhancement.enableGlobalProxies,
              onChanged: (value) => _update(
                (current) => current.copyWith(enableGlobalProxies: value),
              ),
            ),
            ListItem.toggle(
              title: Text(appLocalizations.autoAttachFirstSelect),
              value: enhancement.autoAttachFirstSelect,
              onChanged: (value) => _update(
                (current) => current.copyWith(autoAttachFirstSelect: value),
              ),
            ),
            ListItem.open(
              title: Text(appLocalizations.localProxies),
              trailing: Text('$globalPoolCount'),
              widget: const CustomProxiesView(),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGlobalPoolSlivers(
    BuildContext context,
    List<CustomProxy> globalPool,
    Set<int> excludedGlobals,
  ) {
    return [
      _buildHeader(context, context.appLocalizations.globalPrependPool),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverPrismList(
          itemCount: globalPool.length,
          itemBuilder: (_, index) {
            final proxy = globalPool[index];
            final included = !excludedGlobals.contains(proxy.id);
            return ItemPositionProvider(
              position: ItemPosition.get(index, globalPool.length),
              child: DecorationListItem(
                title: EmojiText(
                  proxy.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  proxy.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Switch(
                  value: included,
                  onChanged: (value) => _update((current) {
                    final next = Set<int>.from(current.excludedGlobalProxyIds);
                    if (value) {
                      next.remove(proxy.id);
                    } else {
                      next.add(proxy.id);
                    }
                    return current.copyWith(
                      excludedGlobalProxyIds: next.toList(),
                    );
                  }),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  List<Widget> _buildExtraSlivers(
    BuildContext context, {
    required String title,
    required List<ExtraProxyEntry> entries,
    required bool prepend,
  }) {
    Widget rowAt(int index) {
      final entry = entries[index];
      return _ExtraProxyRow(
        entry: entry,
        position: ItemPosition.get(index, entries.length),
        onEdit: () => _handleQuickResidential(prepend: prepend, editing: entry),
        onAttachGroups: () => _handleEditAttachGroups(entry),
        onDelete: () => _update(
          (current) => prepend
              ? current.copyWith(
                  prependProxies: [
                    for (final item in current.prependProxies)
                      if (item.id != entry.id) item,
                  ],
                )
              : current.copyWith(
                  appendProxies: [
                    for (final item in current.appendProxies)
                      if (item.id != entry.id) item,
                  ],
                ),
        ),
      );
    }

    return [
      _buildHeader(context, title, primary: true),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: _query.isEmpty
            ? SliverPrismReorderableList(
                itemCount: entries.length,
                proxyDecorator: (child, index, animation) =>
                    commonProxyDecorator(rowAt(index), index, animation),
                onReorderItem: (oldIndex, newIndex) => _handleReorderExtra(
                  prepend: prepend,
                  oldIndex: oldIndex,
                  newIndex: newIndex,
                ),
                itemBuilder: (_, index) => ReorderDragStartListener(
                  key: ValueKey('${prepend ? 'p' : 'a'}_${entries[index].id}'),
                  index: index,
                  child: rowAt(index),
                ),
              )
            : SliverPrismList(
                itemCount: entries.length,
                itemBuilder: (_, index) => rowAt(index),
              ),
      ),
    ];
  }

  List<Widget> _buildSubscriptionSlivers(
    BuildContext context,
    List<Map<String, dynamic>> visibleBase,
    Set<String> deletedSet,
  ) {
    final appLocalizations = context.appLocalizations;
    return [
      _buildHeader(
        context,
        '${appLocalizations.subscriptionProxies} (${visibleBase.length})',
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverPrismList(
          itemCount: visibleBase.length,
          itemBuilder: (_, index) {
            final item = visibleBase[index];
            final name = item['name']?.toString() ?? '';
            final type = item['type']?.toString() ?? '';
            final isDeleted = deletedSet.contains(name);
            return ItemPositionProvider(
              position: ItemPosition.get(index, visibleBase.length),
              child: DecorationListItem(
                invalid: isDeleted,
                title: EmojiText(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: isDeleted
                      ? AppTextStyle.body
                            .of(context)
                            .copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: context.colorScheme.onSurfaceVariant,
                            )
                      : null,
                ),
                subtitle: Text(
                  isDeleted ? '$type · ${appLocalizations.deletedMark}' : type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: GlyphIcon(
                    isDeleted ? AppGlyphs.undo : AppGlyphs.delete,
                  ),
                  tooltip: isDeleted
                      ? appLocalizations.restoreItem
                      : appLocalizations.delete,
                  onPressed: () => _update((current) {
                    final next = Set<String>.from(current.deletedProxyNames);
                    if (isDeleted) {
                      next.remove(name);
                    } else {
                      next.add(name);
                    }
                    return current.copyWith(deletedProxyNames: next.toList());
                  }),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final enhancement =
        ref.watch(enhancementProvider(widget.profileId)).value ??
        ProfileEnhancement(profileId: widget.profileId);
    final allGlobals = ref.watch(customProxiesProvider).value ?? const [];
    final globalPool = [
      for (final proxy in allGlobals)
        if (proxy.globalPrepend) proxy,
    ];
    final summary =
        ref.watch(profileSourceSummaryProvider(widget.profileId)).value ??
        const ProfileSourceSummary();

    bool matches(String name, String type) =>
        _query.isEmpty || _query.matches([name, type]);

    final visiblePrepend = [
      for (final item in enhancement.prependProxies)
        if (matches(item.name, item.type)) item,
    ];
    final visibleAppend = [
      for (final item in enhancement.appendProxies)
        if (matches(item.name, item.type)) item,
    ];
    final visibleBase = [
      for (final item in summary.proxies)
        if (matches(
          item['name']?.toString() ?? '',
          item['type']?.toString() ?? '',
        ))
          item,
    ];

    return Scaffold(
      title: appLocalizations.extraProxies,
      searchState: AppBarSearchState(onSearch: _handleSearch),
      iconActions: [
        IconButtonData(
          glyph: AppGlyphs.code,
          tooltip: appLocalizations.edit,
          onPressed: () => _handleAdvancedYaml(enhancement),
        ),
      ],
      menuItems: [
        PopupMenuItem(
          glyph: AppGlyphs.addCircle,
          label: appLocalizations.quickResidentialForm,
          onPressed: _handleQuickResidential,
        ),
        PopupMenuItem(
          glyph: AppGlyphs.link,
          label: appLocalizations.importShareLinks,
          onPressed: _handleImportShareLinks,
        ),
        PopupMenuItem(
          glyph: AppGlyphs.listAdd,
          label: appLocalizations.pickFromLocalProxies,
          onPressed: _handlePickLocalProxies,
        ),
        PopupMenuItem(
          glyph: AppGlyphs.code,
          label: appLocalizations.importYamlProxies,
          onPressed: _handleImportYaml,
        ),
      ],
      body: Builder(
        builder: (context) => CustomScrollView(
          slivers: [
            _buildSettingsSliver(context, enhancement, globalPool.length),
            if (enhancement.enableGlobalProxies && globalPool.isNotEmpty)
              ..._buildGlobalPoolSlivers(
                context,
                globalPool,
                enhancement.excludedGlobalProxyIds.toSet(),
              ),
            if (visiblePrepend.isNotEmpty)
              ..._buildExtraSlivers(
                context,
                title: appLocalizations.prependProxies,
                entries: visiblePrepend,
                prepend: true,
              ),
            if (visibleAppend.isNotEmpty)
              ..._buildExtraSlivers(
                context,
                title: appLocalizations.appendProxies,
                entries: visibleAppend,
                prepend: false,
              ),
            ..._buildSubscriptionSlivers(
              context,
              visibleBase,
              enhancement.deletedProxyNames.toSet(),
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

class _ExtraProxyRow extends StatelessWidget {
  const _ExtraProxyRow({
    required this.entry,
    required this.position,
    required this.onEdit,
    required this.onAttachGroups,
    required this.onDelete,
  });

  final ExtraProxyEntry entry;
  final ItemPosition position;
  final VoidCallback onEdit;
  final VoidCallback onAttachGroups;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final subtitleParts = [
      entry.type,
      if (entry.address != null) entry.address!,
      if (entry.attachGroups.isNotEmpty) entry.attachGroups.join(', '),
    ];
    return ItemPositionProvider(
      position: position,
      child: DecorationListItem(
        onPressed: onEdit,
        title: EmojiText(
          entry.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          subtitleParts.join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const GlyphIcon(AppGlyphs.listAdd),
              tooltip: appLocalizations.attachToGroups,
              onPressed: onAttachGroups,
            ),
            IconButton(
              icon: const GlyphIcon(AppGlyphs.delete),
              tooltip: appLocalizations.delete,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
