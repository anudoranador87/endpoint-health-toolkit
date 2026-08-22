[CmdletBinding()]
param(
    [ValidateSet('Terminal', 'Csv', 'Html')]
    [string]$OutputFormat = 'Terminal',
    [string]$OutputPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'SilentlyContinue'

function Get-Status([string]$Name, [string]$Value, [string]$Status = 'Healthy', [string]$Note = '') {
    [pscustomobject]@{ Check = $Name; Value = $Value; Status = $Status; Note = $Note }
}

$os = Get-CimInstance Win32_OperatingSystem
$computer = Get-CimInstance Win32_ComputerSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
$freeMemory = [math]::Round(($os.FreePhysicalMemory / $os.TotalVisibleMemorySize) * 100, 1)
$uptime = (Get-Date) - $os.LastBootUpTime
$results = [System.Collections.Generic.List[object]]::new()

$results.Add((Get-Status 'Hostname' $env:COMPUTERNAME))
$results.Add((Get-Status 'Operating system' ($os.Caption + ' ' + $os.Version)))
$results.Add((Get-Status 'Manufacturer / model' ($computer.Manufacturer + ' ' + $computer.Model)))
$results.Add((Get-Status 'Processor' ($cpu.Name)))
$results.Add((Get-Status 'Memory available' "$freeMemory%" $(if ($freeMemory -lt 10) { 'Critical' } elseif ($freeMemory -lt 20) { 'Warning' } else { 'Healthy' }) 'Free physical memory'))
$results.Add((Get-Status 'System uptime' ("{0} days, {1} hours" -f [math]::Floor($uptime.TotalDays), $uptime.Hours) $(if ($uptime.TotalDays -gt 30) { 'Warning' } else { 'Healthy' }) 'Time since last restart'))
foreach ($disk in $disks) {
    $free = [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 1)
    $state = if ($free -lt 10) { 'Critical' } elseif ($free -lt 20) { 'Warning' } else { 'Healthy' }
    $results.Add((Get-Status "Disk $($disk.DeviceID) free space" "$free%" $state "$([math]::Round($disk.FreeSpace / 1GB, 1)) GB free of $([math]::Round($disk.Size / 1GB, 1)) GB"))
}

function Export-Results($Rows) {
    if ($OutputFormat -eq 'Terminal') { $Rows | Format-Table -AutoSize; return }
    if (-not $OutputPath) { throw 'OutputPath is required for Csv or Html output.' }
    $directory = Split-Path -Parent $OutputPath
    if ($directory) { New-Item -ItemType Directory -Force -Path $directory | Out-Null }
    if ($OutputFormat -eq 'Csv') { $Rows | Export-Csv -NoTypeInformation -Encoding UTF8 -Path $OutputPath; return }
    $title = "Endpoint Health Report — $env:COMPUTERNAME"
    $body = ($Rows | ConvertTo-Html -Fragment | Out-String)
    @"
<html><head><meta charset='utf-8'><title>$title</title><style>body{font-family:Arial;margin:2rem;color:#17202a}table{border-collapse:collapse;width:100%}th,td{border:1px solid #d5d8dc;padding:.6rem;text-align:left}th{background:#17202a;color:white}</style></head><body><h1>$title</h1><p>Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm')</p>$body</body></html>
"@ | Set-Content -Encoding UTF8 -Path $OutputPath
}

Export-Results $results
