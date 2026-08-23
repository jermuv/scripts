# Backup script for copying a folder to a timestamped backup directory.
# The script reads a JSON config file, validates the source and destination,
# then creates a dated backup snapshot in the destination directory.

[CmdletBinding()]
param(
    # Optional path to the JSON config. Defaults to a file named backup.config.json next to this script.
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'backup.config.json')
)

# Fail on undefined variables and treat errors as terminating so the script stops on unexpected problems.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Converts a config value like %USERPROFILE%\Vault into a full absolute path that the filesystem commands can use.
function Resolve-ConfiguredPath {
    param(
        [Parameter(Mandatory)]
        [string]$Path # The raw path from the config file, which may contain environment variables.
    )

    # Expand environment variables such as %USERPROFILE% before converting to a full path.
    $expandedPath = [Environment]::ExpandEnvironmentVariables($Path)

    # Normalize the path into a consistent absolute path for all later checks and copies.
    return [System.IO.Path]::GetFullPath($expandedPath)
}

# Appends a timestamped message to the configured log file, if logging is enabled.
function Write-BackupLog {
    param(
        [Parameter(Mandatory)]
        [string]$Message,

        [Parameter(Mandatory)]
        [string]$LogPath,

        [bool]$LogEnabled = $true
    )

    if (-not $LogEnabled) {
        return
    }

    if ([string]::IsNullOrWhiteSpace($LogPath)) {
        return
    }

    $resolvedLogPath = Resolve-ConfiguredPath -Path $LogPath
    $logDirectory = [System.IO.Path]::GetDirectoryName($resolvedLogPath)

    if (-not [string]::IsNullOrWhiteSpace($logDirectory)) {
        New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null
    }

    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    Add-Content -LiteralPath $resolvedLogPath -Value "[$timestamp] $Message"
}

# Confirm the config file exists before reading it.
if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
    throw "Configuration file was not found: $ConfigPath"
}

# Read the config JSON file and turn it into an object with properties such as sourcePath and destinationPath.
$config = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json

# Validate required config values so a missing or blank path fails early with a clear error.
if ([string]::IsNullOrWhiteSpace($config.sourcePath)) {
    throw "The configuration value 'sourcePath' is required."
}

if ([string]::IsNullOrWhiteSpace($config.destinationPath)) {
    throw "The configuration value 'destinationPath' is required."
}

# Optional logging settings: logEnabled controls whether the script writes to a file,
# and logPath is where the log entries should be stored.
$logEnabled = $true
if ($config.PSObject.Properties.Name -contains 'logEnabled') {
    $logEnabled = [bool]$config.logEnabled
}

$logPath = $null
if ($config.PSObject.Properties.Name -contains 'logPath') {
    $logPath = $config.logPath
}

# Resolve both configured locations to full paths so they are safe to compare and use in file operations.
$sourcePath = Resolve-ConfiguredPath -Path $config.sourcePath
$destinationPath = Resolve-ConfiguredPath -Path $config.destinationPath

# If the config does not provide a log file, default to a backup.log in the destination directory.
if ([string]::IsNullOrWhiteSpace($logPath)) {
    $logPath = Join-Path $destinationPath 'backup.log'
}

# Ensure the source actually exists and is a directory. Without this, there is no content to back up.
if (-not (Test-Path -LiteralPath $sourcePath -PathType Container)) {
    throw "Source directory was not found: $sourcePath"
}

# Add a trailing separator to both roots so string comparisons can detect when the destination is nested inside the source.
$sourceRoot = [System.IO.Path]::GetFullPath($sourcePath).TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
$destinationRoot = [System.IO.Path]::GetFullPath($destinationPath).TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar

# Prevent dangerous recursive backups where the destination sits inside the source tree.
if ($destinationRoot.StartsWith($sourceRoot, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Destination must not be inside the source directory, because backups would be copied into themselves."
}

# Create the destination directory if it does not already exist. -Force ensures the command does not fail if it is already there.
New-Item -ItemType Directory -Path $destinationPath -Force | Out-Null

# Build a unique backup folder name using the source folder name and the current date/time.
# Example result: MyProject - 20260823_1430
$sourceFolderName = Split-Path -Path $sourcePath -Leaf
$backupFolderName = "$sourceFolderName - $(Get-Date -Format 'yyyyMMdd_HHmm')"
$backupPath = Join-Path $destinationPath $backupFolderName

# Guard against duplicate timestamps; if this script is run twice within the same minute, it should stop instead of overwriting data.
if (Test-Path -LiteralPath $backupPath) {
    throw "A backup folder already exists for this timestamp: $backupPath"
}

# Log the start of the backup so there is a record of timing and the exact resolved source/destination paths.
Write-BackupLog -Message "Starting backup from '$sourcePath' to '$destinationPath' using sourcePath='$sourcePath' and destinationPath='$destinationPath'" -LogPath $logPath -LogEnabled $logEnabled

# Create the timestamped backup directory and count the items that will be copied.
# Copy-Item does not reliably return the copied objects here, so the count is taken from the source tree first.
New-Item -ItemType Directory -Path $backupPath | Out-Null
$itemsToCopy = Get-ChildItem -LiteralPath $sourcePath -Force -Recurse
$fileCount = @($itemsToCopy).Count
Get-ChildItem -LiteralPath $sourcePath -Force | Copy-Item -Destination $backupPath -Recurse -Force

# Log the final status, output location, and the total number of backed-up items.
Write-BackupLog -Message "Backup completed: $backupPath (files copied: $fileCount)" -LogPath $logPath -LogEnabled $logEnabled

# Output the final backup location so the user knows where the snapshot was written.
Write-Output "Backup completed: $backupPath (files copied: $fileCount)"
