#!/usr/bin/env python3
# /// script
# requires-python = ">=3.11"
# dependencies = ["lupa>=2.0"]
# ///
"""Runs the whole addon in Lua 5.1 against a small stand-in for the game (tests/client.lua)."""
import pathlib
import re

import lupa.lua51 as lupa

ROOT = pathlib.Path(__file__).resolve().parents[1]
CLIENT = (ROOT / "tests/client.lua").read_text(encoding="utf-8")
ALLIANCE = {1, 3, 4, 7}
FRAME = 1 / 20


def files():
    toc = (ROOT / "RingEntrance.toc").read_text(encoding="utf-8")
    return [line.strip() for line in toc.splitlines() if line.strip() and not line.startswith("#")]


class Game:
    def __init__(self, race=2, faction="Horde", locale="enUS", setup=""):
        self.lua = lupa.LuaRuntime(unpack_returned_tuples=True)
        self.lua.execute(CLIENT)
        self.g = self.lua.globals()
        self.g.RACE, self.g.FACTION, self.g.LOCALE = race, faction, locale
        self.lua.execute(setup)
        self.ns = self.lua.eval("{}")
        load = self.lua.eval("function(src, name) return assert(loadstring(src, name)) end")
        for name in files():
            load((ROOT / name).read_text(encoding="utf-8"), f"={name}")("RingEntrance", self.ns)
        self.fire("ADDON_LOADED", "RingEntrance")

    def fire(self, event, *args):
        for frame in list(self.g.FRAMES.values()):
            handler = frame.scripts["OnEvent"]
            if handler:
                handler(frame, event, *args)

    def running(self):
        return self.ns.GetShow() is not None

    def play(self, index):
        """Plays one show to its end and returns how long it took."""
        self.ns.Start(index)
        root, t = self.ns.Stage.root, 0
        while self.running():
            root.scripts["OnUpdate"](root, FRAME)
            self.g.NOW += FRAME
            t += FRAME
            assert t < 20, f"show {index} does not end"
        assert not root.shown, "the stage stays on the screen"
        return t


def test_factions():
    cases = [(1, "Alliance"), (2, "Horde"), (3, "Alliance"), (4, "Alliance"), (5, "Horde"), (6, "Horde"), (7, "Alliance"), (8, "Horde"), (10, "Horde")]
    for race, faction in cases:
        game = Game(race, faction)
        for i in range(1, 21):
            assert game.ns.WrestlerLook(game.ns.Roster[i].sex, i).race == race
            assert 9 < game.play(i) < 16
        rivals = {game.ns.OpponentLook().race for _ in range(200)}
        assert all((r in ALLIANCE) != (faction == "Alliance") for r in rivals), (race, rivals)


def test_fallbacks():
    Game(setup="NOPROJECT = true").play(1)
    Game(setup="LOADFAIL = true").play(1)


def test_combat():
    game = Game()
    game.g.COMBAT = True
    game.fire("PLAYER_LEVEL_UP", 5)
    assert not game.running(), "covers the screen in a fight"
    game.g.COMBAT = False
    game.fire("PLAYER_REGEN_ENABLED")
    assert game.running(), "the show after the fight is missing"
    game.fire("PLAYER_REGEN_DISABLED")
    assert not game.running(), "a new fight has to end the show"
    game.fire("PLAYER_REGEN_ENABLED")
    assert not game.running(), "the same level up is shown twice"
    game.fire("PLAYER_LEVEL_UP", 6)
    assert game.running()


def test_panel_and_commands():
    for locale in ("enUS", "deDE"):
        game = Game(locale=locale)
        command = game.g.SlashCmdList.RINGENTRANCE
        command("test")
        buttons = [f for f in game.g.FRAMES.values() if f.scripts["OnClick"]]
        assert len(buttons) == 27
        for b in buttons:
            b.scripts["OnClick"](b)
        for text in ("", "3", "stop", "sound", "scale 1.2", "list", "help"):
            command(text)
        assert game.g.RingEntranceDB.scale == 1.2


def test_locale():
    used = set()
    for name in files():
        used |= set(re.findall(r'\bL\["(.+?)"\]', (ROOT / name).read_text(encoding="utf-8")))
    known = set(Game().ns.deDE.keys())
    assert used == known, f"missing: {used - known}, unused: {known - used}"


def test_sounds():
    game = Game()
    assert len(game.ns.Roster) == 20
    for i in range(1, 21):
        assert (ROOT / f"sounds/intro{i:02d}.ogg").is_file()
        assert game.ns.Moves[game.ns.Roster[i].move], i


if __name__ == "__main__":
    for name, test in list(globals().items()):
        if name.startswith("test_"):
            test()
            print("ok", name)
