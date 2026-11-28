param(
    [Parameter(Mandatory)][string]$SecurityRun,
    [Parameter(Mandatory)][string]$NormalRun,
    [pscredential]$Credential=(Get-Credential -Message 'Local Splunk account')
)
$ErrorActionPreference='Stop'
if ($SecurityRun -notmatch '^[a-zA-Z0-9_-]+$' -or $NormalRun -notmatch '^[a-zA-Z0-9_-]+$') { throw 'Invalid run ID' }
$root=Split-Path $PSScriptRoot -Parent
$evidence=Join-Path $root 'testing/evidence'
New-Item -ItemType Directory -Force $evidence | Out-Null
$auth=@{Authorization='Basic '+[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($Credential.UserName+':'+$Credential.GetNetworkCredential().Password))}
$checks=[Collections.Generic.List[object]]::new()
function Search-Lab([string]$Search,[string]$EvidenceName) {
    $result=Invoke-RestMethod 'https://127.0.0.1:8089/servicesNS/nobody/web_security_lab/search/jobs?output_mode=json&count=0' -Method Post -Headers $auth -SkipCertificateCheck -Body @{search=$Search;exec_mode='oneshot';count='0'} -TimeoutSec 90
    $result | ConvertTo-Json -Depth 40 | Set-Content (Join-Path $evidence "$EvidenceName.json") -Encoding utf8
    if (@($result.messages | Where-Object type -eq 'ERROR').Count) { throw "Search error: $EvidenceName" }
    return ,@($result.results)
}
function Check([string]$Id,[bool]$Passed,[string]$Detail) {
    $checks.Add([pscustomobject]@{id=$Id;passed=$Passed;detail=$Detail})
    Write-Output "$Id : $Passed : $Detail"
}
try {
    $base='index=web_security sourcetype="web_security:nginx:json"'
    $bounds=Search-Lab ("search "+$base+' earliest=-7d lab_run="'+$SecurityRun+'" | stats min(_time) AS first max(_time) AS last count') 'run-bounds'
    if ([int]$bounds[0].count -ne 63) { throw 'Expected exactly 63 events for a full, unique security run' }
    $start=[long][double]$bounds[0].first-1
    $end=[long][double]$bounds[0].last+1
    $scope='earliest='+$start+' latest='+$end+' lab_run="'+$SecurityRun+'"'
    $queries=Get-Content (Join-Path $root 'testing/query-catalog.json') -Raw | ConvertFrom-Json
    foreach ($q in $queries) {
        $query=$q.query -replace 'earliest=-\d+m latest=now',$scope
        $rows=Search-Lab ('search '+$query) $q.id
        $valid=$rows.Count -gt 0
        switch ($q.id) {
            'Q01' {$valid=[int]$rows[0].total_requests -eq 63}
            'Q02' {$valid=[int]$rows[0].successful_requests -eq 42}
            'Q03' {$valid=[int]$rows[0].failed_requests -eq 21}
            'Q04' {$valid=($rows | Measure-Object count -Sum).Sum -eq 63 -and $rows.Count -eq 4}
            'Q05' {$valid=[int]$rows[0].unique_sources -eq 1}
            'Q06' {$valid=[int]$rows[0].count -eq 63}
            'Q07' {$valid=($rows | Measure-Object count -Sum).Sum -eq 63}
            'Q08' {$valid=$rows[0].http_method -eq 'GET' -and [int]$rows[0].count -eq 63}
            'Q09' {$valid=($rows | Measure-Object count -Sum).Sum -eq 63 -and $rows.Count -eq 2}
            'Q10' {$valid=($rows | Measure-Object count -Sum).Sum -eq 63}
            'Q11' {$valid=[int]$rows[0].count -eq 13}
            'Q12' {$valid=$rows[0].detection_id -eq 'DET-005' -and [int]$rows[0].matched_requests -eq 4}
            'Q13' {$valid=$rows[0].detection_id -eq 'DET-001' -and [int]$rows[0].matched_requests -eq 4}
            'Q14' {$valid=[int]$rows[0].matched_requests -eq 2}
            'Q15' {$valid=[int]$rows[0].matched_requests -eq 2}
            'Q16' {$valid=[int]$rows[0].matched_requests -eq 2}
            'Q17' {$valid=[int]$rows[0].matched_requests -eq 3}
            'Q18' {$valid=[int]$rows[0].matched_requests -eq 34}
            'Q19' {$valid=[int]$rows[0].matched_requests -eq 1}
            'Q20' {$valid=[int]$rows[0].categories -eq 8}
        }
        Check $q.id $valid ("Validated "+$rows.Count+" result rows")
    }
    $normal=Search-Lab ('search '+$base+' earliest=-7d lab_run="'+$NormalRun+'" | `web_security_enrich` | stats count sum(suspicious) AS suspicious') 'normal-negative'
    Check 'NORMAL' ([int]$normal[0].count -eq 12 -and [int]$normal[0].suspicious -eq 0) '12 normal requests; no detections'
    $dupes=Search-Lab ('search '+$base+' '+$scope+' | stats count dc(request_id) AS unique_requests') 'duplicates'
    Check 'DUPLICATES' ([int]$dupes[0].count -eq [int]$dupes[0].unique_requests) 'One event per Nginx request_id'
    $timing=Search-Lab ('search '+$base+' '+$scope+' | spath input=_raw path=timestamp output=raw_timestamp | eval error=abs(_time-strptime(raw_timestamp,"%Y-%m-%dT%H:%M:%S%:z")), latency=_indextime-_time | stats max(error) AS time_error min(latency) AS min_latency max(latency) AS max_latency avg(latency) AS avg_latency') 'timing'
    Check 'TIMESTAMP' ([double]$timing[0].time_error -eq 0) ($timing[0] | ConvertTo-Json -Compress)
    foreach ($case in @(@('directory_scan','flag_scan',4,6,2),@('unauthorized','flag_denied',4,6,2),@('high_rate','flag_rate',29,35,6))) {
        $prefix='search '+$base+' '+$scope+' lab_scenario="'+$case[0]+'"'
        $negative=Search-Lab ($prefix+' | head '+$case[2]+' | `web_security_enrich` | stats sum('+$case[1]+') AS matches') ('below-'+$case[0])
        Check ('BOUNDARY-'+$case[0]) ([int]$negative[0].matches -eq 0) 'Below-threshold sample must not match'
        $positive=Search-Lab ($prefix+' | `web_security_enrich` | stats count sum('+$case[1]+') AS matches') ('isolated-'+$case[0])
        Check ('ISOLATED-'+$case[0]) ([int]$positive[0].count -eq $case[3] -and [int]$positive[0].matches -eq $case[4]) 'Isolated scenario reaches the expected rolling threshold'
    }
    $checks | ConvertTo-Json -Depth 10 | Set-Content (Join-Path $evidence 'assertions.json') -Encoding utf8
    if (@($checks | Where-Object { -not $_.passed }).Count) { throw 'Validation failed; inspect evidence/assertions.json' }
} finally { $auth.Clear() }
