import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/conversation.dart';

class ChatApiException implements Exception {
  ChatApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => 'ChatApiException($statusCode): $message';
}

class ChatApiService {
  ChatApiService({
    String? baseUrl,
    String Function()? baseUrlProvider,
    http.Client Function()? clientFactory,
  })  : _staticBaseUrl = baseUrl,
        _baseUrlProvider = baseUrlProvider,
        _clientFactory = clientFactory;

  final String? _staticBaseUrl;
  final String Function()? _baseUrlProvider;
  final http.Client Function()? _clientFactory;

  String get baseUrl {
    final provided = _baseUrlProvider?.call();
    if (provided != null && provided.trim().isNotEmpty) {
      return provided.trim().replaceAll(RegExp(r'/+$'), '');
    }
    if (_staticBaseUrl != null && _staticBaseUrl.trim().isNotEmpty) {
      return _staticBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    }
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8001';
    }
    return 'http://127.0.0.1:8001';
  }

  http.Client _newClient() => _clientFactory?.call() ?? http.Client();

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final parsed = Uri.parse('$baseUrl$path');
    if (queryParameters == null || queryParameters.isEmpty) {
      return parsed;
    }
    return parsed.replace(queryParameters: queryParameters);
  }

  Future<bool> health() async {
    return (await healthDetails()) != null;
  }

  Future<Map<String, dynamic>?> healthDetails() async {
    final client = _newClient();
    try {
      final res = await client
          .get(_uri('/health'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  Future<List<String>> models({String? provider}) async {
    final client = _newClient();
    try {
      final query = (provider != null && provider.trim().isNotEmpty)
          ? {'provider': provider.trim()}
          : null;
      final res = await client
          .get(_uri('/models', query))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['models'] as List<dynamic>? ?? []).cast<String>();
    } catch (_) {
      return [];
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>?> uploadAttachment(Attachment attachment) async {
    if (kIsWeb || attachment.path.isEmpty) return null;
    final file = File(attachment.path);
    if (!await file.exists()) return null;

    final client = _newClient();
    try {
      final request = http.MultipartRequest('POST', _uri('/upload'))
        ..files.add(
          await http.MultipartFile.fromPath(
            'file',
            attachment.path,
            filename: attachment.name,
          ),
        );
      final streamed =
          await client.send(request).timeout(const Duration(seconds: 30));
      final body = await utf8.decoder.bind(streamed.stream).join();
      if (streamed.statusCode != 200) {
        throw ChatApiException(body, statusCode: streamed.statusCode);
      }
      return jsonDecode(body) as Map<String, dynamic>;
    } finally {
      client.close();
    }
  }

  Future<String> chat({
    required String message,
    String? conversationId,
    List<Map<String, String>> history = const [],
    String? model,
    String? provider,
  }) async {
    final client = _newClient();
    try {
      final res = await client
          .post(
            _uri('/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': message,
              'conversation_id': conversationId,
              'history': history,
              'model': model,
              if (provider != null && provider.isNotEmpty) 'provider': provider,
            }),
          )
          .timeout(const Duration(seconds: 120));
      if (res.statusCode != 200) {
        throw ChatApiException(res.body, statusCode: res.statusCode);
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['reply'] as String;
    } finally {
      client.close();
    }
  }

  Stream<String> chatStream({
    required String message,
    String? conversationId,
    List<Map<String, String>> history = const [],
    String? model,
    String? provider,
  }) async* {
    final client = _newClient();
    try {
      final request = http.Request(
        'POST',
        _uri('/chat/stream'),
      )
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode({
          'message': message,
          'conversation_id': conversationId,
          'history': history,
          'model': model,
          if (provider != null && provider.isNotEmpty) 'provider': provider,
        });
      final streamed =
          await client.send(request).timeout(const Duration(seconds: 120));
      if (streamed.statusCode != 200) {
        final body = await utf8.decoder.bind(streamed.stream).join();
        throw ChatApiException(body, statusCode: streamed.statusCode);
      }
      await for (final line in utf8.decoder
          .bind(streamed.stream)
          .transform(const LineSplitter())) {
        if (line.isEmpty) continue;
        final payload = line.startsWith('data: ') ? line.substring(6) : line;
        if (payload == '[DONE]') break;
        try {
          final decoded = jsonDecode(payload) as Map<String, dynamic>;
          if (decoded.containsKey('error')) {
            throw ChatApiException(decoded['error'].toString());
          }
          final reply = decoded['reply'];
          if (reply != null) yield reply as String;
        } on FormatException {
          continue;
        }
      }
    } finally {
      client.close();
    }
  }
}
