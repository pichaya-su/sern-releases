# Copies the repository's changed files into a new folder, keeping their paths. Everything it
# needs comes from the plugin's settings, which SERN passes as environment variables:
#   SERN_SETTING_OUT_DIR    the "Export to" folder
#   SERN_SETTING_UNTRACKED  "true" or "false": also copy files git doesn't track yet
#   SERN_SETTING_PREFIX     the start of the new folder's name
# It runs in the open repository. With -DryRun it only lists what it would copy.
param([switch]$DryRun)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$outDir = $env:SERN_SETTING_OUT_DIR
if (-not $outDir) { throw "No folder to export to: choose one in the plugin's settings." }
if (-not (Test-Path -LiteralPath $outDir -PathType Container)) { throw "The folder to export to doesn't exist: $outDir" }
$prefix = if ($env:SERN_SETTING_PREFIX) { $env:SERN_SETTING_PREFIX } else { "changes" }

# Changed tracked files (staged or not), then, if asked, untracked ones git doesn't ignore.
$files = @(git -c core.quotePath=false diff --name-only HEAD)
if ($env:SERN_SETTING_UNTRACKED -eq "true") { $files += @(git -c core.quotePath=false ls-files --others --exclude-standard) }
# Deleted files have nothing to copy.
$files = @($files | Sort-Object -Unique | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf })
if (-not $files.Count) { "Nothing to export: no changed files."; exit 0 }

$dest = Join-Path $outDir "$prefix-$(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss')"
if ($DryRun) {
    $files
    "Would export $($files.Count) file(s) to $dest"
    exit 0
}
for ($i = 0; $i -lt $files.Count; $i++) {
    $file = $files[$i]
    Write-Output "##sern[progress] $([int](100 * $i / $files.Count)) $file"
    $target = Join-Path $dest $file
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    Copy-Item -LiteralPath $file -Destination $target
    Write-Output $file
}
"Exported $($files.Count) file(s) to $dest"
