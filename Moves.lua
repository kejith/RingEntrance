local _, ns = ...

-- Animation ids from the client's AnimationData table. Every player race has them.
local A = {
    STAND = 0, DEATH = 1, RUN = 5, WOUND = 9, CRITICAL = 10, STUN = 14, PUNCH = 16, READY = 25,
    JUMP_START = 37, JUMP = 38, JUMP_END = 39, REACH = 51, ROAR = 55, CHEER = 68, BIG_ROAR = 74, FLEX = 82,
    KICK = 95, SIT = 97, SIT_UP = 98, LIE = 100, KNEEL_DOWN = 114, KNEEL = 115, KNEEL_UP = 116,
    KNOCKDOWN = 121, GRAB = 125, CHOKED = 474, SLAM = 654, SPIN_KICK = 660, PALM = 670,
    FLY_START = 704, FLY = 702, FLY_END = 706, UPPERCUT = 736, CHARGE = 816,
}
ns.Anim = A

-- A move is two tracks of keyframes, "a" for the wrestler and "v" for the victim,
-- plus camera keyframes. The first value is the time in seconds; whatever a
-- keyframe leaves out keeps its last value.
--   s      along the ring, positive is screen right
--   d      towards the audience
--   up     how far the body is raised, in heights of the wrestler
--   upv    the same in heights of the victim (LOW puts a tilted body on the mat)
--   yaw    facing: 0 audience, 90 right, -90 left
--   pitch  tilt around the middle of the body: 90 face down, -90 on the back, 180 upside down
--   arc    extra height halfway to this keyframe, for jumps and throws
--   ease   "in" accelerates towards this keyframe, "out" slows down, "line" is even
--   anim, from, speed   animation started at this keyframe
--   cut    switch pose at once instead of blending
-- Camera: az angle around the ring (0 audience), tilt looking down, f how many
-- yards fit on the screen from top to bottom, s and z what it looks at.
local R, L = 90, -90
local LOW = -0.38

