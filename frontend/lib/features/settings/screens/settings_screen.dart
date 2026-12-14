import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/api_service.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../shared/widgets/ambient_background.dart';
import '../../../shared/widgets/glass_container.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.apiService});

  final ChatApiService? apiService;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _urlCtrl;
  bool _checking = false;
  bool? _healthy;
  String? _statusMessage;
  List<String> _models = [];

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _urlCtrl = TextEditingController(text: settings.apiBaseUrl);
    _refreshBackendInfo();
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshBackendInfo() async {
    final api = widget.apiService;
    if (api == null) return;
    final provider = context.read<SettingsProvider>().selectedProvider;
    setState(() => _checking = true);
    final details = await api.healthDetails();
    final models = details != null
        ? await api.models(provider: provider)
        : <String>[];
    if (!mounted) return;
    setState(() {
      _checking = false;
      _healthy = details != null;
      _models = models;
      if (details != null) {
        final serverModel = details['model']?.toString() ?? '';
        final serverProvider = details['provider']?.toString() ?? '';
        _statusMessage =
            '${AppStrings.of(context).connected} ($serverProvider / $serverModel)';
      } else {
        _statusMessage = AppStrings.of(context).connectionFailed;
      }
    });
  }

  Future<void> _saveUrlAndTest() async {
    final settings = context.read<SettingsProvider>();
    await settings.setApiBaseUrl(_urlCtrl.text);
    await _refreshBackendInfo();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = context.watch<ThemeProvider>();
    final strings = AppStrings.of(context);
    final isDark = theme.mode == ThemeMode.dark ||
        (theme.mode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    final modelOptions = <String?>[null, ..._models];
    if (settings.selectedModel != null &&
        !modelOptions.contains(settings.selectedModel)) {
      modelOptions.add(settings.selectedModel);
    }

    return AmbientBackground(
      isDark: isDark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(strings.settings),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GlassContainer(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        strings.backendUrl,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _urlCtrl,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                hintText: 'http://127.0.0.1:8001',
                                isDense: true,
                              ),
                              onSubmitted: (_) => _saveUrlAndTest(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            onPressed: _checking ? null : _saveUrlAndTest,
                            icon: _checking
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.sync),
                            label: Text(strings.testConnection),
                          ),
                        ],
                      ),
                      if (_statusMessage != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              _healthy == true
                                  ? Icons.check_circle
                                  : Icons.error_outline,
                              size: 16,
                              color: _healthy == true
                                  ? Colors.green
                                  : Theme.of(context).colorScheme.error,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _statusMessage!,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        strings.aiProvider,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: settings.selectedProvider,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'ollama',
                            child: Text('Ollama (Local)'),
                          ),
                          DropdownMenuItem(
                            value: 'auto',
                            child: Text('Auto Failover'),
                          ),
                          DropdownMenuItem(
                            value: 'openai',
                            child: Text('OpenAI'),
                          ),
                          DropdownMenuItem(
                            value: 'anthropic',
                            child: Text('Anthropic'),
                          ),
                          DropdownMenuItem(
                            value: 'google',
                            child: Text('Google Gemini'),
                          ),
                        ],
                        onChanged: (value) async {
                          if (value == null) return;
                          await settings.setSelectedProvider(value);
                          await _refreshBackendInfo();
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            strings.model,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          TextButton.icon(
                            onPressed: _checking ? null : _refreshBackendInfo,
                            icon: const Icon(Icons.refresh, size: 16),
                            label: Text(strings.refreshModels),
                          ),
                        ],
                      ),
                      DropdownButtonFormField<String?>(
                        initialValue: settings.selectedModel,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: modelOptions
                            .map(
                              (m) => DropdownMenuItem<String?>(
                                value: m,
                                child: Text(m ?? strings.defaultModelOption),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => settings.setSelectedModel(value),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(strings.streamingResponses),
                        value: settings.streamResponses,
                        onChanged: settings.setStreamResponses,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassContainer(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        strings.themeMode,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(strings.themeSystem),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(strings.themeLight),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(strings.themeDark),
                          ),
                        ],
                        selected: {theme.mode},
                        onSelectionChanged: (sel) => theme.setMode(sel.first),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        strings.language,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'en', label: Text('English')),
                          ButtonSegment(value: 'ar', label: Text('العربية')),
                        ],
                        selected: {settings.localeCode},
                        onSelectionChanged: (sel) =>
                            settings.setLocaleCode(sel.first),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await settings.resetDefaults();
                          _urlCtrl.text = settings.apiBaseUrl;
                          await _refreshBackendInfo();
                        },
                        icon: const Icon(Icons.restore),
                        label: Text(strings.resetDefaults),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
