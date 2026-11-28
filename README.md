# Splunk Web Server Attack Detection and SOC Monitoring Lab

A local, reproducible SOC practice project: Nginx records HTTP requests, an existing Windows Splunk instance continuously monitors the logs, and SPL rules explain suspicious patterns through a dashboard and incident investigations.

**Purpose:** learn to distinguish suspicious HTTP indicators from evidence of a successful compromise. All security traffic is harmless, bounded and explicitly labeled synthetic.

## Architecture
```mermaid
flowchart LR
  Python["Bounded Python requests"] --> Nginx["Nginx: localhost:8080"]
  Browser --> Nginx
  Nginx --> Logs["Persistent JSON access + error logs"]
  Logs --> Splunk["Windows Splunk / web_security"]
  Splunk --> Rules["8 SPL detections"]
  Rules --> Dashboard["SOC dashboard + local alerts"]
  Dashboard --> Reports["3 evidence-based investigations"]
```

## Stack and verified environment
Windows / PowerShell 7.6.9, Docker Desktop 4.96.3, Engine 29.9.2, Compose 5.6.1, Nginx 1.30.8, Python 3.12 container, Splunk Enterprise 10.6.2.5, Git. No cloud deployment, extra VM or paid subscription was added.

The current Splunk Enterprise trial permits 500 MB/day and expires **24 January 2027, 17:58 IST**. Scheduled alerts depend on that trial. [Manual fallback](documentation/alert-guide.md) is included. Existing Splunk network listeners were not changed.

## Start here
Run from PowerShell 7:
```powershell
Set-Location B:\codex_project\splunk-web_server
.\scripts\setup.ps1
.\scripts\Install-SplunkLab.ps1
```
The second command prompts for the existing local Splunk admin account; credentials remain in process memory. For a different checkout folder, the installer derives monitor paths automatically. Do not manually install inputs.conf alongside the REST installer.

Open [demo website](http://localhost:8080) and [SOC dashboard](http://127.0.0.1:8000/en-US/app/web_security_lab/web_security_dashboard).

Generate and test a fresh, uniquely named run:
```powershell
$stamp = Get-Date -Format yyyyMMddHHmmss
docker compose run --rm traffic scripts/generate_normal_traffic.py --run-id "normal-$stamp"
docker compose run --rm traffic scripts/generate_security_events.py --run-id "security-$stamp"
.\scripts\Test-Lab.ps1 -NormalRun "normal-$stamp" -SecurityRun "security-$stamp"
.\scripts\Test-Latency.ps1
```
Allow a few seconds for ingestion before validation. Do not reuse a run ID: the test expects 12 normal and 63 security requests. Python is provided by Docker; no host Python installation is needed.

## Detection use cases
| ID | Pattern |
|---|---|
| DET-001 | Five distinct 404 URLs in five minutes |
| DET-002 | SQL-like URI strings |
| DET-003 | XSS-like URI strings |
| DET-004 | Traversal-like URI strings |
| DET-005 | Five denied responses in five minutes |
| DET-006 | Sensitive-file requests |
| DET-007 | Thirty requests within sixty seconds |
| DET-008 | Scanner-like user-agent strings |

These are deliberately small lab thresholds. Eight rule files include investigation guidance, false positives and limitations. [Classification context](documentation/classification.md) avoids unsupported attack claims.

## Example SPL
Run in the Web Security Lab app so the shared macro is available:
```spl
index=web_security sourcetype="web_security:nginx:json"
| stats count BY status
```
```spl
index=web_security sourcetype="web_security:nginx:json" earliest=-5m
| `web_security_enrich`
| where flag_sql=1
| table _time src_ip uri status
```
Twenty documented queries are in spl-queries/. For historical evidence, adjust the search time bounds; the operational detection files intentionally use the latest five minutes.

## Verified results
The first fixture contains **75 requests: 12 normal and 63 security tests**. All 20 queries and eight categories matched expected results; the baseline produced zero detections. Request IDs were unique, timestamps parsed correctly, and the first 63 security events had 0–3 second index latency (mean 1.44 seconds). A separate request became visible in search after 3.93 seconds, including polling/search overhead. Logs survived a container restart. See [validation report](testing/validation-report.md) for evidence and alert status.

The dashboard uses collected events, with time, source, status and detection filters. “Detection matches” counts request/category pairs; a single request can match several rules. Synthetic lookup matches are not malicious-IP verdicts.

![SOC overview](screenshots/soc-overview.png)

## Incident investigations
- [INC-001](incident-reports/INC-001.md): SQL-like query strings; 200 responses from a static page do not prove database execution.
- [INC-002](incident-reports/INC-002.md): six nonexistent paths; observed 404s support the scanning detector test.
- [INC-003](incident-reports/INC-003.md): correlation of eight synthetic categories from the same local source.

## Limitations
Local source diversity is limited. Payload signatures are incomplete, body inspection and endpoint telemetry are absent, and rate thresholds need tuning for real workloads. Nginx timestamps have one-second precision; order within a second is not reliable. Dashboard base-search post-processing is limited to 10,000 results. Index retention is seven days or 256 MB, whichever removes old buckets first; preserve needed evidence before expiry. Raw log files are persistent but not automatically rotated; traffic generation is finite and manual.

## Documentation
[Installation](documentation/installation-guide.md) · [Detection guide](documentation/detection-guide.md) · [Troubleshooting](documentation/troubleshooting.md) · [Alerts](documentation/alert-guide.md) · [Interview preparation](documentation/interview-preparation.md) · [Progress](PROGRESS.md)

Stop this lab with `./scripts/cleanup.ps1`. It preserves logs and Splunk data. No GitHub publication is performed by any setup script.

## Future improvements
Add independent source hosts in an isolated network, richer application/authentication logs, managed log rotation, broader encoding tests, and a larger false-positive corpus. Benchmark with representative traffic before making production claims.
