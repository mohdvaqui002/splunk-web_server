# Environment verification — 28 November 2026
| Component | Version / observation | Status / action |
|---|---|---|
| Docker Desktop | 4.96.3 | Running; Linux engine reachable outside execution sandbox |
| Docker Engine | 29.9.2 | Ready; 16 pre-existing containers, all stopped, left unchanged |
| Docker Compose | 5.6.1 | Available |
| Splunk Enterprise | 10.6.2.5 | Splunkd running; HTTP 8000 returns 200; sign-in and REST authentication verified |
| License | Active download-trial; 500 MB/day; expires 24 January 2027 17:58 IST | Scheduled alerts verified; Free fallback documented |
| Account permissions | admin | Verified via REST |
| Python host | No registered interpreter in py launcher | Reuse existing python:3.12-slim Docker image |
| PowerShell | 7.6.9 | Available |
| Git | 2.56.0.windows.3 | Available; empty remote cloned |
| Physical memory | 7.75 GiB total; 682 MiB available at initial check | Constrain each lab container to 64 MiB, one Nginx worker |
| Disk | B: approximately 161 GiB free; C: approximately 76 GiB free | Adequate at initial check |
| Ports | 8000, 8089 already used by Splunk; 8080 available | Bind Nginx only to 127.0.0.1:8080 |
| Splunk filesystem | Direct access denied by Windows permissions | Use authenticated REST instead; no ACL changes |
| Splunk listeners | Existing 8000 and 8089 on 0.0.0.0 | Existing configuration, not created by this lab. Effective remote access depends on Windows firewall; not assessed |
| GitHub | Empty repository | Local changes only; publishing not authorized |

Credentials are excluded from repository files. Metrics are point-in-time observations.
