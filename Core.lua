local addonName, ns = ...
local L = ns.L

local LOAD_TIMEOUT = 3
local FADE = 0.6
local ZOOM = 1.12 -- air around the figures
local SOUNDS = "Interface\\AddOns\\" .. addonName .. "\\sounds\\"

local db
local nameText, titleText, moveText
local show -- the running entrance, or nil
local waiting -- a level up during combat, shown afterwards
local lastPick

local function say(text)
    print("|cffffcc00Ring Entrance:|r " .. text)
end

local function createText()
    local front = ns.Stage.front
    nameText = front:CreateFontString(nil, "OVERLAY")
    nameText:SetFont(STANDARD_TEXT_FONT, 64, "THICKOUTLINE")
    nameText:SetPoint("BOTTOM", 0, 150)
    titleText = front:CreateFontString(nil, "OVERLAY")
    titleText:SetFont(STANDARD_TEXT_FONT, 28, "OUTLINE")
    titleText:SetPoint("TOP", nameText, "BOTTOM", 0, -6)
    moveText = front:CreateFontString(nil, "OVERLAY")
    moveText:SetFont(STANDARD_TEXT_FONT, 76, "THICKOUTLINE")
    moveText:SetPoint("BOTTOM", 0, 140)
end

-- Tracks ---------------------------------------------------------------------

local POSE = { s = 0, d = 0, up = 0, upv = 0, yaw = 0, pitch = 0 }
local VIEW = { az = 0, tilt = 0, f = 4, s = 0, z = 1 }