ns.Moves = {
    -- One hand around the throat, up, and straight down.
    chokeslam = {
        len = 4.4,
        hits = { 0.55, 2.75 },
        a = {
            { 0, s = -1.3, yaw = R, anim = A.READY },
            { 0.1, anim = A.PUNCH },
            { 0.45, s = -0.5, ease = "out" },
            { 1.1, anim = A.GRAB },
            { 1.5, s = -0.4 },
            { 2.4, anim = A.SLAM, from = 0.25 },
            { 3.4, anim = A.READY },
        },
        v = {
            { 0, s = 0.65, yaw = L, anim = A.READY },
            { 0.55, anim = A.STUN },
            { 1.15, s = 0.5, anim = A.CHOKED },
            { 1.75, s = 0.55, up = 0.3, ease = "out" },
            { 2.4, up = 0.34 },
            { 2.55, up = 0.5, pitch = -25 },
            { 2.75, s = 1.5, up = 0, upv = LOW, pitch = -90, ease = "in" },
            { 2.75, upv = 0, pitch = 0, anim = A.LIE, cut = true },
            { 3.05, s = 1.7, arc = 0.12 },
        },
        cam = {
            { 0, az = 10, tilt = 6, f = 3.6, s = 0.1, z = 1.1 },
            { 1.15, az = 20, tilt = 2, f = 3.3, z = 1.3 },
            { 2.4, az = 44, tilt = -5, f = 3.8, z = 1.6 },
            { 2.8, az = 34, tilt = 10, f = 3.3, s = 0.7, z = 0.8, ease = "in" },
            { 4.4, az = 6, tilt = 14, f = 3.6 },
        },
    },

    -- Turned around, hoisted upside down, then the wrestler sits down.
    piledriver = {
        len = 5.0,
        hits = { 0.55, 3.0 },
        a = {
            { 0, s = -1.2, yaw = R, anim = A.READY },
            { 0.1, anim = A.PUNCH },
            { 0.45, s = -0.5, ease = "out" },
            { 1.1, anim = A.REACH },
                        { 2.7, anim = A.JUMP },
            { 3.0, arc = 0.08, ease = "line" },
            { 3.0, anim = A.SIT, cut = true },
            { 3.75, anim = A.SIT_UP },
            { 5.0, anim = A.READY },
        },
        v = {
            { 0, s = 0.5, yaw = L, anim = A.READY },
            { 0.55, anim = A.STUN },
            { 0.9, yaw = L },
            { 1.25, yaw = R, s = 0.3 },
            { 1.4, anim = A.CHOKED },
            { 2.1, s = 0.2, up = 0.26, pitch = 180 },
            { 2.7, up = 0.3 },
            { 3.0, up = 0, arc = 0.22, ease = "line" },
            { 3.35, up = 0 },
            { 3.85, s = 1.2, upv = LOW, pitch = 270, ease = "in" },
            { 3.85, upv = 0, pitch = 0, anim = A.LIE, cut = true },
        },
        cam = {
            { 0, az = -8, tilt = 6, f = 3.6, s = 0, z = 1.1 },
            { 1.4, az = 12, tilt = 4, f = 3.4 },
            { 2.7, az = 34, tilt = 0, f = 3.7, z = 1.3 },
            { 3.05, az = 28, tilt = 8, f = 2.8, s = 0.1, z = 0.7, ease = "in" },
            { 4.8, az = 5, tilt = 14, f = 3.6, s = 0.3 },
        },
    },

    -- Overhead press, two proud turns, thrown across the ring.
    press = {
        len = 5.0,
        hits = { 0.55, 3.55 },
        a = {
            { 0, s = -1.4, yaw = R, anim = A.READY },
            { 0.1, anim = A.PUNCH },
            { 0.45, s = -0.7, ease = "out" },
            { 1.0, anim = A.REACH },
            { 1.35, anim = A.GRAB },
            { 1.8, yaw = R },
            { 2.9, yaw = R + 360 },
            { 3.0, s = -0.8, anim = A.SLAM, from = 0.3 },
            { 3.3, s = -1.2 },
            { 4.0, anim = A.READY },
        },
        v = {
            { 0, s = 0.45, yaw = L, anim = A.READY },
            { 0.55, anim = A.STUN },
            { 1.0, s = 0.1, anim = A.CHOKED },
            { 1.2, s = 0.1, up = 0.1 },
            { 1.75, s = -0.7, up = 1.08, upv = LOW, pitch = -90, ease = "out" },
            { 1.8, yaw = L },
            { 2.9, yaw = L + 360 },
            { 3.05, s = -0.6, up = 1.2 },
            { 3.55, s = 2.0, up = 0, arc = 0.35, ease = "line" },
            { 3.55, upv = 0, pitch = 0, anim = A.LIE, cut = true },
            { 3.85, s = 2.3, arc = 0.12 },
        },
        cam = {
            { 0, az = 10, tilt = 6, f = 3.8, s = -0.2, z = 1.2 },
            { 1.7, az = 24, tilt = -4, f = 4.4, s = -0.4, z = 1.7 },
            { 2.9, az = 4, tilt = -4, f = 4.6 },
            { 3.55, az = 16, tilt = 8, f = 4.2, s = 0.6, z = 1.0 },
            { 5.0, az = 4, tilt = 14, f = 4.0 },
        },
    },

    -- Punch, long run-up, boot to the chin.
    boot = {
        len = 4.6,
        hits = { 0.55, 3.05 },
        a = {
            { 0, s = -1.0, yaw = R, anim = A.READY },
            { 0.1, anim = A.PUNCH },
            { 0.45, s = -0.35, ease = "out" },
            { 1.0, yaw = R, anim = A.READY },
            { 1.2, yaw = L, anim = A.RUN },
            { 1.75, s = -2.9, ease = "line" },
            { 1.95, yaw = R, anim = A.ROAR },
            { 2.35, anim = A.CHARGE },
            { 2.8, s = -0.55, anim = A.KICK, from = 0.18, ease = "line" },
            { 3.05, s = -0.2 },
            { 3.6, anim = A.READY },
        },
        v = {
            { 0, s = 0.8, yaw = L, anim = A.READY },
            { 0.55, anim = A.STUN },
            { 2.2, s = 0.8 },
            { 3.05, s = 0.85, anim = A.KNOCKDOWN },
            { 3.62, s = 1.9, arc = 0.15, ease = "out", anim = A.LIE },
        },
        cam = {
            { 0, az = 12, tilt = 6, f = 3.6, s = 0, z = 1.1 },
            { 1.2, az = 24, tilt = 4, f = 4.2, s = -0.6 },
            { 2.3, az = 46, tilt = 2, f = 4.4, s = -0.8, z = 1.2 },
            { 3.05, az = 14, tilt = 0, f = 3.2, s = 0.3, z = 1.2 },
            { 4.6, az = 0, tilt = 14, f = 3.8, s = 0.7, z = 0.9 },
        },
    },

    -- Leaping grab, sit-out, and the victim bounces off the mat.
    cutter = {
        len = 4.6,
        hits = { 0.55, 2.2 },
        a = {
            { 0, s = -1.2, yaw = R, anim = A.READY },
            { 0.1, anim = A.PUNCH },
            { 0.45, s = -0.45, ease = "out" },
            { 1.1, anim = A.ROAR },
            { 1.65, anim = A.JUMP_START, from = 0.1 },
            { 2.2, s = -0.15, yaw = R - 180, arc = 0.1, ease = "line" },
            { 2.2, anim = A.SIT, cut = true },
            { 3.0, anim = A.SIT_UP },
            { 3.9, yaw = R - 180 },
            { 4.2, yaw = R, anim = A.READY },
        },
        v = {
            { 0, s = 0.65, yaw = L, anim = A.READY },
            { 0.55, anim = A.STUN },
            { 1.85, s = 0.5 },
            { 2.2, s = 0.45, pitch = 55, upv = -0.12, ease = "in" },
            { 2.35, s = 0.5, pitch = 0, upv = 0, arc = 0.1, ease = "out", anim = A.KNOCKDOWN },
            { 2.92, s = 1.8, arc = 0.35, ease = "line", anim = A.LIE },
        },
        cam = {
            { 0, az = 8, tilt = 6, f = 3.6, s = 0, z = 1.1 },
            { 1.6, az = 22, tilt = 2, f = 3.6, z = 1.3 },
            { 2.2, az = 34, tilt = 2, f = 3.6, s = 0.2, z = 1.0 },
            { 4.6, az = 0, tilt = 14, f = 3.8, s = 0.6, z = 0.8 },
        },
    },

    -- Knocks the victim flat, climbs the ropes and lands a somersault on top.
    dive = {
        len = 6.2,
        hits = { 0.62, 4.1 },
        a = {
            { 0, s = -0.9, yaw = R, anim = A.READY },
            { 0.2, s = -0.6, anim = A.KICK },
            { 1.0, yaw = R },
            { 1.15, yaw = L, anim = A.RUN },
            { 1.75, s = -2.7, ease = "line" },
            { 1.75, anim = A.JUMP },
            { 2.15, s = -3.0, up = 0.62, arc = 0.2, anim = A.STAND },
            { 2.4, yaw = R, anim = A.ROAR },
            { 3.1, anim = A.JUMP },
            { 3.2, up = 0.62, pitch = 0 },
            { 4.1, s = 0.95, up = -0.28, pitch = 450, arc = 0.6, ease = "line" },
            { 4.45, up = -0.28 },
            { 4.9, s = 0.3, up = 0, pitch = 360, anim = A.KNEEL_UP, from = 0.4 },
            { 5.4, pitch = 360, anim = A.READY },
        },
        v = {
            { 0, s = 0.5, yaw = L, anim = A.READY },
            { 0.62, anim = A.KNOCKDOWN },
            { 1.18, s = 1.0, ease = "out", anim = A.LIE },
            { 4.1, s = 1.0 },
            { 4.4, arc = 0.1 },
        },
        cam = {
            { 0, az = 12, tilt = 6, f = 3.6, s = 0, z = 1.1 },
            { 1.2, az = 10, tilt = 6, f = 4.8, s = -0.8, z = 1.3 },
            { 2.4, az = 38, tilt = -8, f = 4.8, s = -1.7, z = 2.0 },
            { 3.2, az = 30, tilt = -4, f = 5.6, s = -1.2, z = 2.1 },
            { 4.1, az = 8, tilt = 6, f = 5.0, s = 0.2, z = 1.4 },
            { 6.2, az = 0, tilt = 14, f = 3.8, s = 0.6, z = 0.9 },
        },
    },

    -- Full sprint, shoulder first, both hit the mat.
    spear = {
        len = 4.6,
        hits = { 1.95, 2.2 },
        a = {
            { 0, s = -2.8, yaw = R, anim = A.ROAR },
            { 0.9, anim = A.CHARGE },
            { 1.75, s = -0.55, ease = "in", anim = A.JUMP },
            { 1.95, s = 0.15, up = -0.1, pitch = 62, ease = "line" },
            { 2.2, s = 1.0, up = -0.3, pitch = 88, ease = "line" },
            { 2.7, s = 1.2, ease = "out" },
            { 3.2, s = 0.6, up = 0, pitch = 0, anim = A.KNEEL_UP, from = 0.4 },
            { 3.7, anim = A.READY },
        },
        v = {
            { 0, s = 0.7, yaw = L, anim = A.STUN },
            { 1.95, s = 0.7, anim = A.KNOCKDOWN },
            { 2.2, s = 1.6, ease = "line" },
            { 2.5, s = 2.1, ease = "out", anim = A.LIE },
        },
        cam = {
            { 0, az = 50, tilt = 2, f = 4.4, s = -1.1, z = 1.1 },
            { 0.9, az = 44, tilt = 2, f = 4.4, s = -1.0 },
            { 1.95, az = 14, tilt = 0, f = 3.5, s = 0.5, z = 0.9 },
            { 4.6, az = -4, tilt = 14, f = 3.8, s = 0.9, z = 0.8 },
        },
    },

    -- Airplane spin on the shoulders until everybody is dizzy, then a toss.
    spin = {
        len = 5.6,
        hits = { 0.55, 4.2 },
        a = {
            { 0, s = -1.0, yaw = R, anim = A.READY },
            { 0.1, anim = A.PUNCH },
            { 0.45, s = -0.3, ease = "out" },
            { 1.0, anim = A.REACH },
            { 1.35, s = 0, anim = A.GRAB },
            { 1.5, yaw = R },
            { 2.2, yaw = R + 360, ease = "in" },
            { 3.6, yaw = R + 1800, ease = "line" },
            { 3.7, anim = A.SLAM, from = 0.3 },
            { 4.0, s = -0.5 },
            { 4.7, anim = A.READY },
        },
        v = {
            { 0, s = 0.85, yaw = L, anim = A.READY },
            { 0.55, anim = A.STUN },
            { 1.0, s = 0.5, anim = A.CHOKED },
            { 1.45, s = 0, up = 1.0, upv = LOW, pitch = -90, ease = "out" },
            { 1.5, yaw = L },
            { 2.2, yaw = L + 360, ease = "in" },
            { 3.6, yaw = L + 1800, ease = "line" },
            { 3.7, s = 0.3, up = 1.1 },
            { 4.2, s = 2.3, up = 0, arc = 0.35, ease = "line" },
            { 4.2, upv = 0, pitch = 0, anim = A.LIE, cut = true },
            { 4.5, s = 2.5, arc = 0.12 },
        },
        cam = {
            { 0, az = 0, tilt = 6, f = 3.6, s = 0.1, z = 1.1 },
            { 1.5, az = 12, tilt = 2, f = 4.2, z = 1.5 },
            { 3.6, az = 20, tilt = 10, f = 4.4 },
            { 4.25, az = 14, tilt = 10, f = 4.2, s = 1.1, z = 0.9 },
            { 5.6, az = 0, tilt = 14, f = 4.0 },
        },
    },

    -- Held upside down for a long moment, then both go over backwards.
    suplex = {
        len = 5.4,
        hits = { 0.55, 3.0 },
        a = {
            { 0, s = -0.2, yaw = R, anim = A.READY },
            { 0.1, anim = A.PUNCH },
            { 0.45, s = 0.6, ease = "out" },
            { 1.1, s = 0.7, anim = A.GRAB },
            { 2.4, pitch = 0 },
            { 2.75, s = 0.35, up = -0.1, pitch = -45, ease = "in" },
            { 3.0, s = -0.35, up = LOW, pitch = -90, ease = "line" },
            { 3.0, up = 0, pitch = 0, anim = A.LIE, cut = true },
            { 3.6, anim = A.SIT_UP },
            { 4.8, anim = A.READY },
        },
        v = {
            { 0, s = 1.5, yaw = L, anim = A.READY },
            { 0.55, anim = A.STUN },
            { 1.1, s = 1.3, anim = A.CHOKED },
            { 1.8, s = 1.0, up = 0.85, pitch = 180, ease = "out" },
            { 2.4, s = 0.9, up = 0.88 },
            { 2.75, s = -0.75, up = 0.7, pitch = 225, ease = "in" },
            { 3.0, s = -2.2, up = 0, upv = LOW, pitch = 270, ease = "line" },
            { 3.0, upv = 0, pitch = 0, anim = A.LIE, cut = true },
            { 3.3, arc = 0.1 },
        },
        cam = {
            { 0, az = 6, tilt = 6, f = 3.6, s = 0.6, z = 1.1 },
            { 1.8, az = 14, tilt = -6, f = 4.8, s = 0.4, z = 1.9 },
            { 2.4, az = 20, tilt = -6, f = 5.0 },
            { 3.05, az = 10, tilt = 10, f = 4.0, s = -0.8, z = 0.8 },
            { 5.2, az = 0, tilt = 14, f = 4.2 },
        },
    },

    -- Whirling kicks, then an uppercut that sends the victim spinning into the air.
    combo = {
        len = 5.0,
        hits = { 0.85, 1.4, 1.95, 3.7 },
        a = {
            { 0, s = -1.6, yaw = R, anim = A.READY },
            { 0.4, up = -0.1, anim = A.SPIN_KICK },
            { 0.85, s = -0.55 },
            { 1.95, s = -0.25, ease = "line" },
            { 2.2, up = 0, anim = A.READY },
            { 2.6, anim = A.UPPERCUT },
            { 3.6, anim = A.READY },
        },
        v = {
            { 0, s = 0.65, yaw = L, anim = A.READY },
            { 0.85, anim = A.WOUND },
            { 1.35, anim = A.STUN },
            { 1.4, s = 0.75, anim = A.WOUND },
            { 1.95, s = 0.9, anim = A.CRITICAL },
            { 2.75, s = 0.75, anim = A.CHOKED },
            { 3.7, s = 2.0, upv = LOW, pitch = -450, arc = 1.25, ease = "line" },
            { 3.7, upv = 0, pitch = 0, anim = A.LIE, cut = true },
            { 4.0, s = 2.2, arc = 0.12 },
        },
        cam = {
            { 0, az = 10, tilt = 6, f = 4.0, s = 0, z = 1.1 },
            { 1.95, az = 20, tilt = 4, f = 4.0, z = 1.3 },
            { 2.65, az = 28, tilt = 0, f = 4.8, s = 0.3, z = 1.7 },
            { 3.2, az = 20, tilt = -8, f = 5.2, s = 0.8, z = 2.2 },
            { 3.75, az = 10, tilt = 10, f = 4.2, s = 0.9, z = 0.9 },
            { 5.0, az = 0, tilt = 14, f = 4.0 },
        },
    },

    -- Forces the victim to its knees and squeezes until the lights go out.
    sleeper = {
        len = 5.2,
        hits = { 0.55, 4.0 },
        a = {
            { 0, s = -1.1, yaw = R, anim = A.READY },
            { 0.1, anim = A.PUNCH },
            { 0.45, s = -0.4, ease = "out" },
            { 1.0, anim = A.RUN },
            { 1.35, s = 0.4, d = -0.9, yaw = 60, ease = "line" },
            { 1.7, s = 1.0, d = 0, yaw = L, ease = "line", anim = A.REACH },
            { 2.6, s = 0.95, anim = A.KNEEL },
            { 3.9, yaw = L, anim = A.KNEEL_UP },
            { 4.8, yaw = L, anim = A.READY },
        },
        v = {
            { 0, s = 0.6, yaw = L, anim = A.READY },
            { 0.55, anim = A.STUN },
            { 1.75, s = 0.45, anim = A.CHOKED },
            { 2.3, up = -0.08 },
            { 2.6, up = 0, anim = A.KNEEL },
            { 3.4, pitch = 0 },
            { 3.6, pitch = 12 },
            { 4.0, s = 0.1, pitch = 80, upv = -0.2, ease = "in" },
        },
        cam = {
            { 0, az = 12, tilt = 6, f = 3.6, s = 0.1, z = 1.1 },
            { 1.7, az = -30, tilt = 4, f = 3.2, s = 0.5 },
            { 3.7, az = -58, tilt = 0, f = 2.6, s = 0.5, z = 1.0 },
            { 5.2, az = -10, tilt = 12, f = 3.8, s = 0.4, z = 0.9 },
        },
    },
}

-- Before the bell: a run towards the audience and a pose, the victim waits.
ns.Entrance = {
    len = 3.6,
    a = {
        { 0, s = -0.3, d = -5.5, yaw = 0, anim = A.RUN },
        { 1.35, d = 0.7, ease = "line", anim = A.FLEX, from = 0.25 },
        { 3.6, yaw = 0 },
    },
    v = {
        { 0, s = 1.7, d = -1.6, yaw = -40, anim = A.READY },
    },
    cam = {
        { 0, az = -16, tilt = 4, f = 4.6, s = 0, z = 1.3 },
        { 1.4, az = -6, tilt = -2, f = 3.4, s = 0.2, z = 1.3 },
        { 3.6, az = 6, tilt = -4, f = 3.1 },
    },
}

-- After the last hit: the wrestler turns to the audience and celebrates.
-- Positions are left out on purpose, both stay where the move ended.
ns.Victory = {
    len = 3.2,
    a = { { 0 }, { 0.3, yaw = 0, anim = A.CHEER }, { 2.75, anim = A.STAND } },
    v = { { 0 } },
    cam = { { 0 }, { 1.0, az = 0, tilt = 4, f = 3.4, z = 1.15 }, { 3.2, f = 3.1, tilt = 0 } },
}
