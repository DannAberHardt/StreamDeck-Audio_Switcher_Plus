<#
.SYNOPSIS
Moves keys made with Audio Switcher (Fred Emmott) or Audio Switcher Plus (Morgan Scruggs) over to Audio Device Switcher.

.DESCRIPTION
Stream Deck keeps every key in its profiles (%APPDATA%\Elgato\StreamDeck\ProfilesV3\...\manifest.json), with the
action's UUID and the settings the plugin saved. This rewrites the actions of the older plugins to this plugin's -
the action's UUID and the plugin it belongs to - and leaves their settings, title, images and place as they are. The
plugin converts the settings when it reads them, as it does for its own older keys: Audio Switcher's and Audio
Switcher Plus 1.1.0's "Set" and "Toggle" keys become "Switch Audio Device" keys with their devices.

Plugins and actions it moves over (each action keeps its last part, such as .toggle):
  com.fredemmott.audiooutputswitch               .set .toggle
  com.morganscruggs.audioswitcherplus            .set .toggle .soundcontrolpanel .soundsettings .volume
  com.morgan-scruggs.audioswitcherplus-node      (the same)
  com.morgan-scruggs.audioswitcherplus-node-demo (the same)

Stream Deck must be fully quit, or it writes its own copy of the profiles back over the change - install.ps1 runs
this while Stream Deck is closed. Each changed profile is first copied into profile-backups\<date and time>\ at the
repo root, under the same path. Running it again changes nothing: there's nothing left to move.

Device icons, colors and custom icons that Audio Switcher Plus kept in its global settings aren't moved: Stream Deck
keeps those per plugin, apart from the profiles.

  powershell -ExecutionPolicy Bypass -File migrate-profiles.ps1 [-DryRun]

.PARAMETER DryRun
Only list the keys that would be moved, changing nothing (Stream Deck can keep running).

.PARAMETER ProfilesDir
The profiles folder to work on - Stream Deck's own by default. Another one (a copy, for trying this out) is changed
whether Stream Deck runs or not.
#>
param(
    [switch]$DryRun,
    [string]$ProfilesDir = (Join-Path $env:APPDATA "Elgato\StreamDeck\ProfilesV3")
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$profilesDir = (Resolve-Path -LiteralPath $ProfilesDir -ErrorAction SilentlyContinue).Path
$ownProfiles = $profilesDir -eq (Join-Path $env:APPDATA "Elgato\StreamDeck\ProfilesV3")
$newPlugin = "com.dannaberhardt.audiodeviceswitcher"
$version = (Get-Content (Join-Path $root "shared\VERSION") -TotalCount 1).Trim() + ".0"
$oldPlugins = @(
    "com.fredemmott.audiooutputswitch",
    "com.morganscruggs.audioswitcherplus",
    "com.morgan-scruggs.audioswitcherplus-node",
    "com.morgan-scruggs.audioswitcherplus-node-demo"
)
$actions = "set|toggle|soundcontrolpanel|soundsettings|volume"

if (-not $profilesDir) {
    Write-Host "  No Stream Deck profiles at $ProfilesDir - nothing to move."
    return
}
if (-not $DryRun -and $ownProfiles -and (Get-Process StreamDeck -ErrorAction SilentlyContinue)) {
    throw "Stream Deck is running - quit it first (install.ps1 does), or it writes its profiles back over the change."
}

# Longest first, so "...-node-demo" isn't taken for "...-node".
$oldPattern = ($oldPlugins | Sort-Object Length -Descending | ForEach-Object { [regex]::Escape($_) }) -join "|"
# An action's own UUID - "UUID": "<old plugin>.<action>" - and the plugin it belongs to, {"Name": ..., "UUID": "<old
# plugin>", "Version": ...}. The JSON is changed as text, so everything else in the file stays exactly as it was.
$actionRegex = [regex]"(""UUID""\s*:\s*"")(?:$oldPattern)\.($actions)("")"
$pluginRegex = [regex]"""Plugin""\s*:\s*\{[^{}]*?""UUID""\s*:\s*""(?:$oldPattern)""[^{}]*\}"
$newPluginJson = """Plugin"":{""Name"":""Audio Device Switcher"",""UUID"":""$newPlugin"",""Version"":""$version""}"

$utf8 = New-Object System.Text.UTF8Encoding($false)
$backupDir = Join-Path $root ("profile-backups\" + (Get-Date -Format "yyyy-MM-dd_HH-mm-ss"))
$moved = 0

foreach ($file in Get-ChildItem $profilesDir -Recurse -Filter manifest.json) {
    $bytes = [System.IO.File]::ReadAllBytes($file.FullName)
    $hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
    $text = $utf8.GetString($bytes, $(if ($hasBom) { 3 } else { 0 }), $bytes.Length - $(if ($hasBom) { 3 } else { 0 }))
    $found = $actionRegex.Matches($text)
    if ($found.Count -eq 0) { continue }

    $relative = $file.FullName.Substring($profilesDir.Length + 1)
    foreach ($match in $found) {
        $old = $match.Value -replace '^"UUID"\s*:\s*"|"$', ''
        Write-Host ("  {0}: {1} -> {2}.{3}" -f $relative, $old, $newPlugin, $match.Groups[2].Value)
    }
    $moved += $found.Count
    if ($DryRun) { continue }

    $target = Join-Path $backupDir $relative
    New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
    Copy-Item -LiteralPath $file.FullName -Destination $target

    $text = $actionRegex.Replace($text, "`${1}$newPlugin.`${2}`${3}")
    $text = $pluginRegex.Replace($text, $newPluginJson)
    $out = $utf8.GetBytes($text)
    if ($hasBom) { $out = [byte[]](0xEF, 0xBB, 0xBF) + $out }
    [System.IO.File]::WriteAllBytes($file.FullName, $out)
}

if ($moved -eq 0) { Write-Host "  No keys of the older plugins to move." }
elseif ($DryRun) { Write-Host "  $moved key(s) would be moved (dry run - nothing changed)." }
else { Write-Host "  Moved $moved key(s). Backups of the changed profiles: $backupDir" }
