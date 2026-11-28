$ErrorActionPreference = 'Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    New-Item -ItemType Directory -Force logs,testing/evidence | Out-Null
    docker compose config --quiet
    if ($LASTEXITCODE) { throw 'Compose validation failed' }
    docker compose up -d --wait web
    if ($LASTEXITCODE) { throw 'Nginx startup failed' }
    Invoke-WebRequest 'http://127.0.0.1:8080/healthz' | Select-Object StatusCode,Content
} finally { Pop-Location }
