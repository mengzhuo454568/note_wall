/// 便签模型（对应 notes 表）。
class Note {
  int? id;
  String title;
  String content;
  int color;
  String tags; // 逗号分隔，如 '学习,Flutter'
  bool pinned;
  int createdAt;
  int updatedAt;
  String lang;
  String? aiSummary;

  Note({
    this.id,
    required this.title,
    required this.content,
    this.color = 0,
    this.tags = '',
    this.pinned = false,
    int? createdAt,
    int? updatedAt,
    this.lang = 'zh',
    this.aiSummary,
  })  : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  List<String> get tagList => tags
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  int get wordCount => content.replaceAll(RegExp(r'\s'), '').length;

  String get preview =>
      content.trim().isEmpty ? title.trim() : content.trim();

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'content': content,
        'color': color,
        'tags': tags,
        'pinned': pinned ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'lang': lang,
        'ai_summary': aiSummary,
      };

  factory Note.fromMap(Map<String, Object?> m) => Note(
        id: m['id'] as int?,
        title: (m['title'] as String?) ?? '',
        content: (m['content'] as String?) ?? '',
        color: (m['color'] as num?)?.toInt() ?? 0,
        tags: (m['tags'] as String?) ?? '',
        pinned: ((m['pinned'] as num?)?.toInt() ?? 0) == 1,
        createdAt: (m['created_at'] as num?)?.toInt() ??
            DateTime.now().millisecondsSinceEpoch,
        updatedAt: (m['updated_at'] as num?)?.toInt() ??
            DateTime.now().millisecondsSinceEpoch,
        lang: (m['lang'] as String?) ?? 'zh',
        aiSummary: m['ai_summary'] as String?,
      );

  factory Note.fromJson(Map<String, dynamic> j) => Note.fromMap(j);

  Note copyWith({
    int? id,
    String? title,
    String? content,
    int? color,
    String? tags,
    bool? pinned,
    int? createdAt,
    int? updatedAt,
    String? lang,
    String? aiSummary,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      color: color ?? this.color,
      tags: tags ?? this.tags,
      pinned: pinned ?? this.pinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lang: lang ?? this.lang,
      aiSummary: aiSummary ?? this.aiSummary,
    );
  }
}

/// 译文（note_translations 表），原文与译文分开存。
class NoteTranslation {
  final int noteId;
  final String lang;
  final String title;
  final String content;
  final int updatedAt;

  const NoteTranslation({
    required this.noteId,
    required this.lang,
    required this.title,
    required this.content,
    required this.updatedAt,
  });

  Map<String, Object?> toMap() => {
        'note_id': noteId,
        'lang': lang,
        'title': title,
        'content': content,
        'updated_at': updatedAt,
      };

  factory NoteTranslation.fromMap(Map<String, Object?> m) => NoteTranslation(
        noteId: (m['note_id'] as num).toInt(),
        lang: m['lang'] as String,
        title: (m['title'] as String?) ?? '',
        content: (m['content'] as String?) ?? '',
        updatedAt: (m['updated_at'] as num?)?.toInt() ?? 0,
      );
}
