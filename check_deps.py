#!/usr/bin/env python
import importlib
import os
from pathlib import Path
import sys

BACKEND_DIR = Path(__file__).resolve().parent / "backend"
os.chdir(BACKEND_DIR)
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

venv_python = BACKEND_DIR / ".venv" / "Scripts" / "python.exe"
if venv_python.exists():
    print(f"Detected venv python: {venv_python}")
print(f"Running with python: {sys.executable}")

for pkg in ("fastapi", "requests", "uvicorn", "dotenv", "multipart"):
    try:
        mod = importlib.import_module(pkg)
        ver = getattr(mod, "__version__", "installed")
        print(f"{pkg} ({ver}) - OK")
    except ImportError as exc:
        print(f"{pkg} import failed: {exc}")

try:
    from config import AI_PROVIDER, DEFAULT_MODEL, OLLAMA_BASE_URL, API_PORT

    print(
        f"config imported - AI_PROVIDER={AI_PROVIDER}, "
        f"DEFAULT_MODEL={DEFAULT_MODEL}, OLLAMA_BASE_URL={OLLAMA_BASE_URL}, API_PORT={API_PORT}"
    )
except Exception as exc:
    print(f"config import failed: {exc}")

try:
    from ai import chat, chat_stream, list_models  # noqa: F401

    print("ai module imported - OK")
except Exception as exc:
    print(f"ai module import failed: {exc}")

try:
    from ollama_provider import OllamaProvider  # noqa: F401

    print("ollama_provider module imported - OK")
except Exception as exc:
    print(f"ollama_provider import failed: {exc}")
