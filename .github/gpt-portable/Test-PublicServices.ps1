# Report only response status and public aggregate counts. A small or missing
# sample is valid. Offline behavior is also tested inside the packaged app.
$ErrorActionPreference = 'Stop'
$targets = [ordered]@{
    KiraraAbyss = 'https://homa.snapgenshin.cn/Statistics/Overview?Last=False'
    KiraraLast = 'https://homa.snapgenshin.cn/Statistics/Overview?Last=True'
    KiraraUsage = 'https://homa.snapgenshin.cn/Statistics/Avatar/UtilizationRate?Last=False'
    KiraraTeams = 'https://homa.snapgenshin.cn/Statistics/Team/Combination?Last=False'
    KiraraTheater = 'https://homa.snapgenshin.cn/RoleCombat/Statistics'
    KiraraWishes = 'https://homa.snapgenshin.cn/GachaLog/Statistics/CurrentEventStatistics'
    PaimonIndex = 'https://raw.githubusercontent.com/MadeBaruna/paimon-moe/main/src/data/banners.js'
    PaimonMirror = 'https://cdn.jsdelivr.net/gh/MadeBaruna/paimon-moe@main/src/data/banners.js'
    # Historical reference banners for the 7.3 contract test. App IDs come from the catalog.
    PaimonCharacters = 'https://api.paimon.moe/wish?banner=300110'
    PaimonWeapons = 'https://api.paimon.moe/wish?banner=400109'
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
            if ($response.IsSuccessStatusCode -and $entry.Key -in 'Overview','Theater','KiraraAbyss','KiraraLast','KiraraTheater' -and $kind -eq 'application/json') {
                $value = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult() | ConvertFrom-Json
                $summary += " code $([int]$value.retcode), period $([int]$value.data.ScheduleId), records $([int]$value.data.RecordTotal)"
                if ($entry.Key -in 'KiraraAbyss','KiraraLast','Overview') {
                    $summary += ", Abyss records $([int]$value.data.SpiralAbyssTotal)"
                }
            } elseif ($response.IsSuccessStatusCode -and $kind -eq 'application/json') {
                $value = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult() | ConvertFrom-Json
                if ($entry.Key -in 'PaimonCharacters','PaimonWeapons') {
                    $summary += " pulls $([long]$value.total.all), users $([int]$value.total.users)"
                } elseif ($entry.Key -in 'KiraraUsage','KiraraTeams') {
                    $floors = @($value.data | Where-Object { $_.Ranks.Count -or $_.Up.Count -or $_.Down.Count } | ForEach-Object { [int]$_.Floor })
                    $summary += " code $([int]$value.retcode) populated floors $($floors -join ',')"
                } elseif ($entry.Key -in 'Wishes','KiraraWishes') {
                    $items = @($value.data.AvatarEvent) + @($value.data.AvatarEvent2) + @($value.data.WeaponEvent) + @($value.data.Chronicled)
                    $summary += " code $([int]$value.retcode) pulls $([long]($items | Measure-Object -Property Count -Sum).Sum)"
                }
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
