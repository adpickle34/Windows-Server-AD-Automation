# Daily Event Log Monitoring Report

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\04-EventLogMonitoring"
$LogFolder = "$Base\Logs\04-EventLogMonitoring"
$ReportFile = "$ReportFolder\EventLogMonitoring.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path "$LogFolder\04-EventLogMonitoring.log" -Append

try {
    Write-Output "Starting event log monitoring..."

    $StartTime = (Get-Date).AddHours(-24)

    Set-Content -Path $ReportFile -Value "DAILY EVENT LOG MONITORING REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"
    Add-Content -Path $ReportFile -Value "Period: Last 24 Hours"

    # 3. System events
    Add-Content -Path $ReportFile -Value "`n--- SYSTEM EVENTS ---"

    $SystemEvents = Get-WinEvent -FilterHashtable @{
        LogName = "System"
        Level = 1, 2, 3
        StartTime = $StartTime
    } -ErrorAction SilentlyContinue

    if ($SystemEvents) {
        $SystemEvents |
        Select-Object TimeCreated, Id, LevelDisplayName, ProviderName, Message |
        Format-List |
        Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "No critical, error or warning events found."
    }

    # 4. Application events
    Add-Content -Path $ReportFile -Value "`n--- APPLICATION EVENTS ---"

    $ApplicationEvents = Get-WinEvent -FilterHashtable @{
        LogName = "Application"
        Level = 1, 2, 3
        StartTime = $StartTime
    } -ErrorAction SilentlyContinue

    if ($ApplicationEvents) {
        $ApplicationEvents |
        Select-Object TimeCreated, Id, LevelDisplayName, ProviderName, Message |
        Format-List |
        Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "No critical, error or warning events found."
    }

    # 5. Windows Services events
    Add-Content -Path $ReportFile -Value "`n--- WINDOWS SERVICES EVENTS ---"

    $ServiceEvents = Get-WinEvent -FilterHashtable @{
        LogName = "System"
        ProviderName = "Service Control Manager"
        Level = 1, 2, 3
        StartTime = $StartTime
    } -ErrorAction SilentlyContinue

    if ($ServiceEvents) {
        $ServiceEvents |
        Select-Object TimeCreated, Id, LevelDisplayName, ProviderName, Message |
        Format-List |
        Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "No critical, error or warning service events found."
    }

    Write-Output "Event log report generated successfully."
}
catch {
    Write-Warning "Event log monitoring failed."
    Write-Output $_
}
finally {
    Write-Output "Event log monitoring completed."
    Stop-Transcript
}
