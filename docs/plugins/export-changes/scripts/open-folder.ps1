# Opens the "Export to" folder from the plugin's settings in Explorer.
$ErrorActionPreference = "Stop"
$outDir = $env:SERN_SETTING_OUT_DIR
if (-not (Test-Path -LiteralPath $outDir -PathType Container)) { throw "The folder to export to doesn't exist: $outDir" }
Invoke-Item -LiteralPath $outDir
