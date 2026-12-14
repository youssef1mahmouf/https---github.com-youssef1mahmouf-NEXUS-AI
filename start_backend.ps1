$proc = Start-Process "python" -ArgumentList "F:\NEXUS-AI\backend\venv\Scripts\python.exe -m uvicorn main:app --host 127.0.0.1 --port 8001" -PassThru
Write-Host "Backend started with PID: $($proc.Id)"