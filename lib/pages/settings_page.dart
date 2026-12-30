import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../app_state.dart';
import '../data/note_repository.dart';
import '../data/settings_store.dart';
import '../services/ai_service.dart';
import '../theme/app_theme.dart';

/// 设置页：模型与密钥 / 外观 / 语言 / 数据管理。
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _store = SettingsStore();
  final _repo = NoteRepository.instance;
  final _baseCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();

  Timer? _saveTimer;
  bool _loaded = false;
  bool _keyVisible = false;
  bool _testing = false;
  bool _testOk = false;
  String? _testMsg;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _baseCtrl.dispose();
    _keyCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final cfg = await _store.load();
    if (!mounted) return;
    _baseCtrl.text = cfg.baseUrl;
    _keyCtrl.text = cfg.apiKey;
    _modelCtrl.text = cfg.model;
    setState(() => _loaded = true);
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), () async {
      await _store.saveModelConfig(
        baseUrl: _baseCtrl.text,
        apiKey: _keyCtrl.text,
        model: _modelCtrl.text,
      );
      if (mounted) setState(() {});
    });
  }

  Future<void> _test() async {
    final s = context.s;
    _saveTimer?.cancel();
    await _store.saveModelConfig(
      baseUrl: _baseCtrl.text,
      apiKey: _keyCtrl.text,
      model: _modelCtrl.text,
    );
    setState(() {
      _testing = true;
      _testMsg = null;
    });
    final r = await AiService.instance.test(
      baseUrl: _baseCtrl.text,
      apiKey: _keyCtrl.text,
      model: _modelCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testOk = r.ok;
      _testMsg = r.ok ? s.testOk(r.ms) : s.testFail(r.error ?? '');
    });
  }

  Future<void> _export() async {
    final s = context.s;
    try {
      final json = await _repo.exportJson();
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(
        dir.path,
        'notewall_export_${DateTime.now().millisecondsSinceEpoch}.json',
      ));
      await file.writeAsString(json);
      if (!mounted) return;
      _snack(s.exported(file.path));
    } catch (e) {
      if (!mounted) return;
      _snack('$e');
    }
  }

  Future<void> _import() async {
    final s = context.s;
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) return;
      final f = picked.files.single;
      String raw;
      if (f.path != null) {
        raw = await File(f.path!).readAsString();
      } else if (f.bytes != null) {
        raw = utf8.decode(f.bytes!);
      } else {
        return;
      }
      final count = await _repo.importJson(raw);
      if (!mounted) return;
      _snack(s.imported(count));
    } catch (e) {
      if (!mounted) return;
      _snack('$e');
    }
  }

  Future<void> _clear() async {
    final s = context.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.clearConfirmTitle),
        content: Text(s.clearConfirmDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.clearAll,
                style: const TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _repo.clearAll();
    if (!mounted) return;
    _snack(s.cleared);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final dark = context.isDark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;

    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(s.settingsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _sectionTitle(s.groupModel, sub),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _baseCtrl,
                  onChanged: (_) => _scheduleSave(),
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: s.apiBaseLabel,
                    hintText: SettingsStore.defaultBase,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _keyCtrl,
                  onChanged: (_) => _scheduleSave(),
                  obscureText: !_keyVisible,
                  decoration: InputDecoration(
                    labelText: s.apiKeyLabel,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_keyCtrl.text.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.accentSoft
                                    .withValues(alpha: dark ? 0.2 : 1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                s.apiKeySaved,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                          ),
                        IconButton(
                          icon: Icon(
                            _keyVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _keyVisible = !_keyVisible),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _modelCtrl,
                  onChanged: (_) => _scheduleSave(),
                  decoration: InputDecoration(
                    labelText: s.modelLabel,
                    hintText: SettingsStore.defaultModel,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _testing ? null : _test,
                    icon: _testing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering, size: 18),
                    label: Text(_testing ? s.testing : s.testConnection),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                if (_testMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _testMsg!,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: _testOk ? const Color(0xFF2E7D32) : AppColors.danger,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(s.groupAppearance, sub),
          _card(
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(s.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(s.themeDark),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(s.themeSystem),
                  ),
                ],
                selected: {context.app.themeMode},
                onSelectionChanged: (set) => context.app.setTheme(set.first),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(s.groupLanguage, sub),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.languageLabel,
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _langChip('中文', 'zh'),
                    _langChip('English', 'en'),
                    _langChip('Tiếng Việt', 'vi'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(s.groupData, sub),
          _card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload_file_outlined),
                  title: Text(s.exportAll),
                  onTap: _export,
                ),
                Divider(height: 1, color: dark ? AppColors.lineDark : AppColors.line),
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: Text(s.importFile),
                  onTap: _import,
                ),
                Divider(height: 1, color: dark ? AppColors.lineDark : AppColors.line),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined,
                      color: AppColors.danger),
                  title: Text(s.clearAll,
                      style: const TextStyle(color: AppColors.danger)),
                  onTap: _clear,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: Text(
              s.aboutText,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: sub),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: color,
        ),
      ),
    );
  }

  Widget _card({required Widget child, EdgeInsets? padding}) {
    final dark = context.isDark;
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: dark ? AppColors.lineDark : AppColors.line),
      ),
      child: child,
    );
  }

  Widget _langChip(String label, String code) {
    final dark = context.isDark;
    final selected = context.app.langCode == code;
    return GestureDetector(
      onTap: () => context.app.setLang(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent
              : (dark ? AppColors.bgDark : AppColors.bgLight),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.accent
                : (dark ? AppColors.lineDark : AppColors.line),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected
                ? Colors.white
                : (dark ? AppColors.inkDark : AppColors.ink),
          ),
        ),
      ),
    );
  }
}
