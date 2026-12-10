# builds every version into dist\<name>\pak01_dir.vpk
#
# needs CSDK 12 for resourcecompiler. run from the repo folder:
#   .\build.ps1 -Csdk "C:\path\to\Reduced_CSDK_12"
# (the folder that has csdkcfg.exe in it)
# add -Bin bin_tools / bin_server / bin_cs2 to use a different resourcecompiler

param(
    [Parameter(Mandatory = $true)][string]$Csdk,
    [string]$Addon = "purried",
    [string]$Bin = "bin"
)

$ErrorActionPreference = "Stop"

$rc       = Join-Path $Csdk "game\$Bin\win64\resourcecompiler.exe"
$content  = Join-Path $Csdk "content\citadel_addons\$Addon"
$game     = Join-Path $Csdk "game\citadel_addons\$Addon"
$shared   = "sounds\player\melee\shared"
$repo     = $PSScriptRoot
$dist     = Join-Path $repo "dist"
$nums     = "1", "2", "3", "4", "5", "6", "7"

if (-not (Test-Path $rc)) { throw "can't find $rc" }

. (Join-Path $repo "vpk.ps1")

function Reset-Addon {
    foreach ($d in $content, $game) {
        if (Test-Path $d) { Remove-Item $d -Recurse -Force }
        New-Item $d -ItemType Directory | Out-Null
    }
    Set-Content (Join-Path $game "addoninfo.txt") "`"AddonInfo`"`r`n{`r`n}"
}

function Compile($file) {
    # csdk mixes deadlock and cs2 tools so the schemas never match exactly
    & $rc -nop4 -danger_mode_ignore_schema_mismatches -i $file
    if ($LASTEXITCODE -ne 0) { throw "resourcecompiler failed on $file" }
}

function Pack($name) {
    $out = Join-Path $dist $name
    New-Item $out -ItemType Directory -Force | Out-Null
    # only the compiled files go in the vpk
    $files = Get-ChildItem $game -Recurse -File -Include *.vsnd_c, *.vsndevts_c
    if (-not $files) { throw "nothing compiled for $name" }
    Write-Vpk -Root $game -Files $files -Out (Join-Path $out "pak01_dir.vpk")
    Write-Host "built $name"
}

if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }

# single versions: replace melee_parry_success with one take + louder soundevent
foreach ($n in $nums) {
    Reset-Addon
    $dir = Join-Path $content $shared
    New-Item $dir -ItemType Directory -Force | Out-Null
    $wav = Join-Path $dir "melee_parry_success.wav"
    Copy-Item (Join-Path $repo "sounds\purried_$n.wav") $wav
    Compile $wav
    $evDir = Join-Path $content "soundevents"
    New-Item $evDir -ItemType Directory -Force | Out-Null
    $ev = Join-Path $evDir "player.vsndevts"
    Copy-Item (Join-Path $repo "single\soundevents\player.vsndevts") $ev
    Compile $ev
    Pack "purried_$n"
}

# random version: all takes + edited soundevent that picks one each parry
Reset-Addon
$dir = Join-Path $content "$shared\purried"
New-Item $dir -ItemType Directory -Force | Out-Null
foreach ($n in $nums) {
    $wav = Join-Path $dir "purried_$n.wav"
    Copy-Item (Join-Path $repo "sounds\purried_$n.wav") $wav
    Compile $wav
}
$evDir = Join-Path $content "soundevents"
New-Item $evDir -ItemType Directory -Force | Out-Null
$ev = Join-Path $evDir "player.vsndevts"
Copy-Item (Join-Path $repo "random\soundevents\player.vsndevts") $ev
Compile $ev
Pack "purried_random"

Write-Host "done, vpks are in $dist"
