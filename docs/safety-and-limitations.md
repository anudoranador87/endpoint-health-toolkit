# Safety and limitations

## Read-only by design

The toolkit is intended for local diagnosis and evidence collection. The scripts read system information, network state, service status, disk capacity and recent event logs. They do not delete files, stop or start services, change firewall rules, reset accounts, modify DNS, or apply remediation automatically.

## Sensitive information

Reports can contain hostnames, IP addresses, usernames, software names and event messages. Only use the toolkit on systems where you have permission to collect this information. Do not commit real customer data, credentials, private IP inventories or unredacted event logs to this repository.

The files under `reports/examples/` are synthetic and sanitised examples. They are not evidence from a production environment.

## Permissions

Some Windows checks may return incomplete information when PowerShell is not running with sufficient permissions. The tools should report or tolerate unavailable data rather than attempting privilege escalation.

## Interpretation

`Healthy`, `Warning`, `Critical` and `Unknown` are indicators for a lab portfolio. They are not a diagnosis by themselves and do not replace an organisation's monitoring, security, change-management or incident-response procedures.

A technician should compare the report with the user's symptoms, collect additional evidence and verify the result after any approved remediation.
