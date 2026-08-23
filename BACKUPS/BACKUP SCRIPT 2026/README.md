# Folder Backup Utility

`backup.ps1` copies the contents of a source directory into a new timestamped folder under the configured destination.

The backup folder name follows this pattern:

```text
<source-folder-name> - yyyyMMdd_HHmm
```

Example:

```text
MyProject - 20260823_1430
```

## Configuration

Edit `backup.config.json` on each computer:

```json
{
  "sourcePath": "C:\\Users\\YourName\\Documents\\MyProject",
  "destinationPath": "D:\\Backups\\SampleBackups",
  "logEnabled": true,
  "logPath": "D:\\Backups\\SampleBackups\\backup.log"
}
```

### Settings

- `sourcePath`: the folder to back up.
- `destinationPath`: the parent folder where timestamped backup folders are created.
- `logEnabled`: turns backup logging on or off.
- `logPath`: the log file used to record backup start and completion messages.

Environment variables are supported in paths, for example `%USERPROFILE%\\Documents\\MyProject`.

### Example log output

```text
[2026-08-23 09:42:15] Starting backup from 'C:\Users\YourName\Documents\MyProject' to 'D:\Backups\SampleBackups'
[2026-08-23 09:42:18] Backup completed: D:\Backups\SampleBackups\MyProject - 20260823_0942 (files copied: 145)
```

## Run

From PowerShell in this folder:

```powershell
.\backup.ps1
```

To use a different configuration file:

```powershell
.\backup.ps1 -ConfigPath .\other-backup.config.json
```

If PowerShell blocks local scripts, run this once for the current user:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```
