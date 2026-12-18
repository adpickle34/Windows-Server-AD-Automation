# Daily DNS and DHCP Monitoring Report

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\06-DNS-DHCPMonitoring"
$LogFolder = "$Base\Logs\06-DNS-DHCPMonitoring"
$ReportFile = "$ReportFolder\DNS-DHCPMonitoring.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path "$LogFolder\06-DNS-DHCPMonitoring.log" -Append

try {
    Write-Output "Starting DNS and DHCP monitoring..."

    Set-Content -Path $ReportFile -Value "DAILY DNS AND DHCP MONITORING REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. DNS service check
    Add-Content -Path $ReportFile -Value "`n--- DNS SERVICE STATUS ---"

    Get-Service -Name DNS -ErrorAction SilentlyContinue |
    Select-Object Name, DisplayName, Status |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 4. DNS zone inventory
    Add-Content -Path $ReportFile -Value "`n--- DNS ZONES ---"

    Get-DnsServerZone -ErrorAction Stop |
    Select-Object ZoneName, ZoneType, IsDsIntegrated, IsReverseLookupZone |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 5. DNS resolution test
    Add-Content -Path $ReportFile -Value "`n--- DNS RESOLUTION TEST ---"

    Resolve-DnsName -Name "google.com" -ErrorAction SilentlyContinue |
    Select-Object Name, Type, IPAddress |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 6. DHCP service check
    Add-Content -Path $ReportFile -Value "`n--- DHCP SERVICE STATUS ---"

    Get-Service -Name DHCPServer -ErrorAction SilentlyContinue |
    Select-Object Name, DisplayName, Status |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 7. DHCP scope inventory and address availability
    Add-Content -Path $ReportFile -Value "`n--- DHCP SCOPE INFORMATION ---"

    $Scopes = Get-DhcpServerv4Scope -ErrorAction Stop

    foreach ($Scope in $Scopes) {

        $Statistics = Get-DhcpServerv4ScopeStatistics -ScopeId $Scope.ScopeId

        Add-Content -Path $ReportFile -Value "`nScope: $($Scope.ScopeId)"
        Add-Content -Path $ReportFile -Value "Name: $($Scope.Name)"
        Add-Content -Path $ReportFile -Value "State: $($Scope.State)"
        Add-Content -Path $ReportFile -Value "Total Addresses: $($Statistics.TotalAddresses)"
        Add-Content -Path $ReportFile -Value "In Use: $($Statistics.AddressesInUse)"
        Add-Content -Path $ReportFile -Value "Available: $($Statistics.AddressesFree)"
    }

    # 8. Infrastructure problem summary
    Add-Content -Path $ReportFile -Value "`n--- INFRASTRUCTURE CHECK SUMMARY ---"

    if ((Get-Service DNS -ErrorAction SilentlyContinue).Status -ne "Running") {
        Add-Content -Path $ReportFile -Value "WARNING: DNS service is not running or is unavailable."
    }
    else {
        Add-Content -Path $ReportFile -Value "DNS service is running."
    }

    if ((Get-Service DHCPServer -ErrorAction SilentlyContinue).Status -ne "Running") {
        Add-Content -Path $ReportFile -Value "WARNING: DHCP service is not running or is unavailable."
    }
    else {
        Add-Content -Path $ReportFile -Value "DHCP service is running."
    }

    Write-Output "DNS and DHCP monitoring report generated successfully."
}
catch {
    Write-Warning "DNS and DHCP monitoring failed."
    Write-Output $_
}
finally {
    Write-Output "DNS and DHCP monitoring completed."
    Stop-Transcript
}
