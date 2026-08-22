Set-StrictMode -Version Latest

function New-DiagnosticResult {
    param(
        [string]$Category,
        [string]$Check,
        [string]$Value,
        [ValidateSet('Healthy','Warning','Critical','Unknown')][string]$Status,
        [string]$Evidence = '',
        [string]$Recommendation = ''
    )
    [pscustomobject]@{
        Timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
        Category = $Category
        Check = $Check
        Value = $Value
        Status = $Status
        Evidence = $Evidence
        Recommendation = $Recommendation
    }
}

function Get-DiagnosticSummary {
    param([Parameter(Mandatory)][object[]]$Results)
    [pscustomobject]@{
        OverallStatus = if (@($Results | Where-Object Status -eq 'Critical').Count -gt 0) { 'Critical' } elseif (@($Results | Where-Object Status -eq 'Warning').Count -gt 0) { 'Warning' } elseif (@($Results | Where-Object Status -eq 'Unknown').Count -gt 0) { 'Unknown' } else { 'Healthy' }
        Healthy = @($Results | Where-Object Status -eq 'Healthy').Count
        Warnings = @($Results | Where-Object Status -eq 'Warning').Count
        Critical = @($Results | Where-Object Status -eq 'Critical').Count
        Unknown = @($Results | Where-Object Status -eq 'Unknown').Count
        Total = @($Results).Count
    }
}
