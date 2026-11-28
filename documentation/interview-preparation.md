# Resume and interview preparation

## Project title
**Splunk Web Server Attack Detection and SOC Monitoring Lab**

## Four evidence-based resume bullets
- Built a local Docker/Nginx monitoring lab with persistent JSON logs and automated ingestion into Splunk Enterprise.
- Implemented 20 documented SPL queries and eight detection rules for scanning, injection indicators, denied access, sensitive-file probes, request frequency and scanner-like user agents.
- Validated a 75-request synthetic fixture, zero detection matches on a separate 12-request normal baseline, unique request IDs and correct timestamp parsing; confirmed all eight scheduled alerts fired.
- Created an interactive SOC dashboard, synthetic lookup enrichment and three evidence-based incident reports, with reproducible PowerShell setup and testing scripts.

Use these only after reviewing the implementation and being able to explain and reproduce it yourself. This is a personal lab, not professional production SOC experience.

## 60-second introduction
I built a local Splunk lab to understand how web requests become security investigation evidence. Nginx runs in Docker and writes structured JSON logs to a persistent Windows folder. My installed Splunk monitors those files into a dedicated index. I created twenty SPL queries and eight rules covering patterns such as directory scanning, SQL-like strings, traversal, denied access and unusual request frequency. I generated harmless synthetic traffic against localhost and compared the results with expected outcomes, including a normal baseline and threshold tests. The dashboard supports filtering and investigation, and all eight scheduled alerts fired during testing. The main lesson was that a suspicious request or HTTP 200 response does not prove compromise; an analyst needs context and additional evidence.

## Five-minute technical explanation
Start with the problem and scope. This project is an isolated learning environment for the SOC workflow: collect, normalize, detect, validate, investigate and document. It is not a vulnerable application exploitation exercise. All generators target a fixed loopback endpoint, use finite request counts and delays, and do not follow redirects.

Describe the deployment. The Nginx service is defined in Docker Compose with a localhost-only published port, a single worker, a health check and a sixty-four-mebibyte memory limit. Static Home, About, Login and Contact pages provide normal routes. The Admin route deliberately returns a 401 for a controlled test. Bind mounts preserve access and error logs outside the container. A restart test confirmed that the log lines remained present. The optional Python container reuses an existing image and shares Nginx's network namespace, so localhost means the lab server inside that namespace.

Explain collection and parsing. The access log is one JSON object per request, containing timestamp, peer IP, method, raw URI, status, response bytes, user-agent, request duration and a server-generated request ID. Client-supplied run and scenario labels let us compare observations with test expectations, but the detection logic does not rely on those labels. Windows Splunk directly monitors the two files, avoiding an extra forwarder. The dedicated index separates the lab from internal data and has explicit retention limits. JSON extraction runs once at search time, and the timestamp format includes its timezone.

Walk through detection. A shared SPL macro decodes URI strings and computes rolling per-source thresholds. Directory scanning requires five distinct missing URLs in five minutes, while repeated unauthorized access counts 401 and 403 responses. A separate sixty-second counter handles frequency. SQL, XSS, traversal, sensitive-file and user-agent rules inspect specific indicators. These signatures are deliberately limited and documented. The rule output summarizes evidence by source, and the dashboard shows both unique suspicious requests and request/category match counts, because one request can match more than one rule.

Explain validation. The initial fixture contains twelve normal requests and sixty-three security-test requests. I checked expected totals and response distributions, all twenty queries, eight detection categories, and a normal baseline with no matches. Boundary tests tested counts immediately below the three rolling thresholds, plus positive tests for isolated scanning, denied access and high-rate scenarios. Comparing event totals with distinct request IDs checked duplicates. Comparing parsed raw timestamps with _time checked time handling. Index latency and observed search visibility are reported separately because polling overhead is not ingestion time.

Discuss alerting and investigation. Eight scheduled searches run at staggered offsets and record local alerts without sending messages externally. The scheduler and triggered-alert records confirmed each fired. The current trial supports this, but the documentation includes a manual workflow for Free licensing. Three investigations cover SQL-like requests, directory scanning and multi-category activity. Each report separates event facts, detection results, impact evidence and recommendations. The synthetic lookup is a teaching join, not a malicious-IP source.

Finish with limitations and learning. Source diversity is limited to a local environment, request bodies and endpoint activity are absent, timestamps have second precision, and production thresholds would need representative baselines. Scheduled window boundaries, suppression and duplicate alert prevention need more work for production. The useful outcome is an explainable pipeline with observable feedback at every step, not a claim that every attack can be detected.

## 25 project-based questions and answers
### 1. What problem does this project solve?
It collects local web-server activity and turns suspicious request patterns into explainable SOC investigation leads.

### 2. Explain the architecture.
A bounded Python generator sends requests to Nginx. Persistent JSON logs are monitored by Windows Splunk, searched with SPL, and presented in a dashboard and local alerts.

### 3. Why direct file monitoring?
Splunk and the logs are on the same laptop. Direct monitoring avoids another forwarder process and extra HEC credentials.

