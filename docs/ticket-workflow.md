# Using a diagnostic report in a support ticket

## Example: slow Windows workstation

**Reported symptom:** The user reports that applications take several minutes to open.

**Initial action:** Run `Get-SystemHealth.ps1` and save a dated HTML report.

**Evidence:** The report shows 8% free space on the system drive and a 21-day uptime. These findings are signals to investigate, not an automatic root-cause statement.

**Investigation:** Confirm the disk threshold, review the user impact and check whether the condition is consistent with the reported slowdown. Review recent events if the application has also been crashing.

**Approved resolution:** Follow the organisation's maintenance process, review temporary files according to policy and restart the workstation during an appropriate maintenance window. The diagnostic toolkit itself does not perform these changes.

**Verification:** Run the report again, ask the user to test the affected applications and attach the before/after reports to the ticket.

**Closure note:** Record the evidence, action, verification result and any follow-up or escalation requirement.

## Ticket fields to capture

```text
Ticket ID
Category
User impact
Priority
SLA target
Reported symptoms
Initial checks
Evidence collected
Root cause or current hypothesis
Resolution or escalation
Verification result
User-facing response
```

## Escalation examples

Escalate when the issue affects multiple users, requires a privileged change outside the technician's scope, suggests a security incident, or remains unresolved after the documented checks. The toolkit supports the evidence-gathering stage; it does not replace incident ownership or organisational policy.
