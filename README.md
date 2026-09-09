# Endpoint Health & Troubleshooting Toolkit

> **Read-only Windows and Linux diagnostics that turn endpoint data into clear, support-ready health reports.**

## Live Demo

Explore the reporting experience in a browser without installing PowerShell or Bash:

**[Open the Endpoint Health Dashboard →](https://anudoranador87.github.io/endpoint-health-toolkit/)**

The demo uses synthetic, sanitised endpoint data so visitors can explore Windows and Ubuntu health reports, filter findings by status and download a sample report. The real diagnostic scripts run locally in read-only mode on Windows or Linux endpoints.

| Experience | Purpose |
|---|---|
| [Live dashboard](https://anudoranador87.github.io/endpoint-health-toolkit/) | Explore the visual reporting workflow in a browser |
| PowerShell scripts | Collect live Windows endpoint data |
| Bash script | Collect live Linux endpoint data |
| [Example reports](reports/examples/) | Review generated output safely |

This portfolio project collects endpoint health signals, classifies findings and produces reports that can be attached to an IT Support ticket. It is designed to demonstrate practical troubleshooting, safe automation, evidence collection and technical communication.

The toolkit follows a simple operational loop:

```text
Collect information → Analyse signals → Report findings → Verify the next action
```

## What it demonstrates

| Capability | Evidence in this project |
|---|---|
| **Windows diagnostics** | PowerShell checks for system health, networking, services, disk space and event errors. |
| **Linux diagnostics** | Bash-based endpoint health report for Ubuntu/Linux systems. |
| **Safe automation** | Read-only collection by default; scripts do not delete files or change configuration. |
| **Support reporting** | Terminal, CSV and HTML output with `Healthy`, `Warning`, `Critical` and `Unknown` states. |
| **Troubleshooting workflow** | Findings are written so they can support investigation, escalation and verification. |

## Toolkit

| Tool | Platform | Purpose |
|---|---|---|
| [`Invoke-EndpointHealthCheck.ps1`](powershell/Invoke-EndpointHealthCheck.ps1) | Windows | Runs the core checks together and produces a unified support-ready report. |
| [`Get-SystemHealth.ps1`](powershell/Get-SystemHealth.ps1) | Windows | CPU, memory, disks, uptime, hostname and operating-system details. |
| [`Get-NetworkDiagnostics.ps1`](powershell/Get-NetworkDiagnostics.ps1) | Windows | IP configuration, gateway, DNS, adapters, connectivity and name resolution. |
| [`Get-ServiceHealth.ps1`](powershell/Get-ServiceHealth.ps1) | Windows | Status of selected Windows services and their startup configuration. |
| [`Get-DiskSpaceReport.ps1`](powershell/Get-DiskSpaceReport.ps1) | Windows | Disk capacity and configurable warning/critical thresholds. |
| [`Get-EventErrors.ps1`](powershell/Get-EventErrors.ps1) | Windows | Recent Error and Critical events from selected Windows logs. |
| [`linux-health-check.sh`](linux/linux-health-check.sh) | Ubuntu/Linux | CPU, memory, disk, uptime, networking and service checks. |

## Common result schema

The combined PowerShell check returns the same fields for every diagnostic finding:

| Field | Meaning |
|---|---|
| `Timestamp` | When the check was collected. |
| `Category` | System, Storage, Network, Services or Events. |
| `Check` | The specific diagnostic performed. |
| `Value` | The observed value. |
| `Status` | `Healthy`, `Warning`, `Critical` or `Unknown`. |
| `Evidence` | The signal collected from the endpoint. |
| `Recommendation` | A safe next step for investigation or verification. |

The combined command also provides an explainable summary instead of an opaque score:

```text
Overall: WARNING | Healthy: 12 | Warning: 3 | Critical: 0 | Unknown: 1 | Total: 16
```

Network checks can be pointed at lab-specific targets when the default public targets are not appropriate:

```powershell
.\powershell\Invoke-EndpointHealthCheck.ps1 `
  -PingTarget "192.168.1.1" `
  -DnsTarget "internal.example.local"
```

## Output formats

Every tool supports terminal output. The PowerShell tools also support CSV and HTML reports, while the Linux tool produces terminal and HTML output.

```text
reports/
├── examples/
│   ├── windows-health-warning.html
│   └── ubuntu-health-healthy.html
└── .gitkeep
```

Example finding:

```text
[HEALTHY] DNS resolution successful
[WARNING] Disk C: has 12% free space
[CRITICAL] Print Spooler service is stopped
```

## Example support workflow

**Ticket:** The user reports that applications take several minutes to open.

**Collection:** Run `Get-SystemHealth.ps1` and save the output to a dated report.

**Finding:** The report identifies low free space and a long system uptime.

**Investigation:** Confirm the disk threshold, review the user impact and check whether the condition is consistent with the reported slowdown.

**Resolution:** Follow the organisation's approved maintenance process and restart the workstation during an appropriate window. The toolkit itself does not perform the remediation automatically.

**Verification:** Run the report again and confirm the disk state. Ask the user to test the affected applications and attach the before/after reports to the ticket.

## Safety and limitations

These scripts are intended for **diagnosis and evidence collection**, not for unattended remediation. They do not delete files, modify services, change firewall rules, reset accounts or expose credentials. Reports should be reviewed before being shared and must not contain sensitive personal or customer data.

The thresholds are indicators for a lab portfolio, not a replacement for enterprise monitoring or an organisation's support policy. A `Warning` or `Critical` result is a prompt for investigation, not proof of the root cause.

See [`docs/safety-and-limitations.md`](docs/safety-and-limitations.md) for details.

## Quick start

### Windows PowerShell

Run PowerShell with the permissions required to read the selected information:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\powershell\Invoke-EndpointHealthCheck.ps1 -OutputFormat Html -OutputPath .\reports\endpoint-health.html
```

Individual checks can also be run when a ticket requires a focused investigation:

```powershell
.\powershell\Get-NetworkDiagnostics.ps1 -OutputFormat Csv -OutputPath .\reports\network-check.csv
```

### Ubuntu/Linux

```bash
chmod +x linux/linux-health-check.sh
./linux/linux-health-check.sh --format html --output reports/ubuntu-health.html
```

## Testing the toolkit

The repository includes a safe Linux smoke-test runner for syntax, configuration, terminal output, HTML output and PowerShell script structure:

```bash
./tests/run-smoke-tests.sh
```

For a realistic demonstration, use a Windows or Ubuntu virtual machine and create a snapshot before testing. Run the diagnostic, review the generated report and document the result as a support ticket. Do not deliberately stop services or remove disk space on a production endpoint.

The repository also includes a GitHub Actions workflow that runs on every push and pull request. It validates the JSON configuration, Bash syntax, smoke tests, report examples and Markdown whitespace.

## Repository structure

```text
powershell/   Windows diagnostic scripts
linux/        Linux diagnostic scripts
config/       Shared thresholds and configuration
reports/      Sanitised example reports only
docs/         Workflow, safety and limitations
tests/        Smoke tests and validation notes
.github/      Continuous integration workflow
```

## Status

**Active portfolio project.** Version 0.3 adds a shared diagnostic result schema, explainable aggregate summaries, configurable network targets and unified report output. Future increments may add automated tests, richer report templates and integration examples for [`SupportDesk Lab`](https://github.com/anudoranador87/supportdesk-lab).

## Project owner

**José Aparicio** · Málaga, Spain

- [GitHub](https://github.com/anudoranador87)
- [LinkedIn](https://www.linkedin.com/in/joseaparicio87/)
- [Portfolio](https://anudoranador87.github.io/JoseMaria-Frontend-Portfolio/)
- [Email](mailto:josemaparicio87@gmail.com)
