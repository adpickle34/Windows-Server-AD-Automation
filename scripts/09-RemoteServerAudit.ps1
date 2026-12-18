# Weekly Remote Server Inventory Report

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\09-RemoteServerAudit"
$LogFolder = "$Base\Logs\09-RemoteServerAudit"
$ReportFile = "$ReportFolder\RemoteServerAudit.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path "$LogFolder\09-RemoteServerAudit.log" -Append

try {
    Write-Output "Starting remote server audit..."

    Set-Content -Path $ReportFile -Value "WEEKLY REMOTE SERVER INVENTORY REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. Remote server list
    $Servers = @("DC01", "SERVER02", "SERVER03")

    foreach ($Server in $Servers) {

        Add-Content -Path $ReportFile -Value "`n================================"
        Add-Content -Path $ReportFile -Value "SERVER: $Server"
        Add-Content -Path $ReportFile -Value "================================"

        # 4. Check server availability
        if (Test-Connection -ComputerName $Server -Count 1 -Quiet) {

            try {
                # 5. OS and hardware information
                Add-Content -Path $ReportFile -Value "`n--- OS AND HARDWARE ---"

                Invoke-Command -ComputerName $Server -ErrorAction Stop -ScriptBlock {
                    Get-CimInstance Win32_ComputerSystem |
                    Select-Object Name, Manufacturer, Model, TotalPhysicalMemory

                    Get-CimInstance Win32_OperatingSystem |
                    Select-Object Caption, Version, LastBootUpTime
                } | Format-List | Out-File -FilePath $ReportFile -Append

                # 6. Remote service availability
                Add-Content -Path $ReportFile -Value "`n--- IMPORTANT SERVICES ---"

                Invoke-Command -ComputerName $Server -ErrorAction Stop -ScriptBlock {
                    Get-Service |
                    Where-Object { $_.Name -in @("NTDS", "DNS", "DHCPServer", "W3SVC", "LanmanServer", "WinRM") } |
                    Select-Object Name, Status
                } | Format-Table -AutoSize | Out-File -FilePath $ReportFile -Append

                # 7. Storage information
                Add-Content -Path $ReportFile -Value "`n--- STORAGE ---"

                Invoke-Command -ComputerName $Server -ErrorAction Stop -ScriptBlock {
                    Get-Volume |
                    Where-Object { $_.DriveLetter -and $_.Size -gt 0 } |
                    Select-Object DriveLetter, FileSystemLabel, Size, SizeRemaining
                } | Format-Table -AutoSize | Out-File -FilePath $ReportFile -Append

                # 8. Network information
                Add-Content -Path $ReportFile -Value "`n--- NETWORK ---"

                Invoke-Command -ComputerName $Server -ErrorAction Stop -ScriptBlock {
                    Get-NetIPConfiguration |
                    Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway
                } | Format-List | Out-File -FilePath $ReportFile -Append

                Add-Content -Path $ReportFile -Value "Audit completed for $Server."
            }
            catch {
                Add-Content -Path $ReportFile -Value "Remote connection or audit failed: $_"
            }
        }
        else {
            Add-Content -Path $ReportFile -Value "Server unavailable — connect the server first."
        }
    }

    Write-Output "Remote server audit report generated successfully."
}
catch {
    Write-Warning "Remote server audit failed."
    Write-Output $_
}
finally {
    Write-Output "Remote server audit completed."
    Stop-Transcript
}
