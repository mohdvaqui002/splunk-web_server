param([pscredential]$Credential=(Get-Credential -Message 'Local Splunk account'))
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$run='latency-'+[guid]::NewGuid().ToString('N')
$auth=@{Authorization='Basic '+[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($Credential.UserName+':'+$Credential.GetNetworkCredential().Password))}
try {
    $started=[datetimeoffset]::UtcNow
    $watch=[Diagnostics.Stopwatch]::StartNew()
    $response=Invoke-WebRequest 'http://127.0.0.1:8080/about' -Headers @{'X-Lab-Run'=$run;'X-Lab-Scenario'='latency';'X-Lab-Synthetic'='true'} -TimeoutSec 5
    if ($response.Headers['X-Lab-Server'] -ne 'splunk-web-security') { throw 'Unexpected local server' }
    $found=$false
    while ($watch.Elapsed.TotalSeconds -lt 45) {
        $result=Invoke-RestMethod 'https://127.0.0.1:8089/servicesNS/nobody/web_security_lab/search/jobs?output_mode=json&count=0' -Method Post -Headers $auth -SkipCertificateCheck -Body @{search=('search index=web_security sourcetype="web_security:nginx:json" earliest=-5m lab_run="'+$run+'" | stats count');exec_mode='oneshot'} -TimeoutSec 10
        if ([int]$result.results[0].count -eq 1) { $found=$true; break }
        Start-Sleep -Seconds 1
    }
    $watch.Stop()
    $evidence=@{run=$run;request_started_utc=$started.ToString('o');visible_in_search=$found;observed_seconds=$watch.Elapsed.TotalSeconds;note='Wall-clock observation includes HTTP time, ingestion, polling and search execution; not a pure ingestion metric.'}
    $evidence | ConvertTo-Json | Tee-Object -FilePath (Join-Path $root 'testing/evidence/search-visibility-latency.json')
    if (-not $found) { throw 'Request did not appear within the observation limit' }
} finally { $auth.Clear() }
