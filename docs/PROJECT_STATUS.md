# Project Status

> Authoritative plan: [`NEXUS_AI_MASTER_PLAN.md`](../NEXUS_AI_MASTER_PLAN.md).

## Current Phase: Core Chat, Streaming, Settings & Localization — Complete

### Implemented & Verified

- **Backend**:
  - `GET /health`, `GET /models`, `POST /chat`, `POST /chat/stream` (SSE via threadpool sync generator), `POST /upload` (filename sanitization + size limit).
  - Local `OllamaProvider` (default) with automatic fallback to an installed local model if `DEFAULT_MODEL` is not pulled locally.
  - Optional `OpenAIProvider`, `AnthropicProvider`, `GoogleProvider`, and `auto` failover in `cloud_providers.py` / `ai.py`.
- **Frontend**:
  - `ChatApiService` + `ChatProvider` supporting streaming SSE, stop/cancel, non-streaming fallback, attachment uploads, and resend / edit-and-resend AI replies.
  - `WelcomeView` (`HolographicOrb`), `ConversationSidebar` (with message counts), `MessageBubble` actions, `Composer` (attachments, dictation, live voice, stop button).
  - `SettingsProvider` + `SettingsScreen` for backend URL, connection check, provider/model selection, streaming toggle, theme, and English/Arabic (`en`/`ar`) localization with RTL support.
  - Real STT (`speech_to_text`), real TTS (`flutter_tts`), and `RealLiveVoiceService`.
- **Automation & Scripts**:
  - `.github/workflows/ci.yml` running `pytest`, `flutter analyze`, and `flutter test`.
  - Fixed `start_backend.ps1`, `start_backend.bat`, `start.bat`, `run_backend.py`, and `check_deps.py`.

### Verification Results

- `pytest -v`: **15 passed**
- `flutter analyze --no-pub`: **0 issues**
- `flutter test --no-pub`: **35 passed**
- Live Ollama verification (`/health`, `/models`, `/chat`, `/chat/stream`): **Verified**

### Windows TTS Build Configuration

- `frontend/tools/nuget.exe` and `frontend/NuGet.Config` (`%USERPROFILE%\.nuget\packages` local cache + `nuget.org` fallback) allow `flutter_tts` CMake builds on Windows.
- Build command (from `frontend/`): `.\build_windows.ps1` -> produces `build\windows\x64\runner\Release\nexus_ai.exe`.

### Remaining Future Items

- SQLite storage migration, cloud sync, authentication, and domain modules (math solver, English learning, web search / MCP, n8n LMS integration).
- Live audio hardware verification for microphone STT and speaker TTS playback.
