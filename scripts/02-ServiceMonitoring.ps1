# Daily Windows Service Monitoring Report

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\02-ServiceMonitoring"
$LogFolder = "$Base\Logs\02-ServiceMonitoring"
$ReportFile = "$ReportFolder\ServiceMonitoring.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path "$LogFolder\02-ServiceMonitoring.log" -Append

try {
    Write-Output "Starting service monitoring..."

    Set-Content -Path $ReportFile -Value "DAILY WINDOWS SERVICE MONITORING REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. Important enterprise services
    Add-Content -Path $ReportFile -Value "`n--- SERVICE STATUS ---"

    $ImportantServices = @(
        "NTDS", "DNS", "DHCPServer", "Netlogon", "Kdc", "DFSR",
        "LanmanServer", "LanmanWorkstation", "W3SVC", "WAS",
        "WinRM", "EventLog", "RpcSs", "Schedule", "VSS",
        "MSSQLSERVER", "SQLSERVERAGENT", "Spooler",
        "Dnscache", "Dhcp", "W32Time", "BITS",
        "CryptSvc", "TrustedInstaller", "Winmgmt",
        "LanmanWorkstation", "vmms"
    )

    $Services = Get-Service | Where-Object {
        $_.Name -in $ImportantServices
    }

    $Services |
    Select-Object Name, DisplayName, Status, StartType |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 4. Stopped service report
    Add-Content -Path $ReportFile -Value "`n--- STOPPED SERVICES ---"

    $StoppedServices = $Services | Where-Object {
        $_.Status -eq "Stopped" -and $_.StartType -eq "Automatic"
    }

    if ($StoppedServices) {
        $StoppedServices |
        Select-Object Name, DisplayName, Status, StartType |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "No automatically configured services are stopped."
    }

    # 5. Service failure summary
    Add-Content -Path $ReportFile -Value "`n--- MONITORING SUMMARY ---"

    Add-Content -Path $ReportFile -Value "Services Found: $($Services.Count)"
    Add-Content -Path $ReportFile -Value "Stopped Automatic Services: $($StoppedServices.Count)"

    Write-Output "Service monitoring report generated successfully."
}
catch {
    Write-Warning "Service monitoring failed."
    Write-Output $_
}
finally {
    Write-Output "Service monitoring completed."
    Stop-Transcript
}
