# Nexus AI — App Feedback Report

> Authoritative plan: [`NEXUS_AI_MASTER_PLAN.md`](../NEXUS_AI_MASTER_PLAN.md).

## 1. Application Capabilities

### UI / Navigation

- Toggle light/dark/system theme (AppBar button & Settings screen).
- Open conversation sidebar (drawer on `<900px` width, fixed panel otherwise).
- Create / rename / delete / select conversations (sidebar & AppBar `+` button).
- Auto-creates a conversation when sending a message with none active.
- Stream AI responses progressively with a Stop Generating control (`cancelStream`).
- Resend and edit-and-resend user messages with live AI replies.
- Attach images, videos, or files and upload them to `POST /upload`.
- Dictate text via speech-to-text (microphone button) without auto-sending.
- Live voice mode toggle (`RealLiveVoiceService`: STT -> `/chat` -> TTS).
- Welcome view with animated `HolographicOrb`; message bubbles with copy, copy code, resend, edit-and-resend, and read-aloud (`flutter_tts`).
- Runtime `SettingsScreen` for backend URL, connection testing, AI provider, model selection, streaming toggle, theme mode, and English/Arabic (`en`/`ar`) localization with RTL support.

### Backend (`backend/`)

- `GET /health` returns `{status, service, provider, model}`.
- `GET /models` returns available models for the selected provider (`ollama`, `openai`, `anthropic`, `google`, `auto`).
- `POST /chat` returns non-streaming AI replies.
- `POST /chat/stream` streams SSE chunks (`data: {"reply": ...}`) and `data: [DONE]`.
- `POST /upload` sanitizes filenames, enforces `MAX_UPLOAD_BYTES`, and stores files in `UPLOAD_DIR`.
- CORS configurable via `CORS_ORIGINS` env (default `"*"`, `allow_credentials=False`).

## 2. Verification Summary

- `pytest -v` (`backend/`): **15 passed**
- `flutter analyze --no-pub` (`frontend/`): **0 issues**
- `flutter test --no-pub` (`frontend/`): **35 passed**
- Live Ollama verification (`/health`, `/models`, `/chat`, `/chat/stream`): **Verified**
- Windows desktop build script: `.\build_windows.ps1` (from `frontend/`, using `frontend/tools/nuget.exe` and `frontend/NuGet.Config`)

## 3. Remaining Future Enhancements

- SQLite persistence + optional cloud sync & user authentication.
- Domain-specific modules (math solver, English tutor, web search / MCP tool calling, n8n LMS integration).
- Hardware-backed automated audio testing for microphone STT and speaker TTS.
