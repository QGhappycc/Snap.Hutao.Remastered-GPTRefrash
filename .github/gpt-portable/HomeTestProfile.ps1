# Test input for the hosted worker. Use the old version before invoking its updater.
function New-HomeTestProfile([string]$Version, [string]$Scenario) {
    $state = @{
        'Snap::Hutao::Application::Update::LastVersion' = $Version
        'Snap::Hutao::Application::Elevation::AutoRestartAsAdmin' = $false
        'Snap::Hutao::UI::Home::Announcement::ActPreviewEnabled' = ($Scenario -eq 'Preview')
        'Snap::Hutao::UI::Home::Announcement::ActivityCalendar::Presented' = ($Scenario -ne 'Disabled')
        'Snap::Hutao::UI::Home::Card::Calendar::Presented' = $true
        'Snap::Hutao::UI::Home::Card::SignIn::Presented' = $true
        'Snap::Hutao::Globalization::Region::Announcement' = 'cn_gf01'
    }
    foreach ($card in 'Achievement','DailyNote','GachaStatistics','LaunchGame','TravelersDiary') {
        $state["Snap::Hutao::UI::Home::Card::${card}::Presented"] = $false
    }
    # Let previous excluded announcement IDs survive as inert data, as on an upgrade.
    $state['Snap::Hutao::Web::Homa::ExcludedAnnouncementIds'] = @{ '9000001'='2026-12-30T00:00:00Z' }
    return $state
}
