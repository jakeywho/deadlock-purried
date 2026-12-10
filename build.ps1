# builds every version into dist\<name>\pak01_dir.vpk
#
# needs CSDK 12 (for resourcecompiler + vpk). run from the repo folder:
#   .\build.ps1 -Csdk "C:\path\to\Reduced_CSDK_12"

param(
    [Parameter(Mandatory = $true)][string]$Csdk,
    [string]$Addon = "purried"
)

$ErrorActionPreference = "Stop"

$rc       = Join-Path $Csdk "game\bin\win64\resourcecompiler.exe"
$vpkTool  = Join-Path $Csdk "game\bin\win64\vpk.exe"
$content  = Join-Path $Csdk "content\citadel_addons\$Addon"
$game     = Join-Path $Csdk "game\citadel_addons\$Addon"
$shared   = "sounds\player\melee\shared"
$repo     = $PSScriptRoot
$dist     = Join-Path $repo "dist"
$nums     = "05", "06", "07", "08", "16", "18", "19"

foreach ($tool in $rc, $vpkTool) {
    if (-not (Test-Path $tool)) { throw "can't find $tool" }
}

function Reset-Addon {
    foreach ($d in $content, $game) {
        if (Test-Path $d) { Remove-Item $d -Recurse -Force }
        New-Item $d -ItemType Directory | Out-Null
    }
}

function Compile($file) {
    & $rc -i $file
    if ($LASTEXITCODE -ne 0) { throw "resourcecompiler failed on $file" }
}

function Pack($name) {
    $stage = Join-Path $env:TEMP "purried_$name"
    if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
    New-Item $stage -ItemType Directory | Out-Null

    # only the compiled files go in the vpk
    Get-ChildItem $game -Recurse -File -Include *.vsnd_c, *.vsndevts_c | ForEach-Object {
        $rel  = $_.FullName.Substring($game.Length + 1)
        $dest = Join-Path $stage $rel
        New-Item (Split-Path $dest) -ItemType Directory -Force | Out-Null
        Copy-Item $_.FullName $dest
    }

    & $vpkTool $stage
    if ($LASTEXITCODE -ne 0) { throw "vpk failed for $name" }

    $out = Join-Path $dist $name
    New-Item $out -ItemType Directory -Force | Out-Null
    Move-Item "$stage.vpk" (Join-Path $out "pak01_dir.vpk") -Force
    Remove-Item $stage -Recurse -Force
    Write-Host "built $name"
}

if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }

# single versions: replace melee_parry_success with one take
foreach ($n in $nums) {
    Reset-Addon
    $dir = Join-Path $content $shared
    New-Item $dir -ItemType Directory -Force | Out-Null
    $wav = Join-Path $dir "melee_parry_success.wav"
    Copy-Item (Join-Path $repo "sounds\purried_$n.wav") $wav
    Compile $wav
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
