# Project pages

Texts and pictures of the pages on CurseForge and Wago. They are updated by hand; the releases themselves are uploaded by `release.yml`.

| Field | Value |
| --- | --- |
| Project | Ring Entrance (ID 1907022) |
| Wago | `ring-entrance` (ID aNDD9pNo) |
| Summary | A random wrestler makes an entrance and hits a finisher in a full-screen 3D ring on every level up. |
| License | GNU General Public License version 3 (GPLv3) |
| Logo | `logo.png` |
| Game version | World of Warcraft: Forever |

The text is in `curseforge-description.md`, the banner and the pictures are in `store/`. The description loads its pictures from the branch `main`. `just store-status` says what changed since the last release.

## The pictures

`just store` paints them from `build/frames` (ignored by git): single moments of the show, recorded by running the addon with `tests/client.lua` and rendered with models exported from the game. The font of the game is needed as `build/gameart/FRIZQT__.TTF`. After a change to a move that is shown, record its frame again. Real screenshots from the game are welcome as a replacement.
