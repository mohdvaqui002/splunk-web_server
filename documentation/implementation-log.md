# Implementation record — 28 November 2026

## Read-only checks
- docker version; docker compose version; docker ps -a; docker images; docker info.
- Windows service, listening-port, disk and memory queries.
- HTTP request to local Splunk Web, followed by authorized local sign-in.
- GitHub contents API confirmed an empty remote; git clone created the local checkout.
- Splunk REST server/license/context/monitor reads confirmed version, active trial, admin role and existing inputs.

Direct access to the Splunk installation folder was denied by Windows. No ACL was modified. An attempt to save a Windows-encrypted credential was rejected by automatic approval review before execution; authentication was subsequently kept only in process memory. No credential file was created.

## Changes
- Created the dedicated splunk-web-security Docker Compose project, leaving the original 16 stopped containers unchanged.
- Created static demonstration pages and JSON access logging.
- Created web_security_lab app, web_security index (256 MB / seven days), two direct file monitors, source types, macro and synthetic lookup through the local REST API.
- Installed Classic XML dashboard and eight staggered locally tracked alerts.
- Created setup, idempotent Splunk installation, traffic generation, validation, latency and cleanup scripts.

## Executed project commands
~~~powershell
docker compose config --quiet
docker compose up -d --wait web
docker compose exec -T web nginx -t
docker compose run --rm traffic scripts/generate_normal_traffic.py --run-id baseline-20261128
docker compose run --rm traffic scripts/generate_security_events.py --run-id security-20261128
docker compose restart web
docker compose run --rm traffic scripts/generate_security_events.py --run-id alerts-20261128
.\scripts\Install-SplunkLab.ps1
.\scripts\Test-Lab.ps1 -SecurityRun security-20261128 -NormalRun baseline-20261128
.\scripts\Test-Latency.ps1
~~~

Credential-bearing invocation arguments are intentionally omitted. The public scripts use a secure credential prompt.

## Validation and corrections
All 29 final assertions passed. Eight scheduled alerts recorded triggers between 09:39:01 and 09:43:01 IST. Live dashboard filters and metrics were checked, and a screenshot was captured from the actual page. The final aggregate was 139 requests, including the second synthetic batch and one probe.

Corrections included limiting threshold flags to relevant current response codes, requesting complete timechart results, fixing PowerShell scalar/array handling and preserving raw UTC timestamps in incident reports.

## Tested image identities
- Nginx 1.30.8: nginx@sha256:8eb04fe3b385090e9aa02961f77398ad09b6bf33ab07f6669a5bb7acce22c0d3
- Reused Python image: python@sha256:5e2bdb1b0d542d5039cffb8181c65930093949194a65c365dfb1b0fe13a4fa5b

Compose defaults use these immutable digests. To use newer images, override the documented environment variables and rerun validation.

## Publication and rollback
No external deployment, GitHub push, email or LinkedIn post was performed. cleanup.ps1 stops only the lab containers/network, preserving logs and Splunk data. Disabling lab monitors and alerts stops processing; deleting retained evidence/indexes requires a separate deliberate cleanup decision.
