# Nexus AI — Architecture

## Overview

Clean separation between the Flutter frontend and Python FastAPI backend.

## Components

- `frontend/` — Flutter application (Dart).
- `backend/` — FastAPI application (Python).
- `docs/` — Documentation.
- `assets/` — Application assets.
- `scripts/` — Maintenance scripts.
- `.github/workflows/` — GitHub Actions CI (`ci.yml`).

## Backend (`backend/`)

FastAPI application with a flat layout:

- `main.py` — FastAPI entrypoint (`GET /health`, `GET /models`, `POST /chat`, `POST /chat/stream`, `POST /upload`).
- `config.py` — Env-based settings via `python-dotenv` (`AI_PROVIDER`, `DEFAULT_MODEL`, `OLLAMA_BASE_URL`, `API_HOST`, `API_PORT`, `REQUEST_TIMEOUT`, `UPLOAD_DIR`, `MAX_UPLOAD_BYTES`, and optional cloud keys).
- `ai.py` — Provider router (`ollama`, `openai`, `anthropic`, `google`, `auto` failover).
- `ollama_provider.py` — Ollama HTTP client (`list_models`, `chat`, `chat_stream`).
- `cloud_providers.py` — Optional OpenAI, Anthropic, and Google Gemini HTTP clients.
- `requirements.txt` — `fastapi`, `uvicorn`, `python-dotenv`, `requests`, `python-multipart`.
- `.env.example` — Example configuration (no secrets committed).
- `tests/` — `test_health.py`, `test_ollama_provider.py`, `test_chat.py`.

## Frontend (`frontend/`)

- `lib/main.dart` — Entrypoint wiring storage, settings, theme, API, chat, TTS, STT, and live voice services.
- `lib/app.dart` — `NexusApp` widget with `MultiProvider` and dynamic LTR/RTL `Directionality`.
- `lib/core/` — `l10n/` (`app_strings.dart`), `models/` (`conversation.dart`), `settings/` (`settings_provider.dart`), `services/`, and `theme/`.
- `lib/features/chat/` — `providers/`, `screens/` (`chat_home_screen.dart`), `widgets/`.
- `lib/features/settings/` — `screens/settings_screen.dart`.
- `lib/shared/widgets/` — `ambient_background.dart`, `glass_container.dart`.

## Communication

Flutter `ChatApiService` <-> FastAPI REST + SSE API (`POST /chat/stream`, `POST /chat`, `POST /upload`, `GET /models`, `GET /health`).

## Data & Security

- Conversations and settings are persisted locally in Flutter `SharedPreferences`. The backend does not persist chat history.
- Secrets stay in `backend/.env` (gitignored). No API keys are stored in Flutter code.
- File uploads sanitize filenames and enforce `MAX_UPLOAD_BYTES`.
