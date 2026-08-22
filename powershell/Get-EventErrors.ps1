[CmdletBinding()]
param([int]$Hours=24,[int]$Limit=50,[ValidateSet('Terminal','Csv','Html')][string]$OutputFormat='Terminal',[string]$OutputPath)
Set-StrictMode -Version Latest
$ErrorActionPreference='SilentlyContinue'
$start=(Get-Date).AddHours(-$Hours)
$rows=Get-WinEvent -FilterHashtable @{LogName=@('System','Application');Level=1,2;StartTime=$start} -MaxEvents $Limit | Select-Object TimeCreated,LogName,ProviderName,Id,LevelDisplayName,Message | ForEach-Object {[pscustomobject]@{Check='Event';Value="$($_.LogName) #$($_.Id)";Status=if($_.LevelDisplayName -eq 'Critical'){'Critical'}else{'Warning'};Note="$($_.TimeCreated) — $($_.ProviderName): $($_.Message -replace '\s+',' ' -replace '^(.{0,240}).*','$1')"}}
if(-not $rows){$rows=[pscustomobject]@{Check='Event errors';Value='None found';Status='Healthy';Note="Checked System and Application logs in the last $Hours hours"}}
if($OutputFormat -eq 'Terminal'){$rows|Format-Table -Wrap -AutoSize;exit};if(-not $OutputPath){throw 'OutputPath is required.'};$dir=Split-Path -Parent $OutputPath;if($dir){New-Item -ItemType Directory -Force -Path $dir|Out-Null};if($OutputFormat -eq 'Csv'){$rows|Export-Csv -NoTypeInformation -Encoding UTF8 -Path $OutputPath;exit};$rows|ConvertTo-Html -Title 'Recent Event Errors'|Set-Content -Encoding UTF8 -Path $OutputPath