-- Joins the tracks of several scenes into one and fills in what keyframes leave out.
local function join(name, defaults, scenes)
    local track, offset, last = {}, 0, defaults
    for n, part in ipairs(scenes) do
        for i, key in ipairs(part[name]) do
            local full = {
                t = key[1] + offset,
                arc = key.arc,
                ease = key.ease,
                anim = key.anim,
                from = key.from,
                speed = key.speed,
                cut = key.cut,
            }
            for field in pairs(defaults) do
                full[field] = key[field] or last[field]
            end
            -- Every move starts with a camera cut to fresh positions.
            if n == 2 and i == 1 then
                full.cut, full.jump = true, true
            end
            -- A finished turn counts as standing still for the next scene.
            if n == 3 and full.yaw and i > 1 then
                local turns = math.floor((last.yaw - full.yaw) / 360 + 0.5)
                full.yaw = full.yaw + turns * 360
            end
            track[#track + 1] = full
            last = full
        end
        offset = offset + part.len
    end
    return track, offset
end

local function eased(p, ease)
    if ease == "in" then
        return p * p
    elseif ease == "out" then
        return 1 - (1 - p) * (1 - p)
    elseif ease == "line" then
        return p
    end
    return p * p * (3 - 2 * p)
end

local function sample(track, fields, t)
    local index = 1
    for i = 2, #track do
        if track[i].t > t then
            break
        end
        index = i
    end
    local from, to = track[index], track[index + 1]
    local out = { index = index, arc = 0 }
    if not to or to.jump then
        to = from
    end
    local span = to.t - from.t
    local p = span > 0 and (t - from.t) / span or 0
    local e = eased(p, to.ease)
    for field in pairs(fields) do
        out[field] = from[field] + (to[field] - from[field]) * e
    end
    if to.arc and to ~= from then
        out.arc = to.arc * 4 * p * (1 - p)
    end
    return out
end

-- Show -----------------------------------------------------------------------

local function stop()
    if not show then
        return
    end
    if show.sound then
        StopSound(show.sound, 500)
    end
    show = nil
    ns.Stage.wrestler:ClearModel()
    ns.Stage.victim:ClearModel()
    ns.Stage.root:Hide()
end

local function animate(actor, track, state, index)
    for i = (state.index or 0) + 1, index do
        if track[i].anim then
            state.key = track[i]
            state.fresh = true
        end
    end
    state.index = index
    if state.fresh then
        state.fresh = false
        ns.Stage.Play(actor, state.key)
    end
end

local function body(pose, own)
    local k = show.k
    return {
        x = pose.d * k,
        y = pose.s * k,
        z = pose.up * show.a.height + pose.upv * show.v.height + pose.arc * show.a.height + own / 2,
        yaw = pose.yaw,
        pitch = pose.pitch,
        lift = math.max(0, pose.up + pose.arc),
    }
end

local function drawText(t)
    local entrance = t < ns.Entrance.len
    local called = t >= show.finish
    nameText:SetShown(entrance and t > 1.2)
    titleText:SetShown(entrance and t > 1.2)
    moveText:SetShown(called)
    if called then
        -- Slams in large and settles.
        local grow = math.max(0, 1 - (t - show.finish) / 0.18)
        moveText:SetScale(1 + grow * 0.9)
    end
end

local function impactAt(t)
    local latest
    for _, hit in ipairs(show.hits) do
        if t >= hit.t then
            latest = hit
        end
    end
    return latest, latest and t - latest.t
end

local function render(t)
    local Stage = ns.Stage
    local a = sample(show.aTrack, POSE, t)
    local v = sample(show.vTrack, POSE, t)
    local c = sample(show.camTrack, VIEW, t)
    local bodyA, bodyV = body(a, show.a.height), body(v, show.v.height)

    Stage.Place(Stage.wrestler, bodyA, show.a.height, db.flip)
    Stage.Place(Stage.victim, bodyV, show.v.height, db.flip)
    animate(Stage.wrestler, show.aTrack, show.aState, a.index)
    animate(Stage.victim, show.vTrack, show.vState, v.index)

    local hit, age = impactAt(t)
    local shake, flash, impact = 0, 0, nil
    if hit then
        local power = hit.final and 1 or 0.35
        shake = 0.22 * power * math.max(0, 1 - age / 0.45)
        flash = 0.55 * power * math.max(0, 1 - age / 0.16)
        if hit.final then
            hit.x, hit.y = hit.x or bodyV.x, hit.y or bodyV.y
            impact = { x = hit.x, y = hit.y, age = age }
        end
    end
    Stage.Flash(flash)

    local k = show.k
    Stage.Draw({
        az = c.az,
        tilt = c.tilt,
        f = c.f * show.view * ZOOM / db.scale,
        x = 0,
        y = c.s * k,
        z = c.z * show.view,
        shake = shake,
    }, k, { bodyA, bodyV }, impact)

    drawText(t)
    Stage.root:SetAlpha(math.max(0, math.min(t / 0.3, (show.len - t) / FADE, 1)))
end

local function update(_, elapsed)
    if not show.running then
        -- Both figures load in the background, the bell rings when they are ready.
        show.wait = show.wait + elapsed
        local ready = ns.Stage.wrestler:IsLoaded() and ns.Stage.victim:IsLoaded()
        if not ready and show.wait < LOAD_TIMEOUT then
            return
        end
        show.running = true
        show.ring = ns.Stage.Calibrate()
        elapsed = 0
    end
    show.t = show.t + elapsed
    if show.t >= show.len then
        stop()
        if ns.onFinished then
            ns.onFinished()
        end
        return
    end
    render(show.t)
end

local function playIntro(index)
    if db.muted then
        return nil, L["muted"]
    end
    local number = string.format("%02d", index)
    -- A file the player adds as customNN.mp3 wins over the built-in tune.
    local file = "custom" .. number .. ".mp3"
    local played, handle = PlaySoundFile(SOUNDS .. file, "Master")
    if not played then
        file = "intro" .. number .. ".ogg"
        played, handle = PlaySoundFile(SOUNDS .. file, "Master")
    end
    if not played then
        return nil, L["no sound (%s not playable, or game sound is off)"]:format(file)
    end
    return handle, file
end

local function pick()
    local index = math.random(#ns.Roster)
    if index == lastPick then
        index = index % #ns.Roster + 1
    end
    return index
end

local function start(index)
    stop()
    if not ns.Stage.root then
        ns.Stage.Create()
        createText()
    end
    local who = ns.Roster[index]
    local move = ns.Moves[who.move]
    lastPick = index

    show = { t = 0, wait = 0, who = who, aState = {}, vState = {}, hits = {} }
    show.a = ns.WrestlerLook(who.sex, index)
    show.v = ns.OpponentLook()
    -- Distances are written for two fighters of 2.1 yards and stretch with them.
    show.k = (show.a.height + show.v.height) / 4.2
    -- The picture has to fit the taller one, even next to a gnome.
    show.view = math.max(show.k, show.a.height / 2.25, show.v.height / 2.25)

    local scenes = { ns.Entrance, move, ns.Victory }
    show.aTrack, show.len = join("a", POSE, scenes)
    show.vTrack = join("v", POSE, scenes)
    show.camTrack = join("cam", VIEW, scenes)
    -- The last camera moves follow the winner.
    local spot = show.aTrack[#show.aTrack].s
    for i = #show.camTrack - #ns.Victory.cam + 2, #show.camTrack do
        show.camTrack[i].s = spot + 0.25
    end
    for i, t in ipairs(move.hits) do
        show.hits[i] = { t = t + ns.Entrance.len, final = i == #move.hits }
    end
    show.finish = show.hits[#show.hits].t

    nameText:SetText(who.name:upper())
    nameText:SetTextColor(unpack(who.color))
    titleText:SetText(who.title)
    moveText:SetText(who.finisher:upper() .. "!")
    moveText:SetTextColor(unpack(who.color))
    nameText:Hide()
    titleText:Hide()
    moveText:Hide()

    local Stage = ns.Stage
    Stage.SetColor(who.color)
    Stage.root:SetAlpha(0)
    Stage.root:Show()
    Stage.Dress(Stage.wrestler, show.a)
    Stage.Dress(Stage.victim, show.v)

    local soundName
    show.sound, soundName = playIntro(index)
    Stage.root:SetScript("OnUpdate", update)
    return soundName
end

local function levelUp()
    -- The show covers the whole screen, so a fight has to end first.
    if InCombatLockdown() then
        waiting = true
    else
        waiting = nil
        start(pick())
    end
end

local function command(input)
    local word, rest = input:lower():match("^%s*(%S*)%s*(.-)%s*$")
    local number = tonumber(word)
    if word == "test" then
        ns.ToggleTest()
    elseif word == "" then
        start(pick())
    elseif number and ns.Roster[number] then
        start(number)
    elseif word == "stop" then
        stop()
    elseif word == "sound" then
        db.muted = not db.muted
        say(db.muted and L["sound off"] or L["sound on"])
    elseif word == "scale" and tonumber(rest) then
        db.scale = math.min(math.max(tonumber(rest), 0.5), 2)
        say(L["scale %s"]:format(db.scale))
    elseif word == "list" then
        for i, who in ipairs(ns.Roster) do
            say(i .. ". " .. who.name .. " - " .. who.finisher)
        end
    else
        say(L["/ring test, /ring [1-20], /ring list, /ring stop, /ring sound, /ring scale 0.5-2"])
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LEVEL_UP")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:SetScript("OnEvent", function(_, event, arg)
    if event == "ADDON_LOADED" then
        if arg ~= addonName then
            return
        end
        RingEntranceDB = RingEntranceDB or {}
        db = RingEntranceDB
        db.scale = db.scale or 1
        if db.version ~= 3 then
            -- Size and mirroring meant something else before the 3D stage.
            db.version, db.scale, db.flip = 3, 1, nil
        end
    elseif event == "PLAYER_LEVEL_UP" then
        if db then
            levelUp()
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        stop() -- never cover the screen in a fight
    elseif waiting then
        levelUp()
    end
end)

-- Used by the test panel in Test.lua.
ns.say = say
ns.Start = start
ns.Stop = stop
ns.Pick = pick
ns.GetDB = function()
    return db
end
ns.GetShow = function()
    return show
end

SLASH_RINGENTRANCE1 = "/ring"
SlashCmdList.RINGENTRANCE = command
