local _, ns = ...

-- The full-screen 3D scene: a ModelScene with two actors, and a ring made of
-- flat polygons and lines that are projected through the same camera.
local Stage = {}
ns.Stage = Stage

local FOV = 0.6 -- radians
local NEAR = 0.3
local RING = 3.4 -- half the width of the mat
local ROPES = { 0.5, 0.87, 1.24 }
local MEDIA = "Interface\\AddOns\\RingEntrance\\media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"

local root, back, scene, front, flash
local quads, lines, shadows, wave
local width, height
local unitX, unitY, flipY -- scene projection to frame coordinates
local focal = 1 -- pixels per yard at one yard distance
local cam = {}

local function polygon(layer, sub, r, g, b, a)
    local list = {}
    for i = 1, 2 do
        local q = back:CreateTexture(nil, layer, nil, sub)
        q:SetTexture(WHITE)
        q:SetVertexColor(r, g, b, a)
        q:SetSize(1, 1)
        q:SetPoint("BOTTOMLEFT")
        list[i] = q
    end
    return list
end

local function decal(file, sub)
    local q = back:CreateTexture(nil, "ARTWORK", nil, sub)
    q:SetTexture(MEDIA .. file)
    q:SetSize(1, 1)
    q:SetPoint("BOTTOMLEFT")
    q:Hide()
    return q
end

