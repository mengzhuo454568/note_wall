import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';

/// SQLite 数据仓库：notes 表 + note_translations 表。
class NoteRepository {
  NoteRepository._();

  static final NoteRepository instance = NoteRepository._();

  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'notewall.db'),
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
CREATE TABLE notes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL DEFAULT '',
  content TEXT NOT NULL DEFAULT '',
  color INTEGER NOT NULL DEFAULT 0,
  tags TEXT NOT NULL DEFAULT '',
  pinned INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  lang TEXT NOT NULL DEFAULT 'zh',
  ai_summary TEXT
)''');
        await db.execute(
            'CREATE INDEX idx_notes_order ON notes(pinned DESC, updated_at DESC)');
        await db.execute(
            'CREATE INDEX idx_notes_updated ON notes(updated_at DESC)');
        await db.execute('''
CREATE TABLE note_translations (
  note_id INTEGER NOT NULL,
  lang TEXT NOT NULL,
  title TEXT NOT NULL DEFAULT '',
  content TEXT NOT NULL DEFAULT '',
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (note_id, lang),
  FOREIGN KEY (note_id) REFERENCES notes(id) ON DELETE CASCADE
)''');
        await db.execute(
            'CREATE INDEX idx_tr_lang ON note_translations(lang)');
        await _seed(db);
      },
    );
    return _db!;
  }

  /// 首次建库灌入演示数据，让首页一开始就有内容。
  Future<void> _seed(Database db) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final samples = <Note>[
      Note(
        title: '期末项目选题',
        content: '做一面 AI 便签墙：本地 SQLite 存储，AI 负责摘要和打标签。'
            '本周先把数据表和页面骨架搭起来，再做 AI。',
        color: 2,
        tags: '学习,Flutter',
        pinned: true,
        createdAt: now - 7200000,
        updatedAt: now - 600000,
      ),
      Note(
        title: '复习清单',
        content: '安全空值操作符、7、11、77；命名路由传参 + pop 返回值；'
            'sqflite 事务与批量插入。',
        color: 0,
        tags: '待办,学习',
        createdAt: now - 86400000,
        updatedAt: now - 3000000,
      ),
      Note(
        title: 'Dart 集合笔记',
        content: 'map / where / fold 三件套；fold 的初始值别写错；'
            'String 的 trim 在导入校验里很有用。',
        color: 1,
        tags: '学习',
        createdAt: now - 172800000,
        updatedAt: now - 7200000,
      ),
      Note(
        title: '一个想法',
        content: '便签墙按颜色分组，长按拖动可以排序，'
            '同一个标签的便签自动聚集到一起。',
        color: 4,
        tags: '想法',
        createdAt: now - 259200000,
        updatedAt: now - 9000000,
      ),
      Note(
        title: '周四前交实验报告',
        content: '周四 23:59 前把报告发到课程邮箱，记得附上源码和截图。',
        color: 3,
        tags: '待办',
        createdAt: now - 345600000,
        updatedAt: now - 18000000,
      ),
      Note(
        title: 'Dark mode 配色',
        content: '深夜不是把浅色反过来：底色降到 #0F1115，'
            '卡片升到 #171A20，便签降饱和。',
        color: 5,
        tags: '设计,待办',
        createdAt: now - 432000000,
        updatedAt: now - 3600000,
      ),
      Note(
        title: '越南语学习',
        content: 'Xin chào = 你好；Cảm ơn = 谢谢；'
            '界面文案要比中文长 30%，按钮要留够宽度。',
        color: 1,
        tags: '语言,学习',
        createdAt: now - 518400000,
        updatedAt: now - 86400000,
      ),
      Note(
        title: '周五组会',
        content: '周五下午三点图书馆三楼，讨论期末演示脚本和分工。',
        color: 2,
        tags: '会议',
        createdAt: now - 604800000,
        updatedAt: now - 200000000,
      ),
    ];
    for (final n in samples) {
      await db.insert('notes', n.toMap());
    }
  }

  Future<List<Note>> listNotes({String? tag}) async {
    final db = await _open();
    final rows = await db.query('notes', orderBy: 'pinned DESC, updated_at DESC');
    var notes = rows.map(Note.fromMap).toList();
    // 标签在 SQL 里用 LIKE 会误命中（如 Flutter 命中 FlutterX），
    // 数据量小，这里在内存里按精确标签过滤，逻辑更可靠。
    if (tag != null && tag.isNotEmpty) {
      notes = notes.where((n) => n.tagList.contains(tag)).toList();
    }
    return notes;
  }

  Future<Note?> byId(int id) async {
    final db = await _open();
    final rows = await db.query('notes', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Note.fromMap(rows.first);
  }

  Future<int> insert(Note note) async {
    final db = await _open();
    final id = await db.insert('notes', note.toMap());
    note.id = id;
    return id;
  }

  Future<void> update(Note note) async {
    if (note.id == null) return;
    final db = await _open();
    note.updatedAt = DateTime.now().millisecondsSinceEpoch;
    final rows = await db.update('notes', note.toMap(),
        where: 'id = ?', whereArgs: [note.id]);
    if (rows == 0) throw StateError('note not found');
  }

  Future<void> delete(int id) async {
    final db = await _open();
    await db.delete('note_translations', where: 'note_id = ?', whereArgs: [id]);
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await _open();
    await db.delete('note_translations');
    await db.delete('notes');
  }

  Future<List<Note>> search(String keyword) async {
    final kw = keyword.trim();
    if (kw.isEmpty) return [];
    final db = await _open();
    final rows = await db.query(
      'notes',
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: ['%$kw%', '%$kw%'],
      orderBy: 'updated_at DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<List<Note>> recent({int days = 7}) async {
    final db = await _open();
    final since = DateTime.now()
        .subtract(Duration(days: days))
        .millisecondsSinceEpoch;
    final rows = await db.query(
      'notes',
      where: 'updated_at >= ?',
      whereArgs: [since],
      orderBy: 'updated_at DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<List<NoteTranslation>> translations(int noteId) async {
    final db = await _open();
    final rows = await db.query(
      'note_translations',
      where: 'note_id = ?',
      whereArgs: [noteId],
      orderBy: 'lang ASC',
    );
    return rows.map(NoteTranslation.fromMap).toList();
  }

  Future<void> saveTranslation(NoteTranslation t) async {
    final db = await _open();
    await db.insert('note_translations', t.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// 导出为带版本号的 JSON；不包含任何 API Key。
  Future<String> exportJson() async {
    final notes = await listNotes();
    final data = {
      'schema': 1,
      'exportedAt': DateTime.now().millisecondsSinceEpoch,
      'notes': notes.map((n) => n.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// 导入：同 id 取 updated_at 较新的那条，不存在则插入。返回导入条数。
  Future<int> importJson(String raw) async {
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic> || data['notes'] is! List) {
      throw const FormatException('invalid export file');
    }
    final db = await _open();
    var count = 0;
    for (final item in data['notes'] as List) {
      if (item is! Map) continue;
      final map = Map<String, Object?>.from(item);
      final id = (map['id'] as num?)?.toInt();
      if (id != null) {
        final existing = await db.query('notes',
            where: 'id = ?', whereArgs: [id], limit: 1);
        if (existing.isNotEmpty) {
          final oldTime = (existing.first['updated_at'] as num?)?.toInt() ?? 0;
          final newTime = (map['updated_at'] as num?)?.toInt() ?? 0;
          if (newTime > oldTime) {
            await db.update('notes', map, where: 'id = ?', whereArgs: [id]);
            count++;
          }
          continue;
        }
      }
      await db.insert('notes', map);
      count++;
    }
    return count;
  }
}
