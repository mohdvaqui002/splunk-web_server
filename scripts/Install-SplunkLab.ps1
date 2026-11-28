param([pscredential]$Credential = (Get-Credential -Message 'Local Splunk admin account'), [switch]$DisableScheduledAlerts)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$auth = @{Authorization='Basic '+[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($Credential.UserName+':'+$Credential.GetNetworkCredential().Password))}
function Invoke-LocalApi([string]$Path, [hashtable]$Body) {
    $args = @{Uri="https://127.0.0.1:8089$Path";Headers=$auth;SkipCertificateCheck=$true;TimeoutSec=90}
    if ($Body) { $args.Method='Post'; $args.Body=$Body; $args.ContentType='application/x-www-form-urlencoded' }
    Invoke-RestMethod @args
}
function Set-LabObject([string]$Endpoint,[string]$Name,[hashtable]$Values) {
    $encoded=[uri]::EscapeDataString($Name)
    $exists=$false
    try { $null=Invoke-LocalApi ($Endpoint+'/'+$encoded+'?output_mode=json'); $exists=$true }
    catch { if ([int]$_.Exception.Response.StatusCode -ne 404) { throw } }
    if ($exists) { $null=Invoke-LocalApi ($Endpoint+'/'+$encoded+'?output_mode=json') $Values }
    else { $Values.name=$Name; $null=Invoke-LocalApi ($Endpoint+'?output_mode=json') $Values }
    Write-Output "Configured $Name"
}
function Read-Conf([string]$Path) {
    $sections=@{}; $current=$null
    foreach ($line in Get-Content -LiteralPath $Path) {
        if ($line -match '^\[(.+)\]$') { $current=$Matches[1]; $sections[$current]=@{} }
        elseif ($current -and $line -match '^([^#;][^=]*?)\s*=\s*(.*)$') { $sections[$current][$Matches[1].Trim()]=$Matches[2] }
    }
    return $sections
}
try {
    $ctx=(Invoke-LocalApi '/services/authentication/current-context?output_mode=json').entry.content
    if ('admin' -notin $ctx.roles) { throw 'Use an authorized local Splunk admin account for installation.' }
    Set-LabObject '/services/apps/local' 'web_security_lab' @{label='Web Security Lab';visible='1'}
    $ns='/servicesNS/nobody/web_security_lab'
    Set-LabObject "$ns/data/indexes" 'web_security' @{maxTotalDataSizeMB='256';frozenTimePeriodInSecs='604800'}
    foreach ($conf in @('props','macros','transforms')) {
        $sections=Read-Conf (Join-Path $root "splunk/configurations/$conf.conf")
        foreach ($name in $sections.Keys) { Set-LabObject "$ns/configs/conf-$conf" $name $sections[$name] }
    }
    $inputs=(Invoke-LocalApi '/services/data/inputs/monitor?output_mode=json&count=0').entry
    foreach ($pair in @(@('access.log','web_security:nginx:json'),@('error.log','web_security:nginx:error'))) {
        $file=Join-Path $root ('logs/'+$pair[0])
        $existing=@($inputs | Where-Object { $_.name -eq $file })
        if ($existing.Count -gt 0 -and ($existing[0].content.index -ne 'web_security' -or $existing[0].acl.app -ne 'web_security_lab')) { throw "Conflicting existing monitor for $file; inspect it before proceeding." }
        Set-LabObject "$ns/data/inputs/monitor" $file @{index='web_security';sourcetype=$pair[1];disabled='0'}
    }
    # Only the bundled synthetic fixture is ingested; no credentials enter SPL.
    $csv=Import-Csv (Join-Path $root 'splunk/lookups/web_security_demo.csv')
    $parts=foreach ($row in $csv) {
        $assign=foreach ($p in $row.PSObject.Properties) {
            if ($p.Value -match '["\r\n]') { throw 'Unexpected fixture character' }
            $p.Name+'="'+$p.Value+'"'
        }
        '| makeresults | eval '+($assign -join ',')+' | fields - _time'
    }
    $lookupSearch=$parts[0]
    foreach ($part in $parts[1..($parts.Count-1)]) { $lookupSearch+=' | append ['+$part+']' }
    $lookupSearch+=' | table ip domain indicator_type threat_category confidence source last_updated | outputlookup web_security_demo.csv'
    $null=Invoke-LocalApi "$ns/search/jobs?output_mode=json&count=0" @{search=$lookupSearch;exec_mode='oneshot'}
    Set-LabObject "$ns/data/ui/views" 'web_security_dashboard' @{'eai:data'=(Get-Content (Join-Path $root 'dashboards/web-security-dashboard/dashboard.xml') -Raw)}
    $groups=(Invoke-LocalApi '/services/licenser/groups?output_mode=json&count=0').entry
    $freeActive=@($groups | Where-Object { $_.content.is_active -and 'free' -in $_.content.stack_ids }).Count -gt 0
    $alerts=Read-Conf (Join-Path $root 'splunk/configurations/savedsearches.conf')
    foreach ($name in $alerts.Keys) {
        if ($freeActive -or $DisableScheduledAlerts) { $alerts[$name].is_scheduled='0' }
        Set-LabObject ('/servicesNS/'+[uri]::EscapeDataString($Credential.UserName)+'/web_security_lab/saved/searches') $name $alerts[$name]
    }
    Write-Output 'Installed. Open http://127.0.0.1:8000/en-US/app/web_security_lab/web_security_dashboard'
} finally { $auth.Clear() }
