import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/note_repository.dart';
import '../models/note.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/empty_view.dart';

/// 搜索页：输入即搜（本地 SQL），空输入时展示最近 7 天。
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _repo = NoteRepository.instance;
  final _controller = TextEditingController();
  Timer? _debounce;

  String _query = '';
  List<Note> _results = [];
  List<Note> _recent = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadRecent() async {
    final list = await _repo.recent(days: 7);
    if (!mounted) return;
    setState(() {
      _recent = list;
      _loading = false;
    });
  }

  void _onChanged(String value) {
    setState(() => _query = value.trim());
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), _search);
  }

  Future<void> _search() async {
    if (_query.isEmpty) {
      setState(() => _results = []);
      return;
    }
    final list = await _repo.search(_query);
    if (!mounted) return;
    setState(() => _results = list);
  }

  Future<void> _open(int id) async {
    await Navigator.pushNamed(context, AppRoutes.detail, arguments: id);
    if (!mounted) return;
    if (_query.isEmpty) {
      _loadRecent();
    } else {
      _search();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final dark = context.isDark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;

    final list = _query.isEmpty ? _recent : _results;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: (_) => _search(),
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: s.searchHint,
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _controller.clear();
                      setState(() {
                        _query = '';
                        _results = [];
                      });
                    },
                  ),
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  child: Text(
                    _query.isEmpty
                        ? s.recentTitle
                        : s.resultCount(_results.length),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: sub,
                    ),
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? EmptyView(
                          icon: Icons.search_off,
                          title: s.noResults,
                          desc: _query.isEmpty ? null : s.emptyDesc,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                          itemCount: list.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final note = list[i];
                            return _resultTile(context, note);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _resultTile(BuildContext context, Note note) {
    final dark = context.isDark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;
    final surface = dark ? AppColors.surfaceDark : Colors.white;
    final line = dark ? AppColors.lineDark : AppColors.line;
    final titleStyle = TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: dark ? AppColors.inkDark : AppColors.ink,
    );
    final bodyStyle = TextStyle(
      fontSize: 13,
      height: 1.55,
      color: dark ? AppColors.ink2Dark : AppColors.ink2,
    );

    return GestureDetector(
      onTap: () => _open(note.id!),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note.title.trim().isNotEmpty)
              _highlight(note.title, titleStyle),
            if (note.title.trim().isNotEmpty) const SizedBox(height: 4),
            _highlight(note.content, bodyStyle, maxLines: 3),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.tagList.isEmpty ? '' : note.tagList.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: sub),
                  ),
                ),
                Text(
                  cardTime(note.updatedAt),
                  style: TextStyle(fontSize: 11, color: sub),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 命中关键词高亮（不区分大小写）。
  Widget _highlight(String text, TextStyle style, {int maxLines = 2}) {
    final kw = _query;
    if (kw.isEmpty) {
      return Text(text,
          maxLines: maxLines, overflow: TextOverflow.ellipsis, style: style);
    }
    final lower = text.toLowerCase();
    final target = kw.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final idx = lower.indexOf(target, start);
      if (idx < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx)));
      }
      spans.add(TextSpan(
        text: text.substring(idx, idx + kw.length),
        style: const TextStyle(
          backgroundColor: Color(0x66FFD84D),
          fontWeight: FontWeight.w600,
        ),
      ));
      start = idx + kw.length;
    }
    return RichText(
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(style: style, children: spans),
    );
  }
}
