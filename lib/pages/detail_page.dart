import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../data/note_repository.dart';
import '../models/ai_result.dart';
import '../models/note.dart';
import '../routes.dart';
import '../services/ai_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/empty_view.dart';

/// 详情页：原文 / 译文双 Tab，支持复制、翻译、删除。
class DetailPage extends StatefulWidget {
  final int noteId;

  const DetailPage({super.key, required this.noteId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final _repo = NoteRepository.instance;
  Note? _note;
  List<NoteTranslation> _translations = [];
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final note = await _repo.byId(widget.noteId);
    if (!mounted) return;
    if (note == null) {
      setState(() {
        _loading = false;
        _note = null;
      });
      return;
    }
    final ts = await _repo.translations(widget.noteId);
    if (!mounted) return;
    setState(() {
      _note = note;
      _translations = ts;
      _loading = false;
    });
  }

  Future<void> _edit() async {
    final note = _note;
    if (note == null) return;
    await Navigator.pushNamed(context, AppRoutes.editor, arguments: note.id);
    if (mounted) _load();
  }

  Future<void> _copy() async {
    final note = _note;
    if (note == null) return;
    final text = note.title.trim().isEmpty
        ? note.content
        : '${note.title}\n\n${note.content}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.s.copied)));
  }

  Future<void> _translate() async {
    final note = _note;
    if (note == null || _busy) return;
    final s = context.s;
    final lang = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(s.translatePick),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'vi'),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text('Tiếng Việt', style: TextStyle(fontSize: 15)),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'en'),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text('English', style: TextStyle(fontSize: 15)),
            ),
          ),
        ],
      ),
    );
    if (lang == null || !mounted) return;

    setState(() => _busy = true);
    final result = await AiService.instance.run(
      AiAction.translate,
      title: note.title,
      content: note.content,
      targetLang: lang,
    );
    if (!mounted) return;
    setState(() => _busy = false);

    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.error(result.errorKey ?? 'errUnknown'))),
      );
      return;
    }

    await _repo.saveTranslation(NoteTranslation(
      noteId: note.id!,
      lang: lang,
      title: note.title,
      content: result.text,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ));
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.translated)));
  }

  Future<void> _delete() async {
    final note = _note;
    if (note == null) return;
    final s = context.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteConfirmTitle),
        content: Text(s.deleteConfirmDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete,
                style: const TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _repo.delete(note.id!);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final note = _note;
    final dark = context.isDark;
    final line = dark ? AppColors.lineDark : AppColors.line;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.detailTitle),
        actions: [
          if (note != null)
            IconButton(
              tooltip: s.editorEdit,
              onPressed: _edit,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : note == null
              ? EmptyView(
                  icon: Icons.search_off,
                  title: s.noResults,
                  actionLabel: s.done,
                  onAction: () => Navigator.pop(context),
                )
              : _buildBody(context, note),
      bottomNavigationBar: note == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_busy) const LinearProgressIndicator(minHeight: 2),
                Container(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: line)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: _actionButton(
                              icon: Icons.copy,
                              label: s.copy,
                              onTap: _copy,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _actionButton(
                              icon: Icons.translate,
                              label: s.translate,
                              onTap: _busy ? null : _translate,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _actionButton(
                              icon: Icons.delete_outline,
                              label: s.delete,
                              danger: true,
                              onTap: _delete,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildBody(BuildContext context, Note note) {
    final s = context.s;
    final sub = context.isDark ? AppColors.ink2Dark : AppColors.ink2;
    final tabs = <String>[
      s.originalTab,
      ..._translations.map((t) => t.lang == 'vi' ? 'Tiếng Việt' : 'English'),
    ];

    final original = _originalView(context, note);
    if (_translations.isEmpty) return original;

    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          TabBar(
            labelColor: AppColors.accent,
            unselectedLabelColor: sub,
            indicatorColor: AppColors.accent,
            tabs: tabs.map((t) => Tab(text: t)).toList(),
          ),
          Expanded(
            child: TabBarView(
              children: [
                original,
                ..._translations.map((t) => _translationView(context, t)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _originalView(BuildContext context, Note note) {
    final s = context.s;
    final dark = context.isDark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.noteColor(note.color, dark),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (note.title.trim().isNotEmpty) ...[
                Text(
                  note.title,
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: dark ? AppColors.inkDark : AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                note.content,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.7,
                  color: dark
                      ? AppColors.inkDark.withValues(alpha: 0.92)
                      : AppColors.ink.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _metaRow(s.createdLabel, fullTime(note.createdAt), sub),
        const SizedBox(height: 8),
        _metaRow(s.updatedLabel, fullTime(note.updatedAt), sub),
        const SizedBox(height: 8),
        _metaRow(s.wordsLabel, '${note.wordCount}', sub),
        if (note.aiSummary != null && note.aiSummary!.trim().isNotEmpty) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: dark ? AppColors.surfaceDark : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: dark ? AppColors.lineDark : AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome,
                        size: 16, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text(s.aiSummaryTitle,
                        style: Theme.of(context).textTheme.titleSmall),
                  ],
                ),
                const SizedBox(height: 8),
                Text(note.aiSummary!,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _translationView(BuildContext context, NoteTranslation t) {
    final dark = context.isDark;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.noteColor(2, dark),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            t.content,
            style: TextStyle(
              fontSize: 15,
              height: 1.7,
              color: dark ? AppColors.inkDark : AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _metaRow(String label, String value, Color sub) {
    return Row(
      children: [
        SizedBox(
          width: 88,
          child: Text(label, style: TextStyle(fontSize: 12.5, color: sub)),
        ),
        Expanded(
          child: Text(value, style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    bool danger = false,
  }) {
    final dark = context.isDark;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 46),
        foregroundColor: danger ? AppColors.danger : null,
        side: BorderSide(
          color: danger
              ? AppColors.danger.withValues(alpha: 0.4)
              : (dark ? AppColors.lineDark : AppColors.line),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
