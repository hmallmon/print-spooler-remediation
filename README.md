Windows Print Spooler Diagnostic & Remediation Tool

A lightweight PowerShell automation tool built for Windows 10/11 Help Desk workflows to diagnose Print Spooler service issues, audit queued print jobs, clear corrupted spooler files (.SPL / .SHD), and generate timestamped CSV incident logs.

Problem Solved

Stuck print queues and unresponsive Print Spooler services are among the most frequent Tier 1 IT Help Desk tickets. Manually stopping the spooler, navigating to System32\spool\PRINTERS, clearing leftover queue files, restarting the service, and documenting the fix takes repetitive effort. This script automates the entire workflow in seconds with built-in audit logging.

Features

• Privilege Verification: Confirms the script is running with Administrator permissions before modifying Windows services.
• Non-Destructive Audit Mode: Checks Spooler service status and counts queued jobs across all installed printers without making changes.
• Automated Queue Remediation (-ClearQueue): Safely stops the Spooler service, purges stuck spool files from C:\Windows\System32\spool\PRINTERS, and restarts the service.
• Incident Audit Logging: Exports a timestamped CSV report to the logs/ directory recording printer names, drivers, ports, stuck job counts, and actions taken.

Project Structure
```
## Project Structure
print-spooler-remediation/
├── invoke-spoolerfix.ps1
├── readme.md
├── .gitignore
├── logs/
└── screenshots/
    ├── remediation-output.png
    └── audit-log-sample.png
```
Prerequisites

• Windows 10 or Windows 11
• PowerShell 5.1 or later
• Local Administrator privileges

Usage


1. Audit Only (Read-Only Check)

Inspect the Print Spooler status and check for stuck jobs without clearing the queue:
powershell
.\invoke-spoolerfix.ps1
Use code with caution.

2. Full Remediation (Flush Queue & Restart Service)

Stop the Print Spooler, clear stuck .SPL/.SHD files, restart the service, and export an audit log:
powershell
.\invoke-spoolerfix.ps1 -ClearQueue
Use code with caution.

Screenshots


PowerShell Remediation Output


Generated CSV Incident Log
