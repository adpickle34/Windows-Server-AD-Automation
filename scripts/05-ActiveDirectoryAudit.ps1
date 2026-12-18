# Weekly Active Directory Audit Report

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\05-ActiveDirectoryAudit"
$LogFolder = "$Base\Logs\05-ActiveDirectoryAudit"
$ReportFile = "$ReportFolder\ActiveDirectoryAudit.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path "$LogFolder\05-ActiveDirectoryAudit.log" -Append

try {
    Import-Module ActiveDirectory

    Write-Output "Starting Active Directory audit..."

    Set-Content -Path $ReportFile -Value "WEEKLY ACTIVE DIRECTORY AUDIT REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. Forest and domain information
    Add-Content -Path $ReportFile -Value "`n--- FOREST AND DOMAINS ---"

    $Forest = Get-ADForest

    Add-Content -Path $ReportFile -Value "Forest: $($Forest.Name)"
    Add-Content -Path $ReportFile -Value "Domains: $($Forest.Domains.Count)"

    $Forest.Domains |
    Out-File -FilePath $ReportFile -Append

    # 4. Domain, OU, user and group inventory
    foreach ($Domain in $Forest.Domains) {

        Add-Content -Path $ReportFile -Value "`n================================"
        Add-Content -Path $ReportFile -Value "DOMAIN: $Domain"
        Add-Content -Path $ReportFile -Value "================================"

        $OUs = Get-ADOrganizationalUnit -Filter * -Server $Domain
        $Users = Get-ADUser -Filter * -Properties Enabled, LockedOut, LastLogonDate, PasswordLastSet, PasswordNeverExpires, PasswordExpired, CanonicalName, AccountExpirationDate -Server $Domain
        $Groups = Get-ADGroup -Filter * -Properties CanonicalName -Server $Domain

        Add-Content -Path $ReportFile -Value "`n--- INVENTORY SUMMARY ---"
        Add-Content -Path $ReportFile -Value "Total OUs: $($OUs.Count)"
        Add-Content -Path $ReportFile -Value "Total Users: $($Users.Count)"
        Add-Content -Path $ReportFile -Value "Total Groups: $($Groups.Count)"

        # 5. Organizational unit hierarchy
        Add-Content -Path $ReportFile -Value "`n--- OU HIERARCHY ---"

        $OUs |
        Select-Object Name, CanonicalName |
        Format-List |
        Out-File -FilePath $ReportFile -Append

        # 6. User inventory and password information
        Add-Content -Path $ReportFile -Value "`n--- USER INVENTORY ---"

        $Users |
        Select-Object Name, SamAccountName, Enabled, CanonicalName,
        LastLogonDate, PasswordLastSet, PasswordNeverExpires,
        PasswordExpired, AccountExpirationDate |
        Format-List |
        Out-File -FilePath $ReportFile -Append

        # 7. Disabled and locked accounts
        Add-Content -Path $ReportFile -Value "`n--- DISABLED ACCOUNTS ---"

        $Users | Where-Object { $_.Enabled -eq $false } |
        Select-Object Name, SamAccountName |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append

        Add-Content -Path $ReportFile -Value "`n--- LOCKED ACCOUNTS ---"

        $Users | Where-Object { $_.LockedOut -eq $true } |
        Select-Object Name, SamAccountName |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append

        # 8. Group inventory and membership
        Add-Content -Path $ReportFile -Value "`n--- GROUP INVENTORY AND MEMBERSHIP ---"

        foreach ($Group in $Groups) {

            Add-Content -Path $ReportFile -Value "`nGroup: $($Group.Name)"
            Add-Content -Path $ReportFile -Value "Location: $($Group.CanonicalName)"

            Get-ADGroupMember -Identity $Group -Server $Domain |
            Select-Object Name, SamAccountName, ObjectClass |
            Format-Table -AutoSize |
            Out-File -FilePath $ReportFile -Append
        }

        # 9. Potentially inactive accounts
        Add-Content -Path $ReportFile -Value "`n--- INACTIVE ACCOUNT REVIEW (90 DAYS) ---"

        $InactiveUsers = $Users | Where-Object {
            $_.Enabled -eq $true -and
            (-not $_.LastLogonDate -or $_.LastLogonDate -lt (Get-Date).AddDays(-90))
        }

        if ($InactiveUsers) {
            $InactiveUsers |
            Select-Object Name, SamAccountName, LastLogonDate |
            Format-Table -AutoSize |
            Out-File -FilePath $ReportFile -Append
        }
        else {
            Add-Content -Path $ReportFile -Value "No potentially inactive enabled accounts found."
        }
    }

    Write-Output "Active Directory audit report generated successfully."
}
catch {
    Write-Warning "Active Directory audit failed."
    Write-Output $_
}
finally {
    Write-Output "Active Directory audit completed."
    Stop-Transcript
}
