<#
.SYNOPSIS
    Copies data from a source folder to a destination folder.

.DESCRIPTION
    This script copies all files and subdirectories from the specified source
    folder to the specified destination folder. It supports recursive copying
    and provides progress feedback.

.PARAMETER Source
    The path of the source folder to copy data from.

.PARAMETER Destination
    The path of the destination folder to copy data to.

.PARAMETER Force
    Overwrites existing files in the destination folder.

.EXAMPLE
    .\copy-data.ps1 -Source "C:\Data\Source" -Destination "C:\Data\Backup"

.EXAMPLE
    .\copy-data.ps1 -Source "C:\Data\Source" -Destination "C:\Data\Backup" -Force
#>

param (
    [Parameter(Mandatory = $true, HelpMessage = "Path of the source folder")]
    [string]$Source,

    [Parameter(Mandatory = $true, HelpMessage = "Path of the destination folder")]
    [string]$Destination,

    [Parameter(Mandatory = $false, HelpMessage = "Overwrite existing files")]
    [switch]$Force
)

# Validate that the source folder exists
if (-not (Test-Path -Path $Source -PathType Container)) {
    Write-Error "Source folder '$Source' does not exist."
    exit 1
}

# Create the destination folder if it does not exist
if (-not (Test-Path -Path $Destination -PathType Container)) {
    Write-Host "Destination folder '$Destination' does not exist. Creating it..."
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
}

# Get all items in the source folder
$items = Get-ChildItem -Path $Source -Recurse

if ($items.Count -eq 0) {
    Write-Host "No files found in source folder '$Source'."
    exit 0
}

Write-Host "Copying $($items.Count) item(s) from '$Source' to '$Destination'..."

$copiedCount = 0
$skippedCount = 0
$errorCount = 0

foreach ($item in $items) {
    # Calculate the relative path and destination path
    $relativePath = [System.IO.Path]::GetRelativePath($Source, $item.FullName)
    $destPath = Join-Path -Path $Destination -ChildPath $relativePath

    try {
        if ($item -is [System.IO.DirectoryInfo]) {
            # Create subdirectory in destination if it doesn't exist
            if (-not (Test-Path -Path $destPath -PathType Container)) {
                New-Item -ItemType Directory -Path $destPath -Force | Out-Null
                Write-Host "  Created directory: $relativePath"
            }
        } else {
            # Copy file to destination
            if ((Test-Path -Path $destPath) -and -not $Force) {
                Write-Warning "  Skipping (already exists): $relativePath"
                $skippedCount++
            } else {
                Copy-Item -Path $item.FullName -Destination $destPath -Force
                Write-Host "  Copied: $relativePath"
                $copiedCount++
            }
        }
    } catch {
        Write-Error "  Failed to copy '$relativePath': $_"
        $errorCount++
    }
}

Write-Host ""
Write-Host "Copy complete."
Write-Host "  Files copied : $copiedCount"
Write-Host "  Files skipped: $skippedCount"
Write-Host "  Errors       : $errorCount"

if ($errorCount -gt 0) {
    exit 1
}
