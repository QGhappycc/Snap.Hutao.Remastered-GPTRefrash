# Report only response status and public aggregate counts. A small or missing
# sample is valid. Offline behavior is also tested inside the packaged app.
$ErrorActionPreference = 'Stop'
$targets = [ordered]@{
    Overview = 'https://hutao.dakang233.com/Statistics/Overview?Last=False'
    Theater = 'https://hutao.dakang233.com/RoleCombat/Statistics?Last=False'
    Wishes = 'https://hutao.dakang233.com/GachaLog/Statistics/CurrentEventStatistics'
    Asset = 'https://static-hutao.dakang233.com/static/raw/AvatarIcon/UI_AvatarIcon_Hutao.png'
    Fallback = 'https://htserver.wdg12.work/static/raw/AvatarIcon/UI_AvatarIcon_Hutao.png'
}
$handler = [Net.Http.SocketsHttpHandler]::new()
$handler.UseCookies = $false
$handler.AllowAutoRedirect = $false
$handler.AutomaticDecompression = [Net.DecompressionMethods]::All
$handler.ConnectTimeout = [TimeSpan]::FromSeconds(4)
$client = [Net.Http.HttpClient]::new($handler)
$client.Timeout = [TimeSpan]::FromSeconds(6)
$client.MaxResponseContentBufferSize = 524288
try {
    foreach ($entry in $targets.GetEnumerator()) {
        $elapsed = [Diagnostics.Stopwatch]::StartNew()
        $response = $null
        try {
            $response = $client.GetAsync($entry.Value).GetAwaiter().GetResult()
            $kind = $response.Content.Headers.ContentType.MediaType
            $summary = "HTTP $([int]$response.StatusCode) $kind"
            if ($response.IsSuccessStatusCode -and $entry.Key -in 'Overview','Theater' -and $kind -eq 'application/json') {
                $value = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult() | ConvertFrom-Json
                $summary += " code $([int]$value.retcode), period $([int]$value.data.ScheduleId), records $([int]$value.data.RecordTotal)"
            }
        } catch {
            $reason = $_.Exception.GetBaseException()
            $summary = $reason.GetType().Name
            if ($reason -is [Net.Sockets.SocketException]) { $summary += " $($reason.SocketErrorCode)" }
        } finally {
            if ($response) { $response.Dispose() }
        }
        Write-Host "::notice::Public service $($entry.Key) $summary ($($elapsed.ElapsedMilliseconds) ms)"
    }
} finally {
    $client.Dispose()
}
