# PowerShell

Small PowerShell snippets and work-in-progress scripts for everyday Windows admin tasks. These are short and mostly meant to be read, run line by line, or copied into a session, so they aren't polished tools.

## Scripts

| Script | What it does | Status |
|---|---|---|
| [SearchModifiedFiles.ps1](SearchModifiedFiles.ps1) | Counts files under `~\OneDrive` changed in the last 24 hours. | Works |
| [WorkWithEventlogs.ps1](WorkWithEventlogs.ps1) | Reads the `Windows PowerShell` event log and groups events by ID and by level. | Works |
| [WorkWithAsrRules.ps1](WorkWithAsrRules.ps1) | Placeholder for listing the current Defender ASR rules and their settings. | Stub, only notes |

### SearchModifiedFiles.ps1

```powershell
.\SearchModifiedFiles.ps1
```

- Prints how many files under `%USERPROFILE%\OneDrive` have a `LastWriteTime` in the last day.
- **Side effect:** the script uses `Set-Location`, so your session ends up in the OneDrive folder afterwards.
- To use a different time window, change `AddDays(-1)`. For example, `AddHours(-6)` covers the last 6 hours.

### WorkWithEventlogs.ps1

```powershell
.\WorkWithEventlogs.ps1
```

Based on Example 10 in the [Get-WinEvent docs](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.diagnostics/get-winevent). The script outputs:

1. the total number of events in the `Windows PowerShell` log
2. event counts per event ID, highest first
3. event counts per level (Information, Warning, Error…)

To look at another log, change `-LogName`. `Get-WinEvent -ListLog *` lists the logs available. Some logs, such as `Security`, need an elevated session.

### WorkWithAsrRules.ps1

Notes for a future script that will list the Attack Surface Reduction rules and how each one is configured. It contains no code yet. Reference: [DefenderASR module on the PowerShell Gallery](https://www.powershellgallery.com/packages/DefenderASR/0.0.3).

To configure ASR rules now, use [../INSTALL/ASRRULES.ps1](../INSTALL/ASRRULES.ps1). To see what is set already:

```powershell
Get-MpPreference | Select-Object AttackSurfaceReductionRules_Ids, AttackSurfaceReductionRules_Actions
```

## Running the scripts

If script execution is blocked, allow it for the current session only:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

The scripts work in Windows PowerShell 5.1 and in PowerShell 7+.

## Related folders

- [../INSTALL](../INSTALL): setup for a new machine (winget apps, ASR rules, Greenshot, ZoomIt, Hyper-V, PowerShell profile)
- [../BACKUPS](../BACKUPS): backup scripts
- [../LABRA](../LABRA): lab and test-environment scripts (WSUS, BGInfo, Hyper-V)

> Provided as-is, with no warranty. Read a script before you run it.
