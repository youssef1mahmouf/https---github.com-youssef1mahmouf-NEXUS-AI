# Nexus AI — Project Guide

Reference overview for Nexus AI development. For current verified repository status and file layout, see [`NEXUS_AI_MASTER_PLAN.md`](../NEXUS_AI_MASTER_PLAN.md).

## What Nexus AI Is

Nexus AI is a cross-platform AI assistant application with a Flutter frontend and a Python (FastAPI) backend. It is local-first: a local Ollama runtime is the primary AI provider, while optional cloud providers (OpenAI, Anthropic, Google) can be configured via `backend/.env`.

## Implemented Features

- Streaming and non-streaming text chat via FastAPI (`POST /chat/stream`, `POST /chat`)
- Local Ollama model discovery and runtime switching (`GET /models`, Settings screen)
- Optional cloud providers (`openai`, `anthropic`, `google`) and `auto` failover
- Conversation history persistence (`SharedPreferences`) with create, rename, delete, resend, and edit-and-resend
- File/image/video attachment picking and upload (`POST /upload`)
- English and Arabic (`en` / `ar`) UI localization with automatic LTR/RTL directionality
- Speech-to-text dictation (`speech_to_text`), text-to-speech (`flutter_tts`), and sequential live voice loop (`RealLiveVoiceService`)
- Light, dark, and system themes

## Security and Privacy Rules

- Never expose API keys in Flutter code.
- Keep secrets in `backend/.env` (gitignored; see `backend/.env.example`).
- Validate inputs and sanitize uploaded filenames on the backend.

## Planned Future Modules

- Local SQLite persistence and optional cloud sync / user accounts
- Dedicated Math problem solving and English conversation correction modes
- Internet search / MCP tool calling and optional n8n LMS integration
