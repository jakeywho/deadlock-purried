# deadlock-purried

Replaces the parry sound in Deadlock with bananas_only saying "parried" (sounds more like "purried").

## Versions

| version | clip |
|---|---|
| purried_1 | uppercut parry |
| purried_2 | parries |
| purried_3 | parry king |
| purried_4 | parry king |
| purried_5 | the master of melee |
| purried_6 | 1700+ GAMES ON BEBOP |
| purried_7 | Love you bananas |
| purried_random | picks one of the above every parry |

All clips are from his Twitch channel, cleaned up and volume matched. The source wavs are in `sounds/`.

## Install

1. Make an `addons` folder in `Deadlock\game\citadel` if you don't have one
2. Open `Deadlock\game\citadel\gameinfo.gi` and add `Game citadel/addons` in SearchPaths, above `Game citadel`
3. Put the `pak01_dir.vpk` from the version you want in `addons`. If you already have a pak01 there, rename it to the next free number (pak02_dir.vpk etc)

Only use one version at a time.

Game updates sometimes reset gameinfo.gi, just add the line again.

## Notes

- Every version ships its own `soundevents/player.vsndevts` with the parry 12db louder (18db in the random version). If a game update changes that file the mod needs rebuilding, and it won't work with other mods that change player sounds
- The single versions replace `sounds/player/melee/shared/melee_parry_success.vsnd`. The game also plays that sound when your rank is protected in ranked, so you'll hear it there too (at normal volume)

## Building

Needs CSDK 12 on Windows. From the repo folder in PowerShell:

```
.\build.ps1 -Csdk "C:\path\to\Reduced_CSDK_12"
```

`-Csdk` is the folder with `csdkcfg.exe` in it. It compiles the sounds with resourcecompiler and packs them with `vpk.ps1`, so nothing else is needed.

Each version ends up in `dist\<version>\pak01_dir.vpk`.

`single/` and `random/` have the game's `player.vsndevts` with only the `Player.Melee.Parry.Success.Shared` event changed. Taken from the 2026-12-07 game files.
