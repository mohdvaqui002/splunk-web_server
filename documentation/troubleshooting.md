# Troubleshooting
| Symptom | Check / correction |
|---|---|
| Docker permission denied from an automation sandbox | Verify outside that sandbox with authorized Docker access; it does not mean Docker is broken |
| Docker daemon unavailable | Open Docker Desktop and wait for the Linux engine; run docker version |
| Port 8080 in use | Inspect Get-NetTCPConnection -LocalPort 8080; do not stop an unknown service |
| Container unhealthy | Run docker compose logs web and docker compose exec -T web nginx -t |
| HTTP 401 on /admin | Expected demonstration response, not a real login failure |
| Python absent on Windows | Use docker compose run --rm traffic; no host install needed |
| Empty index | Confirm the local log grows, monitor path/index/source type, Windows service read access and search time range |
| Access to Splunk Program Files denied | Use the tested authenticated REST installer; do not loosen filesystem ACLs |
| JSON fields missing | Check sourcetype and KV_MODE=json; run spath against _raw |
| Time appears shifted | Raw logs use UTC; Splunk UI uses local timezone. Compare _time with strptime of the raw timestamp |
| duplicate fields/events | Avoid simultaneous indexed JSON/search-time extraction, duplicate monitors and manual reuploads |
| Macro not found | Use the Web Security Lab app context |
| Dashboard numbers differ from isolated validation | Dashboard includes all selected runs and cross-request rolling counts; narrow time/source/category and compare identical scope |
| No recent detections | Operational rules search five minutes; use historical bounds for saved test data |
| Alerts no longer run | Check active license; trial expiration disables scheduled alerts. Use the documented manual workflow |
| Empty list from a test | Allow ingestion time and use the correct unique run ID; do not mark it passed |
| RAM pressure | Stop the optional traffic container after its finite run; keep the one-worker Nginx design; inspect other apps before changing them |

Commands: docker compose ps; docker compose logs --tail 50 web; Get-Content ./logs/access.log -Tail 5. Avoid pasting raw personal logs or credentials into GitHub.
