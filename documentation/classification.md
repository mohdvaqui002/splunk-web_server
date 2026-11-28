# Contextual security classification
Mappings describe what a signature might indicate in a real investigation, not techniques proven to have occurred in this synthetic lab.

| Detection | MITRE ATT&CK context | OWASP Top 10:2025 context |
|---|---|---|
| DET-001 | T1595.003 Wordlist Scanning, if deliberate path enumeration is confirmed | No direct vulnerability demonstrated |
| DET-002 | Possible T1190 attempt only if an actual vulnerable public-facing application is targeted; not confirmed here | A05 Injection indicators |
| DET-003 | No automatic ATT&CK mapping from a URL string alone | A05 Injection (XSS indicators) |
| DET-004 | Possible T1190 attempt, subject to target/context evidence | A01 Broken Access Control if traversal actually bypasses restrictions; not demonstrated |
| DET-005 | No automatic T1110/Brute Force mapping: these are response codes, not verified password attempts | A07 Authentication Failures is investigation context only; a denial can mean controls worked |
| DET-006 | T1595.003 or T1595.002 when reconnaissance intent is supported | A02 Security Misconfiguration if a sensitive file is exposed; not demonstrated |
| DET-007 | No DoS mapping without evidence of availability impact | No direct category from request rate alone |
| DET-008 | Possible T1595.002 if scanning is corroborated | No direct category from user-agent alone |

Sources: [MITRE wordlist scanning](https://attack.mitre.org/techniques/T1595/003/), [vulnerability scanning](https://attack.mitre.org/techniques/T1595/002/), [T1190](https://attack.mitre.org/techniques/T1190/), [OWASP 2025](https://top10.owasp.org/2025/).
