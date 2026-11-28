# Installation and reproduction
## Prerequisites
Windows with PowerShell 7, a running Docker Linux engine and Compose, and an existing supported Splunk Enterprise installation with an authorized admin account. Tested versions are in environment-report.md. Allow room for the official Nginx/Python images and the bounded 256 MB index. Reuse the existing Splunk; do not deploy a second instance on this 8 GB laptop.

## Steps
1. Clone the repository or unpack the project. Use PowerShell in its root.
2. Run scripts/setup.ps1. This creates the log directories and starts only the named splunk-web-security Compose project. Check http://127.0.0.1:8080/healthz.
3. Run scripts/Install-SplunkLab.ps1. Enter your existing credentials in the secure prompt, not a file or command committed to Git. The installer creates/updates the dedicated app, index, source types, two monitors, macro, lookup, dashboard and eight saved searches. It refuses to adopt a monitor owned by a different app.
4. Open the Web Security Lab dashboard. Generate one normal and one security batch with unique run IDs as shown in README.
5. Wait a few seconds, then run Test-Lab.ps1 with those IDs. Review testing/evidence/assertions.json and the live dashboard.
6. Run Test-Latency.ps1 for a wall-clock visibility observation. Scheduled alerts run every five minutes with staggered offsets; allow a full cycle after the security batch, then inspect Activity > Triggered Alerts.

## Configuration choices
- Ports: Nginx is explicitly published only to 127.0.0.1:8080. Python shares its network namespace and has a hardcoded loopback target. No external target option or redirect following.
- Resources: 64 MiB and 0.25 CPU limits per lab container; one Nginx worker.
- Logs: one JSON line per access event, no health-check noise; error logs use a separate source type. Splunk monitors both files directly.
- Parsing: explicit timestamp format and line breaking; JSON fields extracted once with KV_MODE=json. No INDEXED_EXTRACTIONS duplication.
- Ingestion: do not also upload these same logs or attach another HEC/forwarder pipeline.
- Retention: seven days / 256 MB index. Local log files remain until explicitly managed.
- API: helper scripts target only https://127.0.0.1:8089 and accommodate the default local self-signed certificate. This is a loopback lab convenience; use trusted certificates for remote deployments.
- Configuration snapshots in splunk/configurations are version-controlled reference files; the REST installer is the tested installation method and derives the actual checkout path.

## Re-running and rollback
The installer was rerun successfully against the same lab objects. It updates objects in web_security_lab only. Start/stop scripts do not touch existing containers. cleanup.ps1 stops/removes this project's containers/network while retaining logs and index data.

To stop Splunk processing, disable the two project monitors and the eight DET saved searches in Splunk Settings. Deleting the lab app/index or log files is a separate destructive action: first export needed evidence and confirm the exact targets. Do not delete unrelated Splunk data.

## Source references
[Splunk file monitoring](https://help.splunk.com/en/splunk-enterprise/get-started/get-data-in/9.3/get-data-from-files-and-directories/monitor-files-and-directories-with-inputs.conf), [JSON extraction](https://help.splunk.com/en/splunk-enterprise/get-started/get-data-in/9.2/configure-indexed-field-extraction/extract-fields-from-files-with-structured-data), [Nginx logging](https://nginx.org/en/docs/http/ngx_http_log_module.html), [official image](https://hub.docker.com/_/nginx).
