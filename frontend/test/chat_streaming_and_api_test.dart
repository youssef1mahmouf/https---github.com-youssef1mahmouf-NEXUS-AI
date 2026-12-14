import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:nexus_ai/core/models/conversation.dart';
import 'package:nexus_ai/core/services/api_service.dart';
import 'package:nexus_ai/core/services/storage_service.dart';
import 'package:nexus_ai/core/settings/settings_provider.dart';
import 'package:nexus_ai/features/chat/providers/chat_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemStorage implements StorageService {
  List<Conversation> convs = [];
  String? activeId;

  @override
  Future<List<Conversation>> loadConversations() async =>
      List<Conversation>.from(convs);

  @override
  Future<void> saveConversations(List<Conversation> conversations) async {
    convs = List<Conversation>.from(conversations);
  }

  @override
  Future<String?> loadActiveConversationId() async => activeId;

  @override
  Future<void> saveActiveConversationId(String? id) async {
    activeId = id;
  }
}

class _FakeApi extends ChatApiService {
  _FakeApi({this.chunks = const [], this.chatReply = 'reply', this.fail = false});
  final List<String> chunks;
  final String chatReply;
  final bool fail;

  @override
  Future<String> chat({
    required String message,
    String? conversationId,
    List<Map<String, String>> history = const [],
    String? model,
    String? provider,
  }) async {
    if (fail) throw ChatApiException('chat failed', statusCode: 502);
    return chatReply;
  }

  @override
  Stream<String> chatStream({
    required String message,
    String? conversationId,
    List<Map<String, String>> history = const [],
    String? model,
    String? provider,
  }) async* {
    for (final c in chunks) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      yield c;
    }
    if (fail) throw ChatApiException('stream failed', statusCode: 502);
  }
}

void main() {
  test('ChatApiService parses health, models, chat, and SSE chatStream', () async {
    final api = ChatApiService(
      baseUrl: 'http://127.0.0.1:8001',
      clientFactory: () => MockClient.streaming((request, bodyStream) async {
        if (request.url.path == '/health') {
          return http.StreamedResponse(
            Stream.value(utf8.encode('{"status":"ok","model":"qwen3:4b"}')),
            200,
          );
        }
        if (request.url.path == '/models') {
          return http.StreamedResponse(
            Stream.value(utf8.encode('{"models":["qwen3:4b","deepseek-r1:8b"]}')),
            200,
          );
        }
        if (request.url.path == '/chat') {
          return http.StreamedResponse(
            Stream.value(utf8.encode('{"reply":"hi back","conversation_id":"c1","model":"qwen3:4b"}')),
            200,
          );
        }
        if (request.url.path == '/chat/stream') {
          const sse =
              'data: {"reply":"Part 1 "}\n\ndata: {"reply":"Part 2"}\n\ndata: [DONE]\n\n';
          return http.StreamedResponse(Stream.value(utf8.encode(sse)), 200);
        }
        return http.StreamedResponse(Stream.empty(), 404);
      }),
    );

    expect(await api.health(), isTrue);
    expect(await api.models(), ['qwen3:4b', 'deepseek-r1:8b']);
    expect(await api.chat(message: 'hi'), 'hi back');
    final streamed = await api.chatStream(message: 'hi').toList();
    expect(streamed, ['Part 1 ', 'Part 2']);
  });

  test('ChatProvider streams progressive reply and persists', () async {
    final storage = _MemStorage();
    final provider = ChatProvider(
      storage: storage,
      apiService: _FakeApi(chunks: ['Hello ', 'Nexus!']),
    );
    await provider.createConversation();
    await provider.sendMessage('hi');

    final messages = provider.activeConversation!.messages;
    expect(messages.length, 2);
    expect(messages.first.isUser, isTrue);
    expect(messages.last.isUser, isFalse);
    expect(messages.last.content, 'Hello Nexus!');
    expect(provider.error, isNull);
    expect(provider.isStreaming, isFalse);
  });

  test('ChatProvider retains partial content on stream error', () async {
    final storage = _MemStorage();
    final provider = ChatProvider(
      storage: storage,
      apiService: _FakeApi(chunks: ['Partial '], fail: true),
    );
    await provider.createConversation();
    await provider.sendMessage('hi');

    final messages = provider.activeConversation!.messages;
    expect(messages.length, 2);
    expect(messages.last.content, 'Partial ');
    expect(provider.error, contains('stream failed'));
    expect(provider.isStreaming, isFalse);
  });

  test('ChatProvider resendMessage triggers AI reply when API is present', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsProvider(prefs: prefs);
    await settings.setStreamResponses(false);
    final storage = _MemStorage();
    final provider = ChatProvider(
      storage: storage,
      apiService: _FakeApi(chatReply: 'Resent reply'),
      settings: settings,
    );
    await provider.createConversation();
    await provider.sendMessage('hello', stream: false);
    final userMsg = provider.activeConversation!.messages.first;

    await provider.resendMessage(userMsg);
    final messages = provider.activeConversation!.messages;
    expect(messages.length, 4);
    expect(messages[2].content, 'hello');
    expect(messages[3].content, 'Resent reply');
  });
}