function Stage.Create()
    root = CreateFrame("Frame", "RingEntranceStage", UIParent)
    root:SetAllPoints(UIParent)
    root:SetFrameStrata("HIGH")
    root:EnableMouse(false)
    root:Hide()

    back = CreateFrame("Frame", nil, root)
    back:SetAllPoints()
    back:SetFrameLevel(1)
    local dim = back:CreateTexture(nil, "BACKGROUND")
    dim:SetAllPoints()
    dim:SetColorTexture(0.01, 0.01, 0.03, 0.72)

    quads = {
        apron = {},
        mat = polygon("BORDER", 2, 0.62, 0.63, 0.68, 1),
        inner = polygon("BORDER", 3, 0.72, 0.73, 0.78, 1),
    }
    for i = 1, 4 do
        quads.apron[i] = polygon("BORDER", 1, 0.10, 0.11, 0.16, 1)
    end
    lines = {}
    for side = 1, 4 do
        lines[side] = {}
        for i = 1, #ROPES + 2 do
            lines[side][i] = back:CreateLine(nil, "ARTWORK", nil, i > #ROPES and 2 or 1)
        end
    end
    shadows = { decal("shadow", 3), decal("shadow", 3) }
    wave = decal("wave", 4)

    scene = CreateFrame("ModelScene", nil, root)
    scene:SetAllPoints()
    scene:SetFrameLevel(5)
    scene:EnableMouse(false)
    scene:SetCameraFieldOfView(FOV)
    scene:SetCameraNearClip(0.1)
    scene:SetCameraFarClip(100)
    scene:SetLightVisible(true)
    scene:SetLightDirection(-0.6, 0.35, -0.75)
    scene:SetLightAmbientColor(0.62, 0.62, 0.68)
    scene:SetLightDiffuseColor(1.0, 0.95, 0.85)
    Stage.wrestler = scene:CreateActor(nil, "ModelSceneActorTemplate")
    Stage.victim = scene:CreateActor(nil, "ModelSceneActorTemplate")

    front = CreateFrame("Frame", nil, root)
    front:SetAllPoints()
    front:SetFrameLevel(10)
    flash = front:CreateTexture(nil, "BACKGROUND")
    flash:SetAllPoints()
    flash:SetColorTexture(1, 1, 1, 1)
    flash:SetAlpha(0)

    Stage.root, Stage.front = root, front
end

function Stage.SetColor(color)
    for side = 1, 4 do
        for i, line in ipairs(lines[side]) do
            if i > #ROPES then
                line:SetColorTexture(0.75, 0.75, 0.8, 1)
            else
                line:SetColorTexture(color[1], color[2], color[3], 1)
            end
        end
    end
end

local function project(x, y, z)
    local px, py = scene:Project3DPointTo2D(x, y, z)
    if not px then
        return nil
    end
    py = py * unitY
    return px * unitX, flipY and height - py or py
end

-- tilt in degrees looking down, az where the camera stands around the ring.
local function aim(az, tilt, dist, x, y, z)
    local yaw, pitch = math.rad(az + 180), math.rad(tilt)
    scene:SetCameraOrientationByYawPitchRoll(yaw, pitch, 0)
    local fx = math.cos(pitch) * math.cos(yaw)
    local fy = math.cos(pitch) * math.sin(yaw)
    local fz = -math.sin(pitch)
    cam.fx, cam.fy, cam.fz = fx, fy, fz
    cam.x, cam.y, cam.z = x - fx * dist, y - fy * dist, z - fz * dist
    scene:SetCameraPosition(cam.x, cam.y, cam.z)
end

-- Measures how the client projects, so framing and ring fit any resolution.
function Stage.Calibrate()
    width, height = root:GetSize()
    focal = height / (2 * math.tan(FOV / 2))
    unitX, unitY, flipY = nil, nil, nil
    aim(0, 0, 10, 0, 0, 1)
    local x0, y0 = scene:Project3DPointTo2D(0, 0, 1)
    local _, y1 = scene:Project3DPointTo2D(0, 0, 2)
    if x0 and y1 and x0 > 0 and y0 > 0 and y1 ~= y0 then
        unitX, unitY = width / 2 / x0, height / 2 / y0
        flipY = y1 < y0
        focal = math.abs(y1 - y0) * unitY * 10
    end
    return unitX ~= nil
end

local function depth(p)
    return (p[1] - cam.x) * cam.fx + (p[2] - cam.y) * cam.fy + (p[3] - cam.z) * cam.fz
end

local function cutAt(p, q, dp, dq)
    local f = (NEAR - dp) / (dq - dp)
    return { p[1] + (q[1] - p[1]) * f, p[2] + (q[2] - p[2]) * f, p[3] + (q[3] - p[3]) * f }
end

local function setQuad(q, a, b, c, d)
    q:SetVertexOffset(1, a[1], a[2] - 1) -- upper left
    q:SetVertexOffset(2, b[1], b[2]) -- lower left
    q:SetVertexOffset(3, d[1] - 1, d[2] - 1) -- upper right
    q:SetVertexOffset(4, c[1] - 1, c[2]) -- lower right
    q:Show()
end

-- Draws a four-sided polygon, clipped where it reaches behind the camera.
local function drawPolygon(list, corners)
    local out = {}
    for i = 1, 4 do
        local p, q = corners[i], corners[i % 4 + 1]
        local dp, dq = depth(p), depth(q)
        if dp >= NEAR then
            out[#out + 1] = p
        end
        if (dp >= NEAR) ~= (dq >= NEAR) then
            out[#out + 1] = cutAt(p, q, dp, dq)
        end
    end
    local flat = {}
    for i, p in ipairs(out) do
        local x, y = project(p[1], p[2], p[3])
        if not x then
            flat = {}
            break
        end
        flat[i] = { x, y }
    end
    list[1]:Hide()
    list[2]:Hide()
    if #flat >= 3 then
        setQuad(list[1], flat[1], flat[2], flat[3], flat[4] or flat[3])
    end
    if #flat == 5 then
        setQuad(list[2], flat[1], flat[4], flat[5], flat[5])
    end
end

local function drawLine(line, p, q, thickness)
    local dp, dq = depth(p), depth(q)
    if dp < NEAR and dq < NEAR then
        line:Hide()
        return
    end
    if dp < NEAR then
        p = cutAt(p, q, dp, dq)
    elseif dq < NEAR then
        q = cutAt(p, q, dp, dq)
    end
    local x1, y1 = project(p[1], p[2], p[3])
    local x2, y2 = project(q[1], q[2], q[3])
    if not x1 or not x2 then
        line:Hide()
        return
    end
    line:SetThickness(math.max(1, thickness * focal / math.max(1, (depth(p) + depth(q)) / 2)))
    line:SetStartPoint("BOTTOMLEFT", back, x1, y1)
    line:SetEndPoint("BOTTOMLEFT", back, x2, y2)
    line:Show()
end

local function square(r, z)
    return { { r, -r, z }, { r, r, z }, { -r, r, z }, { -r, -r, z } }
end

local function drawRing(k)
    local r = RING * k
    local mat = square(r * 1.12, 0)
    drawPolygon(quads.mat, mat)
    drawPolygon(quads.inner, square(r * 0.98, 0))
    local post = square(r, 0)
    for side = 1, 4 do
        local p, q = post[side], post[side % 4 + 1]
        -- Only the far sides get ropes, the near ones would hide the fight.
        local far = (p[1] + q[1]) * cam.fx + (p[2] + q[2]) * cam.fy > 0
        for i = 1, #ROPES + 2 do
            local line = lines[side][i]
            if not far then
                line:Hide()
            elseif i <= #ROPES then
                local z = ROPES[i] * k
                drawLine(line, { p[1], p[2], z }, { q[1], q[2], z }, 0.045 * k)
            else
                local c = i == #ROPES + 1 and p or q
                drawLine(line, { c[1], c[2], 0 }, { c[1], c[2], 1.35 * k }, 0.12 * k)
            end
        end
        local a, b = mat[side], mat[side % 4 + 1]
        if far then
            quads.apron[side][1]:Hide()
            quads.apron[side][2]:Hide()
        else
            drawPolygon(quads.apron[side], { a, { a[1], a[2], -1.1 * k }, { b[1], b[2], -1.1 * k }, b })
        end
    end
end

local function drawDecal(q, x, y, size, alpha)
    local flat = {}
    for i, c in ipairs({ { size, -size }, { size, size }, { -size, size }, { -size, -size } }) do
        local p = { x + c[1], y + c[2], 0.01 }
        local px, py
        if depth(p) > NEAR then
            px, py = project(p[1], p[2], p[3])
        end
        if not px then
            q:Hide()
            return
        end
        flat[i] = { px, py }
    end
    setQuad(q, flat[1], flat[2], flat[3], flat[4])
    q:SetAlpha(alpha)
end

-- view: az, tilt, f (yards from top to bottom), x, y, z of the target, shake.
function Stage.Draw(view, k, bodies, impact)
    local jolt = view.shake
    aim(
        view.az,
        view.tilt,
        focal * view.f / height,
        view.x,
        view.y + (math.random() - 0.5) * jolt,
        view.z + (math.random() - 0.5) * jolt
    )
    if not unitX then
        return -- the client gives no projection: fight without a ring
    end
    drawRing(k)
    for i, body in ipairs(bodies) do
        drawDecal(shadows[i], body.x, body.y, 0.6 * k, math.max(0.15, 0.55 - body.lift * 0.25))
    end
    if impact and impact.age < 0.5 then
        drawDecal(wave, impact.x, impact.y, (0.4 + impact.age * 4) * k, 0.8 * (1 - impact.age * 2))
    else
        wave:Hide()
    end
end

function Stage.Flash(alpha)
    flash:SetAlpha(alpha)
end

-- pose: x, y and z of the middle of the body, yaw and pitch in degrees.
-- Actors turn around their feet, so the feet are placed to keep the middle put.
function Stage.Place(actor, pose, bodyHeight, flipPitch)
    local yaw, pitch = math.rad(pose.yaw), math.rad(pose.pitch)
    local half = bodyHeight / 2
    local lean = math.sin(pitch) * half
    actor:SetPosition(
        pose.x - math.cos(yaw) * lean,
        pose.y - math.sin(yaw) * lean,
        pose.z - math.cos(pitch) * half
    )
    actor:SetYaw(yaw)
    actor:SetPitch(flipPitch and -pitch or pitch)
end

function Stage.Play(actor, key)
    if actor.SetAnimationBlendOperation and Enum.ModelBlendOperation then
        local op = key.cut and Enum.ModelBlendOperation.None or Enum.ModelBlendOperation.Anim
        actor:SetAnimationBlendOperation(op)
    end
    actor:SetAnimation(key.anim, 0, key.speed or 1, key.from or 0)
end

function Stage.Dress(actor, look)
    actor:ClearModel()
    if look.display and actor:SetModelByCreatureDisplayID(look.display) then
        return
    end
    actor:SetModelByUnit("player", true, false, true, true, false, look.display and look.race or nil)
end
