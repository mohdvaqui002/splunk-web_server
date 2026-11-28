# Synthetic enrichment demonstration

This CSV is a training fixture, not live threat intelligence. 127.0.0.1 is included only so collected local events can demonstrate a real lookup join. It is not malicious. The other IPs are documentation addresses and the .invalid domains are examples, not network targets. Confidence is demo_only; do not use this data for blocking or real reputation decisions. Match on observed src_ip; domain entries are illustrative and are not treated as observed DNS traffic.

```spl
index=web_security sourcetype="web_security:nginx:json"
| lookup web_security_demo ip AS src_ip OUTPUT threat_category confidence source
| stats count BY src_ip threat_category confidence
```
