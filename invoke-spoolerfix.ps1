<#
.SYNOPSIS
    Automated Windows Print Spooler Diagnostics & Queue Remediation Tool.
.DESCRIPTION
    Checks Print Spooler status, audits stuck print jobs, flushes corrupted 
    spooler queue files (.SPL/.SHD), restarts the service, and logs results.
#>

[CmdletBinding()]
param (
    [switch]$ClearQueue
)

# 1. Check for Administrator Privileges
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Warning "Please run PowerShell as Administrator to manage the Print Spooler service."
    exit 1
}

# 2. Setup Logging
$logDir = Join-Path -Path $PSScriptRoot -ChildPath "logs"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$logFile = Join-Path -Path $logDir -ChildPath "spooler-audit-$timestamp.csv"
$spoolFolder = "$env:SystemRoot\System32\spool\PRINTERS"

Write-Host "`n=== Windows Print Spooler Diagnostic & Remediation ===" -ForegroundColor Cyan

# 3. Audit Service & Installed Printers
$spooler = Get-Service -Name "Spooler"
Write-Host "[*] Current Spooler Service Status: $($spooler.Status)" -ForegroundColor Yellow

$printers = Get-Printer
$auditResults = @()

foreach ($printer in $printers) {
    $jobs = Get-PrintJob -PrinterName $printer.Name -ErrorAction SilentlyContinue
    $jobCount = ($jobs | Measure-Object).Count
    
    Write-Host "    - Printer: $($printer.Name) | Status: $($printer.PrinterStatus) | Queued Jobs: $jobCount"
    
    $auditResults += [PSCustomObject]@{
        Timestamp      = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
        PrinterName    = $printer.Name
        DriverName     = $printer.DriverName
        PortName       = $printer.PortName
        PrinterStatus  = $printer.PrinterStatus
        StuckJobsFound = $jobCount
        ActionTaken    = if ($ClearQueue) { "Spooler Flushed & Restarted" } else { "Audit Only" }
    }
}

# 4. Remediation Mode (Flush Queue & Restart Service)
if ($ClearQueue) {
    Write-Host "`n[*] Initiating Print Spooler Remediation..." -ForegroundColor Cyan
    
    Write-Host "    -> Stopping Print Spooler service..."
    Stop-Service -Name "Spooler" -Force
    Start-Sleep -Seconds 2

    $spoolFiles = Get-ChildItem -Path $spoolFolder -File -ErrorAction SilentlyContinue
    $fileCount = ($spoolFiles | Measure-Object).Count

    if ($fileCount -gt 0) {
        Write-Host "    -> Removing $fileCount stuck spool file(s) from $spoolFolder..." -ForegroundColor Yellow
        Remove-Item -Path "$spoolFolder\*" -Force -ErrorAction SilentlyContinue
    } else {
        Write-Host "    -> Spool directory is already clean (0 stuck files)."
    }

    Write-Host "    -> Starting Print Spooler service..."
    Start-Service -Name "Spooler"
    $newStatus = (Get-Service -Name "Spooler").Status
    Write-Host "[+] Remediation Complete. Spooler Status: $newStatus" -ForegroundColor Green
} else {
    Write-Host "`n[i] Run with -ClearQueue to flush stuck jobs and restart the service." -ForegroundColor Gray
}

# 5. Export Audit Log
$auditResults | Export-Csv -Path $logFile -NoTypeInformation
Write-Host "[+] Audit report exported to: $logFile`n" -ForegroundColor Green