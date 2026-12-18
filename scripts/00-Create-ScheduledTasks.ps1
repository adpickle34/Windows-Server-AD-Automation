
# PowerShell Scheduled Tasks - Master Setup
# Creates or updates all 9 scheduled tasks.

$ErrorActionPreference = "Stop"

# Configuration
$Base = $PSScriptRoot
$FolderName = "PowerShell-Scripts"
$PowerShell = (Get-Command pwsh.exe -ErrorAction Stop).Source

# Connect to Task Scheduler
$Service = New-Object -ComObject Schedule.Service
$Service.Connect()

$Root = $Service.GetFolder("\")

# Create Task Scheduler folder if missing
try {
    $TaskFolder = $Service.GetFolder("\$FolderName")
}
catch {
    $TaskFolder = $Root.CreateFolder($FolderName)
}

# Scheduled scripts
$Tasks = @(
    @{ Name="01-ServerHealth-Daily";       File="01-ServerHealth.ps1";          Schedule="DAILY";    Time="07:00" }
    @{ Name="02-ServiceMonitoring-Daily";  File="02-ServiceMonitoring.ps1";     Schedule="DAILY";    Time="07:00" }
    @{ Name="03-StorageMonitoring-Daily";   File="03-StorageMonitoring.ps1";    Schedule="DAILY";    Time="07:00" }
    @{ Name="04-EventLogMonitoring-Daily";  File="04-EventLogMonitoring.ps1";   Schedule="DAILY";    Time="07:00" }
    @{ Name="05-ActiveDirectory-Weekly";    File="05-ActiveDirectoryAudit.ps1"; Schedule="WEEKLY";   Time="08:00"; Day="SUN" }
    @{ Name="06-DNS-DHCP-Daily";            File="06-DNS-DHCPMonitoring.ps1";   Schedule="DAILY";    Time="07:00" }
    @{ Name="07-IIS-FileServer-Daily";      File="07-IIS-FileServerAudit.ps1";  Schedule="DAILY";    Time="07:00" }
    @{ Name="08-Backup-PatchAudit-Weekly";  File="08-Backup-PatchAudit.ps1";    Schedule="WEEKLY";   Time="08:00"; Day="SUN" }
    @{ Name="09-RemoteServer-Monthly";      File="09-RemoteServerAudit.ps1";    Schedule="MONTHLY";  Time="09:00"; Day="1" }
)

# Create or update tasks
foreach ($Task in $Tasks) {

    $ScriptPath = Join-Path $Base $Task.File

    if (-not (Test-Path $ScriptPath -PathType Leaf)) {
        Write-Warning "Missing script: $ScriptPath"
        continue
    }

    $TaskPath = "\$FolderName\$($Task.Name)"
    $Action = "`"$PowerShell`" -NoProfile -ExecutionPolicy Bypass -File `"$ScriptPath`""

    $Arguments = @(
        "/Create"
        "/TN", $TaskPath
        "/TR", $Action
        "/SC", $Task.Schedule
        "/ST", $Task.Time
        "/RU", "SYSTEM"
        "/RL", "HIGHEST"
        "/F"
    )

    if ($Task.Day) {
        $Arguments += @("/D", $Task.Day)
    }

    & schtasks.exe @Arguments

    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Failed to create/update: $TaskPath"
        continue
    }

    # Enable missed-start execution
    try {
        $RegisteredTask = $TaskFolder.GetTask($Task.Name)
        $Definition = $RegisteredTask.Definition
        $Definition.Settings.StartWhenAvailable = $true

        $TaskFolder.RegisterTaskDefinition(
            $Task.Name,
            $Definition,
            6,
            "SYSTEM",
            $null,
            5,
            $null
        ) | Out-Null

        Write-Host "Configured: $TaskPath" -ForegroundColor Green
    }
    catch {
        Write-Warning "Task created, but settings update failed: $TaskPath - $($_.Exception.Message)"
    }
}

Write-Host "`nScheduled task setup completed." -ForegroundColor Cyan
