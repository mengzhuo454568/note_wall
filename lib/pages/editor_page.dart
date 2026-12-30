import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/note_repository.dart';
import '../models/ai_result.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/ai_sheet.dart';

/// 编辑页：标题 + 正文 + 标签 + 颜色 + 置顶，300ms 防抖自动保存。
class EditorPage extends StatefulWidget {
  final int? noteId;

  const EditorPage({super.key, this.noteId});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final _repo = NoteRepository.instance;
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();

  Note? _note;
  bool _loading = true;
  bool _dirty = false;
  bool _saving = false;
  Timer? _debounce;

  List<String> _tags = [];
  int _color = 0;
  bool _pinned = false;
  String? _aiSummary;
  DateTime? _lastSaved;

  bool get _isNew => widget.noteId == null;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    if (widget.noteId == null) {
      _note = Note(title: '', content: '');
      setState(() => _loading = false);
      return;
    }
    final n = await _repo.byId(widget.noteId!);
    if (!mounted) return;
    if (n == null) {
      Navigator.pop(context);
      return;
    }
    _note = n;
    _titleCtrl.text = n.title;
    _contentCtrl.text = n.content;
    _tags = n.tagList;
    _color = n.color;
    _pinned = n.pinned;
    _aiSummary = n.aiSummary;
    _lastSaved = DateTime.fromMillisecondsSinceEpoch(n.updatedAt);
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _onChanged() {
    setState(() {});
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _persist);
  }

  Future<void> _persist() async {
    final note = _note;
    if (note == null || _saving || !_dirty) return;
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text;
    if (title.isEmpty && content.trim().isEmpty && note.id == null) return;

    _saving = true;
    note.title = title;
    note.content = content;
    note.tags = _tags.join(',');
    note.color = _color;
    note.pinned = _pinned;
    note.aiSummary = _aiSummary;
    if (mounted) note.lang = context.app.langCode;
    try {
      if (note.id == null) {
        await _repo.insert(note);
      } else {
        await _repo.update(note);
      }
      _dirty = false;
      if (mounted) {
        setState(() => _lastSaved = DateTime.now());
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      _saving = false;
    }
  }

  Future<void> _saveAndClose() async {
    _debounce?.cancel();
    _dirty = true;
    await _persist();
    if (!mounted) return;
    Navigator.pop(context, _note?.id);
  }

  Future<void> _openAi() async {
    final s = context.s;
    if (_titleCtrl.text.trim().isEmpty && _contentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.aiEmpty)));
      return;
    }
    final outcome = await showModalBottomSheet<AiOutcome>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AiSheet(
        title: _titleCtrl.text.trim(),
        content: _contentCtrl.text,
      ),
    );
    if (outcome == null || !mounted) return;

    switch (outcome.action) {
      case AiAction.summary:
        setState(() => _aiSummary = outcome.text);
        break;
      case AiAction.tags:
        final incoming = outcome.text
            .split(RegExp(r'[,，、;；\s]+'))
            .map((e) => e.replaceAll('#', '').trim())
            .where((e) => e.isNotEmpty);
        setState(() {
          for (final t in incoming) {
            if (t.length <= 12 && !_tags.contains(t) && _tags.length < 8) {
              _tags.add(t);
            }
          }
        });
        break;
      case AiAction.rewrite:
        _contentCtrl.text = outcome.text;
        setState(() {});
        break;
      case AiAction.todo:
        final cur = _contentCtrl.text.trimRight();
        _contentCtrl.text =
            cur.isEmpty ? outcome.text : '$cur\n\n${outcome.text}';
        setState(() {});
        break;
      case AiAction.translate:
        break;
    }

    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _persist);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.applied)));
  }

  Future<void> _addTag() async {
    final s = context.s;
    final ctrl = TextEditingController();
    final tag = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.addTag),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: s.addTagHint),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text(s.done),
          ),
        ],
      ),
    );
    if (tag != null) {
      final t = tag.replaceAll(',', '').trim();
      if (t.isNotEmpty && !_tags.contains(t) && _tags.length < 8) {
        setState(() => _tags.add(t));
        _onChanged();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final dark = context.isDark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;
    final surface = dark ? AppColors.surfaceDark : Colors.white;
    final line = dark ? AppColors.lineDark : AppColors.line;
    final words = _contentCtrl.text.replaceAll(RegExp(r'\s'), '').length;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? s.editorNew : s.editorEdit),
        actions: [
          TextButton(
            onPressed: _saveAndClose,
            child: Text(
              s.save,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _titleCtrl,
                          onChanged: (_) => _onChanged(),
                          maxLines: null,
                          style: TextStyle(
                            fontSize: 21,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: dark ? AppColors.inkDark : AppColors.ink,
                          ),
                          decoration: InputDecoration.collapsed(
                            hintText: s.titleHint,
                            hintStyle: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink3
                                  .withValues(alpha: dark ? 0.7 : 1),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Divider(color: line),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _contentCtrl,
                          onChanged: (_) => _onChanged(),
                          minLines: 10,
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.7,
                            color: dark ? AppColors.inkDark : AppColors.ink,
                          ),
                          decoration: InputDecoration.collapsed(
                            hintText: s.contentHint,
                            hintStyle: TextStyle(
                              fontSize: 15,
                              color: AppColors.ink3
                                  .withValues(alpha: dark ? 0.7 : 1),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _sectionTitle(s.tagsTitle, sub),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ..._tags.map(
                              (t) => InputChip(
                                label: Text(t),
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  color: sub,
                                ),
                                backgroundColor: surface,
                                side: BorderSide(color: line),
                                deleteIconColor: AppColors.ink3,
                                onDeleted: () {
                                  setState(() => _tags.remove(t));
                                  _onChanged();
                                },
                              ),
                            ),
                            ActionChip(
                              avatar: const Icon(Icons.add, size: 16),
                              label: Text(s.addTag),
                              labelStyle: TextStyle(
                                  fontSize: 12, color: sub),
                              backgroundColor: surface,
                              side: BorderSide(color: line),
                              onPressed: _addTag,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _sectionTitle(s.colorTitle, sub),
                        const SizedBox(height: 10),
                        Row(
                          children: List.generate(6, (i) {
                            final selected = _color == i;
                            return Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() => _color = i);
                                  _onChanged();
                                },
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.noteColor(i, dark),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.accent
                                          : line,
                                      width: selected ? 2.5 : 1,
                                    ),
                                  ),
                                  child: selected
                                      ? const Icon(Icons.check,
                                          size: 18, color: AppColors.accent)
                                      : null,
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _pinned,
                          activeTrackColor: AppColors.accent,
                          onChanged: (v) {
                            setState(() => _pinned = v);
                            _onChanged();
                          },
                          title: Text(s.pinTitle,
                              style: Theme.of(context).textTheme.titleSmall),
                          subtitle: Text(
                            s.pinSubtitle,
                            style: TextStyle(fontSize: 12, color: sub),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    border: Border(top: BorderSide(color: line)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _lastSaved == null
                                  ? ''
                                  : s.savedState(
                                      words,
                                      hhmm(_lastSaved!.millisecondsSinceEpoch),
                                    ),
                              style: TextStyle(fontSize: 11.5, color: sub),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: _openAi,
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            label: Text(s.aiAssistant),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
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

  Widget _sectionTitle(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: color,
      ),
    );
  }
}
