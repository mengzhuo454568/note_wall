import '../models/ai_result.dart';

/// 无 API Key 时的本地规则兜底（设计文档 7.5）。
class LocalRules {
  static const _keywords = <String>[
    '学习', '作业', '复习', '考试', '项目', '会议', '待办', '计划',
    '想法', '设计', '代码', '实习', '报告', '实验', '论文',
    'Flutter', 'Dart', 'AI', 'SQLite', 'API', 'UI',
  ];

  static String run(AiAction action, String title, String content) {
    final text = '$title\n$content'.trim();
    switch (action) {
      case AiAction.summary:
        return summary(text);
      case AiAction.tags:
        return tags(text);
      case AiAction.rewrite:
        return rewrite(text);
      case AiAction.todo:
        return todo(text);
      case AiAction.translate:
        return '';
    }
  }

  static String summary(String text) {
    final parts = text
        .split(RegExp(r'[。！？!?\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    var out = parts.take(2).join('。');
    if (out.length > 60) out = '${out.substring(0, 60)}…';
    return out;
  }

  static String tags(String text) {
    final found = <String>[];
    for (final k in _keywords) {
      if (text.toLowerCase().contains(k.toLowerCase()) && !found.contains(k)) {
        found.add(k);
      }
      if (found.length >= 4) break;
    }
    if (found.isEmpty) {
      final first = text.replaceAll(RegExp(r'\s'), '');
      if (first.isEmpty) return '随记';
      found.add(first.length > 4 ? first.substring(0, 4) : first);
    }
    return found.join(',');
  }

  static const _rewrites = <String, String>{
    '搞': '进行',
    '弄': '处理',
    '然后': '随后',
    '挺': '较为',
    '特别': '格外',
    '超级': '非常',
    '好多': '许多',
    '啥': '什么',
  };

  static String rewrite(String text) {
    var out = text;
    _rewrites.forEach((k, v) => out = out.replaceAll(k, v));
    out = out.replaceAll(RegExp(r'[ \t]+'), ' ');
    out = out.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return out.trim();
  }

  static const _todoHints = <String>[
    '要', '记得', '前', '截止', '交', '完成', '准备', '复习', '买', '写', '发',
  ];

  static String todo(String text) {
    final sentences = text
        .split(RegExp(r'[。！？!?\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final todos = <String>[];
    for (final s in sentences) {
      if (_todoHints.any(s.contains)) {
        todos.add('- [ ] $s');
      }
    }
    return todos.join('\n');
  }
}
