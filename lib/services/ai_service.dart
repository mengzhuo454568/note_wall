import 'dart:async';

import '../data/settings_store.dart';
import '../models/ai_result.dart';
import 'chat_client.dart';
import 'local_rules.dart';
import 'prompt_factory.dart';

class TestResult {
  final bool ok;
  final int ms;
  final String? error;

  const TestResult({required this.ok, required this.ms, this.error});
}

/// AI 服务：有 Key 走模型，无 Key 走本地规则；任何失败都不影响本地数据。
class AiService {
  AiService._();

  static final AiService instance = AiService._();

  final ChatClient _client = ChatClient();
  final SettingsStore _settings = SettingsStore();

  Future<AiResult> run(
    AiAction action, {
    required String title,
    required String content,
    String? targetLang,
  }) async {
    final cfg = await _settings.load();

    // 翻译没有可靠的本地规则，必须提示用户先配置。
    if (action == AiAction.translate && cfg.apiKey.isEmpty) {
      return AiResult.failure('needKeyTranslate');
    }

    if (cfg.apiKey.isEmpty) {
      final text = LocalRules.run(action, title, content);
      if (text.trim().isEmpty) return AiResult.failure('errEmpty');
      return AiResult.localResult(text);
    }

    try {
      final text = await _client.chat(
        baseUrl: cfg.baseUrl,
        apiKey: cfg.apiKey,
        model: cfg.model,
        messages:
            PromptFactory.build(action, title, content, targetLang: targetLang),
      );
      if (text.trim().isEmpty) return AiResult.failure('errEmpty');
      return AiResult.modelResult(text, cfg.model);
    } on TimeoutException {
      return AiResult.failure('errTimeout');
    } on ApiException catch (e) {
      if (e.code == 401 || e.code == 403) {
        return AiResult.failure('errInvalidKey');
      }
      if (e.code == 429) return AiResult.failure('errQuota');
      if (e.message == 'empty') return AiResult.failure('errEmpty');
      if (e.message == 'network') return AiResult.failure('errNetwork');
      return AiResult.failure('errUnknown');
    } catch (_) {
      return AiResult.failure('errNetwork');
    }
  }

  /// 设置页「测试连接」：发一次最小请求并记录耗时。
  Future<TestResult> test({
    required String baseUrl,
    required String apiKey,
    required String model,
  }) async {
    if (apiKey.trim().isEmpty) {
      return const TestResult(ok: false, ms: 0, error: 'missing key');
    }
    final sw = Stopwatch()..start();
    try {
      await _client.chat(
        baseUrl: baseUrl,
        apiKey: apiKey,
        model: model,
        messages: [
          {'role': 'user', 'content': 'ping'},
        ],
        timeout: const Duration(seconds: 10),
      );
      sw.stop();
      return TestResult(ok: true, ms: sw.elapsedMilliseconds);
    } on ApiException catch (e) {
      sw.stop();
      return TestResult(ok: false, ms: sw.elapsedMilliseconds, error: e.message);
    } catch (e) {
      sw.stop();
      return TestResult(ok: false, ms: sw.elapsedMilliseconds, error: '$e');
    }
  }
}
