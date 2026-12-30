import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// 兼容 OpenAI 协议的 HTTP 客户端。
class ApiException implements Exception {
  final int? code;
  final String message;

  ApiException(this.code, this.message);

  @override
  String toString() => 'ApiException($code): $message';
}

class ChatClient {
  Future<String> chat({
    required String baseUrl,
    required String apiKey,
    required String model,
    required List<Map<String, String>> messages,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final root = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$root/chat/completions');
    http.Response resp;
    try {
      resp = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': model,
              'messages': messages,
              'temperature': 0.3,
              'max_tokens': 300,
            }),
          )
          .timeout(timeout);
    } on SocketException {
      throw ApiException(null, 'network');
    }

    if (resp.statusCode == 200) {
      final body = jsonDecode(utf8.decode(resp.bodyBytes));
      final content = body['choices']?[0]?['message']?['content'];
      if (content is String && content.trim().isNotEmpty) {
        return content.trim();
      }
      throw ApiException(200, 'empty');
    }
    if (resp.statusCode == 401 || resp.statusCode == 403) {
      throw ApiException(resp.statusCode, 'invalid key');
    }
    if (resp.statusCode == 429) {
      throw ApiException(429, 'quota');
    }
    throw ApiException(resp.statusCode, 'http ${resp.statusCode}');
  }
}
