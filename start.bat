@echo off
cd /d F:\NEXUS-AI\backend
python -m uvicorn main:app --host 127.0.0.1 --port 8001 --app-dir . 2>&1
timeout /t 5 /nobreak >nul