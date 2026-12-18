# Weekly Backup and Patch Audit Report

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\08-Backup-PatchAudit"
$LogFolder = "$Base\Logs\08-Backup-PatchAudit"
$ReportFile = "$ReportFolder\Backup-PatchAudit.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path "$LogFolder\08-Backup-PatchAudit.log" -Append

try {
    Write-Output "Starting backup and patch audit..."

    Set-Content -Path $ReportFile -Value "WEEKLY BACKUP AND PATCH AUDIT REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. Backup job status
    Add-Content -Path $ReportFile -Value "`n--- BACKUP STATUS ---"

    if (Get-Command Get-WBSummary -ErrorAction SilentlyContinue) {
        Get-WBSummary | Format-List | Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "Windows Server Backup tools are not installed."
    }

    # 4. Backup event results (last 7 days)
    Add-Content -Path $ReportFile -Value "`n--- BACKUP EVENTS ---"

    Get-WinEvent -FilterHashtable @{
        LogName = "Microsoft-Windows-Backup"
        StartTime = (Get-Date).AddDays(-7)
    } -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, Id, LevelDisplayName, Message |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 5. Installed Windows updates
    Add-Content -Path $ReportFile -Value "`n--- RECENT WINDOWS UPDATES ---"

    Get-HotFix |
    Sort-Object InstalledOn -Descending |
    Select-Object -First 20 HotFixID, Description, InstalledOn |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 6. Pending restart check
    Add-Content -Path $ReportFile -Value "`n--- PENDING RESTART ---"

    if (
        (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending") -or
        (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired")
    ) {
        Add-Content -Path $ReportFile -Value "WARNING: Restart is pending."
    }
    else {
        Add-Content -Path $ReportFile -Value "No pending restart indicators found."
    }

    Write-Output "Backup and patch audit report generated successfully."
}
catch {
    Write-Warning "Backup and patch audit failed."
    Write-Output $_
}
finally {
    Write-Output "Backup and patch audit completed."
    Stop-Transcript
}
