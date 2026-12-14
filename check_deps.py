#!/usr/bin/env python
import sys
import os

# Add backend to path
os.chdir('F:/NEXUS-AI/backend')

# Check if venv python is available
venv_python = 'F:/NEXUS-AI/backend/venv/Scripts/python.exe'
if os.path.exists(venv_python):
    print(f"Using venv python: {venv_python}")
    sys.executable = venv_python
    
# Check imports
try:
    import fastapi
    print(f"fastapi {fastapi.__version__} - OK")
except ImportError as e:
    print(f"fastapi import failed: {e}")

try:
    import requests
    print(f"requests {requests.__version__} - OK")
except ImportError as e:
    print(f"requests import failed: {e}")

try:
    import uvicorn
    print(f"uvicorn {uvicorn.__version__} - OK")
except ImportError as e:
    print(f"uvicorn import failed: {e}")

try:
    from config import AI_PROVIDER, DEFAULT_MODEL, OLLAMA_BASE_URL, API_PORT
    print(f"config imported - AI_PROVIDER={AI_PROVIDER}, DEFAULT_MODEL={DEFAULT_MODEL}, API_PORT={API_PORT}")
except Exception as e:
    print(f"config import failed: {e}")

try:
    from ai import chat, list_models
    print("ai module imported - OK")
except Exception as e:
    print(f"ai module import failed: {e}")

try:
    from ollama_provider import OllamaProvider
    print("ollama_provider module imported - OK")
except Exception as e:
    print(f"ollama_provider import failed: {e}")