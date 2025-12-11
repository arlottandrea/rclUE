# Populate Plugins\rclUE\ThirdParty\Win64\ros from a ROS 2 prefix
# Usage (PowerShell):
#   .\populate_ros.ps1 -RosPrefix "C:\path\to\pixi\envs\ros2-jazzy\Library" -WorkspaceInstall "C:\path\to\ws\install"
#
# If -WorkspaceInstall is provided, its include/lib/bin will overlay on top of the base prefix (useful for source-built packages).

param(
    [Parameter(Mandatory = $true)]
    [string]$RosPrefix,
    [Parameter(Mandatory = $false)]
    [string]$WorkspaceInstall = ""
)

$ErrorActionPreference = "Stop"

function Copy-Tree($source, $dest, $filter) {
    if (-not (Test-Path $source)) { return }
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    robocopy $source $dest $filter /E | Out-Null
}

$dstRoot = Join-Path $PSScriptRoot "ros"
$dstInclude = Join-Path $dstRoot "include"
$dstLib     = Join-Path $dstRoot "lib"
$dstBin     = Join-Path $dstRoot "bin"

Write-Host "Populating rclUE ThirdParty ROS from: $RosPrefix"
New-Item -ItemType Directory -Force -Path $dstRoot | Out-Null

Copy-Tree (Join-Path $RosPrefix "include") $dstInclude "*.*"
Copy-Tree (Join-Path $RosPrefix "lib")     $dstLib     "*.lib"
Copy-Tree (Join-Path $RosPrefix "bin")     $dstBin     "*.dll"

if ($WorkspaceInstall -ne "") {
    Write-Host "Overlaying workspace install: $WorkspaceInstall"
    Copy-Tree (Join-Path $WorkspaceInstall "include") $dstInclude "*.*"
    Copy-Tree (Join-Path $WorkspaceInstall "lib")     $dstLib     "*.lib"
    Copy-Tree (Join-Path $WorkspaceInstall "bin")     $dstBin     "*.dll"
}

Write-Host "Done. Verify all files come from the same ROS build/RMW and rebuild the project."
