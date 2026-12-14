import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nexus_ai/core/settings/settings_provider.dart';

void main() {
  test('SettingsProvider loads defaults and persists updates', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsProvider(prefs: prefs);
    await settings.load();

    expect(settings.apiBaseUrl, SettingsProvider.defaultBaseUrl);
    expect(settings.selectedModel, isNull);
    expect(settings.selectedProvider, 'ollama');
    expect(settings.streamResponses, isTrue);
    expect(settings.localeCode, 'en');

    await settings.setApiBaseUrl('http://127.0.0.1:9000/');
    await settings.setSelectedModel('qwen2.5-coder:7b');
    await settings.setSelectedProvider('auto');
    await settings.setStreamResponses(false);
    await settings.setLocaleCode('ar');

    final reloaded = SettingsProvider(prefs: prefs);
    await reloaded.load();
    expect(reloaded.apiBaseUrl, 'http://127.0.0.1:9000');
    expect(reloaded.selectedModel, 'qwen2.5-coder:7b');
    expect(reloaded.selectedProvider, 'auto');
    expect(reloaded.streamResponses, isFalse);
    expect(reloaded.localeCode, 'ar');
    expect(reloaded.isArabic, isTrue);

    await reloaded.resetDefaults();
    expect(reloaded.apiBaseUrl, SettingsProvider.defaultBaseUrl);
    expect(reloaded.selectedModel, isNull);
    expect(reloaded.selectedProvider, 'ollama');
    expect(reloaded.streamResponses, isTrue);
    expect(reloaded.localeCode, 'en');
  });
}
