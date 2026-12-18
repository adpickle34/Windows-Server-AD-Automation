# Daily Storage Monitoring Report

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\03-StorageMonitoring"
$LogFolder = "$Base\Logs\03-StorageMonitoring"
$ReportFile = "$ReportFolder\StorageMonitoring.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path "$LogFolder\03-StorageMonitoring.log" -Append

try {
    Write-Output "Starting storage monitoring..."

    Set-Content -Path $ReportFile -Value "DAILY STORAGE MONITORING REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. Disk and volume information
    Add-Content -Path $ReportFile -Value "`n--- STORAGE DETAILS ---"

    Get-Volume | Where-Object { $_.DriveLetter -and $_.Size -gt 0 } |
    ForEach-Object {

        $Total = [math]::Round($_.Size / 1GB, 2)
        $Free = [math]::Round($_.SizeRemaining / 1GB, 2)
        $Used = [math]::Round($Total - $Free, 2)

        $UsedPercent = [math]::Round(($Used / $Total) * 100, 2)
        $FreePercent = [math]::Round(($Free / $Total) * 100, 2)

        Add-Content -Path $ReportFile -Value "`nDrive: $($_.DriveLetter):"
        Add-Content -Path $ReportFile -Value "Total: $Total GB"
        Add-Content -Path $ReportFile -Value "Used: $Used GB ($UsedPercent %)"
        Add-Content -Path $ReportFile -Value "Free: $Free GB ($FreePercent %)"
    }

    # 4. Low free-space warning
    Add-Content -Path $ReportFile -Value "`n--- LOW STORAGE WARNING ---"

    $LowStorage = Get-Volume | Where-Object {
        $_.DriveLetter -and $_.Size -gt 0 -and
        (($_.SizeRemaining / $_.Size) * 100) -lt 15
    }

    if ($LowStorage) {
        $LowStorage | Select-Object DriveLetter, FileSystemLabel,
        @{Name="FreeSpaceGB";Expression={[math]::Round($_.SizeRemaining / 1GB, 2)}} |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "No volumes below 15% free space."
    }

    Write-Output "Storage monitoring report generated successfully."
}
catch {
    Write-Warning "Storage monitoring failed."
    Write-Output $_
}
finally {
    Write-Output "Storage monitoring completed."
    Stop-Transcript
}
