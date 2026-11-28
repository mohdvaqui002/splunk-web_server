# Detection and investigation guide
Start with a question: which requests need explanation? Use the dashboard to select a time range, source and category, then inspect the raw records. A match is a lead, not a conclusion.

The shared macro URL-decodes URI strings twice, sorts by event time and computes per-source rolling counts. Scanning flags only current 404 events after five distinct missing URLs; denied-access flags only current 401/403 events after five denials. The rate flag applies to each request at or above thirty within sixty seconds. Per-event signatures match immediately.

A detector summary counts events at/after its threshold, not all contributing events. The six isolated scanning requests produce two flagged events. The six isolated denials also produce two; the thirty-five-request rate test produces six. Window boundaries and second-resolution timestamps can change which tied event is displayed first.

The live dashboard uses all selected events; isolated tests constrain lab_run or lab_scenario before the macro to measure controlled expectations. Those labels are not part of detection logic. Correlated live traffic can therefore produce a different rate count from an isolated test.

## Workflow
1. Validate the raw request and parsing.
2. Compare source, time, path, response and user-agent with authorized tests.
3. Build a timeline across related events.
4. Separate observed behavior from assumed intent.
5. Seek application, authentication or endpoint evidence for impact.
6. Classify and record the reasoning. Synthetic expected matches are true positives for the test pattern and benign authorized activity.
7. Close the lab investigation; propose mitigation appropriate to a real affected application without claiming it was needed here.

Normal negative control: twelve ordinary requests to four static routes must produce no matches in isolation. Boundary tests ensure scanning/denials below five and rate below thirty do not match.

See the individual rule .md files and classification.md for thresholds, caveats and mappings.
