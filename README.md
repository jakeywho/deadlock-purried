# deadlock-purried

Replaces the parry sound in Deadlock with bananas_only saying "parried" (sounds more like "purried").

## Versions

| version | clip |
|---|---|
| purried_05 | uppercut parry |
| purried_06 | parries |
| purried_07 | parry king |
| purried_08 | parry king |
| purried_16 | the master of melee |
| purried_18 | 1700+ GAMES ON BEBOP |
| purried_19 | Love you bananas |
| purried_random | picks one of the above every parry |

All clips are from his Twitch channel, cleaned up and volume matched. The source wavs are in `sounds/`.

## Install

1. Make an `addons` folder in `Deadlock\game\citadel` if you don't have one
2. Open `Deadlock\game\citadel\gameinfo.gi` and add `Game citadel/addons` in SearchPaths, above `Game citadel`
3. Put the `pak01_dir.vpk` from the version you want in `addons`. If you already have a pak01 there, rename it to the next free number (pak02_dir.vpk etc)

Only use one version at a time.

Game updates sometimes reset gameinfo.gi, just add the line again.

## Notes

- The single versions replace `sounds/player/melee/shared/melee_parry_success.vsnd`. The game also plays that sound when your rank is protected in ranked, so you'll hear it there too
- The random version ships its own `soundevents/player.vsndevts` so it can list all the takes. If a game update changes that file the random version needs rebuilding, and it won't work with other mods that change player sounds

## Building

Needs CSDK 12 on Windows. From the repo folder in PowerShell:

```
.\build.ps1 -Csdk "C:\path\to\Reduced_CSDK_12"
```

`-Csdk` is the folder with `csdkcfg.exe` in it. It compiles the sounds with resourcecompiler and packs them with `vpk.ps1`, so nothing else is needed.

Each version ends up in `dist\<version>\pak01_dir.vpk`.

`random/soundevents/player.vsndevts` is the game's file with only the `Player.Melee.Parry.Success.Shared` event changed. Taken from the 2026-12-07 game files.
