# Validation report — 28 November 2026

## Scope and fixtures
Local environment: documentation/environment-report.md. No external target or exploitation.
- baseline-20261128: 12 normal requests.
- security-20261128: 63 harmless security-indicator requests.
- alerts-20261128: second 63-request batch for actual scheduled-alert validation.
- One separate latency probe. Dashboard: 139 total, 97 successful, 42 failed, 102 suspicious requests, 2 transport sources, 116 request/category matches.
- All 29 automated assertions passed (20 queries, normal baseline, duplicates, timestamp accuracy and six threshold checks).

## Scenario matrix
| Test | Expected event/detection | Observed initial-run result | Index delay | Status / evidence |
|---|---|---|---|---|
| DET-001 | 6 directory_scan requests; rule matches | 4 matching requests across full security fixture | 1-2 s | PASS; Q13, reviewed sample logs |
| DET-002 | 2 sqli requests; rule matches | 2 matching requests across full security fixture | 1-1 s | PASS; Q14, reviewed sample logs |
| DET-003 | 2 xss requests; rule matches | 2 matching requests across full security fixture | 0-0 s | PASS; Q15, reviewed sample logs |
| DET-004 | 2 traversal requests; rule matches | 2 matching requests across full security fixture | 3-3 s | PASS; Q16, reviewed sample logs |
| DET-005 | 6 unauthorized requests; rule matches | 4 matching requests across full security fixture | 1-2 s | PASS; Q12, reviewed sample logs |
| DET-006 | 3 sensitive_files requests; rule matches | 3 matching requests across full security fixture | 0-1 s | PASS; Q17, reviewed sample logs |
| DET-007 | 35 high_rate requests; rule matches | 34 matching requests across full security fixture | 0-3 s | PASS; Q18, reviewed sample logs |
| DET-008 | 1 suspicious_ua requests; rule matches | 1 matching requests across full security fixture | 0-0 s | PASS; Q19, reviewed sample logs |
| Repeated 404 | Six identical missing-page requests; Q11 >=5 | Q11 returned 13 total 404s across the fixture, including these six | 0-3 s overall | PASS; Q11 and sample logs |
| Normal | 12 requests, no detections | 12 requests, zero matches | Not separately benchmarked | PASS; NORMAL assertion |

Full-fixture threshold counts include earlier related requests from the same source. Isolated tests: six scanning events produced two flagged requests; six denials produced two; thirty-five rate requests produced six. Below-threshold samples (4, 4, 29) produced zero matches.

## Pipeline and UI checks
| Check | Result | Evidence |
|---|---|---|
| Nginx syntax and health | PASS | nginx -t; healthy Compose state; localhost binding |
| Persistent logs | PASS | 75 lines before/after lab container restart |
| Automated ingestion | PASS | 12 + 63 initial requests searchable without upload |
| Post-restart duplication | PASS | Each batch count equals distinct request_id count |
| Timestamp extraction | PASS | 63 parsed raw timestamps exactly match _time |
| Index latency | OBSERVED | 0-3 s, mean 1.44 s; integer-second precision |
| Search visibility | PASS | Separate probe visible after 3.93 s, including polling/search overhead |
| Dashboard totals | PASS | Screenshot and independent SPL: 139 / 97 / 42 / 102 / 2 / 116 |
| Category filter | PASS | DET-002 before alert batch: 2 events |
| Status filter | PASS | 404 after both batches: 26 events |
| Source filter | PASS | 127.0.0.1: 138 events, excluding host-origin latency probe |
| Time filter | PASS | Last 24 hours changed to last hour; expected 138 scoped events retained |
| Synthetic lookup | PASS | Initial security fixture: 63 demo_only loopback matches |
| Reproducible installer | PASS | Rerun updated dedicated lab objects successfully |

## Actual scheduled alerts
All eight fired through the scheduler, each with one recorded trigger. No external action was configured.

| Detection | Trigger (IST) | Delay after scenario threshold request |
|---|---|---|
| DET-001 | 2026-11-28T09:40:02.0000000+05:30 | 95.04 s |
| DET-002 | 2026-11-28T09:41:02.0000000+05:30 | 154.54 s |
| DET-003 | 2026-11-28T09:42:02.0000000+05:30 | 214 s |
| DET-004 | 2026-11-28T09:43:01.0000000+05:30 | 272.49 s |
| DET-005 | 2026-11-28T09:39:01.0000000+05:30 | 30.98 s |
| DET-006 | 2026-11-28T09:40:02.0000000+05:30 | 91.48 s |
| DET-007 | 2026-11-28T09:41:02.0000000+05:30 | 142.96 s |
| DET-008 | 2026-11-28T09:42:02.0000000+05:30 | 210.71 s |

Delays include staggered scheduling, ingestion and search execution; they are not ingestion latency. Threshold references are the corresponding scenario requests; combined-source state can become eligible earlier. Exact trigger times: alert-results.json.

## Query assertions
| Check | Passed | Detail |
|---|---|---|
| Q01 | True | Validated 1 result rows |
| Q02 | True | Validated 1 result rows |
| Q03 | True | Validated 1 result rows |
| Q04 | True | Validated 4 result rows |
| Q05 | True | Validated 1 result rows |
| Q06 | True | Validated 1 result rows |
| Q07 | True | Validated 19 result rows |
| Q08 | True | Validated 1 result rows |
| Q09 | True | Validated 2 result rows |
| Q10 | True | Validated 2 result rows |
| Q11 | True | Validated 1 result rows |
| Q12 | True | Validated 1 result rows |
| Q13 | True | Validated 1 result rows |
| Q14 | True | Validated 1 result rows |
| Q15 | True | Validated 1 result rows |
| Q16 | True | Validated 1 result rows |
| Q17 | True | Validated 1 result rows |
| Q18 | True | Validated 1 result rows |
| Q19 | True | Validated 1 result rows |
| Q20 | True | Validated 1 result rows |
| NORMAL | True | 12 normal requests; no detections |
| DUPLICATES | True | One event per Nginx request_id |
| TIMESTAMP | True | {"time_error":"0.000000","min_latency":"0","max_latency":"3","avg_latency":"1.4444444444444444"} |
| BOUNDARY-directory_scan | True | Below-threshold sample must not match |
| ISOLATED-directory_scan | True | Isolated scenario reaches the expected rolling threshold |
| BOUNDARY-unauthorized | True | Below-threshold sample must not match |
| ISOLATED-unauthorized | True | Isolated scenario reaches the expected rolling threshold |
| BOUNDARY-high_rate | True | Below-threshold sample must not match |
| ISOLATED-high_rate | True | Isolated scenario reaches the expected rolling threshold |

## Evidence and limitations
Live logs and raw REST responses remain locally in ignored folders. The repository contains reviewed synthetic JSONL, sanitized assertion/alert summaries, reports and a real dashboard screenshot. No credential is included.
Results validate this small fixture, not production detection coverage. Source diversity, signature coverage, second-resolution event order, dashboard result limits, scheduling boundaries and trial licensing are documented. No production false-positive percentage or successful compromise is claimed.

## Corrections during validation
- Restricted scan and denial flags to current matching status codes after rolling thresholds.
- Retested timechart using exact fixture bounds and complete REST results.
- Fixed PowerShell single-result array handling; all 29 checks passed afterward.
