param(
    [Parameter(Mandatory)][pscredential]$Credential,
    [Parameter(Mandatory)][string]$Manifest
)
$ErrorActionPreference = 'Stop'
$headers = @{ Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($Credential.UserName + ':' + $Credential.GetNetworkCredential().Password)) }
try {
    foreach ($task in (Get-Content -LiteralPath $Manifest -Raw | ConvertFrom-Json -AsHashtable)) {
        if (-not $task.path.StartsWith('/services')) { throw 'Invalid API path' }
        $params = @{ Uri = ('https://127.0.0.1:8089' + $task.path); Headers = $headers; SkipCertificateCheck = $true; TimeoutSec = 90; Method = 'Get' }
        if ($task.method) { $params.Method = $task.method }
        if ($task.body) { $params.Body = $task.body; $params.ContentType = 'application/x-www-form-urlencoded' }
        $result = Invoke-RestMethod @params
        if ($task.save) { $result | ConvertTo-Json -Depth 50 | Set-Content -LiteralPath $task.save -Encoding utf8 }
        if ($task.fields) { $result.entry.content | Select-Object -Property $task.fields | ConvertTo-Json -Depth 20 -Compress }
        elseif ($task.results) { $result.results | ConvertTo-Json -Depth 20 -Compress }
        else { @{task=$task.label; entries=@($result.entry).Count; messages=$result.messages} | ConvertTo-Json -Depth 10 -Compress }
    }
} finally { $headers.Clear() }
