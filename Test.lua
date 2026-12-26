local _, ns = ...
local L = ns.L

-- Test panel: play any wrestler, run all of them in a row, check sound and facing.
local panel, status
local nextInRow -- number of the next wrestler while "play all" runs

local function play(index)
    local who = ns.Roster[index]
    local sound = ns.Start(index)
    local line = index .. ". " .. who.name .. " - " .. who.move .. " - " .. sound
    status:SetText(line)
    ns.say(line)
end

local function stopAll()
    nextInRow = nil
    ns.Stop()
end

ns.onFinished = function()
    if nextInRow and ns.Roster[nextInRow] then
        local index = nextInRow
        nextInRow = index + 1
        play(index)
    else
        nextInRow = nil
    end
end

local function button(label, width, x, y, onClick)
    local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    b:SetSize(width, 22)
    b:SetPoint("TOPLEFT", x, y)
    b:SetText(label)
    b:SetScript("OnClick", onClick)
    return b
end

local function createPanel()
    panel = CreateFrame("Frame", "RingEntranceTest", UIParent, "BasicFrameTemplateWithInset")
    panel:SetSize(360, 410)
    panel:SetPoint("LEFT", 40, 0)
    panel:SetFrameStrata("DIALOG")
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    panel:SetScript("OnHide", stopAll)
    panel:Hide()
    table.insert(UISpecialFrames, "RingEntranceTest") -- Escape closes it

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    title:SetPoint("TOP", 0, -5)
    title:SetText("Ring Entrance - " .. L["Test mode"])

    for i, who in ipairs(ns.Roster) do
        local column, row = (i - 1) % 2, math.floor((i - 1) / 2)
        button(i .. ". " .. who.name, 168, 10 + column * 172, -32 - row * 24, function()
            nextInRow = nil
            play(i)
        end)
    end

    button(L["Test level-up"], 168, 10, -280, function()
        nextInRow = nil
        play(ns.Pick())
    end)
    button(L["Play all"], 168, 182, -280, function()
        nextInRow = 2
        play(1)
    end)
    button(L["Stop"], 168, 10, -304, stopAll)
    button(L["Sound on/off"], 168, 182, -304, function()
        local db = ns.GetDB()
        db.muted = not db.muted
        status:SetText(db.muted and L["sound off"] or L["sound on"])
    end)
    button(L["Flip tilt"], 168, 10, -328, function()
        local db = ns.GetDB()
        db.flip = not db.flip
        status:SetText(db.flip and L["tilt flipped"] or L["tilt normal"])
    end)

    local function resize(step)
        local db = ns.GetDB()
        db.scale = math.min(math.max(db.scale + step, 0.5), 2)
        status:SetText(L["scale %s"]:format(string.format("%.1f", db.scale)))
    end
    button(L["Smaller"], 82, 182, -328, function()
        resize(-0.1)
    end)
    button(L["Larger"], 82, 268, -328, function()
        resize(0.1)
    end)

    status = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    status:SetPoint("BOTTOMLEFT", 14, 14)
    status:SetWidth(332)
    status:SetText(L["Click a wrestler."])
end

ns.ToggleTest = function()
    if not ns.GetDB() then
        return
    end
    if not panel then
        createPanel()
    end
    panel:SetShown(not panel:IsShown())
end
