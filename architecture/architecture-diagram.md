# Local architecture
```mermaid
flowchart TD
  T["Python generator: fixed 127.0.0.1:8080, max 5 req/s"] --> N["Nginx container: 64 MiB"]
  B["Browser: localhost:8080"] --> N
  N --> L["Windows bind-mounted access.log + error.log"]
  L --> M["Existing Windows Splunk: direct file monitor"]
  M --> I["web_security index"]
  I --> S["SPL detections"]
  S --> D["SOC dashboard + alerts"]
  D --> R["Evidence-based incident reports"]
```

The temporary Python container shares Nginx's network namespace, so its fixed loopback target reaches only the demonstration server. It has no configurable external URL and does not follow redirects. Nginx logs the actual peer IP, never an untrusted X-Forwarded-For value. Lab labels are client-supplied metadata used for validation, not detection criteria.

Direct file monitoring avoids an extra forwarder and HEC token on this single laptop. Windows Splunk must be able to read the bind-mounted log directory. Do not configure another ingestion method for these same files.
