# Nexus AI — Roadmap

## Phase 1: Understand Existing (DONE)

## Phase 2: Documentation (DONE)

## Phase 3: Clean Structure & Core Chat (DONE)

## Phase 4: Core Features & Polish (DONE)

1. Project structure, CI workflow, and docs (DONE)
2. Flutter frontend setup & responsive UI with `WelcomeView` / `HolographicOrb` (DONE)
3. Python FastAPI backend setup (`OllamaProvider`, SSE `/chat/stream`, `/upload`, `/models`, `/health`) (DONE)
4. API communication, streaming UI + Stop button, resend / edit-and-resend AI replies, attachment uploads (DONE)
5. Cloud provider support (`openai`, `anthropic`, `google`, `auto` failover) (DONE)
6. Settings screen (backend URL, connection test, provider/model switching, streaming toggle, theme) (DONE)
7. English / Arabic (`en` / `ar`) localization with RTL support (DONE)
8. Microphone STT dictation, TTS (`flutter_tts`), and `RealLiveVoiceService` (DONE)
9. Automated tests (`pytest` + `flutter analyze` + `flutter test`) and GitHub Actions CI (DONE)

## Phase 5: Future Expansion (PLANNED)

- Local SQLite persistence + cloud sync
- Auth and user accounts
- Dedicated Math problem solving & English learning modules
- Web search / MCP tool calling
- LMS integrations (n8n)
