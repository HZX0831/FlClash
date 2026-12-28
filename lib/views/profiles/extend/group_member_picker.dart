import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

const _builtInMembers = ['DIRECT', 'REJECT', 'REJECT-DROP', 'PASS'];

class GroupEditorContext {
  const GroupEditorContext({
    required this.customNodeNames,
    required this.subscriptionNodeNames,
    required this.allGroupNames,
    required this.effectiveProxies,
    required this.effectiveGroups,
  });

  final List<String> customNodeNames;
  final List<String> subscriptionNodeNames;
  final List<String> allGroupNames;
  final List<Map<String, dynamic>> effectiveProxies;
  final List<Map<String, dynamic>> effectiveGroups;

  List<String> get allNodeNames => [
    ...customNodeNames,
    ...subscriptionNodeNames,
  ];
}

typedef GroupEditorResult = ({
  ProxyGroup group,
  bool prepend,
  ProxyGroupEdit? edit,
});

class OverrideMemberPickerSheet extends StatefulWidget {
  const OverrideMemberPickerSheet({
    super.key,
    required this.editorContext,
    required this.selfGroupName,
    required this.selected,
  });

  final GroupEditorContext editorContext;
  final String selfGroupName;
  final List<String> selected;

  @override
  State<OverrideMemberPickerSheet> createState() =>
      _OverrideMemberPickerSheetState();
}

class _OverrideMemberPickerSheetState extends State<OverrideMemberPickerSheet> {
  late final Set<String> _picked;
  var _query = SearchQuery('');

  @override
  void initState() {
    super.initState();
    _picked = Set<String>.from(widget.selected);
  }

  void _toggle(String name) {
    setState(() {
      if (!_picked.add(name)) {
        _picked.remove(name);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    bool matches(String name) => _query.isEmpty || _query.matches([name]);

    final customNodes = [
      for (final n in widget.editorContext.customNodeNames)
        if (matches(n)) n,
    ];
    final builtIns = [
      for (final n in _builtInMembers)
        if (matches(n)) n,
    ];
    final groups = [
      for (final n in widget.editorContext.allGroupNames)
        if (n != widget.selfGroupName && matches(n)) n,
    ];
    final subNodes = [
      for (final n in widget.editorContext.subscriptionNodeNames)
        if (matches(n)) n,
    ];

    final sections = [
      if (customNodes.isNotEmpty)
        (
          label: appLocalizations.customNodesFirst,
          items: customNodes,
          expanded: true,
        ),
      if (builtIns.isNotEmpty)
        (
          label: appLocalizations.basicStrategy,
          items: builtIns,
          expanded: false,
        ),
      if (groups.isNotEmpty)
        (label: appLocalizations.proxyGroup, items: groups, expanded: false),
      if (subNodes.isNotEmpty)
        (
          label: appLocalizations.subscriptionProxies,
          items: subNodes,
          expanded: customNodes.isEmpty,
        ),
    ];

    return Scaffold(
      title: appLocalizations.proxies,
      searchState: AppBarSearchState(
        onSearch: (q) => setState(() => _query = SearchQuery(q)),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_picked.toList()),
          child: Text(appLocalizations.confirm),
        ),
      ],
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
                          final name = section.items[index];
                          final checked = _picked.contains(name);
                          return DecorationListItem(
                            isSelected: checked,
                            title: EmojiText(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onPressed: () => _toggle(name),
                            trailing: Checkbox(
                              value: checked,
                              isCircle: true,
                              onChanged: (_) => _toggle(name),
                            ),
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
