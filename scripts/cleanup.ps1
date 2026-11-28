# Stops only this Compose project. Preserves logs, evidence and Splunk configuration.
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    docker compose down
    if ($LASTEXITCODE) { throw 'Compose cleanup failed' }
} finally { Pop-Location }
