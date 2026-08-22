[CmdletBinding()]
param([double]$WarningPercent=20,[double]$CriticalPercent=10,[ValidateSet('Terminal','Csv','Html')][string]$OutputFormat='Terminal',[string]$OutputPath)
Set-StrictMode -Version Latest
$ErrorActionPreference='SilentlyContinue'
$rows=foreach($disk in (Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3")){$free=[math]::Round(($disk.FreeSpace/$disk.Size)*100,1);$status=if($free -lt $CriticalPercent){'Critical'}elseif($free -lt $WarningPercent){'Warning'}else{'Healthy'};[pscustomobject]@{Check="Disk $($disk.DeviceID) free space";Value="$free%";Status=$status;Note="$([math]::Round($disk.FreeSpace/1GB,1)) GB free of $([math]::Round($disk.Size/1GB,1)) GB"}}
if($OutputFormat -eq 'Terminal'){$rows|Format-Table -AutoSize;exit};if(-not $OutputPath){throw 'OutputPath is required.'};$dir=Split-Path -Parent $OutputPath;if($dir){New-Item -ItemType Directory -Force -Path $dir|Out-Null};if($OutputFormat -eq 'Csv'){$rows|Export-Csv -NoTypeInformation -Encoding UTF8 -Path $OutputPath;exit};$rows|ConvertTo-Html -Title 'Disk Space Report'|Set-Content -Encoding UTF8 -Path $OutputPath
