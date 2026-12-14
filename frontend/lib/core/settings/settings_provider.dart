import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({SharedPreferences? prefs}) : _prefs = prefs;

  static const _baseUrlKey = 'nexus_api_base_url_v1';
  static const _modelKey = 'nexus_selected_model_v1';
  static const _providerKey = 'nexus_selected_provider_v1';
  static const _streamKey = 'nexus_stream_responses_v1';
  static const _localeKey = 'nexus_locale_v1';

  static String get defaultBaseUrl {
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8001';
    }
    return 'http://127.0.0.1:8001';
  }

  SharedPreferences? _prefs;
  String _apiBaseUrl = defaultBaseUrl;
  String? _selectedModel;
  String _selectedProvider = 'ollama';
  bool _streamResponses = true;
  String _localeCode = 'en';

  String get apiBaseUrl => _apiBaseUrl;
  String? get selectedModel => _selectedModel;
  String get selectedProvider => _selectedProvider;
  bool get streamResponses => _streamResponses;
  String get localeCode => _localeCode;
  bool get isArabic => _localeCode == 'ar';

  Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _instance;
    final storedUrl = prefs.getString(_baseUrlKey);
    if (storedUrl != null && storedUrl.trim().isNotEmpty) {
      _apiBaseUrl = storedUrl.trim();
    }
    final storedModel = prefs.getString(_modelKey);
    _selectedModel = (storedModel != null && storedModel.trim().isNotEmpty)
        ? storedModel.trim()
        : null;
    final storedProvider = prefs.getString(_providerKey);
    if (storedProvider != null && storedProvider.trim().isNotEmpty) {
      _selectedProvider = storedProvider.trim();
    }
    _streamResponses = prefs.getBool(_streamKey) ?? true;
    final storedLocale = prefs.getString(_localeKey);
    if (storedLocale == 'en' || storedLocale == 'ar') {
      _localeCode = storedLocale!;
    }
    notifyListeners();
  }

  Future<void> setApiBaseUrl(String value) async {
    final normalized = value.trim().replaceAll(RegExp(r'/+$'), '');
    if (normalized.isEmpty) return;
    _apiBaseUrl = normalized;
    final prefs = await _instance;
    await prefs.setString(_baseUrlKey, normalized);
    notifyListeners();
  }

  Future<void> setSelectedModel(String? model) async {
    final normalized = model?.trim();
    _selectedModel = (normalized == null || normalized.isEmpty) ? null : normalized;
    final prefs = await _instance;
    if (_selectedModel == null) {
      await prefs.remove(_modelKey);
    } else {
      await prefs.setString(_modelKey, _selectedModel!);
    }
    notifyListeners();
  }

  Future<void> setSelectedProvider(String provider) async {
    final normalized = provider.trim().toLowerCase();
    if (normalized.isEmpty) return;
    _selectedProvider = normalized;
    final prefs = await _instance;
    await prefs.setString(_providerKey, normalized);
    notifyListeners();
  }

  Future<void> setStreamResponses(bool enabled) async {
    _streamResponses = enabled;
    final prefs = await _instance;
    await prefs.setBool(_streamKey, enabled);
    notifyListeners();
  }

  Future<void> setLocaleCode(String code) async {
    if (code != 'en' && code != 'ar') return;
    _localeCode = code;
    final prefs = await _instance;
    await prefs.setString(_localeKey, code);
    notifyListeners();
  }

  Future<void> resetDefaults() async {
    _apiBaseUrl = defaultBaseUrl;
    _selectedModel = null;
    _selectedProvider = 'ollama';
    _streamResponses = true;
    _localeCode = 'en';
    final prefs = await _instance;
    await prefs.remove(_baseUrlKey);
    await prefs.remove(_modelKey);
    await prefs.remove(_providerKey);
    await prefs.remove(_streamKey);
    await prefs.remove(_localeKey);
    notifyListeners();
  }
}
