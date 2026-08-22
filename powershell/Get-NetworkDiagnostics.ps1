[CmdletBinding()]
param([ValidateSet('Terminal','Csv','Html')][string]$OutputFormat='Terminal',[string]$OutputPath)
Set-StrictMode -Version Latest
$ErrorActionPreference='SilentlyContinue'
function Row($Check,$Value,$Status='Healthy',$Note=''){[pscustomobject]@{Check=$Check;Value=$Value;Status=$Status;Note=$Note}}
$rows=[System.Collections.Generic.List[object]]::new()
$adapters=Get-NetAdapter | Where-Object Status -eq 'Up'
$rows.Add((Row 'Active adapters' $adapters.Count $(if($adapters.Count -eq 0){'Critical'}else{'Healthy'})))
foreach($adapter in $adapters){$config=Get-NetIPConfiguration -InterfaceIndex $adapter.ifIndex;$ipv4=($config.IPv4Address.IPAddress -join ', ');$gateway=($config.IPv4DefaultGateway.NextHop -join ', ');$dns=($config.DNSServer.ServerAddresses -join ', ');$rows.Add((Row "$($adapter.Name) IPv4" $ipv4));$rows.Add((Row "$($adapter.Name) gateway" $(if($gateway){$gateway}else{'Not configured'}) $(if($gateway){'Healthy'}else{'Warning'})));$rows.Add((Row "$($adapter.Name) DNS" $(if($dns){$dns}else{'Not configured'}) $(if($dns){'Healthy'}else{'Warning'})))}
$ping=Test-Connection -ComputerName 8.8.8.8 -Count 1 -Quiet;$rows.Add((Row 'Internet reachability' $(if($ping){'Reachable'}else{'No response'}) $(if($ping){'Healthy'}else{'Critical'})))
$dnsOk=Resolve-DnsName www.microsoft.com -ErrorAction SilentlyContinue;$rows.Add((Row 'DNS resolution' $(if($dnsOk){'Successful'}else{'Failed'}) $(if($dnsOk){'Healthy'}else{'Critical'})))
if($OutputFormat -eq 'Terminal'){$rows|Format-Table -AutoSize;exit};if(-not $OutputPath){throw 'OutputPath is required.'};New-Item -ItemType Directory -Force -Path (Split-Path -Parent $OutputPath)|Out-Null;if($OutputFormat -eq 'Csv'){$rows|Export-Csv -NoTypeInformation -Encoding UTF8 -Path $OutputPath;exit};$rows|ConvertTo-Html -Title 'Network Diagnostics'|Set-Content -Encoding UTF8 -Path $OutputPath
