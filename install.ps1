<#
.SYNOPSIS
Installs the built Audio Device Switcher plugin into Stream Deck.

.DESCRIPTION
Copies what build-all.ps1 built (the plugin folder at the repo root) into %APPDATA%\Elgato\StreamDeck\Plugins\.
Stream Deck has to be fully quit for that - its main process holds files open in its Plugins folder, so they can't
be replaced while it runs - so this closes it, copies the plugin in, and starts it again, even if the copy failed.
If the plugin hasn't been built, Stream Deck isn't closed at all.

While Stream Deck is closed, it also moves keys made with the older plugins - Audio Switcher (Fred Emmott) and Audio
Switcher Plus (Morgan Scruggs) - over to this one, keeping their settings (see migrate-profiles.ps1, which backs up
each profile it changes into profile-backups\). -SkipMigration leaves them as they are.

Run it from anywhere, after build-all.ps1:
  powershell -ExecutionPolicy Bypass -File install.ps1 [-SkipMigration]

.PARAMETER SkipMigration
Don't move keys of the older plugins over.
#>
param([switch]$SkipMigration)

$root = $PSScriptRoot
$streamDeckExe = "C:\Program Files\Elgato\StreamDeck\StreamDeck.exe"
$pluginsDir = Join-Path $env:APPDATA "Elgato\StreamDeck\Plugins"
# The built plugin folder at the repo root, installed under the same name, with a file only its build makes.
$plugins = [ordered]@{
    "com.dannaberhardt.audiodeviceswitcher.sdPlugin" = "audiodeviceswitcher.exe"
}

if (-not (Test-Path $pluginsDir)) { throw "Stream Deck's Plugins folder isn't at $pluginsDir - is Stream Deck installed?" }

$built = @($plugins.Keys | Where-Object { Test-Path (Join-Path $root (Join-Path $_ $plugins[$_])) })
foreach ($name in $plugins.Keys) {
    if ($built -notcontains $name) { Write-Warning "$name hasn't been built - leaving it out (run build-all.ps1)." }
}
if ($built.Count -eq 0) { throw "Nothing has been built yet - run build-all.ps1 first." }

Write-Host "`n== Installing into Stream Deck" -ForegroundColor Cyan
# Stream Deck must quit on its own, never be killed: it writes the plugins' global settings (a key in Credential
# Manager, the encrypted settings in the registry) at different times, and killing it in between leaves them
# unreadable - every picked icon is lost. So it's asked to close, and if it doesn't, you're asked to quit it.
if (Get-Process StreamDeck -ErrorAction SilentlyContinue) {
    & taskkill.exe /IM StreamDeck.exe 2>&1 | Out-Null
    for ($i = 0; $i -lt 30 -and (Get-Process StreamDeck -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Milliseconds 500 }
    if (Get-Process StreamDeck -ErrorAction SilentlyContinue) {
        Write-Host "  Quit Stream Deck now (tray icon -> Quit Stream Deck) - waiting up to 2 minutes..." -ForegroundColor Yellow
        for ($i = 0; $i -lt 240 -and (Get-Process StreamDeck -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Milliseconds 500 }
        if (Get-Process StreamDeck -ErrorAction SilentlyContinue) { throw "Stream Deck is still running - quit it and run install.ps1 again." }
    }
}
# The plugin's own process may outlive Stream Deck for a moment; it holds no settings, so it may be stopped.
Get-Process audiodeviceswitcher -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500
try {
    foreach ($name in $built) {
        $installed = Join-Path $pluginsDir $name
        # A link back to the repo (a development setup) already sees every build.
        if ((Test-Path $installed) -and (Get-Item $installed -Force).LinkType) {
            Write-Host "  $name is a link to the build - nothing to copy"
            continue
        }
        # Files can stay locked for a moment after Stream Deck and its plugins exit, so retry briefly.
        for ($attempt = 1; ; $attempt++) {
            try {
                # Replaces what's in the folder rather than the folder itself: a program working in it (a terminal,
                # or a window the plugin opened) keeps the folder from being removed, but not its contents.
                New-Item -ItemType Directory -Force $installed | Out-Null
                Get-ChildItem -LiteralPath $installed -Force | Remove-Item -Recurse -Force -ErrorAction Stop
                Copy-Item -Path (Join-Path (Join-Path $root $name) "*") -Destination $installed -Recurse -Force -ErrorAction Stop
                # The exe's debug symbols are for debugging locally, not for Stream Deck (the package leaves
                # them out too, via .sdignore).
                Get-ChildItem -LiteralPath $installed -Filter *.pdb -Recurse | Remove-Item -Force
                break
            }
            catch {
                if ($attempt -ge 5) { throw "Couldn't install $name into Stream Deck: $($_.Exception.Message)" }
                Start-Sleep -Seconds 1
            }
        }
        Write-Host "  Installed $name"
    }
    Write-Host "`nInstalled $($built.Count) of $($plugins.Count) plugins." -ForegroundColor Green

    if (-not $SkipMigration) {
        Write-Host "`n== Moving keys of the older plugins over" -ForegroundColor Cyan
        # Its own failure doesn't undo the install; Stream Deck is started again either way.
        try { & (Join-Path $root "migrate-profiles.ps1") }
        catch { Write-Warning "Couldn't move the older plugins' keys: $($_.Exception.Message)" }
    }
}
finally {
    Write-Host "`n== Starting Stream Deck" -ForegroundColor Cyan
    if (Test-Path $streamDeckExe) { Start-Process $streamDeckExe }
    else { Write-Warning "Stream Deck isn't at $streamDeckExe - start it yourself." }
}
