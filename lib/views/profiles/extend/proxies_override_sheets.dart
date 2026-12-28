import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ResidentialFormResult = ({
  ExtraProxyEntry entry,
  bool prepend,
  bool saveToGlobal,
});

class QuickResidentialFormSheet extends StatefulWidget {
  const QuickResidentialFormSheet({
    super.key,
    required this.availableGroups,
    this.initialEntry,
    this.initialPrepend = true,
  });

  final List<String> availableGroups;
  final ExtraProxyEntry? initialEntry;
  final bool initialPrepend;

  @override
  State<QuickResidentialFormSheet> createState() =>
      _QuickResidentialFormSheetState();
}

class _QuickResidentialFormSheetState extends State<QuickResidentialFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _serverController;
  late final TextEditingController _portController;
  late final TextEditingController _userController;
  late final TextEditingController _passController;
  late String _type;
  late bool _tls;
  late bool _skipCertVerify;
  late bool _udp;
  late bool _prepend;
  late bool _saveToGlobal;
  late List<String> _attachGroups;

  @override
  void initState() {
    super.initState();
    final def = widget.initialEntry?.definition ?? const <String, dynamic>{};
    _nameController = TextEditingController(
      text: def['name']?.toString() ?? '',
    );
    _serverController = TextEditingController(
      text: def['server']?.toString() ?? '',
    );
    _portController = TextEditingController(
      text: def['port']?.toString() ?? '',
    );
    _userController = TextEditingController(
      text: def['username']?.toString() ?? '',
    );
    _passController = TextEditingController(
      text: def['password']?.toString() ?? '',
    );
    final rawType = def['type']?.toString() ?? 'socks5';
    _type = rawType == 'http' ? 'http' : 'socks5';
    _tls = def['tls'] == true;
    _skipCertVerify = def['skip-cert-verify'] == true;
    _udp = def['udp'] ?? true;
    _prepend = widget.initialPrepend;
    _saveToGlobal = false;
    _attachGroups = List<String>.from(widget.initialEntry?.attachGroups ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _serverController.dispose();
    _portController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final name = _nameController.text.trim();
    final server = _serverController.text.trim();
    final port = int.tryParse(_portController.text.trim());
    if (name.isEmpty ||
        server.isEmpty ||
        port == null ||
        port < 1 ||
        port > 65535) {
      dialogs.showBanner(
        context.appLocalizations.shareLinksInvalid,
        level: BannerLevel.warning,
      );
      return;
    }
    final user = _userController.text;
    final pass = _passController.text;
    final baseDef = Map<String, dynamic>.from(
      widget.initialEntry?.definition ?? const <String, dynamic>{},
    );
    final nextDef = <String, dynamic>{
      ...baseDef,
      'name': name,
      'type': widget.initialEntry != null && baseDef['type'] != null
          ? baseDef['type']
          : _type,
      'server': server,
      'port': port,
      if (user.isNotEmpty) 'username': user,
      if (pass.isNotEmpty) 'password': pass,
      if (_tls) 'tls': true,
      if (_skipCertVerify) 'skip-cert-verify': true,
      'udp': _udp,
    };
    if (user.isEmpty) nextDef.remove('username');
    if (pass.isEmpty) nextDef.remove('password');
    if (!_tls) nextDef.remove('tls');
    if (!_skipCertVerify) nextDef.remove('skip-cert-verify');

    final entry = ExtraProxyEntry(
      id: widget.initialEntry?.id ?? '${snowflake.id}',
      definition: nextDef,
      attachGroups: _attachGroups,
    );
    Navigator.of(
      context,
    ).pop((entry: entry, prepend: _prepend, saveToGlobal: _saveToGlobal));
  }

  Future<void> _handlePickGroups() async {
    final picked = await showNestedSheet<List<String>>(
      context,
      builder: (_) => AttachGroupsSheet(
        availableGroups: widget.availableGroups,
        selected: _attachGroups,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _attachGroups = picked);
    }
  }

  List<Widget> _buildConnectionItems(BuildContext context, bool isEditing) {
    final appLocalizations = context.appLocalizations;
    return [
      FormRow(
        title: appLocalizations.name,
        trailing: FormRowTextField(
          controller: _nameController,
          hintText: appLocalizations.name,
        ),
      ),
      if (!isEditing)
        ListItem<String>.options(
          title: Text(appLocalizations.proxyType),
          options: const ['socks5', 'http'],
          value: _type,
          textBuilder: (v) => v.toUpperCase(),
          onChanged: (v) => setState(() => _type = v),
        ),
      FormRow(
        title: appLocalizations.server,
        trailing: FormRowTextField(
          controller: _serverController,
          hintText: '198.51.100.1',
          autocorrect: false,
          enableIMEPersonalizedLearning: false,
        ),
      ),
      FormRow(
        title: appLocalizations.port,
        trailing: FormRowTextField(
          controller: _portController,
          hintText: '1080',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autocorrect: false,
          enableIMEPersonalizedLearning: false,
        ),
      ),
      FormRow(
        title: appLocalizations.username,
        trailing: FormRowTextField(
          controller: _userController,
          hintText: appLocalizations.username,
          autocorrect: false,
          enableIMEPersonalizedLearning: false,
        ),
      ),
      FormRow(
        title: appLocalizations.password,
        trailing: FormRowSecretTextField(
          controller: _passController,
          hintText: appLocalizations.password,
        ),
      ),
    ];
  }

  List<Widget> _buildOptionItems(BuildContext context, bool isEditing) {
    final appLocalizations = context.appLocalizations;
    return [
      ListItem.toggle(
        title: const Text('TLS'),
        value: _tls,
        onChanged: (v) => setState(() => _tls = v),
      ),
      if (_tls)
        ListItem.toggle(
          title: Text(appLocalizations.skipCertVerify),
          value: _skipCertVerify,
          onChanged: (v) => setState(() => _skipCertVerify = v),
        ),
      ListItem.toggle(
        title: const Text('UDP'),
        value: _udp,
        onChanged: (v) => setState(() => _udp = v),
      ),
      if (!isEditing) ...[
        ListItem.toggle(
          title: Text(appLocalizations.globalPrepend),
          subtitle: Text(appLocalizations.globalPrependDesc),
          value: _saveToGlobal,
          onChanged: (v) => setState(() => _saveToGlobal = v),
        ),
        if (!_saveToGlobal)
          ListItem<bool>.options(
            title: Text(appLocalizations.addToPrepend),
            options: const [true, false],
            value: _prepend,
            textBuilder: (v) => v
                ? appLocalizations.addToPrepend
                : appLocalizations.addToAppend,
            onChanged: (v) => setState(() => _prepend = v),
          ),
      ],
      if (widget.availableGroups.isNotEmpty)
        ListItem(
          title: Text(appLocalizations.attachToGroups),
          subtitle: _attachGroups.isEmpty
              ? Text(appLocalizations.none)
              : Text(_attachGroups.join(', ')),
          trailing: const GlyphIcon(AppGlyphs.chevronForward),
          onTap: _handlePickGroups,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final isEditing = widget.initialEntry != null;
    return Scaffold(
      title: appLocalizations.quickResidentialForm,
      actions: [
        FilledButton(
          onPressed: _handleSave,
          child: Text(appLocalizations.save),
        ),
      ],
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              context.contentTopPadding,
              16,
              24 + context.bottomInset,
            ),
            sliver: SliverList.list(
              children: [
                generateSection(
                  items: [
                    ..._buildConnectionItems(context, isEditing),
                    ..._buildOptionItems(context, isEditing),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

typedef BulkImportResult = ({List<ExtraProxyEntry> entries, bool prepend});

class ImportShareLinksSheet extends ConsumerStatefulWidget {
  const ImportShareLinksSheet({super.key, required this.availableGroups});

  final List<String> availableGroups;

  @override
  ConsumerState<ImportShareLinksSheet> createState() =>
      _ImportShareLinksSheetState();
}

class _ImportShareLinksSheetState extends ConsumerState<ImportShareLinksSheet> {
  final _controller = TextEditingController();
  bool _prepend = true;
  bool _decoding = false;
  List<String> _attachGroups = const [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<String> _extractLinks(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const [];
    }
    var decoded = trimmed;
    if (!trimmed.contains('://')) {
      try {
        final normalized = base64.normalize(
          trimmed.replaceAll(RegExp(r'\s+'), ''),
        );
        decoded = utf8.decode(base64.decode(normalized));
      } catch (_) {}
    }
    return [
      for (final line in decoded.split(RegExp(r'\r?\n')))
        if (line.trim().isNotEmpty) line.trim(),
    ];
  }

  Future<void> _handleImport() async {
    final appLocalizations = context.appLocalizations;
    final links = _extractLinks(_controller.text);
    if (links.isEmpty) {
      dialogs.showBanner(
        appLocalizations.shareLinksInvalid,
        level: BannerLevel.warning,
      );
      return;
    }
    setState(() => _decoding = true);
    try {
      final core = ref.read(coreHandlerProvider);
      final results = await core.decodeShareLinks(links);
      final defs = <Map<String, dynamic>>[
        for (final group in results) ...group,
      ];
      if (defs.isEmpty) {
        throw MessageException(appLocalizations.shareLinksInvalid);
      }
      final issues = await core.validateProxies(defs);
      if (issues.isNotEmpty) {
        final first = issues.entries.first;
        throw MessageException('#${first.key + 1}: ${first.value}');
      }
      if (!mounted) {
        return;
      }
      final entries = [
        for (final def in defs)
          ExtraProxyEntry(
            id: '${snowflake.id}',
            definition: def,
            attachGroups: _attachGroups,
          ),
      ];
      Navigator.of(context).pop((entries: entries, prepend: _prepend));
    } catch (error) {
      if (mounted) {
        dialogs.showBanner(compactError(error), level: BannerLevel.error);
      }
    } finally {
      if (mounted) {
        setState(() => _decoding = false);
      }
    }
  }

  Future<void> _handlePickGroups() async {
    final picked = await showNestedSheet<List<String>>(
      context,
      builder: (_) => AttachGroupsSheet(
        availableGroups: widget.availableGroups,
        selected: _attachGroups,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _attachGroups = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Scaffold(
      title: appLocalizations.importShareLinks,
      isLoading: _decoding,
      actions: [
        FilledButton(
          onPressed: _decoding ? null : _handleImport,
          child: Text(appLocalizations.import),
        ),
      ],
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              context.contentTopPadding,
              16,
              24 + context.bottomInset,
            ),
            sliver: SliverList.list(
              children: [
                TextField(
                  controller: _controller,
                  maxLines: 8,
                  minLines: 5,
                  autocorrect: false,
                  enableIMEPersonalizedLearning: false,
                  decoration: const InputDecoration(
                    hintText: 'vless://...\nsocks5://...\nBase64...',
                  ),
                ),
                const SizedBox(height: 16),
                generateSection(
                  items: [
                    ListItem<bool>.options(
                      title: Text(appLocalizations.addToPrepend),
                      options: const [true, false],
                      value: _prepend,
                      textBuilder: (v) => v
                          ? appLocalizations.addToPrepend
                          : appLocalizations.addToAppend,
                      onChanged: (v) => setState(() => _prepend = v),
                    ),
                    if (widget.availableGroups.isNotEmpty)
                      ListItem(
                        title: Text(appLocalizations.attachToGroups),
                        subtitle: _attachGroups.isEmpty
                            ? Text(appLocalizations.none)
                            : Text(_attachGroups.join(', ')),
                        trailing: const GlyphIcon(AppGlyphs.chevronForward),
                        onTap: _handlePickGroups,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AttachGroupsSheet extends StatefulWidget {
  const AttachGroupsSheet({
    super.key,
    required this.availableGroups,
    required this.selected,
  });

  final List<String> availableGroups;
  final List<String> selected;

  @override
  State<AttachGroupsSheet> createState() => _AttachGroupsSheetState();
}

class _AttachGroupsSheetState extends State<AttachGroupsSheet> {
  late Set<String> _picked;

  @override
  void initState() {
    super.initState();
    _picked = Set<String>.from(widget.selected);
  }

  void _toggle(String group) {
    setState(() {
      if (!_picked.add(group)) {
        _picked.remove(group);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Scaffold(
      title: appLocalizations.attachToGroups,
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_picked.toList()),
          child: Text(appLocalizations.confirm),
        ),
      ],
      body: PrismListView(
        padding: EdgeInsets.fromLTRB(
          16,
          context.contentTopPadding,
          16,
          24 + context.bottomInset,
        ),
        itemCount: widget.availableGroups.length,
        itemBuilder: (_, index) {
          final group = widget.availableGroups[index];
          final checked = _picked.contains(group);
          return ItemPositionProvider(
            position: ItemPosition.get(index, widget.availableGroups.length),
            child: DecorationListItem(
              isSelected: checked,
              title: EmojiText(
                group,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onPressed: () => _toggle(group),
              trailing: Checkbox(
                value: checked,
                isCircle: true,
                onChanged: (_) => _toggle(group),
              ),
            ),
          );
        },
      ),
    );
  }
}
