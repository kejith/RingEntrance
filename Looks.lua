local _, ns = ...

-- Creature display ids of ordinary townsfolk and fighters, chosen because they
-- look like they could step into a ring. The index is the race id.
-- h: standing height in yards, male and female.
local LOOKS = {
    [1] = { h = { 2.00, 1.90 }, m = { 3629, 11804, 127952, 16608, 16609, 144257 }, f = { 176, 1287, 1297, 1300, 1612 } }, -- human
    [2] = { h = { 2.25, 2.05 }, m = { 3950, 8891, 9577, 116307, 126593, 140307, 11895, 142413 }, f = { 1312, 1380, 1868, 1874, 2577, 3564, 3850 } }, -- orc
    [3] = { h = { 1.60, 1.50 }, m = { 6568, 6845, 9283, 11740, 3513 }, f = { 1766, 1839, 1927, 2286, 3056, 3062 } }, -- dwarf
    [4] = { h = { 2.40, 2.25 }, m = { 136165, 138358, 145231, 1703, 1704, 1706 }, f = { 1682, 1705, 1707, 1710, 1714, 1716, 1719 } }, -- night elf
    [5] = { h = { 2.00, 1.90 }, m = { 1578, 1580, 1583, 1585, 1588, 1589 }, f = { 1603, 1634, 1636, 2658, 2659, 2666, 2672 } }, -- undead
    [6] = { h = { 2.75, 2.60 }, m = { 10049, 10050, 143079, 147922, 1624, 2083, 2086, 2087 }, f = { 2113, 2901, 3770, 3780, 3784 } }, -- tauren
    [7] = { h = { 1.15, 1.05 }, m = { 1832, 2872, 2897, 2950, 3107, 3118, 3482 }, f = { 7138, 9818, 9821, 10008, 11175 } }, -- gnome
    [8] = { h = { 2.50, 2.35 }, m = { 4609, 3608, 3986, 3991, 3997, 4001, 4003 }, f = { 1882, 1897, 3990, 3992, 3998, 4002, 4080 } }, -- troll
}

local RIVALS = {
    Horde = { 1, 3, 4, 7 },
    Alliance = { 2, 5, 6, 8 },
}

local function look(race, sex, index)
    local entry = LOOKS[race]
    local pool = entry[sex]
    return {
        race = race,
        display = pool[(index - 1) % #pool + 1],
        height = entry.h[sex == "m" and 1 or 2],
    }
end

-- The wrestler always has the player's race. Races without a list of looks
-- borrow the player's own character instead.
function ns.WrestlerLook(sex, index)
    local _, _, race = UnitRace("player")
    if LOOKS[race] then
        return look(race, sex, index)
    end
    return { race = race, height = 2.1 }
end

-- The opponent always comes from the other faction.
function ns.OpponentLook()
    local rivals = RIVALS[UnitFactionGroup("player")] or RIVALS.Horde
    local race = rivals[math.random(#rivals)]
    return look(race, math.random(2) == 1 and "m" or "f", math.random(100))
end

ns.LOOKS = LOOKS
