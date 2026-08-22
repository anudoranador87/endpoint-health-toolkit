[CmdletBinding()]
param(
    [ValidateSet('Terminal', 'Csv', 'Html')]
    [string]$OutputFormat = 'Terminal',
    [string]$OutputPath,
    [string]$ConfigPath = "$PSScriptRoot\..\config\thresholds.json",
    [string]$PingTarget = '8.8.8.8',
    [string]$DnsTarget = 'www.microsoft.com'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'SilentlyContinue'
. "$PSScriptRoot\Diagnostic.Common.ps1"

function Add-Check([string]$Category, [string]$Check, [string]$Value, [string]$Status, [string]$Evidence, [string]$Recommendation) {
    New-DiagnosticResult -Category $Category -Check $Check -Value $Value -Status $Status -Evidence $Evidence -Recommendation $Recommendation
}

$config = if (Test-Path $ConfigPath) { Get-Content $ConfigPath -Raw | ConvertFrom-Json } else { $null }
$diskWarning = if ($config) { $config.disk.warningFreePercent } else { 20 }
$diskCritical = if ($config) { $config.disk.criticalFreePercent } else { 10 }
$memoryWarning = if ($config) { $config.memory.warningFreePercent } else { 20 }
$memoryCritical = if ($config) { $config.memory.criticalFreePercent } else { 10 }
$uptimeWarning = if ($config) { $config.uptime.warningDays } else { 30 }

$rows = [System.Collections.Generic.List[object]]::new()
$os = Get-CimInstance Win32_OperatingSystem
$uptime = (Get-Date) - $os.LastBootUpTime
$memoryFree = [math]::Round(($os.FreePhysicalMemory / $os.TotalVisibleMemorySize) * 100, 1)
$memoryStatus = if ($memoryFree -lt $memoryCritical) { 'Critical' } elseif ($memoryFree -lt $memoryWarning) { 'Warning' } else { 'Healthy' }
$uptimeStatus = if ($uptime.TotalDays -gt $uptimeWarning) { 'Warning' } else { 'Healthy' }

$rows.Add((Add-Check 'System' 'Operating system' "$($os.Caption) $($os.Version)" 'Healthy' "Hostname: $env:COMPUTERNAME" 'No immediate action'))
$rows.Add((Add-Check 'System' 'Memory available' "$memoryFree%" $memoryStatus 'Free physical memory' 'Investigate memory pressure if symptoms persist'))
$rows.Add((Add-Check 'System' 'System uptime' ("{0} days, {1} hours" -f [math]::Floor($uptime.TotalDays), $uptime.Hours) $uptimeStatus 'Time since last restart' 'Consider an approved restart during a maintenance window'))

foreach ($disk in (Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3")) {
    $free = [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 1)
    $status = if ($free -lt $diskCritical) { 'Critical' } elseif ($free -lt $diskWarning) { 'Warning' } else { 'Healthy' }
    $rows.Add((Add-Check 'Storage' "Disk $($disk.DeviceID) free space" "$free%" $status "$([math]::Round($disk.FreeSpace / 1GB, 1)) GB free" 'Review disk usage according to policy'))
}

$adapters = Get-NetAdapter | Where-Object Status -eq 'Up'
$rows.Add((Add-Check 'Network' 'Active adapters' $adapters.Count $(if ($adapters.Count -eq 0) { 'Critical' } else { 'Healthy' }) 'Adapters reported as Up' 'Check physical or virtual connectivity'))
$pingOk = Test-Connection -ComputerName $PingTarget -Count 1 -Quiet
$rows.Add((Add-Check 'Network' "Reachability: $PingTarget" $(if ($pingOk) { 'Reachable' } else { 'No response' }) $(if ($pingOk) { 'Healthy' } else { 'Warning' }) 'ICMP connectivity test' 'Compare with gateway and internal targets'))
$dnsOk = Resolve-DnsName $DnsTarget -ErrorAction SilentlyContinue
$rows.Add((Add-Check 'Network' "DNS resolution: $DnsTarget" $(if ($dnsOk) { 'Successful' } else { 'Failed' }) $(if ($dnsOk) { 'Healthy' } else { 'Critical' }) 'Name resolution test' 'Check DNS configuration and resolver reachability'))

foreach ($serviceName in @('Spooler', 'w32time', 'Winmgmt', 'EventLog')) {
    $service = Get-Service -Name $serviceName
    if ($service) {
        $status = if ($service.Status -eq 'Running') { 'Healthy' } else { 'Warning' }
        $rows.Add((Add-Check 'Services' $serviceName $service.Status $status "Startup type: $($service.StartType)" 'Investigate before changing service state'))
    } else {
        $rows.Add((Add-Check 'Services' $serviceName 'Not found' 'Unknown' 'Service is not installed' 'Confirm whether the service is expected'))
    }
}

$eventHours = if ($config) { $config.events.lookbackHours } else { 24 }
$eventLimit = if ($config) { $config.events.maximumResults } else { 50 }
$eventCount = @(Get-WinEvent -FilterHashtable @{ LogName = @('System', 'Application'); Level = 1, 2; StartTime = (Get-Date).AddHours(-$eventHours) } -MaxEvents $eventLimit).Count
$eventStatus = if ($eventCount -gt 10) { 'Warning' } else { 'Healthy' }
$rows.Add((Add-Check 'Events' 'Recent critical/error events' $eventCount $eventStatus "System and Application logs; last $eventHours hours" 'Review event details and correlate with the user report'))

$summary = Get-DiagnosticSummary -Results @($rows)

function Export-Report($ReportRows, $ReportSummary) {
    if ($OutputFormat -eq 'Terminal') {
        Write-Output "Endpoint Health Summary — $env:COMPUTERNAME"
        Write-Output "Overall: $($ReportSummary.OverallStatus) | Healthy: $($ReportSummary.Healthy) | Warning: $($ReportSummary.Warnings) | Critical: $($ReportSummary.Critical) | Unknown: $($ReportSummary.Unknown) | Total: $($ReportSummary.Total)"
        Write-Output ''
        $ReportRows | Format-Table Category, Check, Value, Status, Recommendation -Wrap -AutoSize
        return
    }
    if (-not $OutputPath) { throw 'OutputPath is required for Csv or Html output.' }
    $directory = Split-Path -Parent $OutputPath
    if ($directory) { New-Item -ItemType Directory -Force -Path $directory | Out-Null }
    if ($OutputFormat -eq 'Csv') { $ReportRows | Export-Csv -NoTypeInformation -Encoding UTF8 -Path $OutputPath; return }
    $safeRows = $ReportRows | ConvertTo-Html -Fragment -Property Timestamp, Category, Check, Value, Status, Evidence, Recommendation
    @"
<!doctype html><html lang='en'><head><meta charset='utf-8'><title>Endpoint Health Report</title><style>body{font-family:Arial;margin:2rem;color:#17202a}table{border-collapse:collapse;width:100%}th,td{border:1px solid #d5d8dc;padding:.6rem;text-align:left;vertical-align:top}th{background:#17202a;color:#fff}.summary{padding:1rem;background:#f6f8fa;border-left:4px solid #1f6feb;line-height:1.8}</style></head><body><h1>Endpoint Health Report</h1><div class='summary'><strong>Endpoint:</strong> $env:COMPUTERNAME<br><strong>Generated:</strong> $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')<br><strong>Overall status:</strong> $($ReportSummary.OverallStatus)<br><strong>Healthy:</strong> $($ReportSummary.Healthy) · <strong>Warning:</strong> $($ReportSummary.Warnings) · <strong>Critical:</strong> $($ReportSummary.Critical) · <strong>Unknown:</strong> $($ReportSummary.Unknown)</div>$safeRows</body></html>
"@ | Set-Content -Encoding UTF8 -Path $OutputPath
}

Export-Report @($rows) $summary
