# Nexus AI — Development & Run Guide

## Prerequisites

- Flutter SDK (Dart `^3.11.5`)
- Python `3.10+`
- [Ollama](https://ollama.com) running locally on `http://127.0.0.1:11434` (with at least one pulled model, e.g. `ollama pull qwen2.5-coder:7b` or `qwen3:4b`)

## 1. Run the Backend

### Option A — Quick start (Windows PowerShell or CMD)

From the repository root (`F:\NEXUS-AI`):

```powershell
.\start_backend.ps1
```

Or using `start_backend.bat` / `start.bat` / `python run_backend.py`.

### Option B — Manual setup

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
.\.venv\Scripts\python.exe -m uvicorn main:app --reload --port 8001
```

Verify the backend is running by opening `http://127.0.0.1:8001/health` (or `http://127.0.0.1:8001/docs` for Swagger UI).

## 2. Run the Frontend (Flutter)

In a second terminal:

```powershell
cd frontend
flutter pub get
flutter run -d windows
```

(Replace `-d windows` with `-d chrome`, `-d android`, etc. as needed. On Android emulators, the default backend URL automatically uses `http://10.0.2.2:8001`, and you can change it anytime inside the app's **Settings** screen.)

### Windows Release Build

From `frontend/`:

```powershell
.\build_windows.ps1
```

## 3. Run Tests & Checks

- **Dependency sanity check**: `.\backend\.venv\Scripts\python.exe check_deps.py`
- **Backend tests**: `cd backend; .\.venv\Scripts\python.exe -m pytest -v`
- **Frontend analyzer**: `cd frontend; flutter analyze`
- **Frontend tests**: `cd frontend; flutter test`

## Git

- Remote: <https://github.com/youssef1mahmouf/NEXUS-AI.git>
- Branch: `main`
