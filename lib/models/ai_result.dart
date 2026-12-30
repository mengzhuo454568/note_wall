/// AI 的四个动作 + 翻译。
enum AiAction { summary, tags, rewrite, todo, translate }

/// AI 调用结果：成功时 text 非空；失败时 errorKey 指向可本地化的错误文案。
class AiResult {
  final String text;
  final bool local;
  final String? model;
  final String? errorKey;

  const AiResult({
    required this.text,
    this.local = false,
    this.model,
    this.errorKey,
  });

  factory AiResult.localResult(String text) =>
      AiResult(text: text, local: true);

  factory AiResult.modelResult(String text, String model) =>
      AiResult(text: text, model: model);

  factory AiResult.failure(String errorKey) =>
      AiResult(text: '', errorKey: errorKey);

  bool get ok => errorKey == null && text.trim().isNotEmpty;

  /// 结果卡右上角的来源标注。
  String sourceLabel(String localLabel) => local ? localLabel : (model ?? '');
}
