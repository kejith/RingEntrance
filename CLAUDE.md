# Ring Entrance

WoW: Forever addon (public, GPL-3.0): a random wrestler makes an entrance on every level up. Released on GitHub, CurseForge and Wago.

## Core Rules

- Public repository: never commit account numbers, private paths, hostnames, character or personal names. Machine-specific details belong in `CLAUDE.local.md` (gitignored). `just check` runs the privacy scan.
- Releases: raise `## Version:` and add a `CHANGELOG.md` section, then push to `main`. CI tags and publishes. Never create tags or releases by hand.
- Only original wrestlers, names, moves and tunes. No real wrestlers, no themes, logos or likenesses of a wrestling company, not even in texts or keywords.
- The winner has the player's race, the opponent the other faction. The show never covers the screen in combat.
- User interface texts go through `ns.L` with a German translation in `Locales.lua`.

## Layout

| Path | Contents |
| --- | --- |
| `Roster.lua`, `Looks.lua` | wrestlers; figures by race with their heights |
| `Moves.lua` | choreography as keyframe tracks (attacker, victim, camera) |
| `Stage.lua` | 3D scene, ring, camera, projection |
| `Core.lua`, `Test.lua` | show loop, events, commands; test panel |
| `tests/` | the addon in Lua 5.1 against `client.lua`, package and changelog checks |
| `docs/` | text and pictures of the project pages |

## Verification

```bash
just check-fast   # seconds
just check        # what CI runs, before every push
```
