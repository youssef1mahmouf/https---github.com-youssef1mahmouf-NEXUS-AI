import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nexus_ai/app.dart';
import 'package:nexus_ai/core/models/conversation.dart';
import 'package:nexus_ai/core/services/attachment_service.dart';
import 'package:nexus_ai/core/services/live_voice_service.dart';
import 'package:nexus_ai/core/services/speech_service.dart';
import 'package:nexus_ai/core/services/storage_service.dart';
import 'package:nexus_ai/core/services/tts_service.dart';
import 'package:nexus_ai/core/settings/settings_provider.dart';
import 'package:nexus_ai/core/theme/theme_provider.dart';
import 'package:nexus_ai/features/chat/providers/chat_provider.dart';
import 'package:nexus_ai/features/chat/widgets/holographic_orb.dart';

class _FakeAttachmentService implements AttachmentService {
  @override
  Future<List<Attachment>> pickImages() async => [];
  @override
  Future<List<Attachment>> pickFiles() async => [];
  @override
  Future<List<Attachment>> pickVideos() async => [];
  @override
  Future<List<Attachment>> pickAny() async => [];
}

class _FakeSpeechService implements SpeechService {
  @override
  bool get isListening => false;
  @override
  Future<bool> initialize() async => false;
  @override
  Future<void> startListening({
    required void Function(String text) onResult,
  }) async {}
  @override
  Future<void> stopListening() async {}
}

void main() {
  testWidgets('app builds with WelcomeView, sidebar count, and SettingsScreen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = SharedPreferencesStorageService(prefs: prefs);
    final themeProvider = ThemeProvider(prefs: prefs);
    await themeProvider.load();
    final settingsProvider = SettingsProvider(prefs: prefs);
    await settingsProvider.load();
    final chatProvider = ChatProvider(
      storage: storage,
      settings: settingsProvider,
    );
    await chatProvider.load();

    await tester.pumpWidget(
      NexusApp(
        storage: storage,
        speech: _FakeSpeechService(),
        attachments: _FakeAttachmentService(),
        liveVoice: SimulatedLiveVoiceService(),
        themeProvider: themeProvider,
        tts: NoOpTextToSpeechService(),
        chatProvider: chatProvider,
        settingsProvider: settingsProvider,
      ),
    );
    await tester.pump();

    expect(find.text('Nexus AI'), findsOneWidget);
    expect(find.byType(HolographicOrb), findsOneWidget);

    await chatProvider.createConversation();
    await chatProvider.sendMessage('hello');
    await tester.pump();
    expect(find.text('1 message'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Backend URL'), findsOneWidget);

    await tester.tap(find.text('العربية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
