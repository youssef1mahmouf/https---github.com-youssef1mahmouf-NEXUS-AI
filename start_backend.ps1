$ErrorActionPreference = "Stop"
$backendDir = Join-Path $PSScriptRoot "backend"
$venvPython = Join-Path $backendDir ".venv\Scripts\python.exe"
$pythonExe = if (Test-Path $venvPython) { $venvPython } else { "python" }

$proc = Start-Process -FilePath $pythonExe `
    -ArgumentList "-m", "uvicorn", "main:app", "--host", "127.0.0.1", "--port", "8001" `
    -WorkingDirectory $backendDir `
    -PassThru

Write-Host "Backend started with PID: $($proc.Id) using $pythonExe"