### 4. When would you use a Universal Forwarder?
When logs originate on another host and need a supported forwarding pipeline to the indexer.

### 5. What is an index?
A logical storage and search boundary. This lab uses web_security with bounded size and retention.

### 6. What is a source type?
It tells Splunk how to parse and interpret an event format. Access JSON and Nginx error text have separate source types.

### 7. How did you normalize fields?
Nginx writes named JSON properties; KV_MODE=json extracts them at search time. Explicit time parsing sets _time.

### 8. How did you check timestamps?
I extracted the raw ISO timestamp, parsed it with the configured format and compared it with _time; the tested difference was zero.

### 9. How do you detect scanning?
Count distinct 404 URLs per source over five minutes; flag current 404 requests after at least five distinct paths.

### 10. Why not count every 404 as an attack?
One missing page can be a typo or broken link. Repetition, diversity and context make the lead more useful.

### 11. How does SQL detection work?
It checks decoded URI strings for a small set of SQL-like patterns. It does not inspect database execution or prove exploitation.

### 12. Does HTTP 200 prove a successful SQL injection?
No. Here a static page returned 200 while ignoring the query string. Impact requires additional evidence.

### 13. How did you test XSS safely?
I sent encoded marker strings to a static page that does not reflect or execute them, then checked the logged indicators.

### 14. How did you handle URL encoding?
The detection macro applies two URL-decode passes. Additional layers and other encodings remain documented gaps.

### 15. Are repeated 401s proof of brute force?
No. This lab has no password validation backend. The rule identifies repeated denied responses, not confirmed credential guessing.

### 16. How does the rate rule work?
A rolling sixty-second per-source counter flags requests at or above thirty. It is a lab threshold, not a production DoS detector.

### 17. Why can a normal URL appear in an alert?
A rate rule considers frequency rather than URL content. Context across requests can matter more than a single path.

### 18. How did you test false positives?
A separate twelve-request normal fixture produced zero matches; below-threshold samples also produced no threshold detections. That is limited coverage, not a universal false-positive rate.

### 19. How did you detect duplicates?
I compared total access-event counts with distinct Nginx request IDs, including after a container restart.

### 20. What latency did you measure?
Initial security events had zero-to-three-second index latency. A separate probe was visible after 3.93 seconds including polling/search overhead. These are small local observations.

### 21. How are alerts configured?
Eight staggered five-minute scheduled searches, nonzero-result triggers, per-source five-minute suppression, and local tracking only.

### 22. What happens when the trial expires?
Scheduled alerts stop under the documented Free limitations. Manual SPL and the dashboard provide a learning workflow; the license must be checked.

### 23. Is the lookup real threat intelligence?
No. It is explicitly synthetic. The loopback match demonstrates a join, and documentation-range addresses are not asserted to be malicious.

### 24. How did you protect secrets?
Credentials were kept outside project files and passed in memory to the local API. Live logs and raw API evidence are ignored by Git; only reviewed synthetic examples are packaged.

### 25. What would you improve before production?
Use representative traffic, tune thresholds, validate more evasion/negative cases, add application and endpoint logs, improve alert windowing and log rotation, and use trusted TLS and appropriately scoped access.

## Practical troubleshooting questions
- **The web page works but Splunk has no events. What next?** Check log growth, monitor path, service access, disabled/index/source-type settings and time range in that order.
- **All events have the same IP. Is parsing broken?** Compare the raw transport peer and Docker topology. A local shared network namespace naturally yields loopback; do not invent external sources.
- **A rule matched yesterday but not now. Why?** The operational query covers five minutes. Search the recorded historical window and check retention.
- **The dashboard and an isolated test differ. Why?** Compare exact scope and rolling-window contributors before assuming a defect.
- **The trial ended and alerts disappeared. What do you do?** Verify the active license and use the documented manual search workflow; do not claim alerting still works.

## Architecture-based questions
- **Where could logs be lost?** Application logging, filesystem persistence, file access, monitoring, parsing or retention; inspect each boundary with a known request ID.
- **What changes for multiple hosts?** Forwarders or a deliberately managed HEC pipeline, trusted transport, source identity, time synchronization and central capacity planning.
- **How would you avoid duplicate ingestion?** One collection path per source, stable monitor identities and independent request/event identifiers where possible.
- **What does container restart prove?** The tested bind-mounted logs survived that restart; it does not prove backup, disaster recovery or indefinite retention.

## LinkedIn draft — not posted
I built a local Splunk Web Server Attack Detection and SOC Monitoring Lab using Docker, Nginx, Python and PowerShell. It includes automated log ingestion, twenty SPL queries, eight detection rules, an interactive dashboard and three documented investigations. I tested it with harmless synthetic localhost traffic, normal-traffic controls and threshold checks, and verified all eight local alerts fired. A key lesson: suspicious HTTP indicators need investigation and do not automatically prove compromise. Next I plan to expand negative testing and source diversity. This is a personal learning project.
