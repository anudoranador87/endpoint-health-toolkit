# Validation notes

The first release is validated with shell-level checks for script syntax, expected output files and safe default behaviour.

Planned automated coverage includes:

- PowerShell output objects contain `Check`, `Value`, `Status` and `Note` fields.
- Disk and memory thresholds classify boundary values correctly.
- Linux terminal and HTML modes return non-zero status for invalid arguments.
- Reports do not include credentials or unredacted personal data.

The scripts are intentionally kept small and composable so that future tests can run against mocked command output without requiring a production endpoint.
