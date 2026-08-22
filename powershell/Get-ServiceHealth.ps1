[CmdletBinding()]
param([string[]]$ServiceName=@('Spooler','w32time','Winmgmt','EventLog'),[ValidateSet('Terminal','Csv','Html')][string]$OutputFormat='Terminal',[string]$OutputPath)
Set-StrictMode -Version Latest
$ErrorActionPreference='SilentlyContinue'
$rows=foreach($name in $ServiceName){$service=Get-Service -Name $name;if($null -eq $service){[pscustomobject]@{Check="Service $name";Value='Not found';Status='Unknown';Note='Service is not installed'};continue};$status=if($service.Status -eq 'Running'){'Healthy'}else{'Warning'};[pscustomobject]@{Check="Service $name";Value=$service.Status;Status=$status;Note="Startup type: $service.StartType"}}
if($OutputFormat -eq 'Terminal'){$rows|Format-Table -AutoSize;exit};if(-not $OutputPath){throw 'OutputPath is required.'};$dir=Split-Path -Parent $OutputPath;if($dir){New-Item -ItemType Directory -Force -Path $dir|Out-Null};if($OutputFormat -eq 'Csv'){$rows|Export-Csv -NoTypeInformation -Encoding UTF8 -Path $OutputPath;exit};$rows|ConvertTo-Html -Title 'Windows Service Health'|Set-Content -Encoding UTF8 -Path $OutputPath
