local _, ns = ...

-- The English text is the key. A missing translation falls back to it.
local deDE = {
    ["sound off"] = "Ton aus",
    ["sound on"] = "Ton an",
    ["muted"] = "stumm",
    ["no sound (%s not playable, or game sound is off)"] = "kein Ton (%s nicht abspielbar, oder Spielton ist aus)",
    ["scale %s"] = "Größe %s",
    ["/ring test, /ring [1-20], /ring list, /ring stop, /ring sound, /ring scale 0.5-2"] = "/ring test, /ring [1-20], /ring list, /ring stop, /ring sound, /ring scale 0.5-2",
    ["Test mode"] = "Testmodus",
    ["Test level-up"] = "Level-up testen",
    ["Play all"] = "Alle nacheinander",
    ["Stop"] = "Stopp",
    ["Sound on/off"] = "Ton an/aus",
    ["Flip tilt"] = "Kippen umkehren",
    ["tilt flipped"] = "Kippen umgekehrt",
    ["tilt normal"] = "Kippen normal",
    ["Smaller"] = "Kleiner",
    ["Larger"] = "Größer",
    ["Click a wrestler."] = "Klick auf einen Wrestler.",
}

ns.L = setmetatable(GetLocale() == "deDE" and deDE or {}, {
    __index = function(_, key)
        return key
    end,
})
ns.deDE = deDE
