import '../models/ai_result.dart';

/// 四个动作共用 system 约束，user 模板按动作切换（设计文档 7.3）。
class PromptFactory {
  static const _systemBase = '你是一个便签整理助手。只输出结果本身，不要解释，'
      '不要加引号或 Markdown 标记。如果原文信息不足，就按原文能支撑的范围作答，不要编造。';

  static const _systemTranslate = '你是翻译助手。只输出译文本身，不解释。'
      '不加引号、不用 Markdown、不加前后缀。保留人名、专有名词与数字，保持原语气。';

  static List<Map<String, String>> build(
    AiAction action,
    String title,
    String content, {
    String? targetLang,
  }) {
    final system =
        action == AiAction.translate ? _systemTranslate : _systemBase;
    return [
      {'role': 'system', 'content': system},
      {'role': 'user', 'content': _user(action, title, content, targetLang)},
    ];
  }

  static String _user(
    AiAction action,
    String title,
    String content,
    String? targetLang,
  ) {
    switch (action) {
      case AiAction.summary:
        return '把下面这条便签压缩成一句不超过 60 字的中文摘要，保留关键人物、时间、动作。'
            '\n标题：$title\n正文：$content';
      case AiAction.tags:
        return '给下面这条便签打 3 到 5 个标签，每个 2–4 个汉字或 1 个英文单词，'
            '用逗号分隔，不要句号。\n标题：$title\n正文：$content';
      case AiAction.rewrite:
        return '在不改变原意的前提下，把下面的文字改写成书面语，'
            '去除口语词和重复，保持段落结构。\n$content';
      case AiAction.todo:
        return '从下面的文字里提取所有需要执行的待办，输出 JSON 数组，'
            '每项形如 {"text": "周五前交作业", "done": false}。没有待办就输出 []。'
            '\n$content';
      case AiAction.translate:
        final lang = targetLang == 'vi'
            ? '越南语（Tiếng Việt）'
            : '英语（English）';
        return '把下面这条便签翻译成$lang。只输出译文。'
            '\n便签标题：$title\n正文：$content';
    }
  }
}
