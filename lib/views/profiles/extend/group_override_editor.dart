import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/custom/icon.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'group_member_picker.dart';

class OverrideGroupEditorSheet extends StatefulWidget {
  const OverrideGroupEditorSheet({
    super.key,
    required this.editorContext,
    this.initialGroup,
    this.baseSubscriptionGroup,
    this.initialEdit,
    this.initialPrepend = true,
  });

  final GroupEditorContext editorContext;
  final ProxyGroup? initialGroup;
  final Map<String, dynamic>? baseSubscriptionGroup;
  final ProxyGroupEdit? initialEdit;
  final bool initialPrepend;

  @override
  State<OverrideGroupEditorSheet> createState() =>
      _OverrideGroupEditorSheetState();
}

class _OverrideGroupEditorSheetState extends State<OverrideGroupEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  late final TextEditingController _intervalController;
  late final TextEditingController _timeoutController;
  late final TextEditingController _toleranceController;
  late final TextEditingController _filterController;
  late final TextEditingController _excludeFilterController;
  late final TextEditingController _excludeTypeController;

  late int _groupId;
  late GroupType _type;
  String? _icon;
  LoadBalanceStrategy? _strategy;
  late bool _includeAllProxies;
  late bool _includeAllProviders;
  late bool _lazy;
  late bool _disableUDP;
  late bool _hidden;
  late bool _prepend;
  late bool _replaceProxies;

  late List<String> _baseMembers;
  late List<String> _members;
  late List<String> _addedProxies;
  late List<String> _removedProxies;
  List<String>? _useProviders;
  String? _error;

  bool get _isSubscriptionEdit => widget.baseSubscriptionGroup != null;
  String get _originalName =>
      widget.baseSubscriptionGroup?['name']?.toString() ??
      widget.initialGroup?.name ??
      '';

  @override
  void initState() {
    super.initState();
    final baseRaw = widget.baseSubscriptionGroup;
    _baseMembers = [
      if (baseRaw != null && baseRaw['proxies'] is List)
        for (final item in baseRaw['proxies'] as List) item.toString(),
    ];
    final initial =
        widget.initialEdit?.group ??
        widget.initialGroup ??
        (baseRaw != null
            ? proxyGroupFromYamlMap(baseRaw)
            : ProxyGroup(id: snowflake.id, name: '', type: GroupType.Selector));
    _groupId = initial.id;
    _nameController = TextEditingController(text: initial.name);
    _urlController = TextEditingController(text: initial.url ?? '');
    _intervalController = TextEditingController(
      text: initial.interval?.toString() ?? '',
    );
    _timeoutController = TextEditingController(
      text: initial.timeout?.toString() ?? '',
    );
    _toleranceController = TextEditingController(
      text: initial.tolerance?.toString() ?? '',
    );
    _filterController = TextEditingController(text: initial.filter ?? '');
    _excludeFilterController = TextEditingController(
      text: initial.excludeFilter ?? '',
    );
    _excludeTypeController = TextEditingController(
      text: initial.excludeType ?? '',
    );
    _type = initial.type;
    _icon = initial.icon;
    _strategy = initial.strategy;
    _includeAllProxies = initial.includeAllProxies ?? false;
    _includeAllProviders = initial.includeAllProviders ?? false;
    _lazy = initial.lazy ?? true;
    _disableUDP = initial.disableUDP ?? false;
    _hidden = initial.hidden ?? false;
    _prepend = widget.initialPrepend;
    _replaceProxies =
        !_isSubscriptionEdit || (widget.initialEdit?.replaceProxies ?? false);
    _addedProxies = List<String>.from(widget.initialEdit?.addedProxies ?? []);
    _removedProxies = List<String>.from(
      widget.initialEdit?.removedProxies ?? [],
    );
    _members = List<String>.from(initial.proxies ?? _baseMembers);
    _useProviders = initial.use == null
        ? null
        : List<String>.from(initial.use!);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _intervalController.dispose();
    _timeoutController.dispose();
    _toleranceController.dispose();
    _filterController.dispose();
    _excludeFilterController.dispose();
    _excludeTypeController.dispose();
    super.dispose();
  }

  List<String> get _effectiveMembers {
    if (_replaceProxies) {
      return _members;
    }
    final removed = _removedProxies.toSet();
    final seen = <String>{};
    return [
      for (final m in _addedProxies)
        if (seen.add(m)) m,
      for (final m in _baseMembers)
        if (!removed.contains(m) && seen.add(m)) m,
    ];
  }

  ProxyGroup _buildDraftGroup() {
    final name = _nameController.text.trim();
    final url = _urlController.text.trim();
    final filter = _filterController.text.trim();
    final excludeFilter = _excludeFilterController.text.trim();
    final excludeType = _excludeTypeController.text.trim();
    return ProxyGroup(
      id: _groupId,
      name: name,
      type: _type,
      proxies: _effectiveMembers,
      use: _useProviders,
      icon: _icon?.trim().isEmpty == true ? null : _icon?.trim(),
      url: url.isEmpty ? null : url,
      interval: int.tryParse(_intervalController.text.trim()),
      timeout: int.tryParse(_timeoutController.text.trim()),
      tolerance: int.tryParse(_toleranceController.text.trim()),
      strategy: _type == GroupType.LoadBalance ? _strategy : null,
      filter: filter.isEmpty ? null : filter,
      excludeFilter: excludeFilter.isEmpty ? null : excludeFilter,
      excludeType: excludeType.isEmpty ? null : excludeType,
      includeAllProxies: _includeAllProxies ? true : null,
      includeAllProviders: _includeAllProviders ? true : null,
      lazy: _lazy ? null : false,
      disableUDP: _disableUDP ? true : null,
      hidden: _hidden ? true : null,
    );
  }

  ({int? count, String? error}) _countRegexMatches(String pattern) {
    final trimmed = pattern.trim();
    if (trimmed.isEmpty) {
      return (count: null, error: null);
    }
    try {
      final regex = RegExp(trimmed, caseSensitive: false);
      return (
        count: widget.editorContext.allNodeNames.where(regex.hasMatch).length,
        error: null,
      );
    } on FormatException catch (e) {
      return (count: null, error: e.message);
    }
  }

  Future<void> _handlePickMembers() async {
    final picked = await showNestedSheet<List<String>>(
      context,
      builder: (_) => OverrideMemberPickerSheet(
        editorContext: widget.editorContext,
        selfGroupName: _nameController.text.trim().isNotEmpty
            ? _nameController.text.trim()
            : _originalName,
        selected: _effectiveMembers,
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (_replaceProxies) {
        final pickedSet = picked.toSet();
        _members = [
          for (final m in _members)
            if (pickedSet.contains(m)) m,
          for (final m in picked)
            if (!_members.contains(m)) m,
        ];
      } else {
        final baseSet = _baseMembers.toSet();
        final pickedSet = picked.toSet();
        _addedProxies = [
          for (final m in picked)
            if (!baseSet.contains(m)) m,
        ];
        _removedProxies = [
          for (final m in _baseMembers)
            if (!pickedSet.contains(m)) m,
        ];
      }
      _error = null;
    });
  }

  void _handlePinCustomToTop() {
    final customSet = widget.editorContext.customNodeNames.toSet();
    if (customSet.isEmpty) {
      return;
    }
    setState(() {
      if (_replaceProxies) {
        final customsIn = [
          for (final name in widget.editorContext.customNodeNames)
            if (_members.contains(name)) name,
        ];
        final toAdd = customsIn.isNotEmpty
            ? customsIn
            : widget.editorContext.customNodeNames;
        final topSet = toAdd.toSet();
        _members = [
          ...toAdd,
          for (final m in _members)
            if (!topSet.contains(m)) m,
        ];
      } else {
        final customs = widget.editorContext.customNodeNames;
        _addedProxies = [
          ...customs,
          for (final m in _addedProxies)
            if (!customSet.contains(m)) m,
        ];
        _removedProxies = [
          for (final m in _removedProxies)
            if (!customSet.contains(m)) m,
        ];
      }
    });
  }

  void _handleRemoveMember(String name) {
    setState(() {
      if (_replaceProxies) {
        _members = [
          for (final m in _members)
            if (m != name) m,
        ];
      } else {
        _addedProxies = [
          for (final m in _addedProxies)
            if (m != name) m,
        ];
        if (_baseMembers.contains(name) && !_removedProxies.contains(name)) {
          _removedProxies = [..._removedProxies, name];
        }
      }
    });
  }

  void _handleReorderMember(int oldIndex, int newIndex) {
    setState(() {
      if (!_replaceProxies) {
        _members = List<String>.from(_effectiveMembers);
        _replaceProxies = true;
      }
      _members = _members.copyAndReorder(oldIndex, newIndex);
    });
  }

  Future<void> _handlePickIcon() async {
    final value = await showNestedSheet<String>(
      context,
      builder: (_) =>
          IconPickerView(value: _icon, groupName: _nameController.text.trim()),
    );
    if (value != null && mounted) {
      setState(() => _icon = value);
    }
  }

  Future<void> _handleQuickEditYaml() async {
    final draft = _buildDraftGroup();
    await showQuickEdit(
      context,
      title: draft.name.isEmpty
          ? context.appLocalizations.quickEdit
          : draft.name,
      content: yaml.encode(draft.definition),
      invalidMessage: context.appLocalizations.definitionNotMap,
      apply: (content) {
        final parsed = loadPlainYaml(content);
        if (parsed is! Map) {
          throw MessageException(context.appLocalizations.definitionNotMap);
        }
        final updated = proxyGroupFromYamlMap(
          Map<String, dynamic>.from(parsed),
        );
        if (!mounted) {
          return;
        }
        setState(() {
          _nameController.text = updated.name;
          _type = updated.type;
          _icon = updated.icon;
          _urlController.text = updated.url ?? '';
          _intervalController.text = updated.interval?.toString() ?? '';
          _timeoutController.text = updated.timeout?.toString() ?? '';
          _toleranceController.text = updated.tolerance?.toString() ?? '';
          _strategy = updated.strategy;
          _filterController.text = updated.filter ?? '';
          _excludeFilterController.text = updated.excludeFilter ?? '';
          _excludeTypeController.text = updated.excludeType ?? '';
          _includeAllProxies = updated.includeAllProxies ?? false;
          _includeAllProviders = updated.includeAllProviders ?? false;
          _lazy = updated.lazy ?? true;
          _disableUDP = updated.disableUDP ?? false;
          _hidden = updated.hidden ?? false;
          _useProviders = updated.use;
          _members = List<String>.from(updated.proxies ?? const []);
          _replaceProxies = true;
          _error = null;
        });
      },
    );
  }

  void _handleSave() {
    final appLocalizations = context.appLocalizations;
    final draft = _buildDraftGroup();
    if (draft.name.isEmpty) {
      setState(() => _error = appLocalizations.inputProxyGroupName);
      return;
    }
    final duplicate = widget.editorContext.allGroupNames.any(
      (n) => n == draft.name && n != _originalName,
    );
    if (duplicate) {
      setState(
        () => _error = appLocalizations.customIssueDuplicateName(draft.name),
      );
      return;
    }
    final simulatedGroups = <Map<String, dynamic>>[
      for (final g in widget.editorContext.effectiveGroups)
        if (g['name']?.toString() != _originalName) g,
      draft.definition,
    ];
    final cycles = detectDocumentCycles(
      proxies: widget.editorContext.effectiveProxies,
      groups: simulatedGroups,
    );
    if (cycles.isNotEmpty) {
      setState(
        () => _error = appLocalizations.chainCycleWarning(
          cycles.first.join(' → '),
        ),
      );
      return;
    }
    final edit = _isSubscriptionEdit
        ? ProxyGroupEdit(
            originalName: _originalName,
            group: draft,
            addedProxies: _replaceProxies ? const [] : _addedProxies,
            removedProxies: _replaceProxies ? const [] : _removedProxies,
            replaceProxies: _replaceProxies,
          )
        : null;
    Navigator.of(context).pop((group: draft, prepend: _prepend, edit: edit));
  }

  Widget _buildRegexHint(
    BuildContext context,
    String label,
    ({int? count, String? error}) result,
  ) {
    if (result.count == null && result.error == null) {
      return const SizedBox.shrink();
    }
    final colorScheme = context.colorScheme;
    final isInvalid = result.error != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Text(
        isInvalid
            ? context.appLocalizations.customIssueInvalidFilter(
                label,
                result.error!,
              )
            : '$label: ${context.appLocalizations.regexMatchesCount(result.count!)}',
        style: AppTextStyle.caption1
            .of(context)
            .copyWith(
              color: isInvalid ? colorScheme.error : colorScheme.primary,
            ),
      ),
    );
  }

  Widget _buildGeneralSection(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final isNewAdded = !_isSubscriptionEdit && widget.initialGroup == null;
    return generateSection(
      title: appLocalizations.general,
      items: [
        FormRow(
          title: appLocalizations.name,
          trailing: FormRowTextField(
            controller: _nameController,
            hintText: appLocalizations.inputProxyGroupName,
            onChanged: (_) => setState(() => _error = null),
          ),
        ),
        ListItem<GroupType>.options(
          title: Text(appLocalizations.proxyType),
          options: GroupType.selectableValues,
          value: _type,
          textBuilder: (item) => item.name,
          onChanged: (value) => setState(() => _type = value),
        ),
        if (_type == GroupType.LoadBalance)
          ListItem<LoadBalanceStrategy>.options(
            title: Text(appLocalizations.strategy),
            options: LoadBalanceStrategy.values,
            value: _strategy ?? LoadBalanceStrategy.consistentHashing,
            textBuilder: (item) => item.value,
            onChanged: (value) => setState(() => _strategy = value),
          ),
        FormRow(
          title: appLocalizations.icon,
          onPressed: _handlePickIcon,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              if (_icon != null && _icon!.isNotEmpty)
                SizedBox.square(
                  dimension: 24,
                  child: CommonTargetIcon(src: _icon!),
                )
              else
                Text(
                  appLocalizations.optional,
                  style: AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              const GlyphIcon(AppGlyphs.chevronForward),
            ],
          ),
        ),
        if (isNewAdded)
          ListItem<bool>.options(
            title: Text(appLocalizations.addToPrepend),
            options: const [true, false],
            value: _prepend,
            textBuilder: (v) => v
                ? appLocalizations.addToPrepend
                : appLocalizations.addToAppend,
            onChanged: (v) => setState(() => _prepend = v),
          ),
        if (_isSubscriptionEdit)
          ListItem.toggle(
            title: Text(appLocalizations.replaceGroupMembers),
            value: _replaceProxies,
            onChanged: (v) {
              setState(() {
                if (v && !_replaceProxies) {
                  _members = List<String>.from(_effectiveMembers);
                }
                _replaceProxies = v;
              });
            },
          ),
      ],
    );
  }

  Widget _buildMemberRow(
    BuildContext context,
    List<String> members,
    int index,
    Set<String> customSet,
  ) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final name = members[index];
    final isCustom = customSet.contains(name);
    return ItemPositionProvider(
      position: ItemPosition.get(index, members.length),
      child: DecorationListItem(
        title: Row(
          spacing: 6,
          children: [
            Flexible(
              child: EmojiText(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isCustom)
              TonalChip(
                label: appLocalizations.customNodesFirst,
                color: colorScheme.primary.opacity15,
                foregroundColor: colorScheme.primary,
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const GlyphIcon(AppGlyphs.delete),
              tooltip: appLocalizations.delete,
              onPressed: () => _handleRemoveMember(name),
            ),
            SortHandle(index: index),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFiltersAndOptions(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final filterMatches = _countRegexMatches(_filterController.text);
    final excludeMatches = _countRegexMatches(_excludeFilterController.text);
    return [
      generateSection(
        title: appLocalizations.filters,
        items: [
          ListItem.toggle(
            title: Text(appLocalizations.allReferencedProxies),
            value: _includeAllProxies,
            onChanged: (v) => setState(() => _includeAllProxies = v),
          ),
          ListItem.toggle(
            title: Text(appLocalizations.allReferencedProxyProviders),
            value: _includeAllProviders,
            onChanged: (v) => setState(() => _includeAllProviders = v),
          ),
          FormRow(
            title: appLocalizations.filter,
            trailing: FormRowTextField(
              controller: _filterController,
              hintText: appLocalizations.optional,
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
              onChanged: (_) => setState(() {}),
            ),
          ),
          FormRow(
            title: appLocalizations.excludeFilter,
            trailing: FormRowTextField(
              controller: _excludeFilterController,
              hintText: appLocalizations.optional,
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
              onChanged: (_) => setState(() {}),
            ),
          ),
          FormRow(
            title: 'exclude-type',
            trailing: FormRowTextField(
              controller: _excludeTypeController,
              hintText: 'ss|vmess',
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
            ),
          ),
        ],
      ),
      _buildRegexHint(context, appLocalizations.filter, filterMatches),
      _buildRegexHint(context, appLocalizations.excludeFilter, excludeMatches),
      const SizedBox(height: 16),
      generateSection(
        title: appLocalizations.options,
        items: [
          FormRow(
            title: appLocalizations.testUrl,
            trailing: FormRowTextField(
              controller: _urlController,
              hintText: appLocalizations.optional,
              keyboardType: TextInputType.url,
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
            ),
          ),
          FormRow(
            title: appLocalizations.testInterval,
            trailing: FormRowTextField(
              controller: _intervalController,
              hintText: '300',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
          FormRow(
            title: appLocalizations.timeout,
            trailing: FormRowTextField(
              controller: _timeoutController,
              hintText: '5000',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
          if (_type == GroupType.URLTest)
            FormRow(
              title: appLocalizations.tolerance,
              trailing: FormRowTextField(
                controller: _toleranceController,
                hintText: '50',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ListItem.toggle(
            title: Text(appLocalizations.testWhenUsed),
            value: _lazy,
            onChanged: (v) => setState(() => _lazy = v),
          ),
          ListItem.toggle(
            title: Text(appLocalizations.disableUDP),
            value: _disableUDP,
            onChanged: (v) => setState(() => _disableUDP = v),
          ),
          ListItem.toggle(
            title: Text(appLocalizations.hideFromList),
            value: _hidden,
            onChanged: (v) => setState(() => _hidden = v),
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final members = _effectiveMembers;
    final customSet = widget.editorContext.customNodeNames.toSet();
    return Scaffold(
      title: _nameController.text.trim().isEmpty
          ? appLocalizations.proxyGroup
          : _nameController.text.trim(),
      iconActions: [
        IconButtonData(
          glyph: AppGlyphs.code,
          tooltip: appLocalizations.quickEdit,
          onPressed: _handleQuickEditYaml,
        ),
      ],
      actions: [
        FilledButton(
          onPressed: _handleSave,
          child: Text(appLocalizations.save),
        ),
      ],
      body: CustomScrollView(
        slivers: [
          if (_error != null)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                context.contentTopPadding,
                16,
                0,
              ),
              sliver: SliverToBoxAdapter(child: ErrorBanner(message: _error)),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              _error == null ? context.contentTopPadding : 12,
              16,
              0,
            ),
            sliver: SliverList.list(
              children: [
                _buildGeneralSection(context),
                const SizedBox(height: 12),
                ListHeader(
                  title: '${appLocalizations.proxies} (${members.length})',
                  actions: [
                    if (customSet.isNotEmpty)
                      IconButtonData(
                        glyph: AppGlyphs.pin,
                        tooltip: appLocalizations.pinCustomToTop,
                        onPressed: _handlePinCustomToTop,
                      ),
                    IconButtonData(
                      glyph: AppGlyphs.addCircle,
                      tooltip: appLocalizations.add,
                      onPressed: _handlePickMembers,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (members.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverPrismReorderableList(
                itemCount: members.length,
                proxyDecorator: (child, index, animation) =>
                    commonProxyDecorator(
                      _buildMemberRow(context, members, index, customSet),
                      index,
                      animation,
                    ),
                onReorderItem: _handleReorderMember,
                itemBuilder: (_, index) => ReorderDragStartListener(
                  key: ValueKey('member_${members[index]}'),
                  index: index,
                  child: _buildMemberRow(context, members, index, customSet),
                ),
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + context.bottomInset),
            sliver: SliverList.list(children: _buildFiltersAndOptions(context)),
          ),
        ],
      ),
    );
  }
}
