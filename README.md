# Windows Server & Active Directory Automation

A PowerShell automation project for Windows Server administration, infrastructure monitoring, Active Directory auditing, and scheduled operational reporting.

This repository contains practical PowerShell scripts developed and tested in a Windows Server lab environment.

## Project Overview

The purpose of this project is to automate common Windows Server administration tasks and demonstrate practical infrastructure support and system administration skills.

The scripts cover:

- Windows Server health monitoring
- Windows service monitoring
- Storage monitoring
- Windows event log monitoring
- Active Directory auditing
- DNS and DHCP monitoring
- IIS and file server auditing
- Backup and patch auditing
- Remote server auditing
- Scheduled task automation

## Repository Structure

```text
Windows-Server-AD-Automation/
│
├── scripts/
│   ├── 00-Create-ScheduledTasks.ps1
│   ├── 01-ServerHealth.ps1
│   ├── 02-ServiceMonitoring.ps1
│   ├── 03-StorageMonitoring.ps1
│   ├── 04-EventLogMonitoring.ps1
│   ├── 05-ActiveDirectoryAudit.ps1
│   ├── 06-DNS-DHCPMonitoring.ps1
│   ├── 07-IIS-FileServerAudit.ps1
│   ├── 08-Backup-PatchAudit.ps1
│   └── 09-RemoteServerAudit.ps1
│
├── Logs/
│   └── .gitkeep
│
├── Reports/
│   └── .gitkeep
│
├── .gitignore
└── README.md
```

## PowerShell Scripts

### 00 — Scheduled Tasks Setup

**File:** `00-Create-ScheduledTasks.ps1`

Master setup script for creating or updating all nine scheduled automation tasks.

Responsibilities:

- Creates the Task Scheduler folder.
- Registers the nine automation scripts.
- Configures daily, weekly, and monthly schedules.
- Runs tasks under the SYSTEM account.
- Configures highest privileges.
- Enables execution after a missed scheduled start.
- Uses the script directory dynamically through `$PSScriptRoot`.

### 01 — Server Health Monitoring

**File:** `01-ServerHealth.ps1`

Performs routine Windows Server health checks and generates operational information about server resources.

### 02 — Service Monitoring

**File:** `02-ServiceMonitoring.ps1`

Monitors Windows services and provides information useful for identifying service-related issues.

### 03 — Storage Monitoring

**File:** `03-StorageMonitoring.ps1`

Checks server storage information and helps identify potential disk-space issues.

### 04 — Event Log Monitoring

**File:** `04-EventLogMonitoring.ps1`

Collects Windows event log information to help identify system and operational errors.

### 05 — Active Directory Audit

**File:** `05-ActiveDirectoryAudit.ps1`

Performs Active Directory auditing and generates directory-related operational information.

### 06 — DNS and DHCP Monitoring

**File:** `06-DNS-DHCPMonitoring.ps1`

Checks DNS and DHCP infrastructure components and provides information for troubleshooting network services.

### 07 — IIS and File Server Audit

**File:** `07-IIS-FileServerAudit.ps1`

Performs auditing of IIS and file server components to support routine infrastructure administration.

### 08 — Backup and Patch Audit

**File:** `08-Backup-PatchAudit.ps1`

Collects backup and patch-related information to support operational checks and maintenance activities.

### 09 — Remote Server Audit

**File:** `09-RemoteServerAudit.ps1`

Performs remote server auditing to support centralized infrastructure administration.

## Automated Task Schedule

The master setup script defines the following schedules:

| Script | Frequency | Schedule |
|---|---|---|
| 01 — Server Health | Daily | 07:00 AM |
| 02 — Service Monitoring | Daily | 07:00 AM |
| 03 — Storage Monitoring | Daily | 07:00 AM |
| 04 — Event Log Monitoring | Daily | 07:00 AM |
| 05 — Active Directory Audit | Weekly | Sunday, 08:00 AM |
| 06 — DNS/DHCP Monitoring | Daily | 07:00 AM |
| 07 — IIS/File Server Audit | Daily | 07:00 AM |
| 08 — Backup/Patch Audit | Weekly | Sunday, 08:00 AM |
| 09 — Remote Server Audit | Monthly | First day, 09:00 AM |

All nine scheduled tasks are defined in the master setup script.

### Task Scheduler Configuration

- Task Scheduler folder: `\PowerShell-Scripts\`
- Execution account: `SYSTEM`
- Privilege level: Highest
- Missed-start handling: Enabled
- PowerShell executable: PowerShell 7 (`pwsh.exe`)

## Requirements

- Windows Server
- PowerShell 7
- Administrator privileges for initial task registration
- Appropriate Windows Server roles and features for the scripts being used
- Active Directory PowerShell module for Active Directory operations
- Network connectivity and suitable permissions for remote auditing

Some scripts require specific server roles, modules, permissions, or configured infrastructure components.

## Installation and Usage

### 1. Clone the Repository

```powershell
git clone git@github.com:adpickle34/Windows-Server-AD-Automation.git
```

### 2. Navigate to the Project

```powershell
cd Windows-Server-AD-Automation
```

### 3. Run an Individual Script

Example:

```powershell
.\scripts\01-ServerHealth.ps1
```

Run PowerShell as an administrator when the script requires elevated privileges.

### 4. Configure Scheduled Tasks

Open an elevated PowerShell 7 session and execute:

```powershell
.\scripts\00-Create-ScheduledTasks.ps1
```

The master setup script creates or updates all nine scheduled tasks.

### 5. Verify Scheduled Tasks

```powershell
Get-ScheduledTask -TaskPath "\PowerShell-Scripts\"
```

Check the task execution information:

```powershell
Get-ScheduledTaskInfo -TaskName "01-ServerHealth-Daily" -TaskPath "\PowerShell-Scripts\"
```

## Logs and Reports

The repository contains two directories:

- `Logs/` — intended for operational log output.
- `Reports/` — intended for generated reports.

Generated log and report files are excluded from Git tracking through `.gitignore`.

The `.gitkeep` files preserve these directories in the repository while they are empty.

## Important Notes

- Review script configuration and environment requirements before running scripts on production servers.
- Update any environment-specific settings before using the scripts on another server.
- Remote auditing requires appropriate connectivity and permissions.
- Running tasks under SYSTEM does not automatically grant access to remote network resources.
- Scheduled execution does not replace manual verification of script results.
- Review generated reports and logs regularly.

## Technologies Used

- Windows Server
- PowerShell 7
- Active Directory
- DNS and DHCP
- IIS
- Windows Task Scheduler
- Git and GitHub

## Skills Demonstrated

- Windows Server administration
- PowerShell scripting and automation
- Active Directory administration and auditing
- Infrastructure monitoring
- Windows services and event log troubleshooting
- Storage administration
- DNS and DHCP operations
- IIS and file server administration
- Scheduled task management
- Backup and patch auditing
- Remote server administration
- Git and GitHub version control

## Author

**Tamur Athir**

GitHub: [@adpickle34](https://github.com/adpickle34)

Repository: [Windows-Server-AD-Automation](https://github.com/adpickle34/Windows-Server-AD-Automation)

---

*This project is part of a hands-on learning journey focused on Windows Server administration, infrastructure operations, and cloud infrastructure support.*
