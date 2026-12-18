# Weekly IIS and File Server Audit Report

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\07-IIS-FileServerAudit"
$LogFolder = "$Base\Logs\07-IIS-FileServerAudit"
$ReportFile = "$ReportFolder\IIS-FileServerAudit.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path "$LogFolder\07-IIS-FileServerAudit.log" -Append

try {
    Write-Output "Starting IIS and File Server audit..."

    Set-Content -Path $ReportFile -Value "WEEKLY IIS AND FILE SERVER AUDIT REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. IIS website inventory
    Add-Content -Path $ReportFile -Value "`n--- IIS WEBSITES ---"

    if (Get-Module -ListAvailable WebAdministration) {

        Import-Module WebAdministration -SkipEditionCheck -ErrorAction Stop

        $Websites = Get-Website

        Add-Content -Path $ReportFile -Value "Total Websites: $($Websites.Count)"

        $Websites |
        Select-Object Name, State, PhysicalPath, ApplicationPool, ServerAutoStart |
        Format-List |
        Out-File -FilePath $ReportFile -Append

        # 4. IIS application pools
        Add-Content -Path $ReportFile -Value "`n--- APPLICATION POOLS ---"

        $Pools = Get-WebAppPoolState

        $Pools |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append

        # 5. Stopped websites and application pools
        Add-Content -Path $ReportFile -Value "`n--- STOPPED IIS COMPONENTS ---"

        $StoppedWebsites = $Websites | Where-Object State -eq "Stopped"
        $StoppedPools = $Pools | Where-Object Value -eq "Stopped"

        Add-Content -Path $ReportFile -Value "Stopped Websites: $($StoppedWebsites.Count)"
        Add-Content -Path $ReportFile -Value "Stopped Application Pools: $($StoppedPools.Count)"

        $StoppedWebsites |
        Select-Object Name, State |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append

        $StoppedPools |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "IIS management tools are not installed."
    }

    # 6. SMB share inventory
    Add-Content -Path $ReportFile -Value "`n--- SMB FILE SHARES ---"

    Get-SmbShare |
    Select-Object Name, Path, Description, ShareState |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 7. Shared folder permissions
    Add-Content -Path $ReportFile -Value "`n--- FOLDER PERMISSIONS ---"

    Get-SmbShare | Where-Object { $_.Path -and (Test-Path $_.Path) } |
    ForEach-Object {
        Add-Content -Path $ReportFile -Value "`nShare: $($_.Name)"
        Add-Content -Path $ReportFile -Value "Path: $($_.Path)"

        Get-Acl -Path $_.Path |
        Select-Object -ExpandProperty Access |
        Select-Object IdentityReference, FileSystemRights, AccessControlType |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append
    }

    Write-Output "IIS and File Server audit report generated successfully."
}
catch {
    Write-Warning "IIS and File Server audit failed."
    Write-Output $_
}
finally {
    Write-Output "IIS and File Server audit completed."
    Stop-Transcript
}
