# Nexus AI — Master Plan (Mirror)

> The authoritative master plan is maintained at the repository root: [`NEXUS_AI_MASTER_PLAN.md`](../NEXUS_AI_MASTER_PLAN.md).

## Summary of Current Verified State

- **Backend (`backend/`)**: FastAPI flat layout (`main.py`, `config.py`, `ai.py`, `ollama_provider.py`, `cloud_providers.py`) exposing `/health`, `/models`, `/chat`, `/chat/stream`, and `/upload`. Supports local Ollama (default) plus optional OpenAI, Anthropic, Google Gemini, and `auto` failover.
- **Frontend (`frontend/`)**: Flutter app with streaming SSE chat (`ChatProvider` + `ChatApiService`), Stop Generating button, attachment uploads, resend / edit-and-resend AI replies, `WelcomeView` with `HolographicOrb`, `SettingsScreen` (backend URL, connection test, provider, model, streaming toggle, theme, English/Arabic + RTL), STT dictation, TTS (`flutter_tts`), and `RealLiveVoiceService`.
- **CI**: `.github/workflows/ci.yml` runs `pytest`, `flutter analyze`, and `flutter test`.
- **Verification**:
  - `pytest -v`: **15 passed**
  - `flutter analyze --no-pub`: **0 issues**
  - `flutter test --no-pub`: **35 passed**
  - Live Ollama `/health`, `/models`, `/chat`, `/chat/stream`: **Verified**
