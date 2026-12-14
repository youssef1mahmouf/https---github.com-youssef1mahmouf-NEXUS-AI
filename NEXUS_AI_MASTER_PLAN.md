# Nexus AI — Master Plan (Authoritative)

This file is the single source of truth for the Nexus AI repository. It reflects the actual verified implementation, architecture, and test status.

---

## 1. Repository Architecture

- `backend/` — FastAPI application (flat Python layout).
- `frontend/` — Flutter cross-platform application (Dart).
- `docs/` — Project documentation.
- `.github/workflows/ci.yml` — GitHub Actions CI running `pytest`, `flutter analyze`, and `flutter test`.
- Root helpers: `start_backend.ps1`, `start_backend.bat`, `start.bat`, `run_backend.py`, `check_deps.py`.

### Backend Files (`backend/`)

- `main.py` — FastAPI app exposing `GET /health`, `GET /models`, `POST /chat`, `POST /upload`, and `POST /chat/stream` (SSE).
- `config.py` — Environment configuration via `python-dotenv` (`AI_PROVIDER`, `DEFAULT_MODEL`, `OLLAMA_BASE_URL`, `API_HOST`, `API_PORT`, `REQUEST_TIMEOUT`, `UPLOAD_DIR`, `MAX_UPLOAD_BYTES`, and optional `OPENAI_*`, `ANTHROPIC_*`, `GOOGLE_*` settings).
- `ai.py` — Provider router supporting `ollama` (default), `openai`, `anthropic`, `google`, and `auto` failover, plus automatic fallback to an installed Ollama model if `DEFAULT_MODEL` is not present locally.
- `ollama_provider.py` — Local Ollama HTTP client (`list_models`, `chat`, `chat_stream`).
- `cloud_providers.py` — Optional OpenAI, Anthropic, and Google Gemini HTTP clients (`requests`-based).
- `requirements.txt` — `fastapi`, `uvicorn`, `python-dotenv`, `requests`, `python-multipart`.
- `.env.example` — Sample environment configuration (no secrets committed).
- `tests/` — `test_health.py`, `test_ollama_provider.py`, `test_chat.py`.

### Frontend Files (`frontend/`)

- `lib/main.dart` — Entrypoint wiring `SharedPreferencesStorageService`, `ThemeProvider`, `SettingsProvider`, `ChatApiService`, `ChatProvider`, `SpeechToTextService`, `FilePickerAttachmentService`, `FlutterTextToSpeechService`, and `RealLiveVoiceService`.
- `lib/app.dart` — `NexusApp` providing `ThemeProvider`, `SettingsProvider`, and `ChatProvider`, with dynamic LTR/RTL `Directionality` for English and Arabic.
- `lib/core/models/conversation.dart` — `Attachment`, `Message`, `Conversation`, and defensive JSON codec.
- `lib/core/settings/settings_provider.dart` — Persisted runtime settings (backend URL, provider, model, streaming toggle, locale).
- `lib/core/l10n/app_strings.dart` — English (`en`) and Arabic (`ar`) localization strings.
- `lib/core/services/` — `api_service.dart`, `attachment_service.dart`, `speech_service.dart`, `storage_service.dart`, `tts_service.dart`, `live_voice_service.dart`, `real_live_voice_service.dart`.
- `lib/core/theme/` — `app_theme.dart`, `theme_provider.dart`.
- `lib/features/chat/providers/chat_provider.dart` — Conversation CRUD, streaming/non-streaming chat, attachment upload integration, cancellation, and resend / edit-and-resend with AI replies.
- `lib/features/chat/screens/chat_home_screen.dart` — Responsive chat workspace with `WelcomeView`, `ConversationSidebar`, `MessageBubble` list, `Composer`, theme toggle, new-conversation button, and Settings navigation.
- `lib/features/chat/widgets/` — `composer.dart`, `message_bubble.dart`, `sidebar.dart`, `welcome_view.dart`, `attachment_preview.dart`, `holographic_orb.dart`, `header.dart`, `pages_sidebar.dart`.
- `lib/features/settings/screens/settings_screen.dart` — Runtime configuration screen (backend URL + connection test, provider, model list/selection, streaming toggle, theme mode, language, reset defaults).
- `lib/shared/widgets/` — `ambient_background.dart`, `glass_container.dart`.
- `test/` — `chat_restore_test.dart`, `chat_streaming_and_api_test.dart`, `conversation_codec_test.dart`, `holographic_orb_regression_test.dart`, `live_voice_service_test.dart`, `settings_provider_test.dart`, `storage_service_test.dart`, `theme_provider_test.dart`, `widget_test.dart`.

---

## 2. Backend Endpoints

| Endpoint | Method | Status | Notes |
| --- | --- | --- | --- |
| `/health` | `GET` | Verified | Returns `{status, service, provider, model}` |
| `/models` | `GET` | Verified | Returns `{models, default_model, provider}` |
| `/chat` | `POST` | Verified | Non-streaming AI reply; validates non-empty input |
| `/chat/stream` | `POST` | Verified | SSE `text/event-stream` via sync generator threadpool |
| `/upload` | `POST` | Verified | Stores sanitized uploads in `UPLOAD_DIR`; rejects empty (`400`) and oversized (`413`) payloads |

---

## 3. Verified Checks

- Backend dependencies (`python check_deps.py`): OK
- Backend tests (`pytest -v` in `backend/`): **15 passed**
- Frontend static analysis (`flutter analyze --no-pub` in `frontend/`): **0 issues**
- Frontend test suite (`flutter test --no-pub` in `frontend/`): **35 passed**
- Live Ollama integration (`/health`, `/models`, `/chat`, `/chat/stream` with `qwen2.5-coder:7b`): **Verified**

---

## 4. How to Run

### Prerequisites

- Python 3.10+ (backend `.venv` already configured in `backend/.venv`)
- Flutter SDK (Dart `^3.11.5`)
- Local [Ollama](https://ollama.com) running at `http://127.0.0.1:11434` (or configure a cloud provider key in `backend/.env`)

### Start Backend

From the repository root:

```powershell
.\start_backend.ps1
```

Or run directly:

```powershell
cd backend
.\.venv\Scripts\python.exe -m uvicorn main:app --host 127.0.0.1 --port 8001
```

### Start Frontend

```powershell
cd frontend
flutter pub get
flutter run -d windows
```

For a Windows release build, run from `frontend/`:

```powershell
.\build_windows.ps1
```

---

## 5. Future / Optional Expansion Items

- Local SQLite persistence + cloud sync and user authentication.
- Dedicated domain modules (math solver, English learning tutor, n8n LMS integration, web search tool-calling / MCP).
- Automated audio hardware E2E verification for microphone STT and speaker TTS playback.
