# Daily Server Health Report

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\01-ServerHealth"
$LogFolder = "$Base\Logs\01-ServerHealth"
$ReportFile = "$ReportFolder\ServerHealth.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path "$LogFolder\01-ServerHealth.log" -Append

try {
    Write-Output "Starting server health check..."

    Set-Content -Path $ReportFile -Value "DAILY SERVER HEALTH REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. Server information
    Add-Content -Path $ReportFile -Value "`n--- SERVER INFORMATION ---"

    Get-CimInstance Win32_OperatingSystem |
    Select-Object CSName, Caption, LastBootUpTime |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 4. CPU information
    Add-Content -Path $ReportFile -Value "`n--- CPU INFORMATION ---"

    $CPU = Get-CimInstance Win32_Processor |
    Measure-Object -Property LoadPercentage -Average

    $CPUTotal = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
    $CPUUsed = [math]::Round($CPU.Average, 2)
    $CPUFree = 100 - $CPUUsed

    Add-Content -Path $ReportFile -Value "Total Logical Processors: $CPUTotal"
    Add-Content -Path $ReportFile -Value "CPU Used: $CPUUsed %"
    Add-Content -Path $ReportFile -Value "CPU Free: $CPUFree %"
    Add-Content -Path $ReportFile -Value "CPU Usage: $CPUUsed %"

    # 5. Memory information
    Add-Content -Path $ReportFile -Value "`n--- MEMORY INFORMATION ---"

    $Memory = Get-CimInstance Win32_OperatingSystem

    $MemoryTotal = [math]::Round($Memory.TotalVisibleMemorySize / 1MB, 2)
    $MemoryFree = [math]::Round($Memory.FreePhysicalMemory / 1MB, 2)
    $MemoryUsed = [math]::Round($MemoryTotal - $MemoryFree, 2)
    $MemoryUsage = [math]::Round(($MemoryUsed / $MemoryTotal) * 100, 2)

    Add-Content -Path $ReportFile -Value "Total Memory: $MemoryTotal GB"
    Add-Content -Path $ReportFile -Value "Used Memory: $MemoryUsed GB"
    Add-Content -Path $ReportFile -Value "Free Memory: $MemoryFree GB"
    Add-Content -Path $ReportFile -Value "Memory Usage: $MemoryUsage %"

    # 6. Storage information
    Add-Content -Path $ReportFile -Value "`n--- STORAGE INFORMATION ---"

    Get-Volume | Where-Object { $_.DriveLetter -and $_.Size -gt 0 } |
    ForEach-Object {

        $DiskTotal = [math]::Round($_.Size / 1GB, 2)
        $DiskFree = [math]::Round($_.SizeRemaining / 1GB, 2)
        $DiskUsed = [math]::Round($DiskTotal - $DiskFree, 2)
        $DiskUsage = [math]::Round(($DiskUsed / $DiskTotal) * 100, 2)

        Add-Content -Path $ReportFile -Value "`nDrive: $($_.DriveLetter):"
        Add-Content -Path $ReportFile -Value "Total: $DiskTotal GB"
        Add-Content -Path $ReportFile -Value "Used: $DiskUsed GB"
        Add-Content -Path $ReportFile -Value "Free: $DiskFree GB"
        Add-Content -Path $ReportFile -Value "Usage: $DiskUsage %"
    }

    # 7. Network information
    Add-Content -Path $ReportFile -Value "`n--- NETWORK INFORMATION ---"

    Get-NetIPConfiguration |
    Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 8. Important enterprise services
    Add-Content -Path $ReportFile -Value "`n--- ENTERPRISE SERVICES ---"

    $CriticalServices = @(
        "NTDS", "DNS", "DHCPServer",
        "Netlogon", "Kdc", "DFSR",
        "LanmanServer", "LanmanWorkstation",
        "W3SVC", "WAS", "VSS",
        "WinRM", "EventLog", "RpcSs",
        "Schedule"
    )

    Get-Service | Where-Object { $_.Name -in $CriticalServices } |
    Select-Object Name, DisplayName, Status |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 9. Connectivity check
    Add-Content -Path $ReportFile -Value "`n--- CONNECTIVITY CHECK ---"

    Test-NetConnection -ComputerName DC01 -Port 53 |
    Select-Object ComputerName, RemotePort, TcpTestSucceeded |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    Write-Output "Server health report generated successfully."
}
catch {
    Write-Warning "Server health check failed."
    Write-Output $_
}
finally {
    Write-Output "Health check completed."
    Stop-Transcript
}
