# Ring Entrance

[![CI](https://github.com/kejith/RingEntrance/actions/workflows/ci.yml/badge.svg)](https://github.com/kejith/RingEntrance/actions/workflows/ci.yml)

![Ring Entrance](docs/store/banner.jpg)

World of Warcraft addon for WoW: Forever (`16001`). On every level up a random wrestler makes an entrance and finishes off an opponent in a full-screen 3D ring. The winner has the race of your character, the opponent comes from the other faction.

All twenty wrestlers, their names and their tunes are made up for this addon. It has no connection to any wrestling company or real wrestler.

## Installation

Unpack the zip of the [latest release](https://github.com/kejith/RingEntrance/releases/latest) into `World of Warcraft\_forever_\Interface\AddOns`, so that the folder `RingEntrance` sits directly inside `AddOns`, and restart the game.

## Commands

| Command | Effect |
| --- | --- |
| `/ring` | Start a random show |
| `/ring 1` to `/ring 20` | Start the show of this wrestler |
| `/ring stop` | End the show |
| `/ring test` | Panel with all wrestlers, sound, size and tilt |
| `/ring sound` | Switch the tunes on or off |
| `/ring scale 0.5-2` | Size of the figures |
| `/ring list` | Name all wrestlers |

A level up in combat is shown after the fight, and a new fight ends the show.

## Your own music

Put `custom01.mp3` to `custom20.mp3` into the folder `sounds` and restart the game: each replaces the tune of the wrestler with that number. Keep a copy, an update by an addon manager can remove it. Names, titles and colors are in `Roster.lua`.

## How it works

Addons can only show models and animations the game already has. `Stage.lua` puts two of them into a `ModelScene` and draws the ring through the same camera. `Moves.lua` holds the choreography: keyframes for both figures and the camera, with positions, rotations and animations of the game. `Looks.lua` lists the figures by race.

## Development

```bash
just check-fast   # the addon in Lua 5.1 against a stand-in for the game, and the privacy check
just check        # what CI runs
just install      # copy the addon into the game folder
```

The tunes are synthesized by `scripts/make_intros.py` (needs ffmpeg). The project page is described in [docs/curseforge.md](docs/curseforge.md).

## Releases

Raise `## Version:` in `RingEntrance.toc`, add a section to `CHANGELOG.md` and push to `main`: CI tags the version and publishes it to GitHub, CurseForge and Wago.

## License

GPL-3.0, see [LICENSE](LICENSE). The game models belong to Blizzard Entertainment and are not part of this repository.
