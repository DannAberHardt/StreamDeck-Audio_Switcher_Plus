<#
.SYNOPSIS
Builds the Audio Device Switcher plugin (the native exe) and, with -Package, packs it as a .streamDeckPlugin file.

.DESCRIPTION
Doesn't touch Stream Deck, which keeps running throughout - install.ps1 installs what this builds, separately:
  1. Builds the exe plugin with CMake (configuring audio-switcher-exe\build the first time) into the repo's own
     plugin folder, com.dannaberhardt.audiodeviceswitcher.sdPlugin - with the build's own copy into Stream Deck's
     Plugins folder turned off (SYNC_TO_STREAMDECK=0), since that fails while Stream Deck runs.
  2. With -Package, packs that folder into dist\ with Elgato's Stream Deck CLI (run through npx, so it needs
     Node.js), ready to share or attach to a GitHub release.

Run it from anywhere:
  powershell -ExecutionPolicy Bypass -File build-all.ps1 [-Package] [-Configuration Debug]

Needs Visual Studio 2022 (or its Build Tools) with the "Desktop development with C++" workload, which brings
CMake 3.28+ with it - see audio-switcher-exe\README.md.

.PARAMETER Package
Also pack the built plugin into dist\ as a .streamDeckPlugin file.

.PARAMETER Configuration
The CMake configuration to build: RelWithDebInfo (the default) or Debug.
#>
param(
    [switch]$Package,
    [ValidateSet("RelWithDebInfo", "Debug")][string]$Configuration = "RelWithDebInfo"
)

$root = $PSScriptRoot
$pluginFolder = "com.dannaberhardt.audiodeviceswitcher.sdPlugin"
# The version of Elgato's Stream Deck CLI that -Package runs.
$streamDeckCli = "@elgato/cli@1.9.0"

function Invoke-Step([string]$Name, [scriptblock]$Command) {
    Write-Host "`n== $Name" -ForegroundColor Cyan
    # Any error in the step (a missing command, say) stops the build, and a stale exit code from an earlier
    # step can't pass for success.
    $ErrorActionPreference = "Stop"
    $global:LASTEXITCODE = 0
    & $Command
    if ($LASTEXITCODE -ne 0) { throw "$Name failed (exit code $LASTEXITCODE)." }
}

# CMake: from PATH, else a standalone install, else the copy Visual Studio (or its Build Tools) brings along.
function Find-CMake {
    $onPath = Get-Command cmake -ErrorAction SilentlyContinue
    if ($onPath) { return $onPath.Source }
    $standalone = "C:\Program Files\CMake\bin\cmake.exe"
    if (Test-Path $standalone) { return $standalone }
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path $vswhere) {
        $vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
        if ($vs) {
            $bundled = Join-Path $vs "Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
            if (Test-Path $bundled) { return $bundled }
        }
    }
    throw "CMake not found - install Visual Studio 2022 (or its Build Tools) with the C++ workload, or CMake itself."
}

$cmake = Find-CMake
Write-Host "Using $cmake"

# The build reads this and skips copying itself into Stream Deck's Plugins folder; install.ps1 installs instead.
$env:SYNC_TO_STREAMDECK = "0"

$exeDir = Join-Path $root "audio-switcher-exe"
$buildDir = Join-Path $exeDir "build"
if (-not (Test-Path (Join-Path $buildDir "CMakeCache.txt"))) {
    Invoke-Step "Configuring" { & $cmake -S $exeDir -B $buildDir }
}
Invoke-Step "Building ($Configuration)" { & $cmake --build $buildDir --config $Configuration --target install --parallel }

if ($Package) {
    # npx.cmd rather than plain npx: PowerShell would pick Node's npx.ps1 shim, which garbles arguments containing
    # spaces. Node.js isn't always on PATH in a new shell after installing it (e.g. with winget).
    if (-not (Get-Command npx.cmd -ErrorAction SilentlyContinue)) { $env:PATH = "C:\Program Files\nodejs;" + $env:PATH }
    if (-not (Get-Command npx.cmd -ErrorAction SilentlyContinue)) { throw "npx not found - install Node.js to package." }
    $plugin = Join-Path $root $pluginFolder
    $dist = Join-Path $root "dist"
    Invoke-Step "Packaging into dist\" {
        npx.cmd --yes $streamDeckCli pack $plugin --output $dist --force --no-update-check
    }
}

Write-Host "`nBuilt $pluginFolder. Install it into Stream Deck with install.ps1." -ForegroundColor Green
