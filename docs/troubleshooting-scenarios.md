# Troubleshooting scenarios

These scenarios show how the toolkit can support an incident investigation. The diagnostic result is evidence for the next decision; it is not an automatic root-cause statement.

## Scenario 1: Slow Windows workstation

**Symptoms:** Applications take several minutes to open.

**Checks:** Run `Invoke-EndpointHealthCheck.ps1` and review system, storage and event findings.

**Possible evidence:** Low free space, long uptime or repeated application errors.

**Next step:** Correlate the findings with the user's symptoms, follow the approved maintenance process and verify the result with a second report.

## Scenario 2: Cannot connect to the network

**Symptoms:** The user cannot reach an internal application.

**Checks:** Run `Get-NetworkDiagnostics.ps1` and compare active adapter state, IP configuration, gateway reachability and DNS resolution.

**Possible evidence:** Missing gateway, failed DNS resolution or a disconnected adapter.

**Next step:** Determine whether the problem is local, network-wide or application-specific before escalating.

## Scenario 3: Application or printer unavailable

**Symptoms:** A Windows application or printer is unavailable after a change.

**Checks:** Run `Get-ServiceHealth.ps1` and `Get-EventErrors.ps1` to identify stopped services and correlated application or system events.

**Possible evidence:** A stopped Print Spooler service, a recent application error or an update-related event.

**Next step:** Record the evidence, follow change policy and verify service and user functionality after the approved action.
