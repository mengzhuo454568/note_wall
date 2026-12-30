import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/note_repository.dart';
import '../models/note.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_view.dart';
import '../widgets/note_card.dart';

/// 首页：标题栏 + 标签筛选 + 双列便签网格 + FAB。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _repo = NoteRepository.instance;
  List<Note> _notes = [];
  String? _filterTag;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notes = await _repo.listNotes();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  List<String> get _allTags {
    final set = <String>{};
    for (final n in _notes) {
      set.addAll(n.tagList);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<Note> get _visible {
    if (_filterTag == null) return _notes;
    return _notes.where((n) => n.tagList.contains(_filterTag)).toList();
  }

  Future<void> _openEditor([int? id]) async {
    final saved = await Navigator.pushNamed(
      context,
      AppRoutes.editor,
      arguments: id,
    );
    if (!mounted) return;
    if (saved is int) _load();
  }

  Future<void> _openDetail(int id) async {
    final changed = await Navigator.pushNamed(
      context,
      AppRoutes.detail,
      arguments: id,
    );
    if (!mounted) return;
    if (changed == true) _load();
  }

  Future<void> _openSettings() async {
    await Navigator.pushNamed(context, AppRoutes.settings);
    if (mounted) _load();
  }

  Future<void> _togglePin(Note note) async {
    final updated = note.copyWith(pinned: !note.pinned);
    await _repo.update(updated);
    await _load();
    if (!mounted) return;
    final s = context.s;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(note.pinned ? s.pinOff : s.pinOn)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final dark = context.isDark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.appName,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.homeSubtitle(
                                    _notes.length, _allTags.length),
                                style: TextStyle(fontSize: 12.5, color: sub),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: s.searchTitle,
                          onPressed: () async {
                            await Navigator.pushNamed(
                                context, AppRoutes.search);
                            if (mounted) _load();
                          },
                          icon: const Icon(Icons.search),
                        ),
                        IconButton(
                          tooltip: s.settingsTitle,
                          onPressed: _openSettings,
                          icon: const Icon(Icons.settings_outlined),
                        ),
                      ],
                    ),
                  ),
                  if (_allTags.isNotEmpty)
                    SizedBox(
                      height: 52,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        children: [
                          _tagChip(s.filterAll, _filterTag == null, () {
                            setState(() => _filterTag = null);
                          }),
                          ..._allTags.map((t) => Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: _tagChip(t, _filterTag == t, () {
                                  setState(() =>
                                      _filterTag = _filterTag == t ? null : t);
                                }),
                              )),
                        ],
                      ),
                    ),
                  Expanded(
                    child: _visible.isEmpty
                        ? EmptyView(
                            icon: Icons.sticky_note_2_outlined,
                            title: s.emptyTitle,
                            desc: s.emptyDesc,
                            actionLabel: s.emptyCta,
                            onAction: () => _openEditor(),
                          )
                        : GridView.builder(
                            padding:
                                const EdgeInsets.fromLTRB(20, 16, 20, 100),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.82,
                            ),
                            itemCount: _visible.length,
                            itemBuilder: (context, i) {
                              final note = _visible[i];
                              return NoteCard(
                                note: note,
                                onTap: () => _openDetail(note.id!),
                                onLongPress: () => _togglePin(note),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
      floatingActionButton: SizedBox(
        width: 62,
        height: 62,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _openEditor(),
            child: Ink(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF5B7BFF), AppColors.accent],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 28),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tagChip(String label, bool selected, VoidCallback onTap) {
    final dark = context.isDark;
    final surface = dark ? AppColors.surfaceDark : Colors.white;
    final line = dark ? AppColors.lineDark : AppColors.line;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.accent : line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected
                ? Colors.white
                : (dark ? AppColors.ink2Dark : AppColors.ink2),
          ),
        ),
      ),
    );
  }
}
