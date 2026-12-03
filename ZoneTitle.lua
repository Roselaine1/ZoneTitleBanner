-- =====================================================================
--  ZoneTitleBanner  —  borderless zone titles for WoW: Forever
--  Every zone gets its own particles, letter entrance, emblem and effect.
--  Art lives in this addon's media\ folder; your own music goes in music\.
-- =====================================================================
local ADDON, ns = ...
ADDON = ADDON or "ZoneTitleBanner"
ns = ns or {}
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"

local W, H        = 1000, 290     -- banner area (the haze reaches a little past it)
local TITLE_Y     = -104          -- title centre, from the top of the banner
local EMBLEM_Y    = -128
local INTRO       = 2.0           -- seconds the entrance takes before the hold starts
local DEFAULT_Y   = -40

-- === EVENTS =============================================================
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("ZONE_CHANGED")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("ZONE_CHANGED_INDOORS")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
pcall(f.RegisterEvent, f, "WEATHER_CHANGED")   -- only exists on clients with C_Weather

if ZoneTextFrame then
    ZoneTextFrame:UnregisterAllEvents()
    ZoneTextFrame:Hide()
end
if SubZoneTextFrame then
    SubZoneTextFrame:UnregisterAllEvents()
    SubZoneTextFrame:Hide()
end

-- === HELPERS ============================================================
local PI2 = math.pi * 2

local function Smooth(tex)
    if tex.SetSnapToPixelGrid then tex:SetSnapToPixelGrid(false) end
    if tex.SetTexelSnappingBias then tex:SetTexelSnappingBias(0) end
    return tex
end

local function Tex(parent, layer, sub, file, blend)
    local t = Smooth(parent:CreateTexture(nil, layer, nil, sub or 0))
    if file then t:SetTexture(MEDIA .. file) end
    if blend then t:SetBlendMode(blend) end
    return t
end

local function HexRGB(h)
    h = string.gsub(h or "ffffff", "#", "")
    return tonumber(string.sub(h, 1, 2), 16) / 255, tonumber(string.sub(h, 3, 4), 16) / 255, tonumber(string.sub(h, 5, 6), 16) / 255
end

local function Clamp01(x)
    if x < 0 then return 0 elseif x > 1 then return 1 end
    return x
end
local function Lerp(a, b, t) return a + (b - a) * t end
local function EaseOut(x) x = Clamp01(x); return 1 - (1 - x) ^ 3 end
local function EaseOutBack(x, s)
    x = Clamp01(x); s = s or 1.7
    local c3 = s + 1
    return 1 + c3 * (x - 1) ^ 3 + s * (x - 1) ^ 2
end
-- Piecewise-linear keyframes: keys = { {u, value}, ... } sorted by u
local function Keys(u, keys)
    if u <= keys[1][1] then return keys[1][2] end
    for i = 2, #keys do
        local k0, k1 = keys[i - 1], keys[i]
        if u <= k1[1] then return Lerp(k0[2], k1[2], (u - k0[1]) / (k1[1] - k0[1])) end
    end
    return keys[#keys][2]
end

-- === BANNER =============================================================
local banner = CreateFrame("Frame", "ZoneTitleBanner", UIParent)
banner:SetSize(W, H)
banner:SetPoint("TOP", UIParent, "TOP", 0, DEFAULT_Y)
banner:SetFrameStrata("LOW")
banner:EnableMouse(false)
banner:Hide()

-- Soft dark haze (no box, no border) and a breathing tint in the zone's colour
local veil = Tex(banner, "BACKGROUND", 0, "veil")
veil:SetPoint("TOPLEFT", -80, 20)
veil:SetPoint("BOTTOMRIGHT", 80, -20)
local tint = Tex(banner, "BACKGROUND", 1, "glow", "ADD")
tint:SetPoint("TOPLEFT", 120, -10)
tint:SetPoint("BOTTOMRIGHT", -120, 10)

-- Emblem watermark behind the title
local emblem = Tex(banner, "BORDER", 3, nil, "ADD")
emblem:SetPoint("CENTER", banner, "TOP", 0, EMBLEM_Y)

-- Glow that sits behind the title letters
local titleGlow = Tex(banner, "BORDER", 4, "glow", "ADD")
titleGlow:SetPoint("CENTER", banner, "TOP", 0, TITLE_Y)

-- === SPECIAL EFFECTS ("flairs") ==========================================
local FLAIRS = {}
local function Flair(key, tex)
    FLAIRS[key] = FLAIRS[key] or {}
    table.insert(FLAIRS[key], tex)
    tex:Hide()
    return tex
end

local rays = Flair("rays", Tex(banner, "BORDER", 0, "rays", "ADD"))
rays:SetSize(760, 760); rays:SetPoint("CENTER", banner, "TOP", 0, EMBLEM_Y)
local vortex = Flair("vortex", Tex(banner, "BORDER", 1, "vortex", "ADD"))
vortex:SetSize(340, 340); vortex:SetPoint("CENTER", banner, "TOP", 0, EMBLEM_Y)
local aurora = Flair("aurora", Tex(banner, "BORDER", 0, "aurora", "ADD"))
aurora:SetSize(920, 110)
local pulse = Flair("pulse", Tex(banner, "BORDER", 1, "glow", "ADD"))
pulse:SetPoint("TOPLEFT", 140, 0); pulse:SetPoint("BOTTOMRIGHT", -140, 0)
local haze = Flair("haze", Tex(banner, "BORDER", 1, "haze", "ADD"))
haze:SetSize(700, 150)
local underglow = Flair("underglow", Tex(banner, "BORDER", 1, "glow", "ADD"))
local glint = Flair("glint", Tex(banner, "OVERLAY", 6, "glow", "ADD"))
glint:SetSize(14, 100)
local ripples = {}
for i = 1, 3 do ripples[i] = Flair("ripple", Tex(banner, "BORDER", 2, "ripple", "ADD")) end
local flash = Flair("lightning", Tex(banner, "BORDER", 2, "glow", "ADD"))
flash:SetPoint("TOPLEFT", -60, 10); flash:SetPoint("BOTTOMRIGHT", 60, -10)
local bolt = Flair("lightning", Tex(banner, "ARTWORK", 7, "bolt", "ADD"))
bolt:SetSize(60, 230); bolt:SetPoint("TOP", banner, "TOPLEFT", W * 0.76, 4)
local shroudVeil = Flair("shroud", Tex(banner, "BACKGROUND", 2, "veil"))
shroudVeil:SetPoint("TOPLEFT", -120, 30); shroudVeil:SetPoint("BOTTOMRIGHT", 120, -30)
local searchlight = Flair("shroud", Tex(banner, "BORDER", 1, "glow", "ADD"))
searchlight:SetSize(300, 220)
local beam = Flair("beam", Tex(banner, "BORDER", 0, "beam", "ADD"))
beam:SetSize(360, 300); beam:SetPoint("TOP", banner, "TOP", 0, 14)
local orbA = Flair("orbit", Tex(banner, "OVERLAY", 5, "mote", "ADD"))
local orbB = Flair("orbit", Tex(banner, "OVERLAY", 5, "mote", "ADD"))

local activeFlair = "none"
local cR, cG, cB = 1, 0.8, 0.4      -- zone glow colour
local aR, aG, aB = 0.85, 0.72, 0.45 -- zone accent colour

local function ShowFlair(key)
    for _, list in pairs(FLAIRS) do
        for _, t in ipairs(list) do t:Hide() end
    end
    activeFlair = key or "none"
    for _, t in ipairs(FLAIRS[activeFlair] or {}) do
        t:SetVertexColor(cR, cG, cB, 0)
        t:Show()
    end
    if activeFlair == "lightning" then
        flash:SetVertexColor(0.88, 0.85, 1, 0)
        bolt:SetVertexColor(0.97, 0.95, 1, 0)
    elseif activeFlair == "glint" then
        glint:SetVertexColor(0.85, 0.93, 1, 0)
    elseif activeFlair == "ripple" then
        for i = 1, 3 do ripples[i]:SetVertexColor(aR, aG, aB, 0) end
    elseif activeFlair == "shroud" then
        shroudVeil:SetVertexColor(0, 0, 0, 0)
    end
end

ns.BEAT = { { 0, 0.05 }, { 0.15, 0.34 }, { 0.30, 0.08 }, { 0.45, 0.26 }, { 1, 0.05 } }
ns.FLASH = { { 0, 0 }, { 0.88, 0 }, { 0.89, 0.85 }, { 0.90, 0.10 }, { 0.92, 0.65 }, { 0.95, 0 }, { 1, 0 } }

local function UpdateFlair(t)
    local k = activeFlair
    if k == "rays" then
        rays:SetRotation(t * PI2 / 80)
        rays:SetVertexColor(cR, cG, cB, 0.42 * EaseOut((t - 0.3) / 2))
    elseif k == "vortex" then
        vortex:SetRotation(-t * PI2 / 4)
        vortex:SetVertexColor(cR, cG, cB, 0.55 * EaseOut(t))
    elseif k == "aurora" then
        aurora:SetPoint("CENTER", banner, "TOP", W * 0.1 * math.sin(t * PI2 / 14), -64)
        aurora:SetVertexColor(cR, cG, cB, (0.5 + 0.1 * math.sin(t * 1.3)) * EaseOut(t / 1.5))
    elseif k == "pulse" then
        pulse:SetVertexColor(cR, cG, cB, t < 1 and 0 or Keys(((t - 1) % 1.6) / 1.6, ns.BEAT))
    elseif k == "haze" then
        local u = (t % 3.6) / 3.6
        haze:SetPoint("CENTER", banner, "CENTER", (-0.55 + 1.1 * u) * W, -10)
        haze:SetVertexColor(cR, cG, cB, 0.5 * math.sin(math.pi * u))
    elseif k == "underglow" then
        local s = 0.5 + 0.5 * math.sin(t * PI2 / 1.9)
        underglow:SetSize(620, 70 * (1 + 0.25 * s))
        underglow:SetPoint("CENTER", banner, "BOTTOM", 0, 36)
        underglow:SetVertexColor(cR, cG, cB, 0.45 + 0.35 * s)
    elseif k == "glint" then
        local u = (t - 1.5) / 1.1
        if u >= 0 and u <= 1 then
            glint:SetPoint("CENTER", banner, "TOP", -300 + 600 * u, TITLE_Y)
            glint:SetVertexColor(0.85, 0.93, 1, (u < 0.3) and (u / 0.3) or ((1 - u) / 0.7))
        else
            glint:SetVertexColor(0.85, 0.93, 1, 0)
        end
    elseif k == "ripple" then
        for i = 1, 3 do
            local ph = ((t + (i - 1)) % 3) / 3
            local s = 0.15 + 1.35 * ph
            ripples[i]:SetSize(360 * s, 46 * s)
            ripples[i]:SetPoint("CENTER", banner, "BOTTOM", 0, 45)
            ripples[i]:SetVertexColor(aR, aG, aB, 0.7 * (1 - ph))
        end
    elseif k == "lightning" then
        local a = (t < 1.5) and 0 or Keys(((t - 1.5) % 5) / 5, ns.FLASH)
        flash:SetVertexColor(0.88, 0.85, 1, a * 0.8)
        bolt:SetVertexColor(0.97, 0.95, 1, a)
    elseif k == "shroud" then
        shroudVeil:SetVertexColor(0, 0, 0, 0.6 * EaseOut(t))
        searchlight:SetPoint("CENTER", banner, "TOP", 260 * math.sin(t * PI2 / 7), TITLE_Y - 20)
        searchlight:SetVertexColor(cR, cG, cB, 0.16 * EaseOut((t - 0.5) / 1.5))
    elseif k == "beam" then
        beam:SetVertexColor(cR, cG, cB, (0.45 + 0.12 * math.sin(t * 1.7)) * EaseOut((t - 0.2) / 1.5))
    elseif k == "orbit" then
        local cx, cy = 0, EMBLEM_Y + 14
        for i, o in ipairs({ orbA, orbB }) do
            local th = (i == 1) and (t * PI2 / 6) or (-t * PI2 / 9 + 2)
            local front = math.sin(th) < 0
            o:SetSize(i == 1 and 14 or 10, i == 1 and 14 or 10)
            o:SetPoint("CENTER", banner, "TOP", cx + 280 * math.cos(th), cy + 68 * math.sin(th))
            o:SetVertexColor(cR, cG, cB, (front and 1 or 0.35) * EaseOut(t / 1.2))
        end
    end
end

-- === PARTICLES ==========================================================
-- x/y are fractions of the banner (y = 0 at the bottom); speeds are px per second.
ns.PRESETS = {
    spark    = { tex = "spark",   n = 30, life = { 2, 4.2 },   w = { 8, 16 },    x = { .06, .94 }, y = { .05, .55 }, vx = { -12, 12 },   vy = { 30, 60 },     spin = 2, flicker = 9 },
    felmote  = { tex = "mote",    n = 26, life = { 2.4, 4.5 }, w = { 6, 12 },    x = { .06, .94 }, y = { .05, .50 }, vx = { -6, 6 },     vy = { 30, 55 },     flicker = 6, sway = { 5, 4 } },
    ember    = { tex = "mote",    n = 34, life = { 1.6, 3.2 }, w = { 4, 9 },     x = { .06, .94 }, y = { 0, .45 },   vx = { -18, 18 },   vy = { 45, 85 },     flicker = 14, wander = 40 },
    snow     = { tex = "mote",    n = 34, life = { 4, 7 },     w = { 4, 8 },     x = { .06, .94 }, y = { .65, 1.1 }, vx = { -10, -2 },   vy = { -35, -20 },   sway = { 6, 2 } },
    blizzard = { tex = "mote",    n = 50, life = { 1.4, 2.4 }, w = { 3, 6 },     x = { .10, 1.1 }, y = { .40, 1.1 }, vx = { -140, -90 }, vy = { -110, -60 } },
    fog      = { tex = "glow",    n = 14, life = { 6, 10 },    w = { 140, 280 }, aspect = .45, x = { -.1, .8 }, y = { .15, .85 }, vx = { 12, 25 }, vy = { -2, 2 }, grow = { .8, 1.25 }, alpha = .55 },
    sand     = { tex = "streak",  n = 30, life = { 1.4, 2.8 }, w = { 40, 90 },   h = { 6, 8 },     x = { -.1, .65 }, y = { .10, .90 }, vx = { 110, 200 }, alpha = .6 },
    wind     = { tex = "streak",  n = 12, life = { 1.6, 2.6 }, w = { 100, 180 }, h = { 4, 5 },     x = { -.1, .60 }, y = { .10, .90 }, vx = { 150, 230 }, alpha = .4 },
    rain     = { tex = "drop",    n = 46, life = { .55, .95 }, w = { 3, 3 },     h = { 18, 34 },   x = { 0, 1.05 },  y = { .8, 1.2 },  vx = { -60, -50 },  vy = { -260, -200 }, rot0 = -0.24 },
    mote     = { tex = "mote",    n = 24, life = { 4, 7 },     w = { 4, 7 },     x = { .06, .94 }, y = { .15, .85 }, vx = { -8, 8 },     vy = { -3, 8 },      wander = 6, alpha = .8 },
    firefly  = { tex = "mote",    n = 18, life = { 4, 7 },     w = { 6, 10 },    x = { .08, .92 }, y = { .20, .85 }, vx = { -8, 8 },     vy = { -8, 8 },      wander = 30, flicker = 5 },
    wisp     = { tex = "glow",    n = 12, life = { 4, 7 },     w = { 16, 28 },   aspect = 3, x = { .08, .92 }, y = { .05, .50 }, vx = { -5, 5 }, vy = { 25, 40 }, grow = { .6, 1.3 }, alpha = .75 },
    bat      = { tex = "bat",     n = 7,  life = { 4, 7 },     w = { 18, 28 },   aspect = .5, x = { -.15, .4 }, y = { .25, .85 }, vx = { 110, 160 }, vy = { -4, 4 }, flap = true, blend = "BLEND", alpha = .95 },
    petal    = { tex = "petal",   n = 22, life = { 4, 7 },     w = { 8, 12 },    aspect = .6, x = { .06, .94 }, y = { .70, 1.1 }, vx = { -12, 4 }, vy = { -30, -24 }, sway = { 14, 2.2 }, spin = 3, blend = "BLEND" },
    leaf     = { tex = "leaf",    n = 18, life = { 4.5, 7.5 }, w = { 12, 18 },   aspect = .55, x = { .06, .94 }, y = { .70, 1.1 }, vx = { -15, 3 }, vy = { -28, -22 }, sway = { 16, 2 }, spin = 3, blend = "BLEND" },
    feather  = { tex = "feather", n = 10, life = { 5, 8 },     w = { 7, 9 },     aspect = 3, x = { .08, .92 }, y = { .75, 1.15 }, vx = { -3, 3 }, vy = { -25, -20 }, sway = { 25, 1.6 }, rock = true, blend = "BLEND" },
    ash      = { tex = "WHITE",   n = 30, life = { 4, 7 },     w = { 2, 5 },     x = { .06, .94 }, y = { .60, 1.1 }, vx = { -6, 4 },     vy = { -25, -20 },   spin = 8, blend = "BLEND", alpha = .85 },
    bubble   = { tex = "bubble",  n = 18, life = { 3, 5 },     w = { 6, 12 },    x = { .08, .92 }, y = { 0, .45 },   vy = { 32, 48 },    sway = { 6, 3 }, alpha = .85 },
    shard    = { tex = "shard",   n = 20, life = { 2.5, 4.5 }, w = { 7, 12 },    x = { .08, .92 }, y = { .05, .50 }, vx = { -6, 6 },     vy = { 25, 45 },     spin = 4 },
    steam    = { tex = "glow",    n = 14, life = { 4, 7 },     w = { 40, 80 },   x = { .08, .92 }, y = { 0, .40 },   vx = { -6, 6 },     vy = { 18, 30 },     grow = { .5, 2.2 }, alpha = .4 },
    star     = { tex = "star",    n = 26, life = { 1.8, 3.5 }, w = { 10, 18 },   x = { .06, .94 }, y = { .10, .90 }, twinkle = true },
    smoke    = { tex = "glow",    n = 12, life = { 4, 7 },     w = { 50, 100 },  x = { .08, .92 }, y = { 0, .45 },   vx = { -6, 6 },     vy = { 14, 26 },     grow = { .6, 1.8 }, blend = "BLEND", alpha = .55 },
    gearbits = { tex = "emblem_gear", n = 16, life = { 2.5, 4.5 }, w = { 10, 18 }, x = { .08, .92 }, y = { 0, .45 }, vx = { -8, 8 }, vy = { 25, 45 }, spin = 3 },
    glitter  = { tex = "star",    n = 26, life = { 2.5, 4.5 }, w = { 6, 11 },    x = { .06, .94 }, y = { .60, 1.05 }, vx = { -4, 4 },    vy = { -18, -10 },   twinkle = true },
    drip     = { tex = "drop",    n = 18, life = { .9, 1.4 },  w = { 2, 2 },     h = { 8, 12 },    x = { .08, .92 }, y = { .75, 1.0 }, vy = { -150, -110 }, alpha = .8 },
    spore    = { tex = "mote",    n = 22, life = { 4, 7 },     w = { 4, 7 },     x = { .06, .94 }, y = { .05, .60 }, vx = { -6, 6 },     vy = { 8, 18 },      wander = 12, flicker = 3, alpha = .8 },
}

local pool = {}
for i = 1, 96 do
    local t = Tex(banner, "ARTWORK", 0)
    t:Hide()
    pool[i] = { tex = t, alive = false }
end
local emitters = {}

local function Rand(r) if not r then return 0 end return r[1] + math.random() * (r[2] - r[1]) end

local function Spawn(em)
    local P = em.preset
    for _, p in ipairs(pool) do
        if not p.alive then
            p.alive, p.em, p.age = true, em, 0
            p.life = Rand(P.life)
            p.w = Rand(P.w)
            p.h = P.h and Rand(P.h) or p.w * (P.aspect or 1)
            p.x, p.y = Rand(P.x) * W, Rand(P.y) * H
            p.vx, p.vy = Rand(P.vx), Rand(P.vy)
            p.rot = math.random() * PI2
            p.vr = P.spin and (math.random() - 0.5) * P.spin or 0
            p.phase = math.random() * PI2
            local t = p.tex
            t:SetTexture(P.tex == "WHITE" and WHITE or (MEDIA .. P.tex))
            t:SetBlendMode(P.blend or "ADD")
            t:SetVertexColor(em.r, em.g, em.b, 0)
            t:SetSize(p.w, p.h)
            t:SetRotation(P.rot0 or (p.vr ~= 0 and p.rot or 0))
            t:Show()
            em.count = em.count + 1
            return
        end
    end
end

local function ClearParticles()
    for _, p in ipairs(pool) do
        p.alive = false
        p.tex:Hide()
    end
    emitters = {}
end

local function AddEmitter(fx, hex, nOverride)
    local base = ns.PRESETS[fx]
    if not base then return end
    local P = base
    if nOverride then
        P = {}
        for k, v in pairs(base) do P[k] = v end
        P.n = nOverride
    end
    local r, g, b = HexRGB(hex)
    table.insert(emitters, { preset = P, r = r, g = g, b = b, acc = 0, count = 0 })
end

local function UpdateParticles(dt)
    for _, em in ipairs(emitters) do
        local P = em.preset
        em.acc = em.acc + dt * P.n / ((P.life[1] + P.life[2]) / 2)
        while em.acc >= 1 do
            em.acc = em.acc - 1
            if em.count < P.n * 1.3 then Spawn(em) end
        end
    end
    local hw, hh = W / 2 + 40, H / 2 + 10
    for _, p in ipairs(pool) do
        if p.alive then
            local em = p.em
            local P = em.preset
            p.age = p.age + dt
            if p.age >= p.life then
                p.alive = false
                p.tex:Hide()
                em.count = em.count - 1
            else
                if P.wander then
                    p.vx = (p.vx + (math.random() - 0.5) * P.wander * dt * 8) * (1 - dt * 0.4)
                    p.vy = (p.vy + (math.random() - 0.5) * P.wander * dt * 8) * (1 - dt * 0.4)
                end
                p.x = p.x + p.vx * dt
                p.y = p.y + p.vy * dt
                local k = p.age / p.life
                local a = math.sin(math.pi * k) * (P.alpha or 1)
                if P.flicker then a = a * (0.55 + 0.45 * math.sin(p.age * P.flicker + p.phase)) end
                local ox = P.sway and math.sin(p.age * P.sway[2] + p.phase) * P.sway[1] or 0
                local ex, ey = (p.x + ox - W / 2) / hw, (p.y - H / 2) / hh
                a = a * Clamp01((1 - (ex * ex + ey * ey)) / 0.55)     -- fade out toward the haze's edge
                if P.grow or P.twinkle or P.flap then
                    local sw, sh = p.w, p.h
                    if P.grow then local g = Lerp(P.grow[1], P.grow[2], k); sw, sh = sw * g, sh * g end
                    if P.twinkle then local g = 0.3 + 0.7 * math.sin(math.pi * k); sw, sh = sw * g, sh * g end
                    if P.flap then sh = sh * (0.35 + 0.65 * math.abs(math.cos(p.age * 11 + p.phase))) end
                    p.tex:SetSize(sw, sh)
                end
                if p.vr ~= 0 then
                    p.rot = p.rot + p.vr * dt
                    p.tex:SetRotation(p.rot)
                elseif P.rock then
                    p.tex:SetRotation(math.sin(p.age * P.sway[2] + p.phase) * 0.5)
                end
                p.tex:SetVertexColor(em.r, em.g, em.b, a)
                p.tex:SetPoint("CENTER", banner, "BOTTOMLEFT", p.x + ox, p.y)
            end
        end
    end
end

-- === TEXT ===============================================================
local TITLE_FONT, TITLE_SIZE = "Fonts\\MORPHEUS.TTF", 40
ns.TITLE_FONTS = { morpheus = "Fonts\\MORPHEUS.TTF", friz = "Fonts\\FRIZQT__.TTF", skurri = "Fonts\\SKURRI.TTF", arial = "Fonts\\ARIALN.TTF" }
local BODY_FONT = "Fonts\\FRIZQT__.TTF"

local letters = {}
for i = 1, 48 do
    local fs = banner:CreateFontString(nil, "OVERLAY")
    fs:SetFont(TITLE_FONT, TITLE_SIZE, "")
    fs:SetShadowOffset(2, -2)
    fs:SetShadowColor(0, 0, 0, 0.95)
    fs:Hide()
    letters[i] = { fs = fs }
end
-- The finished title is drawn as ONE string, exactly as the game lays it out (kerning included).
-- The per-letter strings above are only used for the entrance, then hand over to this one.
local titleFS = banner:CreateFontString(nil, "OVERLAY")
titleFS:SetFont(TITLE_FONT, TITLE_SIZE, "")
titleFS:SetShadowOffset(2, -2)
titleFS:SetShadowColor(0, 0, 0, 0.95)
titleFS:SetJustifyH("LEFT")
titleFS:SetAlpha(0)

-- Measuring string: parented to UIParent and kept visible (but transparent, off-screen) so widths are always real.
local measure = UIParent:CreateFontString(nil, "BACKGROUND")
measure:SetFont(TITLE_FONT, TITLE_SIZE, "")
measure:SetPoint("TOPLEFT", UIParent, "BOTTOMRIGHT", 200, -200)
measure:SetAlpha(0)
local function TextWidth(text)
    if text == "" then return 0 end
    -- a trailing space has no width on its own, so measure it against a following letter
    local pad = (string.sub(text, -1) == " ")
    measure:SetText(pad and (text .. "l") or text)
    local w = measure.GetUnboundedStringWidth and measure:GetUnboundedStringWidth() or measure:GetStringWidth()
    if pad then
        measure:SetText("l")
        w = w - (measure.GetUnboundedStringWidth and measure:GetUnboundedStringWidth() or measure:GetStringWidth())
    end
    return w or 0
end

local function ApplyTitleFont()
    local key = (ZoneTitleBannerDB and ZoneTitleBannerDB.font) or "morpheus"
    TITLE_FONT = ns.TITLE_FONTS[key] or ns.TITLE_FONTS.morpheus
    for _, L in ipairs(letters) do L.fs:SetFont(TITLE_FONT, TITLE_SIZE, "") end
    titleFS:SetFont(TITLE_FONT, TITLE_SIZE, "")
    measure:SetFont(TITLE_FONT, TITLE_SIZE, "")
end

local shine = Tex(banner, "OVERLAY", 7, "glow", "ADD")
shine:SetSize(46, 80)

local function MakeLine(font, size, y)
    local fs = banner:CreateFontString(nil, "OVERLAY")
    fs:SetFont(font, size, "")
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetJustifyH("CENTER")
    fs.baseY = y
    return fs
end
local epithet = MakeLine(BODY_FONT, 14, -150)
local line1   = MakeLine(BODY_FONT, 15, -175)
local line2   = MakeLine(BODY_FONT, 15, -199)

local function MakeRule(y)
    local r = Tex(banner, "ARTWORK", 2, "rule")
    r:SetHeight(8)
    r:SetPoint("CENTER", banner, "TOP", 0, y)
    local d = Tex(banner, "ARTWORK", 3, "diamond")
    d:SetSize(10, 10)
    d:SetPoint("CENTER", r, "CENTER", 0, 0)
    return r, d
end
local rule1, dia1 = MakeRule(-66)
local rule2, dia2 = MakeRule(-222)

-- Letter entrances: return alpha, x offset, y offset, colour mix (+ toward white, - toward grey)
ns.ENTRANCES = {
    rise   = { dur = .75, fn = function(u) local e = EaseOut(u); return e, 0, -8 * (1 - e), 0 end },
    drop   = { dur = .75, fn = function(u) local e = EaseOutBack(u, 1.6); return Clamp01(u * 1.6), 0, 14 * (1 - e), 0 end },
    stamp  = { dur = .60, fn = function(u) local e = EaseOutBack(u, 2.6); return Clamp01(u * 2.5), 0, 30 * (1 - e), (1 - Clamp01(u * 1.5)) ^ 2 end },
    smoke  = { dur = 1.2, fn = function(u) local e = EaseOut(u); return u ^ 1.4, -12 * (1 - e), 0, -(1 - e) end },
    wind   = { dur = .75, fn = function(u) local e = EaseOut(u); return e, -22 * (1 - e), 0, 0 end },
    wave   = { dur = .90, fn = function(u) return Clamp01(u * 2.5), 0, -12 * math.cos(u * math.pi * 2.5) * (1 - u) ^ 1.6, 0 end },
    blur   = { dur = 1.0, fn = function(u) return u * u, 0, 0, -(1 - u) * 0.6 end },
    sway   = { dur = .95, fn = function(u) local e = EaseOut(u); return Clamp01(u * 1.7), -6 * (1 - e) + math.sin(u * PI2) * 4 * (1 - u), 10 * (1 - e), 0 end },
    unfold = { dur = .80, fn = function(u) local e = EaseOut(u); return e, 0, -10 * (1 - e) ^ 2, 0.5 * (1 - e) end },
    frost  = { dur = 1.0, fn = function(u) return Clamp01(u * 1.6), 0, 0, (1 - u) ^ 0.7 end },
    arcane = { dur = .75, fn = function(u) local e = EaseOut(u); return e, 0, 10 * (1 - e), Clamp01(1.4 * (1 - u)) end },
    fire   = { dur = .75, fn = function(u) local e = EaseOut(u); return e, 0, -14 * (1 - e), 1 - u end },
    -- out of stealth: a faint shimmer that flickers, then snaps into focus
    stealth = { dur = 1.3, fn = function(u)
        local a = (u < 0.7) and (0.12 + 0.12 * math.sin(u * 40)) or Lerp(0.24, 1, EaseOut((u - 0.7) / 0.3))
        return a, (1 - u) * math.sin(u * 50) * 2.5, 0, -(1 - u) * 0.8 end },
    -- descending light
    holy   = { dur = 1.0, fn = function(u) local e = EaseOut(u); return Clamp01(u * 1.5), 0, 18 * (1 - e), (1 - u) ^ 0.6 end },
    -- clockwork bounce
    tinker = { dur = .80, fn = function(u) return Clamp01(u * 3), 0, 10 * math.abs(math.sin(u * math.pi * 3)) * (1 - u), 0 end },
}

local look = nil            -- the zone look currently shown
local nLetters, titleW = 0, 0
local tR, tG, tB = 1, 0.84, 0.36

local function LayoutTitle(text)
    for _, L in ipairs(letters) do L.fs:Hide() end
    local chars = {}
    for ch in string.gmatch(text, "[%z\1-\127\194-\244][\128-\191]*") do chars[#chars + 1] = ch end
    nLetters = math.min(#chars, #letters)
    titleW = TextWidth(text)
    -- Each letter starts where the text before it ends, so spacing and kerning match the real string.
    -- The title is ONE string the whole time (the game's own spacing and kerning). Letters are revealed
    -- left to right with the string's character fade, so nothing is swapped mid-animation.
    nLetters = #chars
    titleFS:SetText(text)
    titleFS:ClearAllPoints()
    titleFS:SetPoint("LEFT", banner, "TOP", -titleW / 2, TITLE_Y)
    titleFS:SetAlpha(0)
    if titleFS.SetAlphaGradient then titleFS:SetAlphaGradient(0, 4) end
end

local shakeX, shakeY = 0, 0
-- Solid, detailed emblems cover more area than the line-art ones, so they're drawn fainter.
ns.EMBLEM_ALPHA = { tower = 0.55 }

local function UpdateText(t)
    veil:SetAlpha(EaseOut(t / 0.9))
    local tin = EaseOut((t - 0.2) / 1.4)
    tint:SetVertexColor(cR, cG, cB, tin * (0.24 + 0.05 * (1 + math.sin((t - 1.6) * PI2 / 4))))

    -- Emblem fades and grows in, then turns slowly
    local e = EaseOut((t - 0.15) / 1.6)
    local es = 300 * (0.7 + 0.3 * e)
    emblem:SetSize(es, es)
    emblem:SetVertexColor(cR, cG, cB, 0.17 * e * ((look and ns.EMBLEM_ALPHA[look.emb]) or 1))
    if look and look.spin and look.spin > 0 then emblem:SetRotation(t * PI2 / look.spin) end

    -- Rules draw outward from the centre
    local rw = 460 * EaseOut((t - 0.3) / 1.0)
    rule1:SetWidth(math.max(1, rw)); rule2:SetWidth(math.max(1, rw))
    local ra = rw > 2 and 1 or 0
    rule1:SetVertexColor(aR, aG, aB, ra); rule2:SetVertexColor(aR, aG, aB, ra)
    local da = Clamp01((t - 0.9) / 0.5)
    dia1:SetVertexColor(aR, aG, aB, da); dia2:SetVertexColor(aR, aG, aB, da)

    -- Letters (then hand over to the single, properly kerned title string)
    local ent = ns.ENTRANCES[look and look.ent or "rise"] or ns.ENTRANCES.rise
    -- the whole title moves with the zone's entrance style while its letters fade in one after another
    local u = Clamp01((t - 0.35) / ent.dur)
    local a, dx, dy, mix = ent.fn(u)
    local tr, tg, tb = 1, 1, 1
    if look and look.ent == "fire" then tr, tg, tb = 1, 0.96, 0.77 end
    local r, g, b = tR, tG, tB
    if mix > 0 then
        r, g, b = Lerp(r, tr, mix), Lerp(g, tg, mix), Lerp(b, tb, mix)
    elseif mix < 0 then
        r, g, b = Lerp(r, 0.35, -mix), Lerp(g, 0.35, -mix), Lerp(b, 0.35, -mix)
    end
    titleFS:SetTextColor(r, g, b)
    titleFS:SetPoint("LEFT", banner, "TOP", -titleW / 2 + dx + shakeX, TITLE_Y + dy + shakeY)
    if titleFS.SetAlphaGradient then
        local shown = math.max(0, math.floor((t - 0.35) / 0.045))
        if shown <= nLetters + 4 then titleFS:SetAlphaGradient(shown, 4) end
        titleFS:SetAlpha(math.max(a, Clamp01((t - 0.35) / 0.3)))
    else
        titleFS:SetAlpha(EaseOut((t - 0.35) / 0.8))
    end

    -- Glow behind the title: breathing, or flickering for fire zones
    titleGlow:SetSize(titleW + 160, 110)
    local g
    if look and look.ent == "fire" then
        g = 0.42 + 0.10 * math.sin(t * 13) + 0.07 * math.sin(t * 7.3)
    else
        g = 0.36 + 0.12 * math.sin((t - 1.6) * PI2 / 3.4)
    end
    if look and look.art and not look.district and ns.ART and ns.ART[look.art] and ns.ART[look.art].capital then
        g = g * 1.3 + 0.35 * math.exp(-((t - 1.0) / 0.6) ^ 2)
    end
    titleGlow:SetVertexColor(cR, cG, cB, g * EaseOut((t - 0.3) / 1.2))

    -- One shine sweep across the title (capitals get a bigger one, twice)
    local cap = look and look.art and not look.district and ns.ART and ns.ART[look.art] and ns.ART[look.art].capital
    local su = (t - 1.25) / 1.3
    if cap and su >= 1 then su = (t - 3.4) / 1.5 end
    shine:SetSize(cap and 80 or 46, cap and 130 or 80)
    if su > 0 and su < 1 then
        shine:SetPoint("CENTER", banner, "TOP", -titleW / 2 - 30 + (titleW + 60) * su, TITLE_Y)
        shine:SetVertexColor(1, 1, 1, (cap and 0.85 or 0.5) * math.sin(math.pi * su))
    else
        shine:SetVertexColor(1, 1, 1, 0)
    end

    -- Text lines
    for _, item in ipairs({ { epithet, 1.05 }, { line1, 1.25 }, { line2, 1.4 } }) do
        local fs, d = item[1], item[2]
        local la = EaseOut((t - d) / 0.8)
        fs:SetAlpha(la)
        fs:SetPoint("CENTER", banner, "TOP", 0, fs.baseY - 5 * (1 - la))
    end
end

-- === ZONE STATUS, LORE & LIVE WEATHER ===================================
local function GetZoneTheme(pvpType)
    if pvpType == "sanctuary" then
        return 0.45, 0.85, 1.0, "Interface\\Icons\\Spell_Holy_PowerWordShield", "Sanctuary"
    elseif pvpType == "friendly" then
        return 0.30, 0.88, 0.45, "Interface\\Icons\\INV_BannerPVP_02", "Allied Territory"
    elseif pvpType == "hostile" then
        return 0.95, 0.25, 0.28, "Interface\\Icons\\INV_BannerPVP_01", "Hostile Territory"
    elseif pvpType == "contested" then
        return 0.98, 0.68, 0.22, "Interface\\Icons\\Ability_DualWield", "Contested Frontier"
    else
        return 0.88, 0.78, 0.52, "Interface\\Icons\\INV_Misc_Map_01", "Uncharted Wilds"
    end
end

-- === ZONE LORE: a unique epithet + atmosphere for every zone in WoW: Forever ===
-- { epithet, weather, interior }  — interior=true keeps the weather line even indoors.
-- Normalize names so "The Riverglades", "Riverglades", "Shen'Dralas" and curly-apostrophe
-- variants all resolve to the same entry.
local function NormalizeZone(name)
    local s = string.lower(name or "")
    s = s:gsub("\226\128\153", "")      -- curly apostrophe
    s = s:gsub("^the%s+", "")
    s = s:gsub("[%p]", "")
    s = s:gsub("%s+", " ")
    s = s:gsub("^%s+", ""):gsub("%s+$", "")
    return s
end

local ZONE_LORE = {}
for name, data in pairs(ns.ZONE_LORE_SRC) do
    ZONE_LORE[NormalizeZone(name)] = data
end
ZONE_LORE[NormalizeZone("Zephyrus Isle")] = ZONE_LORE[NormalizeZone("Zephras Isle")]
ZONE_LORE[NormalizeZone("Hyjal")]         = ZONE_LORE[NormalizeZone("Mount Hyjal")]

-- Subzone first (cities, instances), then the parent zone.
local function GetZoneLore(subZone, zoneName)
    if subZone and subZone ~= "" then
        local l = ZONE_LORE[NormalizeZone(subZone)]
        if l then return l end
    end
    return ZONE_LORE[NormalizeZone(zoneName)]
end

-- === LIVE WEATHER: reads C_Weather (added in patch 12.1.5, available in WoW: Forever) ===
-- Blizzard hasn't published the exact return shape, so this reads it defensively and
-- falls back to the hand-written zone atmosphere when the API is missing or unclear.
-- Use "/zonebanner weather" in-game to print exactly what the API returns.

-- Reverse lookup for any Enum table whose name mentions weather (e.g. Enum.WeatherType).
ns.WEATHER_ENUM_NAMES = {}
if Enum then
    for enumName, enumTable in pairs(Enum) do
        if type(enumTable) == "table" and string.find(string.lower(enumName), "weather") then
            for k, v in pairs(enumTable) do
                if type(v) == "number" then ns.WEATHER_ENUM_NAMES[v] = k end
            end
        end
    end
end
-- Classic engine weather types, used only when no Enum is exposed.
ns.LEGACY_WEATHER = { [0] = "clear", [1] = "rain", [2] = "snow", [3] = "sandstorm" }

local function ReadLiveWeather()
    if not (C_Weather and C_Weather.GetCurrentWeather) then return nil end
    local ok, a, b = pcall(C_Weather.GetCurrentWeather)
    if not ok or a == nil then return nil end
    local wType, intensity
    if type(a) == "table" then
        wType = a.weatherType or a.type or a.weather or a.name or a.weatherID or a.id
        intensity = a.intensity or a.weatherIntensity or a.density or a.strength
    else
        wType, intensity = a, b
    end
    return wType, intensity
end

local function ClassifyWeather(wType)
    local name
    if type(wType) == "number" then
        name = ns.WEATHER_ENUM_NAMES[wType] or ns.LEGACY_WEATHER[wType]
    elseif type(wType) == "string" then
        name = wType
    end
    if not name then return nil end
    name = string.lower(name)
    if string.find(name, "sand") or string.find(name, "dust") then return "sand"
    elseif string.find(name, "snow") or string.find(name, "blizzard") then return "snow"
    elseif string.find(name, "storm") or string.find(name, "thunder") or string.find(name, "lightning") then return "storm"
    elseif string.find(name, "rain") or string.find(name, "drizzle") then return "rain"
    elseif string.find(name, "fog") or string.find(name, "mist") or string.find(name, "haze") then return "fog"
    elseif string.find(name, "clear") or string.find(name, "none") or string.find(name, "fine") or string.find(name, "sun") then return "clear"
    end
    return nil
end

-- { light, normal, heavy, noun-for-indoors }
ns.LIVE_LABELS = {
    rain  = { "Light Rain",      "Steady Rain",  "Downpour",          "Rain" },
    snow  = { "Light Snowfall",  "Snowfall",     "Blizzard",          "Snow" },
    sand  = { "Drifting Dust",   "Sandstorm",    "Raging Sandstorm",  "Sandstorm" },
    storm = { "Distant Thunder", "Thunderstorm", "Raging Tempest",    "Storm" },
    fog   = { "Thin Mist",       "Fog",          "Thick Fog",         "Fog" },
}

-- Returns kind ("clear"/"rain"/...) and a themed label, or nil if the live API can't be read.
local function GetLiveWeather()
    local wType, intensity = ReadLiveWeather()
    local kind = ClassifyWeather(wType)
    if not kind then return nil end
    if kind == "clear" then return "clear" end
    local i = tonumber(intensity) or 0.5
    if i > 1 then i = i / 100 end
    local labels = ns.LIVE_LABELS[kind]
    local label = (i < 0.3 and labels[1]) or (i < 0.7 and labels[2]) or labels[3]
    return kind, label, labels[4], math.max(0, math.min(1, i))
end

ns.PRECIP_WORDS = { "rain", "drizzle", "snow", "sandstorm", "storm", "blizzard" }
local function MentionsPrecip(text)
    local t = string.lower(text or "")
    for _, w in ipairs(ns.PRECIP_WORDS) do
        if string.find(t, w) then return true end
    end
    return false
end

local function GetAtmosphericStatus(zoneName, hour, lore)
    local lowerZ = string.lower(zoneName or "")
    local timePhase
    if hour >= 5 and hour < 8 then
        timePhase = "First Light"
    elseif hour >= 8 and hour < 12 then
        timePhase = "Morning Watch"
    elseif hour >= 12 and hour < 17 then
        timePhase = "Afternoon"
    elseif hour >= 17 and hour < 20 then
        timePhase = "Dusk"
    else
        timePhase = "Dead of Night"
    end

    local weather = "Clear Skies"
    local indoors = IsIndoors and IsIndoors()
    local interior = lore and lore[3]
    local liveKind, liveLabel, liveNoun = GetLiveWeather()

    if liveKind and liveKind ~= "clear" and not interior then
        -- Real weather from the game client
        weather = indoors and ("Sheltered from the " .. liveNoun) or liveLabel
    elseif liveKind == "clear" and not interior and not indoors then
        -- Live says clear: keep the zone's flavor unless it promises rain or snow
        weather = (lore and lore[2] and not MentionsPrecip(lore[2])) and lore[2] or "Clear Skies"
    elseif lore and lore[2] and (interior or not indoors) then
        weather = lore[2]
    elseif indoors then
        weather = "Sheltered Indoors"
    elseif string.find(lowerZ, "duskwood") or string.find(lowerZ, "tirisfal") or string.find(lowerZ, "plaguelands") then
        weather = "Heavy Mist & Gloom"
    elseif string.find(lowerZ, "stranglethorn") or string.find(lowerZ, "feralas") or string.find(lowerZ, "riverglade") or string.find(lowerZ, "swamp") then
        weather = "Humid Canopy & Drizzle"
    elseif string.find(lowerZ, "tanaris") or string.find(lowerZ, "silithus") or string.find(lowerZ, "badlands") then
        weather = "Dry Desert Winds"
    elseif string.find(lowerZ, "winterspring") or string.find(lowerZ, "dun morogh") or string.find(lowerZ, "alterac") then
        weather = "Biting Frost & Snow"
    elseif string.find(lowerZ, "searing") or string.find(lowerZ, "burning") or string.find(lowerZ, "blasted") then
        weather = "Ash & Scorching Heat"
    elseif string.find(lowerZ, "hyjal") or string.find(lowerZ, "felwood") or string.find(lowerZ, "ashenvale") then
        weather = "Whispering Starlight"
    elseif hour >= 21 or hour < 5 then
        weather = "Starlit Night Air"
    end

    return timePhase, weather
end

local function Hex(r, g, b)
    return string.format("%02x%02x%02x", math.floor(r * 255), math.floor(g * 255), math.floor(b * 255))
end


-- === CUSTOM MUSIC: play your own .mp3/.ogg for a zone + weather ===
-- Put your files in:  Interface\AddOns\ZoneTitleBanner\music\
-- (Fully restart WoW after adding a new file; /reload won't find it.)
local MUSIC_DIR = "Interface\\AddOns\\" .. ADDON .. "\\music\\"

-- weather: "sand", "rain", "snow", "storm", "fog", "clear" or "any"
-- duration: seconds to play (0 = play until you leave the zone)
local MUSIC_TRIGGERS = {
    { zone = "Tanaris", weather = "sand", file = "dune.mp3", duration = 120 },
}

local music = { playing = nil, handle = nil, stopTimer = nil, armed = {} }

local function MusicSettings()
    ZoneTitleBannerDB = ZoneTitleBannerDB or {}
    ZoneTitleBannerDB.music = ZoneTitleBannerDB.music or {}
    return ZoneTitleBannerDB.music
end

local function StopCustomMusic()
    if not music.playing then return end
    if music.stopTimer then music.stopTimer:Cancel(); music.stopTimer = nil end
    if music.handle then
        StopSound(music.handle, 2500)        -- 2.5s fade out
        music.handle = nil
    else
        StopMusic()                           -- zone music resumes on its own
    end
    music.playing = nil
end

local function StartCustomMusic(trig)
    StopCustomMusic()
    local path = MUSIC_DIR .. trig.file
    local dur = MusicSettings().duration or trig.duration or 0
    if GetCVar and GetCVar("Sound_EnableMusic") == "0" then
        -- Music channel is off in your settings: play it as a sound instead
        local _, handle = PlaySoundFile(path, "Master")
        music.handle = handle
    else
        PlayMusic(path)                       -- replaces the zone music, uses your Music volume
    end
    music.playing = trig
    if dur > 0 then
        music.stopTimer = C_Timer.NewTimer(dur, function()
            music.stopTimer = nil
            StopCustomMusic()
        end)
    end
    print("|cffffd100ZoneTitleBanner:|r Playing |cffffffff" .. trig.file .. "|r" .. (dur > 0 and (" for " .. dur .. "s") or "") .. ". (/zonebanner music stop)")
end

local function MusicCheck()
    if MusicSettings().disabled then StopCustomMusic(); return end
    local zone = NormalizeZone(GetRealZoneText() or "")
    local kind = GetLiveWeather()
    for i, trig in ipairs(MUSIC_TRIGGERS) do
        local here = (zone == NormalizeZone(trig.zone))
        local weatherOK = (trig.weather == "any") or (kind == trig.weather)
        if here and weatherOK then
            -- Fire once per storm; re-arms when the storm ends or you leave
            if music.armed[i] ~= false and not music.playing then
                music.armed[i] = false
                StartCustomMusic(trig)
            end
        else
            music.armed[i] = true
            if music.playing == trig and not here then StopCustomMusic() end
        end
    end
end

-- Weather can change without an event on some clients, so also check every 5 seconds.
C_Timer.NewTicker(5, MusicCheck)


-- === ZONE LOOKS: one unique combination per zone ========================
-- { name, status (A/H/C), title, glow, accent, particle colour, particles, entrance, emblem, effect }
ns.SPIN = { arcane = 60, snowflake = 140, spiral = 30, sun = 160, flame = 90, crescents = 120, stones = 200, hex = 180, gear = 24, compass = 240, web = 200, coin = 40 }
ns.STATUS = { A = { "Alliance Territory", "#7ab8ff" }, H = { "Horde Territory", "#ff7a6a" }, C = { "Contested Frontier", "#fbae38" } }

local LOOKS, ORDER = {}, {}
for _, r in ipairs(ns.LOOKS_SRC) do
    local lk = { name = r[1], s = r[2], t = r[3], c = r[4], a = r[5], p = r[6], fx = r[7], ent = r[8], emb = r[9], fl = r[10] }
    lk.spin = ns.SPIN[lk.emb] or 0
    LOOKS[NormalizeZone(lk.name)] = lk
    ORDER[#ORDER + 1] = lk.name
end
local DEFAULT_LOOK = { name = "", s = "C", t = "#ffe6a8", c = "#ffc35a", a = "#d9b870", p = "#ffe8b0", fx = "mote", ent = "rise", emb = "shield", fl = "none", spin = 0 }

-- Dungeons, raids and battlegrounds borrow the look of the zone they sit in.
-- Each gets its own copy, so zone paintings don't leak into dungeons (those get their own art later).
for k, v in pairs(ns.ALIASES) do
    local src = LOOKS[NormalizeZone(v)]
    if src then
        local c = {}
        for kk, vv in pairs(src) do c[kk] = vv end
        LOOKS[NormalizeZone(k)] = c
    end
end

-- === SUBZONES, DUNGEONS, RAIDS & BATTLEGROUNDS: their own looks ==========
-- { name, kind, status, title, glow, accent, particle colour, particles, entrance, emblem, effect, epithet, weather, indoors }
local EXTRA_ORDER = {}
for _, r in ipairs(ns.EXTRA_SRC) do
    local lk = { name = r[1], s = r[3], t = r[4], c = r[5], a = r[6], p = r[7], fx = r[8], ent = r[9], emb = r[10], fl = r[11] }
    lk.spin = ns.SPIN[lk.emb] or 0
    local key = NormalizeZone(lk.name)
    if not (LOOKS[key] and LOOKS[key].fromExtra) then EXTRA_ORDER[#EXTRA_ORDER + 1] = lk.name end
    lk.fromExtra = true
    LOOKS[key] = lk
    if r[12] ~= "" then ZONE_LORE[key] = { r[12], r[13], r[14] == 1 } end
end

local function GetLook(subZone, zoneName)
    if subZone and subZone ~= "" then
        local l = LOOKS[NormalizeZone(subZone)]
        if l then return l end
    end
    return LOOKS[NormalizeZone(zoneName)] or DEFAULT_LOOK
end

-- For /zonebanner preview: exact name first, then the first zone whose name contains the text.
local function FindLook(query)
    local q = NormalizeZone(query)
    if q == "" then return nil end
    if LOOKS[q] and LOOKS[q].name ~= "" then return LOOKS[q] end
    for _, list in ipairs({ ORDER, EXTRA_ORDER }) do
        for _, name in ipairs(list) do
            if string.find(NormalizeZone(name), q, 1, true) then return LOOKS[NormalizeZone(name)] end
        end
    end
end

-- === LIVE WEATHER ON TOP OF THE ZONE'S OWN PARTICLES =====================
ns.WEATHER_FX = {
    rain  = { "rain", "#cde8ff", 30 },
    storm = { "rain", "#d8e4ff", 46 },
    snow  = { "snow", "#ffffff", 26 },
    sand  = { "sand", "#f0d090", 24 },
    fog   = { "fog",  "#c8d0d8", 10 },
}
ns.SAME_AS = { rain = { rain = true }, storm = { rain = true }, snow = { snow = true, blizzard = true }, sand = { sand = true }, fog = { fog = true } }

local ApplyWeatherOverlay   -- defined below, once the mood helpers exist
-- === DAY / NIGHT & WEATHER MOOD =========================================
-- The banner's colours shift with the in-game time of day and with the live weather,
-- and the weather drives extra effects: heavier weather = more, faster particles.
ns.PRESETS.nightstar = { tex = "star", n = 12, life = { 2.5, 4.5 }, w = { 5, 9 }, x = { .05, .95 }, y = { .62, .95 }, twinkle = true, alpha = .75 }

local mood = { phase = "day", outdoor = false, kind = nil, i = 0 }
local shakeAmp, nextFlash, flashStart = 0, nil, nil

local horizon = Tex(banner, "BORDER", 0, "glow", "ADD")
horizon:SetSize(720, 90); horizon:SetPoint("CENTER", banner, "BOTTOM", 0, 62)
local moonHalo = Tex(banner, "BORDER", 0, "glow", "ADD")
moonHalo:SetSize(130, 130); moonHalo:SetPoint("CENTER", banner, "TOP", 380, -52)
local moonDisc = Tex(banner, "BORDER", 1, "emblem_moon", "ADD")
moonDisc:SetSize(40, 40); moonDisc:SetPoint("CENTER", moonHalo, "CENTER", 0, 0)
local nightShade = Tex(banner, "BACKGROUND", 2, "veil")
nightShade:SetPoint("TOPLEFT", -80, 20); nightShade:SetPoint("BOTTOMRIGHT", 80, -20)
local fogWash = Tex(banner, "BACKGROUND", 3, "glow", "BLEND")
fogWash:SetPoint("TOPLEFT", -40, 10); fogWash:SetPoint("BOTTOMRIGHT", 40, -10)
local wFlash = Tex(banner, "BORDER", 2, "glow", "ADD")
wFlash:SetPoint("TOPLEFT", -60, 10); wFlash:SetPoint("BOTTOMRIGHT", 60, -10)
local wBolt = Tex(banner, "ARTWORK", 7, "bolt", "ADD")
wBolt:SetSize(60, 230)
local wHaze = Tex(banner, "BORDER", 1, "haze", "ADD")
wHaze:SetSize(800, 170)
local MOOD_TEX = { horizon, moonHalo, moonDisc, nightShade, fogWash, wFlash, wBolt, wHaze }
for _, t in ipairs(MOOD_TEX) do t:Hide() end

local function PhaseFor(hour)
    hour = hour or 12
    if hour >= 5 and hour < 8 then return "dawn"
    elseif hour >= 8 and hour < 17 then return "day"
    elseif hour >= 17 and hour < 20 then return "dusk" end
    return "night"
end

-- colour grades: { toward-colour for glow, for title, for accent, strength }
ns.TIME_GRADE = {
    dawn  = { c = { 1.00, 0.70, 0.75 }, t = { 1.00, 0.92, 0.90 }, a = { 1.00, 0.86, 0.82 }, k = 0.25 },
    dusk  = { c = { 1.00, 0.50, 0.30 }, t = { 1.00, 0.85, 0.70 }, a = { 1.00, 0.78, 0.60 }, k = 0.30 },
    night = { c = { 0.45, 0.55, 1.00 }, t = { 0.85, 0.90, 1.00 }, a = { 0.70, 0.78, 0.95 }, k = 0.35 },
}
ns.WEATHER_GRADE = {
    rain  = { c = { 0.55, 0.70, 0.90 }, t = { 0.85, 0.90, 0.95 }, a = { 0.70, 0.80, 0.90 }, k = 0.30 },
    storm = { c = { 0.50, 0.55, 0.95 }, t = { 0.85, 0.88, 1.00 }, a = { 0.70, 0.74, 0.95 }, k = 0.40 },
    snow  = { c = { 0.80, 0.90, 1.00 }, t = { 0.92, 0.96, 1.00 }, a = { 0.85, 0.92, 1.00 }, k = 0.35 },
    sand  = { c = { 1.00, 0.75, 0.40 }, t = { 0.95, 0.82, 0.60 }, a = { 0.95, 0.80, 0.55 }, k = 0.35 },
    fog   = { c = { 0.70, 0.72, 0.75 }, t = { 0.82, 0.84, 0.86 }, a = { 0.78, 0.80, 0.82 }, k = 0.35 },
}
-- zones whose particles suit fireflies after dark
ns.NIGHT_FIREFLY = { leaf = true, petal = true, mote = true, wisp = true, spore = true }

local function Grade(g, k)
    cR, cG, cB = Lerp(cR, g.c[1], k), Lerp(cG, g.c[2], k), Lerp(cB, g.c[3], k)
    tR, tG, tB = Lerp(tR, g.t[1], k), Lerp(tG, g.t[2], k), Lerp(tB, g.t[3], k)
    aR, aG, aB = Lerp(aR, g.a[1], k), Lerp(aG, g.a[2], k), Lerp(aB, g.a[3], k)
end

local function ScaledPreset(fx, nBase, i)
    local base = ns.PRESETS[fx]
    local P = {}
    for k, v in pairs(base) do P[k] = v end
    local sp = 0.75 + 0.6 * i
    P.n = math.max(4, math.floor(nBase * (0.45 + 1.1 * i) + 0.5))
    if base.vx then P.vx = { base.vx[1] * sp, base.vx[2] * sp } end
    if base.vy then P.vy = { base.vy[1] * sp, base.vy[2] * sp } end
    if fx == "snow" and i > 0.5 then
        local gust = 80 * (i - 0.5)
        P.vx = { (P.vx and P.vx[1] or 0) - gust, (P.vx and P.vx[2] or 0) - gust }
    end
    return P
end

local function AddPresetEmitter(P, hex, tag)
    local r, g, b = HexRGB(hex)
    table.insert(emitters, { preset = P, r = r, g = g, b = b, acc = 0, count = 0, overlay = tag == "weather", mood = tag == "mood" })
end

local function ApplyMood(m)
    mood = m
    for _, t in ipairs(MOOD_TEX) do t:Hide() end
    shakeAmp, nextFlash, flashStart = 0, nil, nil
    local dayNight = m.outdoor and not (ZoneTitleBannerDB and ZoneTitleBannerDB.noDayNight)
    local precip = m.kind and m.kind ~= "clear"

    if dayNight and ns.TIME_GRADE[m.phase] then Grade(ns.TIME_GRADE[m.phase], ns.TIME_GRADE[m.phase].k) end
    if precip and ns.WEATHER_GRADE[m.kind] then Grade(ns.WEATHER_GRADE[m.kind], ns.WEATHER_GRADE[m.kind].k * (0.5 + 0.5 * m.i)) end

    if dayNight then
        if m.phase == "dawn" or m.phase == "dusk" then
            local hr, hg, hb = 1, 0.62, 0.58                     -- dawn rose
            if m.phase == "dusk" then hr, hg, hb = 1, 0.50, 0.22 end   -- dusk amber
            horizon:SetVertexColor(Lerp(hr, cR, 0.5), Lerp(hg, cG, 0.5), Lerp(hb, cB, 0.5), 0)
            horizon:Show()
        elseif m.phase == "night" then
            nightShade:SetVertexColor(0, 0, 0, 0); nightShade:Show()
            if not precip then
                moonHalo:SetVertexColor(0.75, 0.82, 1, 0); moonHalo:Show()
                moonDisc:SetVertexColor(0.88, 0.92, 1, 0); moonDisc:Show()
                if look and look.fx ~= "star" then AddPresetEmitter(ns.PRESETS.nightstar, "#dce6ff", "mood") end
                if look and ns.NIGHT_FIREFLY[look.fx] then
                    local P = {}
                    for k, v in pairs(ns.PRESETS.firefly) do P[k] = v end
                    P.n = 10
                    AddPresetEmitter(P, "#e8ff90", "mood")
                end
            end
        end
    end

    if precip then
        if m.kind == "fog" then
            fogWash:SetVertexColor(0.72, 0.75, 0.80, 0); fogWash:Show()
            wHaze:SetVertexColor(0.85, 0.88, 0.92, 0); wHaze:Show()
        elseif m.kind == "sand" then
            if m.i >= 0.5 then wHaze:SetVertexColor(1, 0.82, 0.55, 0); wHaze:Show() end
            if m.i > 0.55 then shakeAmp = (m.i - 0.55) * 5 end      -- heavy sandstorm: the title trembles
        end
        if m.kind == "storm" or (m.kind == "rain" and m.i > 0.85) then
            wFlash:SetVertexColor(0.88, 0.88, 1, 0); wFlash:Show()
            wBolt:SetVertexColor(0.97, 0.95, 1, 0); wBolt:Show()
            nextFlash = 1.2 + math.random() * 2
        end
    end
end

ns.STRIKE = { { 0, 0 }, { 0.02, 0.9 }, { 0.08, 0.15 }, { 0.14, 0.7 }, { 0.35, 0 } }

local function UpdateMood(t)
    local fade = EaseOut(t / 1.5)
    if horizon:IsShown() then
        local r, g, b = horizon:GetVertexColor()
        horizon:SetVertexColor(r, g, b, 0.18 * fade * (0.85 + 0.15 * math.sin(t * 0.9)))
    end
    if nightShade:IsShown() then nightShade:SetVertexColor(0, 0, 0, 0.28 * EaseOut(t)) end
    if moonDisc:IsShown() then
        local m = EaseOut((t - 0.4) / 1.5)
        moonHalo:SetVertexColor(0.75, 0.82, 1, 0.18 * m)
        moonDisc:SetVertexColor(0.88, 0.92, 1, 0.45 * m)
    end
    if fogWash:IsShown() then fogWash:SetVertexColor(0.72, 0.75, 0.80, 0.22 * EaseOut(t)) end
    if wHaze:IsShown() then
        local u = (t % 3.2) / 3.2
        local r, g, b = wHaze:GetVertexColor()
        wHaze:SetPoint("CENTER", banner, "CENTER", (-0.55 + 1.1 * u) * W, -6)
        wHaze:SetVertexColor(r, g, b, 0.35 * (0.6 + 0.6 * mood.i) * math.sin(math.pi * u))
    end

    -- Lightning: random strikes during storms
    if nextFlash and t >= nextFlash then
        flashStart = t
        nextFlash = t + 2.5 + math.random() * 4.5
        wBolt:ClearAllPoints()
        wBolt:SetPoint("TOP", banner, "TOPLEFT", W * (0.15 + math.random() * 0.7), 4)
    end
    mood.flash = 0
    if flashStart then
        local a = Keys(t - flashStart, ns.STRIKE)
        mood.flash = a
        wFlash:SetVertexColor(0.88, 0.88, 1, a * 0.75)
        wBolt:SetVertexColor(0.97, 0.95, 1, a)
    end

    -- Heavy sandstorm: tremble
    if shakeAmp > 0 then
        shakeX = (math.random() - 0.5) * 2 * shakeAmp
        shakeY = (math.random() - 0.5) * 1.2 * shakeAmp
    else
        shakeX, shakeY = 0, 0
    end
end


ApplyWeatherOverlay = function(kind, intensity)
    for i = #emitters, 1, -1 do
        if emitters[i].overlay then table.remove(emitters, i) end
    end
    local i = intensity or 0.5
    local w = kind and ns.WEATHER_FX[kind]
    if not (w and look) then return end
    if ns.SAME_AS[kind] and ns.SAME_AS[kind][look.fx] then
        -- the zone already has this kind of particle: make it heavier instead of doubling it up
        for _, em in ipairs(emitters) do
            if not em.mood and not em.overlay and em.preset == ns.PRESETS[look.fx] then
                em.preset = ScaledPreset(look.fx, ns.PRESETS[look.fx].n, i)
            end
        end
        return
    end
    AddPresetEmitter(ScaledPreset(w[1], w[3], i), w[2], "weather")
    if kind == "sand" and i > 0.6 then AddPresetEmitter(ScaledPreset("wind", 8, i), "#f8e0b0", "weather") end
end

-- === PAINTED ART EMBLEMS: layered, animated artwork ======================
do   -- self-contained: its locals do not count toward the file's 200-local limit
-- Depth layers for the painted art. Each is a frame that the camera scales and pans on its own,
-- so the back (wings, glows) drifts least, the painting more, and the particles most: parallax.
-- The text sits on its own frame above all of them and never moves.
local lvl = banner:GetFrameLevel()
local function Host(level)
    local h = CreateFrame("Frame", nil, banner)
    h:SetSize(W, H); h:SetPoint("TOP", banner, "TOP")
    h:SetFrameLevel(lvl + level)
    return h
end
local hostBack, artMid, hostFront, shadeHost, textHost = Host(1), Host(2), Host(3), Host(4), Host(6)
ns.artHosts = { { hostBack, 0.45 }, { artMid, 1.0 }, { hostFront, 1.7 } }
ns.shadeHost = shadeHost
-- the title, lines, rules and the zone's own particles go above the art
for _, r in ipairs(letters) do r.fs:SetParent(textHost) end
for _, r in ipairs({ titleFS, shine, epithet, line1, line2, rule1, dia1, rule2, dia2, titleGlow }) do r:SetParent(textHost) end
for _, p in ipairs(pool) do p.tex:SetParent(textHost) end
-- weather that should play over the paintings (bolts, sand haze, fog, the storm flash)
for _, t in ipairs({ wBolt, wHaze, fogWash, wFlash }) do t:SetParent(textHost) end
-- Coordinates below are in the source painting's pixels (1024 x 1024).
ns.ART = {
    plague_skull = {
        size = 320,                                   -- on-screen size of the whole painting
        base = "art_skull_base", fire = "art_skull_fire",
        fireCrop = { 150, 0, 880, 880 },              -- where the fire flipbook sits (eye flames + side flames)
        fireFrames = 16, fireCols = 4, fireFPS = 14,
        eyes = { { 392, 486 }, { 632, 486 } }, eyeSize = 300,
        backY = 470, backSize = 900,
        glow = { 0.35, 1.0, 0.30 },
        baseAlpha = 0.48,                             -- kept fainter so the title stays readable
        textShade = 0.62,                             -- dark wash behind the text, above the art
    },
}
ns.ART.forge = {
    kind = "forge", size = 320, cycle = 2.0, sparks = 20, bloom = 140, shock = 1.0, shake = 0,
    base = "art_forge_base", hammer = "art_forge_hammer", rune = "art_forge_rune", bar = "art_forge_bar", coal = "art_forge_coal",
    pivot = { 858, 402 }, impact = { 538, 449 },          -- grip pivot and where the head meets the bar
    textShade = 0.72,
}
-- Dalaran: arcane tendrils stream inward across the rune ring and pour into the crystal
ns.ART.dalaran_crystal = {
    kind = "arcane", size = 340,
    base = "art_arcane_base", flow = "art_arcane_flow", crystal = "art_arcane_crystal", runes = "art_arcane_runes",
    centre = { 510, 504 }, ringR = 300, flowFrames = 32, flowCols = 8, flowRows = 4, flowLoop = 3.2,
    shards = { { 422, 351 }, { 626, 370 }, { 715, 408 }, { 321, 427 }, { 696, 595 }, { 295, 594 }, { 416, 688 } },
    glow = { 0.75, 0.5, 1.0 }, textShade = 0.72,
}
-- Karazhan: the haunted tower, moon behind it, ghost mist, fel-touched windows and a circling raven
ns.ART.karazhan = {
    kind = "kara", wide = true, size = 960,
    base = "art_kzW_base", moon = "art_kzW_moon", windows = "art_kzW_windows", mist = "art_kzW_mist", raven = "art_kara_raven",
    moonC = { 1024, 329 }, moonR = 109,
    wins = { { 1022, 543 }, { 1041, 632 }, { 1041, 680 }, { 1040, 737 }, { 1058, 738 }, { 1022, 311 }, { 1023, 378 }, { 1039, 380 }, { 1007, 379 }, { 1043, 313 } },
    mistFrames = 32, mistCols = 8, mistRows = 4, mistLoop = 9.0,
    ravenFrames = 8, ravenCols = 4, ravenRows = 2, ravenSize = 60, ravenLap = 15, ravenRX = 300, ravenRY = 26,
    fel = { 0.35, 1.0, 0.25 }, textShade = 0.7,
}
-- Caverns of Time: the Bronze Dragonflight's hourglass, sand falling, the clock ring turning, gems pulsing
ns.ART.hourglass = {
    kind = "hourglass", size = 350,
    base = "art_hg_base", sand = "art_hg_sand", runes = "art_hg_runes", stream = "art_hg_stream",
    streamBox = { 470, 430, 556, 702 }, streamFrames = 32, streamCols = 8, streamRows = 4, streamLoop = 1.1,
    neck = { 513, 505 }, pileY = 672, ringC = { 513, 512 }, ringR = 340,
    gems = { { 514, 174 }, { 514, 241 }, { 365, 514 }, { 664, 514 }, { 513, 817 }, { 515, 877 } },
    textShade = 0.72,
}
-- Tanaris: Gadgetzan against the setting sun, windmill turning, flag snapping, smoke, lamplight and blowing sand
ns.ART.gadgetzan = {
    kind = "gadgetzan", wide = true, size = 960,
    base = "art_gzW_base", sails = "art_gzW_sails", flag = "art_gzW_flag", smoke = "art_gzW_smoke",
    windows = "art_gzW_windows", rays = "art_gzW_rays", sand = "art_gzW_sand",
    hub = { 1147, 352 }, sailsSize = 300, spinTime = 9, sunC = { 1020, 430 },
    flagBox = { 880, 62, 1013, 147 }, smokeBox = { 1260, 250, 1480, 470 },
    flagLoop = 1.1, smokeLoop = 3.6, raysLoop = 7, sandLoop = 2.6,
    wins = { { 742, 433 }, { 912, 616 }, { 848, 691 }, { 1078, 402 }, { 1268, 648 }, { 958, 465 } },
    textShade = 0.72,
}
-- ===== general scenes (reused across many zones, tinted per zone) =====
ns.ART.forest = {
    kind = "scene", size = 360, base = "art_forest_base", glow = { 1, 0.85, 0.5, 0.08 },
    flips = { { "art_forest_shafts", depth = "back", box = { 272, 276, 824, 624 }, loop = 7, alpha = 0.5, rgb = { 1, 0.9, 0.62 } } },
    parts = {
        { "leaf", rate = 2.2, box = { 170, 170, 880, 430 }, floor = 860, size = 20, rgb = { 0.8, 0.78, 0.35 }, alpha = 0.95, wind = 14, fall = 34 },
        { "firefly", rate = 1.6, box = { 180, 600, 860, 860 }, size = 24, rgb = { 1, 0.88, 0.45 }, night = true, dayRate = 0.4, dayAlpha = 0.45 },
    },
    textShade = 0.7,
}
ns.ART.forest_moon = {
    nightArt = true,
    kind = "scene", size = 360, base = "art_forest_moon_base", glow = { 0.55, 0.65, 1, 0.10 },
    flips = { { "art_forest_shafts", depth = "back", box = { 272, 276, 824, 624 }, loop = 9, alpha = 0.55, rgb = { 0.7, 0.85, 1 } } },
    parts = {
        { "leaf", rate = 1.6, box = { 170, 170, 880, 430 }, floor = 860, size = 20, rgb = { 0.55, 0.75, 0.8 }, alpha = 0.8, wind = 10, fall = 26 },
        { "wisp", rate = 1.3, box = { 180, 520, 860, 860 }, size = 40, rgb = { 0.55, 0.75, 1 }, alpha = 0.7, wander = 26, rise = 10 },
    },
    textShade = 0.7,
}
ns.ART.snow_peaks = {
    kind = "scene", size = 360, base = "art_snow_base", glow = { 0.6, 0.7, 1, 0.08 },
    flips = {
        { "art_snow_drift", box = { 312, 92, 884, 404 }, loop = 3.2, alpha = 0.8 },
        { "art_snow_mist", depth = "front", box = { 144, 396, 896, 724 }, loop = 16, alpha = 0.6 },
        { "art_snow_aurora", depth = "back", box = { 92, 80, 932, 492 }, loop = 11, alpha = 1.0, night = true },
    },
    parts = { { "snow", rate = 5, prefill = 30, box = { 110, 90, 920, 900 }, size = 10, rgb = { 0.95, 0.97, 1 }, wind = 45, fall = 70 } },
    textShade = 0.72,
}
ns.ART.plains = {
    kind = "scene", size = 360, base = "art_plains_base", glow = { 1, 0.9, 0.6, 0.06 },
    flips = {
        { "art_plains_shadow", depth = "front", box = { 56, 500, 968, 956 }, loop = 26, alpha = 0.35, blend = true },
        { "art_plains_wind", box = { 56, 504, 964, 956 }, loop = 5, alpha = 0.85 },
    },
    parts = {
        { "bird", rate = 0.35, box = { 130, 120, 900, 420 }, size = 30, rgb = { 0.12, 0.12, 0.16 }, alpha = 0.9 },
        { "mote", rate = 1.2, box = { 150, 560, 880, 860 }, size = 12, rgb = { 1, 0.95, 0.75 }, alpha = 0.5, wander = 30, rise = 8 },
        { "firefly", rate = 1.2, box = { 150, 600, 880, 860 }, size = 22, rgb = { 1, 0.9, 0.5 }, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.7,
}
ns.ART.swamp = {
    nightArt = true,
    kind = "scene", size = 370, base = "art_swamp_base", glow = { 0.4, 0.7, 0.6, 0.06 },
    flips = {
        { "art_swamp_ripples", box = { 296, 624, 768, 840 }, loop = 5, alpha = 0.9 },
        { "art_swamp_fog", depth = "front", box = { 120, 292, 904, 724 }, loop = 18, alpha = 0.75 },
    },
    parts = {
        { "wisp", rate = 0.9, box = { 230, 380, 800, 700 }, size = 34, rgb = { 0.45, 1, 0.75 }, alpha = 0.75, wander = 40, rise = 4, night = true, dayRate = 0.35, dayAlpha = 0.4 },
        { "mote", rate = 1.0, box = { 200, 300, 820, 760 }, size = 10, rgb = { 0.7, 0.9, 0.8 }, alpha = 0.35, wander = 20, rise = 3 },
    },
    textShade = 0.68,
}
ns.ART.volcanic = {
    kind = "scene", size = 420, base = "art_volcano_base", glow = { 1, 0.35, 0.1, 0.10 },
    flips = { { "art_volcano_lava", box = { 176, 416, 844, 848 }, loop = 6, alpha = 0.9 } },
    lights = {
        { 505, 272, size = 170, rgb = { 1, 0.5, 0.15 }, alpha = 0.55, period = 2.6 },
        { 520, 640, size = 260, rgb = { 1, 0.35, 0.08 }, alpha = 0.25, period = 4.2 },
    },
    parts = {
        { "mote", rate = 7, box = { 260, 460, 780, 830 }, size = 12, rgb = { 1, 0.55, 0.15 }, alpha = 0.95, wander = 14, rise = 55 },
        { "mote", rate = 1.5, box = { 470, 240, 540, 285 }, size = 10, rgb = { 1, 0.7, 0.3 }, alpha = 0.8, wander = 10, rise = 30 },
    },
    textShade = 0.72,
}
ns.ART.jungle = {
    kind = "scene", size = 380, base = "art_jungle_base", glow = { 0.5, 1, 0.7, 0.06 },
    flips = {
        { "art_jungle_pool", box = { 216, 752, 844, 916 }, loop = 6, alpha = 0.8 },
        { "art_jungle_fall", box = { 428, 292, 596, 772 }, loop = 1.6, alpha = 0.85 },
        { "art_jungle_mist", depth = "front", box = { 220, 576, 812, 884 }, loop = 9, alpha = 0.85 },
    },
    parts = {
        { "bird", rate = 0.3, box = { 190, 150, 840, 420 }, size = 26, rgb = { 0.08, 0.1, 0.08 }, alpha = 0.85 },
        { "mote", rate = 3, box = { 380, 700, 650, 780 }, size = 11, rgb = { 0.85, 1, 1 }, alpha = 0.6, wander = 22, rise = 38 },
        { "mote", rate = 1, box = { 200, 300, 820, 760 }, size = 10, rgb = { 1, 1, 0.75 }, alpha = 0.4, wander = 26, rise = 5 },
        { "firefly", rate = 1.2, box = { 200, 450, 820, 820 }, size = 22, rgb = { 0.8, 1, 0.5 }, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.7,
}
ns.ART.haunted = {
    nightArt = true,
    kind = "scene", size = 370, base = "art_haunted_base", glow = { 0.5, 0.65, 0.9, 0.07 },
    flips = { { "art_haunted_fog", depth = "front", box = { 40, 464, 980, 952 }, loop = 16, alpha = 0.8 } },
    lights = {
        { 430, 327, size = 300, rgb = { 0.6, 0.8, 1 }, alpha = 0.35, period = 6 },
        { 754, 435, size = 120, rgb = { 1, 0.6, 0.2 }, alpha = 0.8, flicker = true },
    },
    parts = {
        { "bird", rate = 0.3, box = { 130, 150, 900, 420 }, size = 30, rgb = { 0.05, 0.06, 0.08 }, alpha = 0.9 },
        { "wisp", rate = 0.7, box = { 200, 560, 850, 820 }, size = 34, rgb = { 0.6, 0.85, 1 }, alpha = 0.45, wander = 30, rise = 14, night = true, dayRate = 0.4, dayAlpha = 0.5 },
    },
    textShade = 0.68,
}
ns.ART.fel = {
    nightArt = true,
    kind = "scene", size = 370, base = "art_fel_base", glow = { 0.35, 1, 0.25, 0.08 },
    flips = {
        { "art_fel_haze", depth = "front", box = { 96, 152, 936, 696 }, loop = 14, alpha = 0.7 },
        { "art_fel_veins", box = { 476, 536, 760, 856 }, loop = 3.5, alpha = 0.95 },
    },
    lights = {
        { 520, 330, size = 380, rgb = { 0.4, 1, 0.25 }, alpha = 0.45, period = 3.2 },
        { 545, 610, size = 160, rgb = { 0.5, 1, 0.3 }, alpha = 0.35, period = 2.1 },
    },
    parts = {
        { "mote", rate = 4, box = { 300, 450, 760, 820 }, size = 12, rgb = { 0.5, 1, 0.3 }, alpha = 0.9, wander = 16, rise = 45 },
        { "mote", rate = 1.2, box = { 150, 250, 880, 650 }, size = 9, rgb = { 0.45, 0.5, 0.42 }, alpha = 0.5, wander = 30, rise = -10 },
    },
    textShade = 0.7,
}
ns.ART.coast = {
    kind = "scene", size = 380, base = "art_coast_base", glow = { 1, 0.8, 0.4, 0.07 },
    flips = {
        { "art_coast_glitter", box = { 552, 672, 968, 836 }, loop = 4, alpha = 0.9 },
        { "art_coast_foam", box = { 240, 640, 876, 928 }, loop = 4.5, alpha = 0.9 },
    },
    lights = {
        { 520, 186, size = 130, rgb = { 1, 0.85, 0.45 }, alpha = 0.6, period = 2.5, beamFlash = true },
        { 780, 600, size = 260, rgb = { 1, 0.75, 0.35 }, alpha = 0.3, period = 5 },
    },
    beam = { 520, 186, file = "art_coast_beam", len = 520, width = 120, period = 7, alpha = 0.55, rgb = { 1, 0.92, 0.7 } },
    parts = {
        { "bird", rate = 0.35, box = { 120, 200, 920, 480 }, size = 24, rgb = { 0.12, 0.1, 0.08 }, alpha = 0.85 },
        { "mote", rate = 5, box = { 150, 700, 860, 860 }, size = 12, rgb = { 1, 1, 1 }, alpha = 0.55, wander = 20, rise = 50 },
    },
    textShade = 0.7,
}
ns.ART.alliance_banner = {
    kind = "scene", size = 370, base = "art_alli_base", glow = { 0.5, 0.65, 1, 0.07 },
    flips = { { "art_alli_banner", box = { 384, 174, 631, 633 }, loop = 2.6, alpha = 1, blend = true } },
    lights = { { 495, 330, size = 260, rgb = { 1, 0.85, 0.4 }, alpha = 0.12, period = 4 } },
    parts = {
        { "bird", rate = 0.3, box = { 180, 120, 860, 560 }, size = 24, rgb = { 0.15, 0.17, 0.25 }, alpha = 0.85 },
        { "mote", rate = 0.8, box = { 200, 560, 820, 900 }, size = 10, rgb = { 1, 0.95, 0.75 }, alpha = 0.4, wander = 26, rise = 6 },
    },
    textShade = 0.7,
}
ns.ART.horde_banner = {
    kind = "scene", size = 380, base = "art_horde_base", glow = { 1, 0.4, 0.2, 0.08 },
    flips = { { "art_horde_banner", box = { 419, 220, 627, 688 }, loop = 2.8, alpha = 1, blend = true } },
    lights = {
        { 333, 605, size = 170, rgb = { 1, 0.55, 0.15 }, alpha = 0.75, flicker = true },
        { 700, 605, size = 170, rgb = { 1, 0.55, 0.15 }, alpha = 0.75, flicker = true },
    },
    parts = {
        { "mote", rate = 3, box = { 318, 575, 348, 600 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 8, rise = 60 },
        { "mote", rate = 3, box = { 685, 575, 715, 600 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 8, rise = 60 },
        { "mote", rate = 1, box = { 150, 650, 880, 900 }, size = 9, rgb = { 0.9, 0.6, 0.4 }, alpha = 0.4, wander = 30, rise = 4 },
    },
    textShade = 0.7,
}
ns.ART.inn = {
    indoor = true,
    kind = "scene", size = 380, base = "art_inn_base", glow = { 1, 0.6, 0.25, 0.10 },
    flips = { { "art_inn_fire", box = { 464, 524, 788, 680 }, loop = 2.2, alpha = 0.9 } },
    lights = {
        { 630, 600, size = 340, rgb = { 1, 0.55, 0.2 }, alpha = 0.45, flicker = true },
        { 269, 163, size = 110, rgb = { 1, 0.75, 0.35 }, alpha = 0.6, flicker = true },
        { 147, 359, size = 70, rgb = { 1, 0.75, 0.35 }, alpha = 0.5, flicker = true },
        { 452, 184, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.55, flicker = true },
        { 498, 184, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.55, flicker = true },
        { 841, 640, size = 90, rgb = { 1, 0.8, 0.4 }, alpha = 0.65, flicker = true },
    },
    parts = {
        { "mote", rate = 5, box = { 540, 570, 720, 630 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.9, wander = 12, rise = 55 },
        { "mote", rate = 2, box = { 570, 450, 650, 470 }, size = 34, rgb = { 0.55, 0.5, 0.45 }, alpha = 0.35, wander = 16, rise = 30 },
    },
    textShade = 0.72,
}
ns.ART.nelf_town = {
    nightArt = true,
    kind = "scene", size = 380, base = "art_nelf_base", glow = { 0.55, 0.5, 1, 0.09 },
    flips = {
        { "art_nelf_well", box = { 384, 644, 808, 760 }, loop = 5, alpha = 0.9 },
        { "art_nelf_falls", box = { 96, 372, 976, 932 }, loop = 1.8, alpha = 0.9 },
        { "art_nelf_banner", box = { 201, 126, 348, 617 }, loop = 3, alpha = 1, blend = true },
    },
    lights = {
        { 596, 702, size = 380, rgb = { 0.6, 0.8, 1 }, alpha = 0.4, period = 4 },
        { 715, 163, size = 280, rgb = { 0.75, 0.82, 1 }, alpha = 0.3, period = 7 },
        { 351, 310, size = 110, rgb = { 0.75, 0.65, 1 }, alpha = 0.6, flicker = true },
        { 131, 302, size = 70, rgb = { 0.75, 0.65, 1 }, alpha = 0.5, flicker = true },
        { 878, 425, size = 80, rgb = { 0.75, 0.65, 1 }, alpha = 0.5, flicker = true },
    },
    parts = {
        { "wisp", rate = 1.4, box = { 470, 660, 720, 720 }, size = 36, rgb = { 0.6, 0.8, 1 }, alpha = 0.7, wander = 20, rise = 40 },
        { "firefly", rate = 1.0, box = { 560, 40, 960, 300 }, size = 12, rgb = { 0.9, 0.95, 1 }, alpha = 0.8, wander = 2, rise = 0 },
        { "leaf", rate = 1.0, box = { 330, 60, 900, 260 }, floor = 820, size = 16, rgb = { 0.65, 0.5, 1 }, alpha = 0.8, wind = 8, fall = 24 },
        { "firefly", rate = 1.2, box = { 150, 600, 900, 900 }, size = 20, rgb = { 0.7, 0.9, 1 }, alpha = 0.8 },
    },
    textShade = 0.7,
}
-- ===== capital cities (their own art) =====
ns.ART.stormwind = {
    arrival = { 1024, 230, size = 1300, rgb = { 1, 0.93, 0.7 }, alpha = 0.5 },
    kind = "scene", capital = true, wide = true, size = 960, base = "art_swW_base", glow = { 0.6, 0.75, 1, 0.06 },
    flips = {
        { "art_swW_banner_0", box = { 621, 403, 741, 725 }, loop = 2.7, alpha = 1, blend = true },
        { "art_swW_banner_1", box = { 1298, 414, 1413, 705 }, loop = 2.9, alpha = 1, blend = true },
        { "art_swW_banner_2", box = { 1180, 510, 1248, 714 }, loop = 2.3, alpha = 1, blend = true },
        { "art_swW_banner_3", box = { 789, 514, 869, 723 }, loop = 2.5, alpha = 1, blend = true },
    },
    lights = {
        { 1025, 458, size = 170, rgb = { 1, 0.85, 0.4 }, alpha = 0.45, period = 3.5 },
        { 1024, 200, size = 900, rgb = { 1, 0.95, 0.8 }, alpha = 0.1, period = 8 },
    },
    parts = {
        { "bird", rate = 0.5, box = { 150, 80, 1900, 380 }, size = 34, rgb = { 0.15, 0.17, 0.25 }, alpha = 0.85 },
        { "mote", rate = 1.2, box = { 300, 780, 1750, 980 }, size = 14, rgb = { 1, 0.95, 0.8 }, alpha = 0.4, wander = 30, rise = 6 },
    },
    textShade = 0.72,
}
ns.ART.darnassus = {
    nightArt = true,
    arrival = { 1022, 822, size = 1100, rgb = { 0.6, 0.75, 1 }, alpha = 0.85 },
    kind = "scene", capital = true, wide = true, size = 960, base = "art_dnW_base", glow = { 0.6, 0.55, 1, 0.08 },
    flips = {
        { "art_dnW_beams", depth = "back", loop = 9, alpha = 0.6 },
        { "art_dnW_water", loop = 2.4, alpha = 0.95 },
    },
    lights = {
        { 1022, 822, size = 520, rgb = { 0.6, 0.75, 1 }, alpha = 0.35, period = 4.5 },
        { 1022, 451, size = 110, rgb = { 0.8, 0.85, 1 }, alpha = 0.55, period = 3.2 },
        { 1022, 625, size = 130, rgb = { 0.8, 0.85, 1 }, alpha = 0.6, period = 3.2 },
        { 1022, 700, size = 220, rgb = { 0.75, 0.82, 1 }, alpha = 0.4, period = 2.6 },
    },
    parts = {
        { "wisp", rate = 1.6, prefill = 10, box = { 800, 790, 1240, 850 }, size = 44, rgb = { 0.6, 0.75, 1 }, alpha = 0.7, wander = 26, rise = 40 },
        { "leaf", rate = 2, box = { 150, 60, 1900, 330 }, floor = 900, size = 20, rgb = { 0.65, 0.5, 1 }, alpha = 0.8, wind = 8, fall = 24 },
        { "firefly", rate = 1.6, box = { 200, 500, 1850, 900 }, size = 20, rgb = { 0.75, 0.85, 1 }, alpha = 0.75 },
        { "mote", rate = 1.4, box = { 850, 150, 1200, 600 }, size = 11, rgb = { 0.85, 0.9, 1 }, alpha = 0.5, wander = 18, rise = -12 },
    },
    textShade = 0.72,
}
ns.ART.orgrimmar = {
    arrival = { 1024, 760, size = 1400, rgb = { 1, 0.45, 0.12 }, alpha = 0.75 },
    kind = "scene", capital = true, wide = true, size = 960, base = "art_ogW_base", glow = { 1, 0.45, 0.2, 0.07 },
    flips = {
        { "art_ogW_dust", depth = "front", loop = 16, alpha = 0.7 },
        { "art_ogW_banner_0", box = { 714, 524, 801, 699 }, loop = 2.4, alpha = 1, blend = true },
        { "art_ogW_banner_1", box = { 1398, 549, 1471, 695 }, loop = 2.7, alpha = 1, blend = true },
        { "art_ogW_banner_2", box = { 1519, 639, 1577, 749 }, loop = 2.2, alpha = 1, blend = true },
    },
    lights = {
        { 620, 748, size = 260, rgb = { 1, 0.5, 0.15 }, alpha = 0.8, flicker = true },
        { 710, 817, size = 140, rgb = { 1, 0.5, 0.15 }, alpha = 0.6, flicker = true },
        { 866, 818, size = 150, rgb = { 1, 0.5, 0.15 }, alpha = 0.6, flicker = true },
        { 986, 798, size = 180, rgb = { 1, 0.5, 0.15 }, alpha = 0.7, flicker = true },
        { 1024, 150, size = 280, rgb = { 1, 0.65, 0.3 }, alpha = 0.3, period = 3 },
    },
    parts = {
        { "mote", rate = 4, prefill = 10, box = { 595, 715, 645, 735 }, size = 14, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 70 },
        { "mote", rate = 3, prefill = 6, box = { 966, 780, 1006, 795 }, size = 12, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 65 },
        { "mote", rate = 2, box = { 850, 805, 880, 815 }, size = 11, rgb = { 1, 0.6, 0.2 }, alpha = 0.9, wander = 8, rise = 55 },
        { "mote", rate = 1.5, box = { 200, 400, 1850, 900 }, size = 11, rgb = { 1, 0.7, 0.5 }, alpha = 0.4, wander = 40, rise = 4 },
    },
    textShade = 0.72,
}
ns.ART.thunderbluff = {
    arrival = { 1024, 330, size = 1300, rgb = { 1, 0.85, 0.55 }, alpha = 0.55 },
    kind = "scene", capital = true, wide = true, size = 960, base = "art_tbW_base", glow = { 1, 0.8, 0.5, 0.06 },
    flips = {
        { "art_tbW_clouds", depth = "front", loop = 24, alpha = 0.8, part = true },
        { "art_tbW_streamer_a", box = { 800, 180, 1000, 300 }, loop = 1.6, alpha = 1, blend = true },
        { "art_tbW_streamer_b", box = { 828, 300, 940, 370 }, loop = 1.4, alpha = 1, blend = true },
        { "art_tbW_streamer_c", box = { 1170, 250, 1250, 320 }, loop = 1.5, alpha = 1, blend = true },
    },
    lights = { { 1024, 360, size = 1000, rgb = { 1, 0.85, 0.55 }, alpha = 0.13, period = 6 } },
    parts = {
        { "bird", rate = 0.5, box = { 120, 160, 1920, 420 }, size = 36, rgb = { 0.25, 0.18, 0.12 }, alpha = 0.85 },
        { "mote", rate = 1.2, box = { 200, 300, 1850, 700 }, size = 11, rgb = { 1, 0.9, 0.7 }, alpha = 0.4, wander = 40, rise = 4 },
    },
    textShade = 0.7,
}
ns.ART.undercity = {
    indoor = true,
    arrival = { 1024, 800, size = 1300, rgb = { 0.5, 1, 0.3 }, alpha = 0.8 },
    kind = "scene", capital = true, wide = true, size = 960, base = "art_ucW_base", glow = { 0.45, 1, 0.3, 0.06 },
    flips = {
        { "art_ucW_slime", loop = 4, alpha = 0.9, surge = true },
        { "art_ucW_mist", depth = "front", loop = 14, alpha = 0.8 },
    },
    lights = {
        { 784, 524, size = 180, rgb = { 0.5, 1, 0.3 }, alpha = 0.7, flicker = true },
        { 1262, 523, size = 180, rgb = { 0.5, 1, 0.3 }, alpha = 0.7, flicker = true },
        { 144, 472, size = 160, rgb = { 0.5, 1, 0.3 }, alpha = 0.65, flicker = true },
        { 1901, 471, size = 160, rgb = { 0.5, 1, 0.3 }, alpha = 0.65, flicker = true },
        { 897, 549, size = 90, rgb = { 0.5, 1, 0.3 }, alpha = 0.55, flicker = true },
        { 1153, 548, size = 90, rgb = { 0.5, 1, 0.3 }, alpha = 0.55, flicker = true },
        { 1024, 820, size = 800, rgb = { 0.45, 1, 0.25 }, alpha = 0.18, period = 3.5 },
    },
    parts = {
        { "mote", rate = 4, prefill = 10, box = { 500, 640, 1550, 980 }, size = 13, rgb = { 0.55, 1, 0.3 }, alpha = 0.8, wander = 16, rise = 40 },
        { "bird", rate = 0.3, box = { 300, 120, 1750, 380 }, size = 26, rgb = { 0.05, 0.06, 0.05 }, alpha = 0.8 },
    },
    textShade = 0.72,
}
ns.ART.elwynn = {
    kind = "scene", wide = true, size = 960, base = "art_elwW_base", glow = { 1, 0.9, 0.6, 0.05 },
    flips = {
        { "art_elwW_shafts", depth = "back", loop = 8, alpha = 0.5 },
        { "art_elwW_water", loop = 2.6, alpha = 0.85 },
    },
    lights = {
        { 1091, 218, size = 900, rgb = { 1, 0.9, 0.6 }, alpha = 0.12, period = 7 },
        { 1033, 553, size = 60, rgb = { 1, 0.75, 0.35 }, alpha = 0.5, flicker = true },
        { 1120, 553, size = 60, rgb = { 1, 0.75, 0.35 }, alpha = 0.5, flicker = true },
    },
    parts = {
        { "mote", rate = 1.5, box = { 1132, 375, 1146, 385 }, size = 26, rgb = { 0.6, 0.58, 0.55 }, alpha = 0.35, wander = 10, rise = 26 },
        { "leaf", rate = 2.2, box = { 150, 100, 1900, 380 }, floor = 950, size = 20, rgb = { 0.8, 0.78, 0.35 }, alpha = 0.9, wind = 14, fall = 30 },
        { "bird", rate = 0.3, box = { 300, 80, 1750, 300 }, size = 26, rgb = { 0.15, 0.12, 0.1 }, alpha = 0.85 },
        { "mote", rate = 1.2, box = { 200, 500, 1850, 900 }, size = 11, rgb = { 1, 0.95, 0.75 }, alpha = 0.45, wander = 30, rise = 5 },
        { "firefly", rate = 1.4, box = { 200, 550, 1850, 950 }, size = 22, rgb = { 1, 0.88, 0.45 }, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.7,
}
ns.ART.hillsbrad = {
    kind = "scene", wide = true, size = 960, base = "art_hilW_base", glow = { 1, 0.95, 0.8, 0.05 },
    flips = { { "art_hilW_water", loop = 5, alpha = 0.85 } },
    spin = { 830, 475, file = "art_hilW_sails", size = 208, period = 11 },
    lights = { { 1200, 180, size = 1000, rgb = { 1, 0.95, 0.85 }, alpha = 0.1, period = 8 } },
    parts = {
        { "leaf", rate = 2, box = { 200, 450, 1850, 700 }, floor = 980, size = 18, rgb = { 1, 0.8, 0.9 }, alpha = 0.9, wind = 16, fall = 24 },
        { "bird", rate = 0.4, box = { 250, 120, 1800, 380 }, size = 26, rgb = { 0.15, 0.15, 0.18 }, alpha = 0.85 },
        { "firefly", rate = 1.2, box = { 200, 600, 1850, 950 }, size = 20, rgb = { 1, 0.9, 0.5 }, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.7,
}
ns.ART.feralas = {
    kind = "scene", wide = true, size = 960, base = "art_ferW_base", glow = { 0.8, 1, 0.75, 0.05 },
    flips = {
        { "art_ferW_shafts", depth = "back", loop = 9, alpha = 0.5 },
        { "art_ferW_falls", loop = 2, alpha = 0.9 },
        { "art_ferW_water", loop = 2.6, alpha = 0.8 },
        { "art_ferW_mist", depth = "front", loop = 18, alpha = 0.7 },
    },
    lights = { { 1400, 220, size = 800, rgb = { 0.95, 1, 0.75 }, alpha = 0.12, period = 7 } },
    parts = {
        { "mote", rate = 3, box = { 575, 690, 690, 730 }, size = 12, rgb = { 0.9, 0.95, 1 }, alpha = 0.55, wander = 20, rise = 32 },
        { "leaf", rate = 1.8, box = { 150, 80, 1900, 380 }, floor = 950, size = 20, rgb = { 0.55, 0.8, 0.35 }, alpha = 0.9, wind = 10, fall = 26 },
        { "bird", rate = 0.3, box = { 300, 80, 1750, 300 }, size = 26, rgb = { 0.1, 0.12, 0.08 }, alpha = 0.85 },
        { "firefly", rate = 1.4, box = { 200, 550, 1850, 950 }, size = 22, rgb = { 0.8, 1, 0.5 }, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.7,
}
ns.ART.ashenvale = {
    nightArt = true,
    kind = "scene", wide = true, size = 960, base = "art_ashW_base", glow = { 0.55, 0.6, 1, 0.07 },
    flips = {
        { "art_ashW_water", loop = 6, alpha = 0.85 },
        { "art_ashW_mist", depth = "front", loop = 18, alpha = 0.7 },
    },
    lights = {
        { 858, 655, size = 340, rgb = { 0.6, 0.75, 1 }, alpha = 0.5, period = 4 },
        { 1276, 193, size = 320, rgb = { 0.8, 0.85, 1 }, alpha = 0.3, period = 7 },
    },
    parts = {
        { "wisp", rate = 1.4, prefill = 4, box = { 800, 620, 920, 660 }, size = 40, rgb = { 0.6, 0.75, 1 }, alpha = 0.7, wander = 22, rise = 38 },
        { "firefly", rate = 2, box = { 200, 300, 1850, 900 }, size = 18, rgb = { 0.75, 0.7, 1 }, alpha = 0.8 },
        { "leaf", rate = 1.4, box = { 150, 60, 1900, 330 }, floor = 950, size = 18, rgb = { 0.6, 0.5, 1 }, alpha = 0.8, wind = 8, fall = 22 },
    },
    textShade = 0.72,
}
ns.ART.teldrassil = {
    nightArt = true,
    kind = "scene", wide = true, size = 960, base = "art_telW_base", glow = { 0.6, 0.55, 1, 0.07 },
    flips = { { "art_telW_mist", depth = "front", loop = 18, alpha = 0.75 } },
    lights = {
        { 441, 531, size = 110, rgb = { 0.6, 0.75, 1 }, alpha = 0.6, flicker = true },
        { 646, 544, size = 90, rgb = { 0.6, 0.75, 1 }, alpha = 0.55, flicker = true },
        { 1078, 654, size = 110, rgb = { 0.6, 0.75, 1 }, alpha = 0.6, flicker = true },
        { 1262, 698, size = 120, rgb = { 0.6, 0.75, 1 }, alpha = 0.6, flicker = true },
        { 1421, 611, size = 90, rgb = { 0.6, 0.75, 1 }, alpha = 0.55, flicker = true },
        { 1639, 589, size = 90, rgb = { 0.6, 0.75, 1 }, alpha = 0.55, flicker = true },
        { 1050, 860, size = 900, rgb = { 0.65, 0.6, 1 }, alpha = 0.12, period = 5 },
    },
    parts = {
        { "wisp", rate = 1.2, box = { 300, 500, 1800, 850 }, size = 36, rgb = { 0.6, 0.7, 1 }, alpha = 0.6, wander = 30, rise = 16 },
        { "firefly", rate = 2, box = { 200, 300, 1850, 950 }, size = 18, rgb = { 0.7, 0.85, 1 }, alpha = 0.8 },
        { "leaf", rate = 1.4, box = { 150, 60, 1900, 330 }, floor = 950, size = 18, rgb = { 0.65, 0.5, 1 }, alpha = 0.8, wind = 6, fall = 22 },
    },
    textShade = 0.72,
}
ns.ART.darkshore = {
    nightArt = true,
    kind = "scene", wide = true, size = 960, base = "art_dksW_base", glow = { 0.55, 0.65, 0.9, 0.06 },
    flips = {
        { "art_dksW_water", loop = 5, alpha = 0.9 },
        { "art_dksW_mist", depth = "front", loop = 18, alpha = 0.75 },
    },
    lights = { { 1328, 291, size = 380, rgb = { 0.8, 0.85, 1 }, alpha = 0.35, period = 7 } },
    parts = {
        { "mote", rate = 3, box = { 900, 690, 1900, 820 }, size = 12, rgb = { 0.9, 0.95, 1 }, alpha = 0.5, wander = 20, rise = 35 },
        { "firefly", rate = 1, box = { 200, 400, 1000, 900 }, size = 18, rgb = { 0.7, 0.85, 1 }, alpha = 0.6 },
        { "bird", rate = 0.25, box = { 300, 100, 1800, 380 }, size = 24, rgb = { 0.05, 0.06, 0.08 }, alpha = 0.8 },
    },
    textShade = 0.72,
}
ns.ART.moonglade = {
    nightArt = true,
    kind = "scene", wide = true, size = 960, base = "art_mglW_base", glow = { 0.5, 0.8, 0.9, 0.06 },
    flips = {
        { "art_mglW_aurora", depth = "back", loop = 12, alpha = 0.9 },
        { "art_mglW_water", loop = 6, alpha = 0.85 },
    },
    lights = {
        { 1225, 157, size = 320, rgb = { 0.85, 0.9, 1 }, alpha = 0.3, period = 7 },
        { 1193, 538, size = 260, rgb = { 0.6, 0.9, 1 }, alpha = 0.45, period = 4 },
        { 371, 575, size = 90, rgb = { 0.6, 0.9, 1 }, alpha = 0.55, flicker = true },
        { 1435, 770, size = 90, rgb = { 0.6, 0.9, 1 }, alpha = 0.55, flicker = true },
    },
    parts = {
        { "wisp", rate = 1.4, box = { 600, 600, 1700, 720 }, size = 36, rgb = { 0.55, 0.9, 1 }, alpha = 0.6, wander = 30, rise = 18 },
        { "firefly", rate = 2, box = { 200, 500, 1850, 950 }, size = 18, rgb = { 0.6, 1, 0.9 }, alpha = 0.8 },
    },
    textShade = 0.72,
}
ns.ART.dunmorogh = {
    kind = "scene", wide = true, size = 960, base = "art_dmW_base", glow = { 0.7, 0.8, 1, 0.05 },
    flips = {
        { "art_dmW_water", loop = 5, alpha = 0.8 },
        { "art_dmW_falls", loop = 2, alpha = 0.9 },
        { "art_dmW_mist", depth = "front", loop = 18, alpha = 0.6 },
        { "art_dmW_flame_0", box = { 621, 698, 689, 766 }, loop = 1.1, alpha = 1, blend = true },
        { "art_dmW_flame_1", box = { 876, 756, 944, 824 }, loop = 1.23, alpha = 1, blend = true },
        { "art_dmW_flame_2", box = { 1036, 622, 1104, 690 }, loop = 1.36, alpha = 1, blend = true },
        { "art_dmW_flame_3", box = { 1238, 636, 1306, 704 }, loop = 1.49, alpha = 1, blend = true },
    },
    lights = {
        { 1018, 145, size = 900, rgb = { 1, 0.75, 0.7 }, alpha = 0.1, period = 8 },
        { 655, 732, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 910, 790, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1070, 656, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1272, 670, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1084, 545, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.45, flicker = true },
        { 1549, 623, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.45, flicker = true },
        { 1396, 502, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.45, flicker = true },
        { 1207, 516, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.45, flicker = true },
        { 465, 527, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.45, flicker = true },
        { 1177, 605, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 1372, 635, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
    },
    parts = {
        { "snow", rate = 4, box = { 150, 60, 1900, 900 }, size = 9, rgb = { 0.95, 0.97, 1 }, alpha = 0.9, prefill = 25, wind = 25, fall = 45 },
        { "mote", rate = 2, box = { 647, 718, 663, 728 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 50 },
        { "mote", rate = 2, box = { 902, 776, 918, 786 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 50 },
        { "mote", rate = 2, box = { 1062, 642, 1078, 652 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 50 },
        { "mote", rate = 2, box = { 1264, 656, 1280, 666 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 50 },
        { "mote", rate = 1.4, box = { 983, 458, 995, 467 }, size = 28, rgb = { 0.7, 0.72, 0.78 }, alpha = 0.35, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 1431, 420, 1443, 429 }, size = 28, rgb = { 0.7, 0.72, 0.78 }, alpha = 0.35, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 1594, 476, 1606, 484 }, size = 28, rgb = { 0.7, 0.72, 0.78 }, alpha = 0.35, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 438, 461, 449, 470 }, size = 28, rgb = { 0.7, 0.72, 0.78 }, alpha = 0.35, wander = 12, rise = 28 },
    },
    textShade = 0.72,
}
ns.ART.lochmodan = {
    kind = "scene", wide = true, size = 960, base = "art_lmW_base", glow = { 1, 0.97, 0.85, 0.05 },
    flips = {
        { "art_lmW_falls", loop = 1.8, alpha = 0.9 },
        { "art_lmW_water", loop = 5, alpha = 0.85 },
        { "art_lmW_mist", depth = "front", loop = 12, alpha = 0.7 },
    },
    lights = {
        { 1018, 175, size = 900, rgb = { 1, 0.97, 0.85 }, alpha = 0.1, period = 8 },
    },
    parts = {
        { "mote", rate = 3, box = { 727, 512, 931, 527 }, size = 12, rgb = { 1, 1, 1 }, alpha = 0.55, wander = 20, rise = 32 },
        { "bird", rate = 0.4, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.12, 0.1, 0.1 }, alpha = 0.85 },
        { "mote", rate = 1.4, box = { 634, 643, 646, 652 }, size = 24, rgb = { 0.8, 0.8, 0.82 }, alpha = 0.3, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 761, 636, 772, 644 }, size = 24, rgb = { 0.8, 0.8, 0.82 }, alpha = 0.3, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 881, 639, 893, 647 }, size = 24, rgb = { 0.8, 0.8, 0.82 }, alpha = 0.3, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 1343, 682, 1354, 691 }, size = 24, rgb = { 0.8, 0.8, 0.82 }, alpha = 0.3, wander = 12, rise = 28 },
    },
    textShade = 0.72,
}
ns.ART.wetlands = {
    kind = "scene", wide = true, size = 960, base = "art_wtW_base", glow = { 0.75, 0.85, 0.85, 0.05 },
    flips = {
        { "art_wtW_rain", depth = "front", loop = 1, alpha = 0.55, wx = "rain", wxBase = 0.3 },
        { "art_wtW_water", loop = 4, alpha = 0.7 },
        { "art_wtW_mist", depth = "front", loop = 18, alpha = 0.75 },
    },
    lights = {
        { 1018, 175, size = 900, rgb = { 0.85, 0.9, 0.95 }, alpha = 0.08, period = 8 },
    },
    parts = {
        { "bird", rate = 0.25, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.08, 0.08, 0.08 }, alpha = 0.85 },
        { "mote", rate = 1, box = { 218, 553, 1891, 873 }, size = 11, rgb = { 0.85, 0.9, 0.9 }, alpha = 0.35, wander = 30, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.westfall = {
    spin = { 922, 297, file = "art_wfW_sails", size = 460, period = 7, rock = 3 },
    kind = "scene", wide = true, size = 960, base = "art_wfW_base", glow = { 1, 0.75, 0.45, 0.06 },
    flips = {
        { "art_wfW_shafts", depth = "back", loop = 9, alpha = 0.45 },
    },
    lights = {
        { 349, 385, size = 500, rgb = { 1, 0.8, 0.45 }, alpha = 0.35, period = 6 },
    },
    parts = {
        { "leaf", rate = 1.8, box = { 145, 436, 1891, 698 }, size = 18, rgb = { 0.85, 0.55, 0.25 }, alpha = 0.9, floor = 980, wind = 18, fall = 22 },
        { "mote", rate = 1.4, box = { 145, 480, 1891, 945 }, size = 11, rgb = { 1, 0.85, 0.5 }, alpha = 0.45, wander = 40, rise = 4 },
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.1, 0.07, 0.05 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.duskwood = {
    nightArt = true,
    kind = "scene", wide = true, size = 960, base = "art_dwW_base", glow = { 0.55, 0.6, 0.9, 0.07 },
    flips = {
        { "art_dwW_cloud", depth = "back", loop = 20, alpha = 0.6 },
        { "art_dwW_fog", depth = "front", loop = 18, alpha = 0.8 },
    },
    lights = {
        { 880, 196, size = 320, rgb = { 0.85, 0.9, 1 }, alpha = 0.3, period = 7 },
        { 851, 541, size = 130, rgb = { 1, 0.8, 0.4 }, alpha = 0.7, flicker = true },
        { 921, 633, size = 80, rgb = { 1, 0.8, 0.4 }, alpha = 0.6, flicker = true },
        { 1130, 560, size = 90, rgb = { 1, 0.8, 0.4 }, alpha = 0.6, flicker = true },
        { 1367, 637, size = 70, rgb = { 1, 0.7, 0.35 }, alpha = 0.5, flicker = true },
    },
    parts = {
        { "bird", rate = 0.4, box = { 300, 100, 1750, 380 }, size = 22, rgb = { 0.03, 0.03, 0.05 }, alpha = 0.9 },
        { "wisp", rate = 0.8, box = { 218, 625, 756, 756 }, size = 34, rgb = { 0.6, 0.7, 1 }, alpha = 0.45, wander = 26, rise = 10 },
        { "mote", rate = 1.4, box = { 1412, 272, 1424, 281 }, size = 26, rgb = { 0.6, 0.65, 0.75 }, alpha = 0.3, wander = 12, rise = 28 },
    },
    textShade = 0.72,
}
ns.ART.stranglethorn = {
    kind = "scene", wide = true, size = 960, base = "art_stvW_base", glow = { 0.85, 1, 0.7, 0.05 },
    flips = {
        { "art_stvW_shafts", depth = "back", loop = 9, alpha = 0.5 },
        { "art_stvW_falls", loop = 1.8, alpha = 0.9 },
        { "art_stvW_water", loop = 2.6, alpha = 0.8 },
        { "art_stvW_mist", depth = "front", loop = 16, alpha = 0.7 },
    },
    lights = {
        { 1164, 175, size = 900, rgb = { 1, 0.97, 0.75 }, alpha = 0.1, period = 7 },
    },
    parts = {
        { "mote", rate = 3, box = { 1200, 815, 1353, 832 }, size = 12, rgb = { 1, 1, 1 }, alpha = 0.55, wander = 20, rise = 35 },
        { "leaf", rate = 1.6, box = { 150, 80, 1900, 380 }, size = 20, rgb = { 0.5, 0.8, 0.3 }, alpha = 0.9, floor = 950, wind = 10, fall = 26 },
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.08, 0.1, 0.06 }, alpha = 0.85 },
        { "firefly", rate = 1.4, box = { 200, 550, 1850, 950 }, size = 22, rgb = { 0.8, 1, 0.5 }, alpha = 0.8, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.72,
}
ns.ART.swampsorrows = {
    kind = "scene", wide = true, size = 960, base = "art_sosW_base", glow = { 0.7, 0.85, 0.7, 0.06 },
    flips = {
        { "art_sosW_water", loop = 6, alpha = 0.7 },
        { "art_sosW_mist", depth = "front", loop = 18, alpha = 0.8 },
    },
    parts = {
        { "firefly", rate = 1.4, box = { 200, 500, 1850, 950 }, size = 20, rgb = { 0.8, 1, 0.5 }, alpha = 0.75 },
        { "mote", rate = 1, box = { 200, 400, 1850, 900 }, size = 10, rgb = { 0.8, 0.9, 0.75 }, alpha = 0.35, wander = 30, rise = 4 },
        { "bird", rate = 0.2, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.05, 0.06, 0.05 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.searinggorge = {
    kind = "scene", wide = true, size = 960, base = "art_sgW_base", glow = { 1, 0.45, 0.2, 0.07 },
    flips = {
        { "art_sgW_lava", loop = 3, alpha = 0.9 },
        { "art_sgW_smoke", depth = "back", loop = 16, alpha = 0.6 },
    },
    lights = {
        { 1004, 902, size = 500, rgb = { 1, 0.45, 0.15 }, alpha = 0.45, period = 2.5 },
        { 1818, 611, size = 150, rgb = { 1, 0.5, 0.15 }, alpha = 0.6, flicker = true },
        { 1018, 436, size = 1000, rgb = { 1, 0.4, 0.15 }, alpha = 0.12, period = 5 },
    },
    parts = {
        { "mote", rate = 4, box = { 902, 815, 1105, 1018 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 60 },
        { "mote", rate = 1.5, box = { 218, 436, 1891, 945 }, size = 10, rgb = { 1, 0.5, 0.15 }, alpha = 0.95, wander = 12, rise = 30 },
        { "mote", rate = 1.4, box = { 416, 214, 428, 223 }, size = 34, rgb = { 0.2, 0.18, 0.18 }, alpha = 0.5, wander = 12, rise = 30 },
        { "mote", rate = 1.4, box = { 1722, 352, 1734, 361 }, size = 34, rgb = { 0.2, 0.18, 0.18 }, alpha = 0.5, wander = 12, rise = 30 },
        { "mote", rate = 1.4, box = { 1820, 308, 1831, 317 }, size = 34, rgb = { 0.2, 0.18, 0.18 }, alpha = 0.5, wander = 12, rise = 30 },
    },
    textShade = 0.72,
}
ns.ART.burningsteppes = {
    kind = "scene", wide = true, size = 960, base = "art_bsW_base", glow = { 1, 0.4, 0.15, 0.07 },
    flips = {
        { "art_bsW_lava", loop = 4, alpha = 0.9 },
        { "art_bsW_smoke", depth = "back", loop = 16, alpha = 0.6 },
    },
    lights = {
        { 1018, 233, size = 300, rgb = { 1, 0.5, 0.15 }, alpha = 0.5, period = 2 },
        { 349, 393, size = 180, rgb = { 1, 0.5, 0.15 }, alpha = 0.4, period = 2.6 },
        { 1549, 378, size = 180, rgb = { 1, 0.5, 0.15 }, alpha = 0.4, period = 2.3 },
        { 1018, 873, size = 1000, rgb = { 1, 0.4, 0.12 }, alpha = 0.15, period = 3 },
    },
    parts = {
        { "mote", rate = 5, box = { 218, 509, 1891, 989 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 45 },
        { "mote", rate = 3, box = { 975, 189, 1062, 247 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 60 },
        { "mote", rate = 2, box = { 250, 150, 1800, 600 }, size = 10, rgb = { 0.45, 0.4, 0.38 }, alpha = 0.5, wander = 30, rise = -14 },
    },
    textShade = 0.72,
}
ns.ART.tirisfal = {
    kind = "scene", wide = true, size = 960, base = "art_tfW_base", glow = { 0.65, 0.9, 0.6, 0.06 },
    flips = {
        { "art_tfW_fog", depth = "front", loop = 18, alpha = 0.8 },
    },
    lights = {
        { 1455, 727, size = 420, rgb = { 0.55, 1, 0.6 }, alpha = 0.2, period = 5 },
    },
    parts = {
        { "wisp", rate = 0.8, box = { 1251, 640, 1673, 815 }, size = 34, rgb = { 0.6, 1, 0.7 }, alpha = 0.5, wander = 26, rise = 12 },
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.04, 0.05, 0.04 }, alpha = 0.85 },
        { "mote", rate = 1.2, box = { 200, 450, 1850, 900 }, size = 10, rgb = { 0.6, 1, 0.6 }, alpha = 0.4, wander = 26, rise = 8 },
    },
    textShade = 0.72,
}
ns.ART.silverpine = {
    kind = "scene", wide = true, size = 960, base = "art_spW_base", glow = { 0.7, 0.78, 0.9, 0.06 },
    flips = {
        { "art_spW_water", loop = 4, alpha = 0.8 },
        { "art_spW_fog", depth = "front", loop = 18, alpha = 0.8 },
    },
    lights = {
        { 1309, 218, size = 500, rgb = { 0.8, 0.85, 1 }, alpha = 0.1, period = 7 },
    },
    parts = {
        { "mote", rate = 3, box = { 480, 684, 553, 727 }, size = 14, rgb = { 1, 1, 1 }, alpha = 0.6, wander = 24, rise = 40 },
        { "bird", rate = 0.3, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.04, 0.05, 0.06 }, alpha = 0.85 },
        { "mote", rate = 1, box = { 300, 400, 1850, 900 }, size = 10, rgb = { 0.85, 0.9, 0.95 }, alpha = 0.35, wander = 30, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.alterac = {
    kind = "scene", wide = true, size = 960, base = "art_amW_base", glow = { 0.85, 0.9, 1, 0.05 },
    flips = {
        { "art_amW_falls", loop = 2, alpha = 0.9 },
        { "art_amW_mist", depth = "front", loop = 16, alpha = 0.6 },
    },
    lights = {
        { 1018, 218, size = 900, rgb = { 0.9, 0.95, 1 }, alpha = 0.08, period = 8 },
    },
    parts = {
        { "snow", rate = 7, box = { 150, 40, 1900, 900 }, size = 10, rgb = { 0.95, 0.97, 1 }, alpha = 0.9, prefill = 40, wind = 60, fall = 80 },
        { "mote", rate = 2, box = { 429, 575, 495, 585 }, size = 12, rgb = { 1, 1, 1 }, alpha = 0.55, wander = 16, rise = 30 },
        { "mote", rate = 2, box = { 1520, 516, 1583, 527 }, size = 12, rgb = { 1, 1, 1 }, alpha = 0.55, wander = 16, rise = 30 },
    },
    textShade = 0.72,
}
ns.ART.arathi = {
    kind = "scene", wide = true, size = 960, base = "art_ahW_base", glow = { 1, 0.95, 0.8, 0.05 },
    flips = {
        { "art_ahW_clouds", depth = "back", loop = 24, alpha = 0.7 },
        { "art_ahW_breeze", depth = "front", loop = 14, alpha = 0.5 },
    },
    lights = {
        { 945, 145, size = 1000, rgb = { 1, 0.97, 0.85 }, alpha = 0.1, period = 8 },
    },
    parts = {
        { "bird", rate = 0.5, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.12, 0.1, 0.08 }, alpha = 0.85 },
        { "mote", rate = 1.2, box = { 200, 500, 1850, 900 }, size = 11, rgb = { 1, 0.95, 0.75 }, alpha = 0.45, wander = 40, rise = 4 },
        { "firefly", rate = 1.2, box = { 200, 550, 1850, 950 }, size = 20, rgb = { 1, 0.9, 0.5 }, alpha = 0.8, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.72,
}
ns.ART.westernplaguelands = {
    kind = "scene", wide = true, size = 960, base = "art_wplW_base", glow = { 0.75, 0.9, 0.5, 0.06 },
    flips = {
        { "art_wplW_plague", depth = "front", loop = 18, alpha = 0.8 },
    },
    lights = {
        { 1455, 436, size = 500, rgb = { 0.7, 1, 0.4 }, alpha = 0.15, period = 5 },
    },
    parts = {
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.05, 0.05, 0.04 }, alpha = 0.85 },
        { "mote", rate = 1.6, box = { 200, 350, 1850, 900 }, size = 10, rgb = { 0.75, 1, 0.45 }, alpha = 0.45, wander = 26, rise = 10 },
    },
    textShade = 0.72,
}
ns.ART.easternplaguelands = {
    grand = 0.7, arrival = { 1018, 262, size = 1000, rgb = { 0.45, 1, 0.4 }, alpha = 0.6 },
    kind = "scene", wide = true, size = 960, base = "art_eplW_base", glow = { 0.5, 1, 0.45, 0.07 },
    flips = {
        { "art_eplW_smoke", depth = "back", loop = 16, alpha = 0.6 },
        { "art_eplW_fire", loop = 2.5, alpha = 0.9 },
        { "art_eplW_plague", depth = "front", loop = 18, alpha = 0.8 },
    },
    lights = {
        { 1018, 582, size = 700, rgb = { 1, 0.5, 0.15 }, alpha = 0.35, period = 2 },
        { 1018, 262, size = 420, rgb = { 0.4, 1, 0.4 }, alpha = 0.3, period = 4 },
        { 858, 422, size = 90, rgb = { 0.4, 1, 0.4 }, alpha = 0.6, period = 2.5 },
        { 1036, 404, size = 90, rgb = { 0.4, 1, 0.4 }, alpha = 0.6, period = 2.2 },
        { 1171, 410, size = 90, rgb = { 0.4, 1, 0.4 }, alpha = 0.6, period = 2.7 },
        { 1025, 662, size = 120, rgb = { 1, 0.55, 0.2 }, alpha = 0.6, flicker = true },
    },
    parts = {
        { "mote", rate = 4, box = { 582, 509, 1455, 640 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 45 },
        { "mote", rate = 2, box = { 829, 407, 1193, 436 }, size = 11, rgb = { 0.45, 1, 0.45 }, alpha = 0.85, wander = 6, rise = -30 },
        { "bird", rate = 0.3, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.04, 0.03, 0.05 }, alpha = 0.85 },
        { "mote", rate = 1.5, box = { 200, 650, 1850, 950 }, size = 10, rgb = { 0.5, 1, 0.5 }, alpha = 0.45, wander = 26, rise = 12 },
    },
    textShade = 0.72,
}
ns.ART.barrens = {
    kind = "scene", wide = true, size = 960, base = "art_brW_base", glow = { 1, 0.8, 0.5, 0.06 },
    flips = {
        { "art_brW_clouds", depth = "back", loop = 24, alpha = 0.7 },
        { "art_brW_dust", depth = "front", loop = 13, alpha = 0.6 },
    },
    lights = {
        { 1018, 218, size = 1000, rgb = { 1, 0.8, 0.5 }, alpha = 0.12, period = 8 },
    },
    parts = {
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 30, rgb = { 0.12, 0.07, 0.05 }, alpha = 0.85 },
        { "mote", rate = 2, box = { 250, 520, 1800, 950 }, size = 12, rgb = { 1, 0.75, 0.45 }, alpha = 0.45, wander = 45, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.mulgore = {
    kind = "scene", wide = true, size = 960, base = "art_mgW_base", glow = { 1, 0.95, 0.8, 0.05 },
    flips = {
        { "art_mgW_clouds", depth = "back", loop = 24, alpha = 0.7 },
        { "art_mgW_water", loop = 4, alpha = 0.85 },
        { "art_mgW_mist", depth = "front", loop = 18, alpha = 0.5 },
    },
    lights = {
        { 1236, 657, size = 160, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1018, 145, size = 1000, rgb = { 1, 0.97, 0.85 }, alpha = 0.1, period = 8 },
    },
    parts = {
        { "mote", rate = 2, box = { 1225, 640, 1248, 652 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 45 },
        { "mote", rate = 1.4, box = { 1231, 633, 1242, 641 }, size = 30, rgb = { 0.75, 0.75, 0.75 }, alpha = 0.35, wander = 12, rise = 30 },
        { "bird", rate = 0.4, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.12, 0.1, 0.1 }, alpha = 0.85 },
        { "mote", rate = 1.2, box = { 200, 550, 1850, 950 }, size = 11, rgb = { 1, 0.97, 0.75 }, alpha = 0.4, wander = 40, rise = 4 },
        { "firefly", rate = 1.2, box = { 200, 550, 1850, 950 }, size = 20, rgb = { 1, 0.9, 0.5 }, alpha = 0.8, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.72,
}
ns.ART.stonetalon = {
    kind = "scene", wide = true, size = 960, base = "art_stW_base", glow = { 0.9, 0.97, 0.9, 0.05 },
    flips = {
        { "art_stW_falls", loop = 1.8, alpha = 0.9 },
        { "art_stW_water", loop = 2.4, alpha = 0.85 },
        { "art_stW_mist", depth = "front", loop = 18, alpha = 0.65 },
    },
    lights = {
        { 1018, 145, size = 900, rgb = { 1, 0.97, 0.9 }, alpha = 0.08, period = 8 },
    },
    parts = {
        { "mote", rate = 3, box = { 596, 720, 713, 742 }, size = 13, rgb = { 1, 1, 1 }, alpha = 0.55, wander = 22, rise = 35 },
        { "mote", rate = 1.4, box = { 1329, 531, 1341, 540 }, size = 34, rgb = { 0.25, 0.22, 0.2 }, alpha = 0.5, wander = 12, rise = 32 },
        { "mote", rate = 1.4, box = { 1031, 668, 1043, 676 }, size = 28, rgb = { 0.25, 0.22, 0.2 }, alpha = 0.45, wander = 12, rise = 30 },
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.1, 0.1, 0.08 }, alpha = 0.85 },
        { "leaf", rate = 1.2, box = { 150, 80, 1900, 380 }, size = 18, rgb = { 0.45, 0.65, 0.3 }, alpha = 0.85, floor = 950, wind = 12, fall = 24 },
    },
    textShade = 0.72,
}
ns.ART.thousandneedles = {
    kind = "scene", wide = true, size = 960, base = "art_tnW_base", glow = { 1, 0.8, 0.55, 0.06 },
    flips = {
        { "art_tnW_haze", depth = "back", loop = 16, alpha = 0.7 },
        { "art_tnW_dust", depth = "front", loop = 13, alpha = 0.55 },
    },
    lights = {
        { 1164, 145, size = 1000, rgb = { 1, 0.8, 0.5 }, alpha = 0.12, period = 8 },
    },
    parts = {
        { "bird", rate = 0.4, box = { 300, 100, 1750, 380 }, size = 30, rgb = { 0.12, 0.07, 0.05 }, alpha = 0.85 },
        { "mote", rate = 2, box = { 250, 450, 1800, 950 }, size = 12, rgb = { 1, 0.8, 0.55 }, alpha = 0.45, wander = 45, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.desolace = {
    kind = "scene", wide = true, size = 960, base = "art_dsW_base", glow = { 0.9, 0.88, 0.92, 0.05 },
    flips = {
        { "art_dsW_clouds", depth = "back", loop = 24, alpha = 0.6 },
        { "art_dsW_dust", depth = "front", loop = 13, alpha = 0.65 },
    },
    lights = {
        { 1024, 150, size = 1000, rgb = { 0.95, 0.92, 0.95 }, alpha = 0.08, period = 8 },
    },
    parts = {
        { "mote", rate = 1.4, box = { 312, 544, 328, 556 }, size = 30, rgb = { 0.6, 0.58, 0.58 }, alpha = 0.35, wander = 12, rise = 26 },
        { "mote", rate = 1.2, box = { 682, 374, 698, 386 }, size = 26, rgb = { 0.6, 0.58, 0.58 }, alpha = 0.3, wander = 12, rise = 24 },
        { "mote", rate = 1.4, box = { 1712, 514, 1728, 526 }, size = 30, rgb = { 0.6, 0.58, 0.58 }, alpha = 0.35, wander = 12, rise = 26 },
        { "mote", rate = 1.2, box = { 1742, 294, 1758, 306 }, size = 26, rgb = { 0.6, 0.58, 0.58 }, alpha = 0.3, wander = 12, rise = 24 },
        { "bird", rate = 0.35, box = { 300, 80, 1750, 320 }, size = 30, rgb = { 0.08, 0.07, 0.07 }, alpha = 0.85 },
        { "mote", rate = 2.2, box = { 150, 450, 1900, 980 }, size = 12, rgb = { 0.92, 0.9, 0.85 }, alpha = 0.45, wander = 50, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.dustwallow = {
    kind = "scene", wide = true, size = 960, base = "art_dswW_base", glow = { 0.8, 0.88, 0.85, 0.05 },
    flips = {
        { "art_dswW_rain", depth = "front", loop = 1, alpha = 0.45, wx = "rain", wxBase = 0.3 },
        { "art_dswW_water", loop = 5, alpha = 0.7 },
        { "art_dswW_mist", depth = "front", loop = 18, alpha = 0.75 },
    },
    lights = {
        { 1331, 608, size = 90, rgb = { 1, 0.8, 0.4 }, alpha = 0.65, flicker = true },
        { 1027, 531, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.55, flicker = true },
        { 1433, 298, size = 60, rgb = { 1, 0.85, 0.5 }, alpha = 0.45, flicker = true },
    },
    parts = {
        { "firefly", rate = 1, box = { 200, 500, 1850, 950 }, size = 18, rgb = { 0.85, 1, 0.55 }, alpha = 0.7 },
        { "bird", rate = 0.2, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.06, 0.06, 0.06 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.ungoro = {
    kind = "scene", wide = true, size = 960, base = "art_ugW_base", glow = { 0.85, 1, 0.75, 0.05 },
    flips = {
        { "art_ugW_falls", loop = 1.8, alpha = 0.9 },
        { "art_ugW_water", loop = 4, alpha = 0.8 },
        { "art_ugW_lava", loop = 3, alpha = 0.9 },
        { "art_ugW_steam", depth = "front", loop = 12, alpha = 0.75 },
    },
    lights = {
        { 1200, 240, size = 260, rgb = { 1, 0.5, 0.15 }, alpha = 0.55, period = 2 },
        { 495, 596, size = 140, rgb = { 0.4, 1, 0.6 }, alpha = 0.55, period = 3 },
        { 1469, 560, size = 130, rgb = { 0.4, 1, 0.6 }, alpha = 0.5, period = 3.4 },
        { 742, 887, size = 110, rgb = { 0.4, 1, 0.6 }, alpha = 0.5, period = 2.8 },
        { 1731, 822, size = 120, rgb = { 0.4, 1, 0.6 }, alpha = 0.5, period = 3.1 },
        { 1018, 145, size = 900, rgb = { 1, 0.95, 0.75 }, alpha = 0.1, period = 7 },
    },
    parts = {
        { "mote", rate = 1.4, box = { 1187, 170, 1199, 179 }, size = 40, rgb = { 0.35, 0.33, 0.33 }, alpha = 0.5, wander = 12, rise = 34 },
        { "mote", rate = 2, box = { 1185, 204, 1222, 233 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 40 },
        { "wisp", rate = 1.2, box = { 582, 553, 1745, 756 }, size = 40, rgb = { 1, 1, 1 }, alpha = 0.3, wander = 18, rise = 30 },
        { "leaf", rate = 1.2, box = { 150, 80, 1900, 380 }, size = 20, rgb = { 0.45, 0.75, 0.3 }, alpha = 0.9, floor = 950, wind = 10, fall = 24 },
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.1, 0.1, 0.06 }, alpha = 0.85 },
        { "firefly", rate = 1.4, box = { 200, 550, 1850, 950 }, size = 20, rgb = { 0.6, 1, 0.6 }, alpha = 0.8, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.72,
}
ns.ART.felwood = {
    nightArt = true,
    kind = "scene", wide = true, size = 960, base = "art_fwW_base", glow = { 0.5, 1, 0.35, 0.07 },
    flips = {
        { "art_fwW_fel", loop = 3, alpha = 0.9 },
        { "art_fwW_mist", depth = "front", loop = 18, alpha = 0.75 },
    },
    lights = {
        { 1004, 335, size = 520, rgb = { 0.45, 1, 0.3 }, alpha = 0.55, period = 2.6 },
        { 1004, 480, size = 260, rgb = { 0.5, 1, 0.35 }, alpha = 0.45, period = 1.8 },
        { 480, 655, size = 140, rgb = { 0.45, 1, 0.3 }, alpha = 0.4, period = 3 },
        { 1695, 611, size = 130, rgb = { 0.45, 1, 0.3 }, alpha = 0.4, period = 3.3 },
    },
    parts = {
        { "mote", rate = 4, box = { 873, 480, 1164, 582 }, size = 12, rgb = { 0.5, 1, 0.35 }, alpha = 0.9, prefill = 8, wander = 18, rise = 40 },
        { "mote", rate = 2, box = { 200, 400, 1850, 950 }, size = 10, rgb = { 0.5, 1, 0.35 }, alpha = 0.5, wander = 26, rise = 10 },
        { "bird", rate = 0.25, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.03, 0.04, 0.03 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.winterspring = {
    nightArt = true,
    kind = "scene", wide = true, size = 960, base = "art_wsW_base", glow = { 0.6, 0.8, 1, 0.06 },
    flips = {
        { "art_wsW_aurora", depth = "back", loop = 12, alpha = 0.9 },
        { "art_wsW_ice", loop = 6, alpha = 0.75 },
        { "art_wsW_mist", depth = "front", loop = 18, alpha = 0.5 },
    },
    lights = {
        { 1215, 160, size = 320, rgb = { 0.85, 0.9, 1 }, alpha = 0.35, period = 7 },
        { 839, 585, size = 70, rgb = { 1, 0.8, 0.45 }, alpha = 0.6, flicker = true },
        { 1050, 637, size = 60, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 1610, 628, size = 80, rgb = { 1, 0.8, 0.45 }, alpha = 0.6, flicker = true },
        { 1244, 502, size = 90, rgb = { 1, 0.75, 0.4 }, alpha = 0.45, flicker = true },
        { 1367, 480, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.4, flicker = true },
    },
    parts = {
        { "snow", rate = 4, box = { 150, 60, 1900, 900 }, size = 9, rgb = { 0.95, 0.97, 1 }, alpha = 0.9, prefill = 25, wind = 15, fall = 40 },
        { "mote", rate = 1.4, box = { 1260, 377, 1271, 385 }, size = 28, rgb = { 0.75, 0.8, 0.9 }, alpha = 0.3, wander = 12, rise = 26 },
        { "firefly", rate = 1.2, box = { 582, 655, 1673, 873 }, size = 14, rgb = { 0.7, 0.9, 1 }, alpha = 0.6 },
    },
    textShade = 0.72,
}
ns.ART.azshara = {
    kind = "scene", wide = true, size = 960, base = "art_azW_base", glow = { 1, 0.65, 0.4, 0.06 },
    flips = {
        { "art_azW_shafts", depth = "back", loop = 9, alpha = 0.45 },
        { "art_azW_sea", loop = 4, alpha = 0.85 },
        { "art_azW_surf", loop = 2.2, alpha = 0.6 },
    },
    lights = {
        { 1673, 364, size = 500, rgb = { 1, 0.75, 0.4 }, alpha = 0.35, period = 6 },
    },
    parts = {
        { "leaf", rate = 2.2, box = { 100, 60, 1900, 500 }, size = 20, rgb = { 0.95, 0.4, 0.15 }, alpha = 0.9, floor = 980, wind = 16, fall = 24 },
        { "mote", rate = 3, box = { 815, 698, 1309, 815 }, size = 14, rgb = { 1, 1, 1 }, alpha = 0.55, wander = 26, rise = 40 },
        { "bird", rate = 0.4, box = { 300, 100, 1750, 380 }, size = 22, rgb = { 0.95, 0.95, 0.95 }, alpha = 0.8 },
    },
    textShade = 0.72,
}
ns.ART.silithus = {
    grand = 0.7, arrival = { 1025, 545, size = 900, rgb = { 1, 0.7, 0.25 }, alpha = 0.6 },
    kind = "scene", wide = true, size = 960, base = "art_siW_base", glow = { 1, 0.75, 0.4, 0.06 },
    flips = {
        { "art_siW_storm", depth = "back", loop = 16, alpha = 0.55 },
        { "art_siW_sand", depth = "front", loop = 10, alpha = 0.65 },
    },
    lights = {
        { 1025, 545, size = 260, rgb = { 1, 0.7, 0.2 }, alpha = 0.4, period = 4 },
        { 1760, 851, size = 110, rgb = { 1, 0.6, 0.15 }, alpha = 0.6, period = 2.4 },
        { 415, 909, size = 80, rgb = { 1, 0.6, 0.15 }, alpha = 0.5, period = 2.8 },
        { 473, 436, size = 70, rgb = { 1, 0.65, 0.15 }, alpha = 0.5, period = 3 },
        { 1542, 349, size = 70, rgb = { 1, 0.65, 0.15 }, alpha = 0.5, period = 3.3 },
        { 1505, 451, size = 60, rgb = { 1, 0.65, 0.15 }, alpha = 0.45, period = 2.7 },
    },
    parts = {
        { "mote", rate = 4, box = { 200, 200, 1850, 900 }, size = 8, rgb = { 0.12, 0.08, 0.05 }, alpha = 0.8, wander = 60, rise = 0 },
        { "mote", rate = 2.5, box = { 250, 350, 1800, 950 }, size = 12, rgb = { 1, 0.8, 0.5 }, alpha = 0.45, wander = 55, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.darkspear = {
    kind = "scene", wide = true, size = 960, base = "art_dkW_base", glow = { 1, 0.75, 0.5, 0.06 },
    flips = {
        { "art_dkW_sea", loop = 4, alpha = 0.85 },
        { "art_dkW_flame_0", box = { 439, 653, 491, 707 }, loop = 1.1, alpha = 1, blend = true },
        { "art_dkW_flame_1", box = { 655, 799, 707, 853 }, loop = 1.23, alpha = 1, blend = true },
        { "art_dkW_flame_2", box = { 1373, 803, 1425, 857 }, loop = 1.36, alpha = 1, blend = true },
    },
    lights = {
        { 465, 680, size = 130, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 681, 826, size = 130, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 1399, 830, size = 130, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 1382, 570, size = 80, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1418, 585, size = 80, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1018, 145, size = 900, rgb = { 1, 0.7, 0.5 }, alpha = 0.12, period = 7 },
    },
    parts = {
        { "mote", rate = 1.5, box = { 459, 667, 471, 675 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 675, 813, 687, 821 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 1393, 817, 1405, 825 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 22, rgb = { 0.95, 0.95, 0.95 }, alpha = 0.8 },
        { "leaf", rate = 1, box = { 100, 80, 1900, 400 }, size = 20, rgb = { 0.45, 0.7, 0.3 }, alpha = 0.85, floor = 980, wind = 16, fall = 22 },
    },
    textShade = 0.72,
}
ns.ART.bootybay = {
    kind = "scene", wide = true, size = 960, base = "art_bbW_base", glow = { 1, 0.75, 0.5, 0.06 },
    flips = {
        { "art_bbW_haze", depth = "back", loop = 18, alpha = 0.5 },
        { "art_bbW_water", loop = 4, alpha = 0.85 },
    },
    lights = {
        { 393, 640, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 390, 819, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1600, 855, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1523, 519, size = 70, rgb = { 1, 0.6, 0.2 }, alpha = 0.55, flicker = true },
        { 1302, 337, size = 60, rgb = { 1, 0.75, 0.35 }, alpha = 0.55, flicker = true },
        { 1345, 371, size = 60, rgb = { 1, 0.75, 0.35 }, alpha = 0.55, flicker = true },
        { 625, 516, size = 60, rgb = { 1, 0.75, 0.35 }, alpha = 0.5, flicker = true },
        { 1455, 218, size = 700, rgb = { 1, 0.75, 0.45 }, alpha = 0.15, period = 7 },
    },
    parts = {
        { "bird", rate = 0.4, box = { 300, 100, 1750, 380 }, size = 22, rgb = { 0.95, 0.95, 0.95 }, alpha = 0.8 },
        { "mote", rate = 1.4, box = { 525, 352, 537, 361 }, size = 26, rgb = { 0.65, 0.62, 0.6 }, alpha = 0.3, wander = 12, rise = 26 },
    },
    textShade = 0.72,
}
ns.ART.ratchet = {
    kind = "scene", wide = true, size = 960, base = "art_rtW_base", glow = { 1, 0.9, 0.75, 0.05 },
    flips = {
        { "art_rtW_clouds", depth = "back", loop = 24, alpha = 0.7 },
        { "art_rtW_sea", loop = 4, alpha = 0.85 },
    },
    lights = {
        { 1600, 291, size = 800, rgb = { 1, 0.95, 0.8 }, alpha = 0.1, period = 8 },
    },
    parts = {
        { "mote", rate = 1.4, box = { 838, 257, 849, 266 }, size = 32, rgb = { 0.3, 0.3, 0.3 }, alpha = 0.5, wander = 12, rise = 32 },
        { "mote", rate = 1.4, box = { 966, 265, 977, 273 }, size = 26, rgb = { 0.3, 0.3, 0.3 }, alpha = 0.45, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 340, 508, 352, 516 }, size = 28, rgb = { 0.6, 0.6, 0.6 }, alpha = 0.4, wander = 12, rise = 28 },
        { "bird", rate = 0.45, box = { 300, 100, 1750, 380 }, size = 22, rgb = { 0.95, 0.95, 0.95 }, alpha = 0.8 },
        { "mote", rate = 2, box = { 931, 698, 1455, 873 }, size = 12, rgb = { 1, 1, 1 }, alpha = 0.45, wander = 24, rise = 30 },
    },
    textShade = 0.72,
}
ns.ART.menethil = {
    kind = "scene", wide = true, size = 960, base = "art_mhW_base", glow = { 0.85, 0.9, 0.95, 0.05 },
    flips = {
        { "art_mhW_water", loop = 5, alpha = 0.8 },
        { "art_mhW_mist", depth = "front", loop = 18, alpha = 0.6 },
    },
    lights = {
        { 1408, 327, size = 220, rgb = { 1, 0.9, 0.6 }, alpha = 0.6, period = 4 },
        { 1408, 327, size = 700, rgb = { 1, 0.92, 0.75 }, alpha = 0.12, period = 4 },
        { 410, 560, size = 50, rgb = { 1, 0.75, 0.4 }, alpha = 0.45, flicker = true },
        { 873, 560, size = 50, rgb = { 1, 0.75, 0.4 }, alpha = 0.45, flicker = true },
    },
    parts = {
        { "mote", rate = 1.4, box = { 303, 454, 314, 463 }, size = 28, rgb = { 0.75, 0.75, 0.78 }, alpha = 0.35, wander = 12, rise = 26 },
        { "mote", rate = 1.4, box = { 493, 415, 505, 423 }, size = 26, rgb = { 0.75, 0.75, 0.78 }, alpha = 0.3, wander = 12, rise = 26 },
        { "mote", rate = 1.4, box = { 736, 425, 748, 433 }, size = 26, rgb = { 0.75, 0.75, 0.78 }, alpha = 0.3, wander = 12, rise = 26 },
        { "bird", rate = 0.4, box = { 300, 100, 1750, 380 }, size = 22, rgb = { 0.95, 0.95, 0.95 }, alpha = 0.8 },
        { "mote", rate = 2, box = { 1513, 538, 1600, 582 }, size = 14, rgb = { 1, 1, 1 }, alpha = 0.5, wander = 24, rise = 30 },
    },
    textShade = 0.72,
}
ns.ART.theramore = {
    kind = "scene", wide = true, size = 960, base = "art_thW_base", glow = { 0.9, 0.93, 1, 0.05 },
    flips = {
        { "art_thW_shafts", depth = "back", loop = 9, alpha = 0.45 },
        { "art_thW_water", loop = 5, alpha = 0.8 },
        { "art_thW_mist", depth = "front", loop = 18, alpha = 0.65 },
    },
    lights = {
        { 1690, 502, size = 90, rgb = { 1, 0.9, 0.6 }, alpha = 0.55, period = 4 },
        { 1600, 175, size = 800, rgb = { 1, 0.97, 0.88 }, alpha = 0.12, period = 8 },
    },
    parts = {
        { "bird", rate = 0.45, box = { 300, 100, 1750, 380 }, size = 22, rgb = { 0.95, 0.95, 0.95 }, alpha = 0.8 },
        { "mote", rate = 1, box = { 200, 450, 1850, 950 }, size = 10, rgb = { 0.9, 0.95, 1 }, alpha = 0.35, wander = 30, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.hyjal = {
    nightArt = true,
    grand = 0.7, arrival = { 1024, 160, size = 1100, rgb = { 0.7, 0.6, 1 }, alpha = 0.6 },
    kind = "scene", wide = true, size = 960, base = "art_hjW_base", glow = { 0.65, 0.6, 1, 0.07 },
    flips = {
        { "art_hjW_falls", loop = 2, alpha = 0.9 },
        { "art_hjW_water", loop = 2.6, alpha = 0.85 },
        { "art_hjW_mist", depth = "front", loop = 18, alpha = 0.6 },
    },
    lights = {
        { 1399, 134, size = 300, rgb = { 0.85, 0.9, 1 }, alpha = 0.35, period = 7 },
        { 1629, 793, size = 260, rgb = { 0.6, 0.65, 1 }, alpha = 0.55, period = 3.5 },
        { 1636, 604, size = 110, rgb = { 0.7, 0.75, 1 }, alpha = 0.6, period = 2.6 },
        { 1770, 713, size = 70, rgb = { 0.6, 0.8, 1 }, alpha = 0.55, flicker = true },
        { 1185, 684, size = 60, rgb = { 0.6, 0.8, 1 }, alpha = 0.5, flicker = true },
        { 1367, 666, size = 50, rgb = { 0.6, 0.8, 1 }, alpha = 0.45, flicker = true },
        { 1018, 291, size = 600, rgb = { 0.75, 0.55, 1 }, alpha = 0.12, period = 6 },
    },
    parts = {
        { "wisp", rate = 1.4, box = { 1527, 698, 1731, 785 }, size = 36, rgb = { 0.65, 0.6, 1 }, alpha = 0.6, prefill = 4, wander = 20, rise = 34 },
        { "firefly", rate = 2, box = { 200, 450, 1850, 950 }, size = 18, rgb = { 0.75, 0.7, 1 }, alpha = 0.8 },
        { "leaf", rate = 1.4, box = { 150, 60, 1900, 330 }, size = 18, rgb = { 0.7, 0.5, 1 }, alpha = 0.8, floor = 950, wind = 8, fall = 22 },
        { "mote", rate = 2.5, box = { 364, 669, 815, 945 }, size = 12, rgb = { 0.9, 0.95, 1 }, alpha = 0.5, wander = 20, rise = 30 },
    },
    textShade = 0.72,
}
ns.ART.riverglades = {
    kind = "scene", wide = true, size = 960, base = "art_rgW_base", glow = { 1, 0.93, 0.78, 0.05 },
    flips = {
        { "art_rgW_clouds", depth = "back", loop = 24, alpha = 0.7 },
        { "art_rgW_water", loop = 4, alpha = 0.85 },
    },
    lights = {
        { 1018, 262, size = 1000, rgb = { 1, 0.92, 0.75 }, alpha = 0.1, period = 8 },
        { 1273, 465, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.4, flicker = true },
    },
    parts = {
        { "mote", rate = 1.4, box = { 1257, 342, 1268, 351 }, size = 30, rgb = { 0.6, 0.6, 0.62 }, alpha = 0.4, wander = 12, rise = 30 },
        { "mote", rate = 1.4, box = { 1148, 391, 1159, 400 }, size = 24, rgb = { 0.6, 0.6, 0.62 }, alpha = 0.35, wander = 12, rise = 28 },
        { "bird", rate = 0.4, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.12, 0.1, 0.1 }, alpha = 0.85 },
        { "mote", rate = 1.2, box = { 200, 550, 1850, 950 }, size = 11, rgb = { 1, 0.95, 0.75 }, alpha = 0.4, wander = 40, rise = 4 },
        { "firefly", rate = 1.2, box = { 200, 550, 1850, 950 }, size = 20, rgb = { 1, 0.9, 0.5 }, alpha = 0.8, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.72,
}
ns.ART.shendralas = {
    kind = "scene", wide = true, size = 960, base = "art_shdW_base", glow = { 0.75, 0.7, 1, 0.06 },
    flips = {
        { "art_shdW_water", loop = 5, alpha = 0.75 },
        { "art_shdW_mist", depth = "front", loop = 18, alpha = 0.75 },
        { "art_shdW_flame_0", box = { 364, 701, 416, 755 }, loop = 1.1, alpha = 1, blend = true },
        { "art_shdW_flame_1", box = { 649, 662, 701, 716 }, loop = 1.23, alpha = 1, blend = true },
        { "art_shdW_flame_2", box = { 988, 756, 1040, 810 }, loop = 1.36, alpha = 1, blend = true },
    },
    lights = {
        { 390, 728, size = 130, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 675, 689, size = 130, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 1014, 783, size = 130, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 1225, 480, size = 170, rgb = { 0.7, 0.45, 1 }, alpha = 0.5, period = 3.2 },
        { 945, 509, size = 90, rgb = { 0.7, 0.45, 1 }, alpha = 0.4, period = 3.7 },
        { 1542, 509, size = 90, rgb = { 0.7, 0.45, 1 }, alpha = 0.4, period = 3.4 },
        { 1225, 684, size = 140, rgb = { 0.7, 0.45, 1 }, alpha = 0.3, period = 3.2 },
    },
    parts = {
        { "mote", rate = 1.5, box = { 384, 715, 396, 723 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 669, 676, 681, 684 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 1008, 770, 1020, 778 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "wisp", rate = 0.9, box = { 873, 436, 1673, 655 }, size = 32, rgb = { 0.75, 0.55, 1 }, alpha = 0.45, wander = 24, rise = 12 },
        { "firefly", rate = 1, box = { 300, 550, 1850, 950 }, size = 16, rgb = { 0.8, 0.7, 1 }, alpha = 0.7 },
        { "bird", rate = 0.2, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.04, 0.04, 0.06 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.zephras = {
    grand = 0.6, arrival = { 1220, 300, size = 1000, rgb = { 1, 0.85, 0.55 }, alpha = 0.5 },
    kind = "scene", wide = true, size = 960, base = "art_ziW_base", glow = { 1, 0.9, 0.75, 0.05 },
    flips = {
        { "art_ziW_clouds", depth = "back", loop = 26, alpha = 0.7 },
        { "art_ziW_wind", depth = "front", loop = 10, alpha = 0.6 },
    },
    lights = {
        { 367, 560, size = 110, rgb = { 0.55, 0.8, 1 }, alpha = 0.6, period = 2.6 },
        { 516, 604, size = 110, rgb = { 0.55, 0.8, 1 }, alpha = 0.6, period = 3.1 },
        { 797, 545, size = 100, rgb = { 0.55, 0.8, 1 }, alpha = 0.6, period = 2.8 },
        { 1254, 545, size = 100, rgb = { 0.55, 0.8, 1 }, alpha = 0.6, period = 3.3 },
        { 1472, 436, size = 90, rgb = { 0.55, 0.8, 1 }, alpha = 0.55, period = 2.9 },
        { 618, 444, size = 80, rgb = { 0.55, 0.8, 1 }, alpha = 0.5, period = 3.5 },
        { 1018, 218, size = 1000, rgb = { 1, 0.9, 0.7 }, alpha = 0.12, period = 8 },
    },
    parts = {
        { "leaf", rate = 2.4, box = { 150, 100, 1900, 800 }, size = 18, rgb = { 0.95, 0.55, 0.2 }, alpha = 0.9, floor = 1000, wind = 45, fall = 14 },
        { "mote", rate = 1.6, box = { 200, 200, 1850, 900 }, size = 10, rgb = { 0.8, 0.92, 1 }, alpha = 0.5, wander = 50, rise = 6 },
        { "bird", rate = 0.3, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.15, 0.12, 0.1 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.dalaran = {
    capital = true,
    arrival = { 1036, 364, size = 1300, rgb = { 0.8, 0.55, 1 }, alpha = 0.8 },
    kind = "scene", wide = true, size = 960, base = "art_dlW_base", glow = { 0.8, 0.65, 1, 0.07 },
    flips = {
        { "art_dlW_dome", loop = 4, alpha = 0.75 },
        { "art_dlW_water", loop = 5, alpha = 0.8 },
        { "art_dlW_mist", depth = "front", loop = 18, alpha = 0.6 },
    },
    lights = {
        { 1036, 436, size = 900, rgb = { 0.8, 0.55, 1 }, alpha = 0.25, period = 3.5 },
        { 1036, 160, size = 130, rgb = { 0.8, 0.55, 1 }, alpha = 0.5, period = 2.5 },
        { 1047, 705, size = 500, rgb = { 0.8, 0.55, 1 }, alpha = 0.3, period = 3 },
        { 1036, 815, size = 400, rgb = { 0.8, 0.55, 1 }, alpha = 0.18, period = 3 },
    },
    parts = {
        { "mote", rate = 4, box = { 611, 291, 1455, 684 }, size = 11, rgb = { 0.8, 0.55, 1 }, alpha = 0.85, prefill = 10, wander = 26, rise = 22 },
        { "firefly", rate = 1.5, box = { 509, 116, 1571, 684 }, size = 14, rgb = { 0.9, 0.75, 1 }, alpha = 0.7 },
        { "bird", rate = 0.25, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.08, 0.06, 0.1 }, alpha = 0.85 },
        { "firefly", rate = 1, box = { 200, 650, 1850, 950 }, size = 18, rgb = { 0.85, 0.75, 1 }, alpha = 0.7, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.72,
}
ns.ART.dalaran_city = {
    capital = true,
    shiftX = -93,   -- the fountain sits right of the painting's centre
    arrival = { 1117, 604, size = 1200, rgb = { 0.8, 0.55, 1 }, alpha = 0.8 },
    kind = "scene", wide = true, size = 960, base = "art_dlcW_base", glow = { 0.85, 0.7, 1, 0.06 },
    flips = {
        { "art_dlcW_runes", depth = "back", loop = 6, alpha = 0.8 },
        { "art_dlcW_fountain", loop = 1.6, alpha = 0.9 },
        { "art_dlcW_crystal", loop = 2.4, alpha = 0.9 },
    },
    lights = {
        { 1117, 604, size = 260, rgb = { 0.8, 0.55, 1 }, alpha = 0.6, period = 2.4 },
        { 1117, 436, size = 900, rgb = { 0.8, 0.55, 1 }, alpha = 0.15, period = 4 },
        { 815, 633, size = 80, rgb = { 0.8, 0.55, 1 }, alpha = 0.55, period = 2.0 },
        { 383, 611, size = 80, rgb = { 0.8, 0.55, 1 }, alpha = 0.55, period = 2.3 },
        { 628, 640, size = 80, rgb = { 0.8, 0.55, 1 }, alpha = 0.55, period = 2.6 },
        { 940, 662, size = 80, rgb = { 0.8, 0.55, 1 }, alpha = 0.55, period = 2.9 },
        { 1248, 662, size = 80, rgb = { 0.8, 0.55, 1 }, alpha = 0.55, period = 3.2 },
        { 1527, 662, size = 80, rgb = { 0.8, 0.55, 1 }, alpha = 0.55, period = 3.5 },
        { 1639, 633, size = 80, rgb = { 0.8, 0.55, 1 }, alpha = 0.55, period = 3.8 },
        { 768, 727, size = 50, rgb = { 0.9, 0.6, 1 }, alpha = 0.45, flicker = true },
        { 858, 727, size = 50, rgb = { 0.9, 0.6, 1 }, alpha = 0.45, flicker = true },
        { 1612, 713, size = 50, rgb = { 0.9, 0.6, 1 }, alpha = 0.45, flicker = true },
        { 1676, 713, size = 50, rgb = { 0.9, 0.6, 1 }, alpha = 0.45, flicker = true },
    },
    parts = {
        { "mote", rate = 4, box = { 300, 150, 1800, 950 }, size = 10, rgb = { 0.8, 0.55, 1 }, alpha = 0.8, prefill = 12, wander = 30, rise = 14 },
        { "mote", rate = 3, box = { 1062, 553, 1178, 655 }, size = 11, rgb = { 0.9, 0.7, 1 }, alpha = 0.9, wander = 14, rise = 26 },
        { "wisp", rate = 1, box = { 410, 720, 436, 735 }, size = 22, rgb = { 0.5, 1, 0.6 }, alpha = 0.45, wander = 10, rise = 26 },
        { "mote", rate = 2, box = { 1018, 756, 1207, 815 }, size = 10, rgb = { 0.85, 0.95, 1 }, alpha = 0.6, wander = 20, rise = 18 },
    },
    textShade = 0.72,
}
ns.ART.ragefire = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_rfcW_base", glow = { 1, 0.45, 0.2, 0.07 },
    flips = {
        { "art_rfcW_lava", loop = 3.5, alpha = 0.9 },
        { "art_rfcW_falls", loop = 2.2, alpha = 0.9 },
        { "art_rfcW_smoke", depth = "back", loop = 16, alpha = 0.55 },
    },
    lights = {
        { 1018, 756, size = 1100, rgb = { 1, 0.4, 0.12 }, alpha = 0.2, period = 3 },
        { 332, 640, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 400, 550, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 436, 628, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 349, 735, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 538, 710, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 1233, 880, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 1268, 870, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 861, 618, size = 110, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 1411, 575, size = 110, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 1135, 524, size = 110, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 550, 436, size = 160, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, period = 2.2 },
        { 1335, 247, size = 150, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, period = 2.6 },
    },
    parts = {
        { "mote", rate = 5, box = { 218, 553, 1891, 1018 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 45 },
        { "mote", rate = 1.5, box = { 250, 150, 1800, 650 }, size = 10, rgb = { 0.45, 0.4, 0.38 }, alpha = 0.45, wander = 30, rise = -12 },
    },
    textShade = 0.72,
}
ns.ART.wailing = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_wcW_base", glow = { 0.75, 1, 0.8, 0.06 },
    flips = {
        { "art_wcW_shafts", depth = "back", loop = 9, alpha = 0.55 },
        { "art_wcW_falls", loop = 1.8, alpha = 0.9 },
        { "art_wcW_water", loop = 3, alpha = 0.8 },
        { "art_wcW_mist", depth = "front", loop = 16, alpha = 0.65 },
    },
    lights = {
        { 356, 575, size = 110, rgb = { 0.4, 1, 0.6 }, alpha = 0.55, period = 3 },
        { 665, 628, size = 90, rgb = { 0.4, 1, 0.6 }, alpha = 0.5, period = 3.4 },
        { 1302, 512, size = 100, rgb = { 0.4, 1, 0.6 }, alpha = 0.5, period = 2.8 },
        { 1324, 662, size = 60, rgb = { 0.5, 1, 0.7 }, alpha = 0.45, period = 3.1 },
        { 815, 145, size = 500, rgb = { 0.85, 1, 0.75 }, alpha = 0.15, period = 6 },
    },
    parts = {
        { "mote", rate = 3, box = { 815, 640, 960, 662 }, size = 13, rgb = { 1, 1, 1 }, alpha = 0.55, wander = 22, rise = 32 },
        { "firefly", rate = 1.4, box = { 250, 300, 1800, 900 }, size = 16, rgb = { 0.6, 1, 0.6 }, alpha = 0.7 },
        { "mote", rate = 1.2, box = { 250, 150, 1800, 900 }, size = 9, rgb = { 0.8, 1, 0.85 }, alpha = 0.4, wander = 30, rise = 6 },
    },
    textShade = 0.72,
}
ns.ART.deadmines = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_dmnW_base", glow = { 1, 0.85, 0.6, 0.05 },
    flips = {
        { "art_dmnW_haze", depth = "back", loop = 18, alpha = 0.5 },
        { "art_dmnW_water", loop = 5, alpha = 0.8 },
        { "art_dmnW_flame_0", box = { 268, 392, 300, 428 }, loop = 1.1, alpha = 1, blend = true },
        { "art_dmnW_flame_1", box = { 380, 363, 412, 399 }, loop = 1.23, alpha = 1, blend = true },
        { "art_dmnW_flame_2", box = { 1828, 491, 1860, 527 }, loop = 1.36, alpha = 1, blend = true },
    },
    lights = {
        { 284, 410, size = 100, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 396, 381, size = 100, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1844, 509, size = 100, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 327, 739, size = 80, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 502, 640, size = 80, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 756, 749, size = 80, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 1564, 633, size = 80, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 1777, 390, size = 80, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 1367, 364, size = 80, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 1716, 349, size = 400, rgb = { 0.85, 0.95, 1 }, alpha = 0.2, period = 6 },
    },
    parts = {
        { "mote", rate = 1.5, box = { 278, 402, 290, 410 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 390, 373, 402, 381 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 1838, 501, 1850, 509 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1, box = { 250, 150, 1800, 900 }, size = 9, rgb = { 1, 0.9, 0.7 }, alpha = 0.35, wander = 30, rise = 4 },
    },
    textShade = 0.72,
}
ns.ART.shadowfang = {
    nightArt = true,
    kind = "scene", wide = true, size = 960, base = "art_sfkW_base", glow = { 0.55, 0.62, 0.9, 0.07 },
    flips = {
        { "art_sfkW_cloud", depth = "back", loop = 20, alpha = 0.6 },
        { "art_sfkW_fog", depth = "front", loop = 18, alpha = 0.8 },
    },
    lights = {
        { 1135, 240, size = 360, rgb = { 0.85, 0.9, 1 }, alpha = 0.35, period = 7 },
        { 636, 633, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.6, flicker = true },
        { 727, 618, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.6, flicker = true },
        { 826, 604, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.6, flicker = true },
        { 895, 589, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.6, flicker = true },
        { 972, 582, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.6, flicker = true },
        { 1073, 567, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.6, flicker = true },
        { 1233, 305, size = 60, rgb = { 1, 0.85, 0.5 }, alpha = 0.45, flicker = true },
        { 1265, 465, size = 60, rgb = { 1, 0.85, 0.5 }, alpha = 0.45, flicker = true },
        { 1367, 502, size = 60, rgb = { 1, 0.85, 0.5 }, alpha = 0.45, flicker = true },
        { 1469, 509, size = 60, rgb = { 1, 0.85, 0.5 }, alpha = 0.45, flicker = true },
        { 1135, 560, size = 60, rgb = { 1, 0.85, 0.5 }, alpha = 0.45, flicker = true },
    },
    parts = {
        { "bird", rate = 0.45, box = { 300, 100, 1750, 380 }, size = 22, rgb = { 0.03, 0.03, 0.05 }, alpha = 0.9 },
        { "mote", rate = 1, box = { 200, 400, 1850, 950 }, size = 10, rgb = { 0.8, 0.85, 1 }, alpha = 0.35, wander = 30, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.blackfathom = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_bfdW_base", glow = { 0.6, 0.85, 1, 0.07 },
    flips = {
        { "art_bfdW_falls", loop = 1.8, alpha = 0.9 },
        { "art_bfdW_water", loop = 5, alpha = 0.85 },
        { "art_bfdW_mist", depth = "front", loop = 18, alpha = 0.7 },
    },
    lights = {
        { 1018, 611, size = 500, rgb = { 0.45, 0.85, 1 }, alpha = 0.35, period = 4 },
        { 1215, 480, size = 160, rgb = { 0.6, 0.9, 1 }, alpha = 0.3, period = 3.2 },
    },
    parts = {
        { "mote", rate = 2, box = { 436, 538, 553, 567 }, size = 12, rgb = { 1, 1, 1 }, alpha = 0.5, wander = 20, rise = 28 },
        { "mote", rate = 2, box = { 1600, 509, 1687, 531 }, size = 12, rgb = { 1, 1, 1 }, alpha = 0.5, wander = 20, rise = 28 },
        { "firefly", rate = 1.4, box = { 364, 436, 1745, 945 }, size = 14, rgb = { 0.6, 0.9, 1 }, alpha = 0.7 },
        { "mote", rate = 1.2, box = { 250, 150, 1800, 900 }, size = 9, rgb = { 0.8, 0.9, 1 }, alpha = 0.4, wander = 30, rise = 6 },
    },
    textShade = 0.72,
}
ns.ART.stockade = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_stkW_base", glow = { 1, 0.8, 0.55, 0.06 },
    flips = {
        { "art_stkW_haze", depth = "back", loop = 18, alpha = 0.45 },
        { "art_stkW_flame_0", box = { 687, 370, 747, 428 }, loop = 1.1, alpha = 1, blend = true },
        { "art_stkW_flame_1", box = { 1298, 370, 1358, 428 }, loop = 1.23, alpha = 1, blend = true },
        { "art_stkW_flame_2", box = { 785, 440, 845, 498 }, loop = 1.36, alpha = 1, blend = true },
        { "art_stkW_flame_3", box = { 1202, 440, 1262, 498 }, loop = 1.49, alpha = 1, blend = true },
    },
    lights = {
        { 717, 399, size = 170, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1328, 399, size = 170, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 815, 469, size = 170, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1232, 469, size = 170, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1023, 582, size = 260, rgb = { 1, 0.75, 0.45 }, alpha = 0.3, period = 5 },
    },
    parts = {
        { "mote", rate = 1.5, box = { 711, 380, 723, 388 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 1322, 380, 1334, 388 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 809, 450, 821, 458 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 1226, 450, 1238, 458 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.2, box = { 400, 250, 1650, 900 }, size = 9, rgb = { 1, 0.85, 0.6 }, alpha = 0.35, wander = 30, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.gnomeregan = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_gnW_base", glow = { 0.6, 1, 0.5, 0.06 },
    flips = {
        { "art_gnW_sludge", loop = 2.6, alpha = 0.9 },
        { "art_gnW_haze", depth = "back", loop = 18, alpha = 0.5 },
    },
    lights = {
        { 1108, 579, size = 90, rgb = { 0.85, 0.95, 1 }, alpha = 0.6, flicker = true },
        { 308, 640, size = 90, rgb = { 0.85, 0.95, 1 }, alpha = 0.6, flicker = true },
        { 1825, 211, size = 90, rgb = { 0.85, 0.95, 1 }, alpha = 0.6, flicker = true },
        { 291, 560, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.45, flicker = true },
        { 1425, 815, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.45, flicker = true },
        { 1258, 560, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.45, flicker = true },
        { 1825, 553, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.45, flicker = true },
        { 815, 291, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.45, flicker = true },
        { 1018, 873, size = 1000, rgb = { 0.45, 1, 0.35 }, alpha = 0.15, period = 3.5 },
    },
    parts = {
        { "mote", rate = 3, box = { 1076, 553, 1149, 596 }, size = 8, rgb = { 0.9, 0.95, 1 }, alpha = 0.95, wander = 40, rise = -10 },
        { "mote", rate = 2, box = { 276, 618, 349, 655 }, size = 8, rgb = { 0.9, 0.95, 1 }, alpha = 0.95, wander = 40, rise = -10 },
        { "mote", rate = 2, box = { 250, 450, 1800, 950 }, size = 10, rgb = { 0.5, 1, 0.35 }, alpha = 0.5, wander = 26, rise = 14 },
    },
    textShade = 0.72,
}
ns.ART.razorfenkraul = {
    kind = "scene", wide = true, size = 960, base = "art_rfkW_base", glow = { 1, 0.82, 0.6, 0.06 },
    flips = {
        { "art_rfkW_shafts", depth = "back", loop = 9, alpha = 0.5 },
        { "art_rfkW_dust", depth = "front", loop = 13, alpha = 0.5 },
        { "art_rfkW_flame_0", box = { 530, 738, 582, 784 }, loop = 1.1, alpha = 1, blend = true },
        { "art_rfkW_flame_1", box = { 1152, 622, 1204, 668 }, loop = 1.23, alpha = 1, blend = true },
    },
    lights = {
        { 556, 761, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 1178, 645, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 1018, 116, size = 900, rgb = { 1, 0.85, 0.6 }, alpha = 0.12, period = 7 },
    },
    parts = {
        { "mote", rate = 1.5, box = { 550, 748, 562, 756 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 1172, 632, 1184, 640 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.4, box = { 550, 723, 561, 732 }, size = 28, rgb = { 0.6, 0.55, 0.5 }, alpha = 0.35, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 1172, 614, 1184, 623 }, size = 24, rgb = { 0.6, 0.55, 0.5 }, alpha = 0.3, wander = 12, rise = 26 },
        { "mote", rate = 1.6, box = { 250, 450, 1800, 950 }, size = 11, rgb = { 1, 0.8, 0.55 }, alpha = 0.4, wander = 40, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.scarlet = {
    kind = "scene", wide = true, size = 960, base = "art_smW_base", glow = { 0.9, 0.85, 0.85, 0.05 },
    flips = {
        { "art_smW_clouds", depth = "back", loop = 24, alpha = 0.6 },
        { "art_smW_fog", depth = "front", loop = 18, alpha = 0.6 },
    },
    lights = {
        { 1069, 415, size = 160, rgb = { 1, 0.35, 0.15 }, alpha = 0.55, period = 3.5 },
        { 1069, 531, size = 110, rgb = { 1, 0.35, 0.15 }, alpha = 0.4, period = 3.1 },
        { 960, 531, size = 60, rgb = { 1, 0.35, 0.15 }, alpha = 0.4, period = 3.3 },
        { 1196, 531, size = 60, rgb = { 1, 0.35, 0.15 }, alpha = 0.4, period = 2.9 },
    },
    parts = {
        { "leaf", rate = 1.6, box = { 100, 200, 1900, 600 }, size = 18, rgb = { 0.85, 0.45, 0.2 }, alpha = 0.9, floor = 980, wind = 18, fall = 22 },
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.04, 0.04, 0.04 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.razorfendowns = {
    kind = "scene", wide = true, size = 960, base = "art_rfdW_base", glow = { 0.8, 0.9, 0.9, 0.06 },
    flips = {
        { "art_rfdW_clouds", depth = "back", loop = 24, alpha = 0.6 },
        { "art_rfdW_glow", loop = 5, alpha = 0.8 },
        { "art_rfdW_mist", depth = "front", loop = 18, alpha = 0.75 },
    },
    lights = {
        { 495, 524, size = 200, rgb = { 0.5, 1, 0.9 }, alpha = 0.45, period = 3.6 },
        { 1360, 436, size = 170, rgb = { 0.5, 1, 0.9 }, alpha = 0.4, period = 3.2 },
    },
    parts = {
        { "wisp", rate = 0.8, box = { 436, 465, 582, 611 }, size = 30, rgb = { 0.5, 1, 0.9 }, alpha = 0.45, wander = 24, rise = 10 },
        { "wisp", rate = 0.7, box = { 1309, 393, 1425, 524 }, size = 30, rgb = { 0.5, 1, 0.9 }, alpha = 0.45, wander = 24, rise = 10 },
        { "bird", rate = 0.3, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.04, 0.04, 0.04 }, alpha = 0.85 },
        { "mote", rate = 1, box = { 250, 400, 1800, 950 }, size = 10, rgb = { 0.85, 0.9, 0.9 }, alpha = 0.35, wander = 30, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.uldaman = {
    kind = "scene", wide = true, size = 960, base = "art_ulW_base", glow = { 1, 0.85, 0.7, 0.05 },
    flips = {
        { "art_ulW_shafts", depth = "back", loop = 9, alpha = 0.55 },
        { "art_ulW_runes", loop = 4, alpha = 0.9 },
        { "art_ulW_dust", depth = "front", loop = 13, alpha = 0.5 },
    },
    lights = {
        { 887, 364, size = 420, rgb = { 0.5, 0.75, 1 }, alpha = 0.25, period = 4 },
        { 349, 640, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 596, 545, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 1804, 541, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 691, 567, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
    },
    parts = {
        { "mote", rate = 2, box = { 300, 100, 1750, 800 }, size = 10, rgb = { 1, 0.9, 0.7 }, alpha = 0.5, wander = 40, rise = 2 },
        { "firefly", rate = 0.8, box = { 611, 175, 1193, 611 }, size = 12, rgb = { 0.6, 0.85, 1 }, alpha = 0.6 },
    },
    textShade = 0.72,
}
ns.ART.zulfarrak = {
    kind = "scene", wide = true, size = 960, base = "art_zfW_base", glow = { 1, 0.88, 0.62, 0.06 },
    flips = {
        { "art_zfW_pool", loop = 4, alpha = 0.8 },
        { "art_zfW_sand", depth = "front", loop = 10, alpha = 0.55 },
    },
    lights = {
        { 1350, 175, size = 360, rgb = { 1, 0.95, 0.7 }, alpha = 0.4, period = 6 },
    },
    parts = {
        { "mote", rate = 2.4, box = { 250, 350, 1800, 950 }, size = 11, rgb = { 1, 0.88, 0.6 }, alpha = 0.5, wander = 55, rise = 3 },
        { "bird", rate = 0.3, box = { 300, 100, 1750, 380 }, size = 28, rgb = { 0.12, 0.08, 0.05 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.maraudon = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_marW_base", glow = { 0.85, 0.7, 1, 0.07 },
    flips = {
        { "art_marW_shafts", depth = "back", loop = 10, alpha = 0.5 },
        { "art_marW_falls", loop = 1.8, alpha = 0.9 },
        { "art_marW_water", loop = 3.5, alpha = 0.8 },
        { "art_marW_mist", depth = "front", loop = 16, alpha = 0.65 },
    },
    lights = {
        { 255, 509, size = 110, rgb = { 0.8, 0.5, 1 }, alpha = 0.55, period = 2.6 },
        { 684, 327, size = 110, rgb = { 0.8, 0.5, 1 }, alpha = 0.55, period = 2.8000000000000003 },
        { 1193, 436, size = 110, rgb = { 0.8, 0.5, 1 }, alpha = 0.55, period = 3.0 },
        { 1724, 669, size = 110, rgb = { 0.8, 0.5, 1 }, alpha = 0.55, period = 3.2 },
        { 829, 873, size = 110, rgb = { 0.8, 0.5, 1 }, alpha = 0.55, period = 3.4000000000000004 },
        { 1564, 916, size = 110, rgb = { 0.8, 0.5, 1 }, alpha = 0.55, period = 3.6 },
        { 422, 458, size = 100, rgb = { 0.45, 1, 0.55 }, alpha = 0.5, period = 3.0 },
        { 793, 429, size = 100, rgb = { 0.45, 1, 0.55 }, alpha = 0.5, period = 3.25 },
        { 1164, 822, size = 100, rgb = { 0.45, 1, 0.55 }, alpha = 0.5, period = 3.5 },
        { 945, 589, size = 100, rgb = { 0.45, 1, 0.55 }, alpha = 0.5, period = 3.75 },
        { 1607, 327, size = 100, rgb = { 0.45, 1, 0.55 }, alpha = 0.5, period = 4.0 },
    },
    parts = {
        { "mote", rate = 2.5, box = { 250, 150, 1800, 900 }, size = 10, rgb = { 0.8, 0.5, 1 }, alpha = 0.7, wander = 30, rise = 10 },
        { "firefly", rate = 1.4, box = { 250, 300, 1800, 900 }, size = 14, rgb = { 0.45, 1, 0.55 }, alpha = 0.7 },
        { "mote", rate = 2, box = { 785, 807, 1004, 829 }, size = 12, rgb = { 1, 0.9, 1 }, alpha = 0.5, wander = 20, rise = 28 },
    },
    textShade = 0.72,
}
ns.ART.sunkentemple = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_st2W_base", glow = { 0.7, 0.9, 0.75, 0.06 },
    flips = {
        { "art_st2W_shafts", depth = "back", loop = 10, alpha = 0.55 },
        { "art_st2W_water", loop = 6, alpha = 0.75 },
        { "art_st2W_mist", depth = "front", loop = 18, alpha = 0.75 },
    },
    lights = {
        { 1047, 640, size = 220, rgb = { 0.45, 1, 0.55 }, alpha = 0.35, period = 3.5 },
        { 1018, 116, size = 500, rgb = { 0.75, 1, 0.75 }, alpha = 0.15, period = 6 },
    },
    parts = {
        { "mote", rate = 1.6, box = { 300, 100, 1750, 900 }, size = 9, rgb = { 0.8, 1, 0.8 }, alpha = 0.45, wander = 30, rise = 6 },
        { "firefly", rate = 1, box = { 436, 509, 1600, 873 }, size = 14, rgb = { 0.6, 1, 0.6 }, alpha = 0.6 },
        { "leaf", rate = 0.8, box = { 655, 87, 1382, 364 }, size = 14, rgb = { 0.4, 0.6, 0.3 }, alpha = 0.8, floor = 900, wind = 6, fall = 18 },
    },
    textShade = 0.72,
}
ns.ART.brd = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_brdW_base", glow = { 1, 0.5, 0.22, 0.07 },
    flips = {
        { "art_brdW_lava", loop = 3, alpha = 0.9 },
    },
    lights = {
        { 1455, 371, size = 320, rgb = { 1, 0.6, 0.25 }, alpha = 0.45, period = 3.5 },
        { 931, 582, size = 110, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 1018, 604, size = 100, rgb = { 1, 0.55, 0.2 }, alpha = 0.6, flicker = true },
        { 844, 655, size = 90, rgb = { 1, 0.55, 0.2 }, alpha = 0.6, flicker = true },
        { 400, 640, size = 90, rgb = { 1, 0.55, 0.2 }, alpha = 0.55, flicker = true },
        { 919, 240, size = 80, rgb = { 1, 0.55, 0.2 }, alpha = 0.6, flicker = true },
        { 960, 276, size = 70, rgb = { 1, 0.55, 0.2 }, alpha = 0.55, flicker = true },
        { 1018, 873, size = 1000, rgb = { 1, 0.4, 0.12 }, alpha = 0.15, period = 3 },
    },
    parts = {
        { "mote", rate = 5, box = { 218, 480, 1891, 1018 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 45 },
        { "mote", rate = 1.4, box = { 911, 214, 922, 223 }, size = 36, rgb = { 0.15, 0.13, 0.13 }, alpha = 0.55, wander = 12, rise = 32 },
        { "mote", rate = 1.4, box = { 954, 250, 966, 259 }, size = 30, rgb = { 0.15, 0.13, 0.13 }, alpha = 0.5, wander = 12, rise = 30 },
        { "mote", rate = 1.5, box = { 250, 150, 1800, 650 }, size = 10, rgb = { 0.45, 0.4, 0.38 }, alpha = 0.45, wander = 30, rise = -12 },
    },
    textShade = 0.72,
}
ns.ART.diremaul = {
    kind = "scene", wide = true, size = 960, base = "art_dirW_base", glow = { 1, 0.85, 0.8, 0.05 },
    flips = {
        { "art_dirW_shafts", depth = "back", loop = 10, alpha = 0.5 },
        { "art_dirW_portal", loop = 3, alpha = 0.95 },
    },
    lights = {
        { 1025, 531, size = 260, rgb = { 0.8, 0.5, 1 }, alpha = 0.5, period = 3 },
        { 1025, 531, size = 600, rgb = { 0.8, 0.5, 1 }, alpha = 0.15, period = 3 },
        { 582, 218, size = 700, rgb = { 1, 0.85, 0.6 }, alpha = 0.12, period = 7 },
    },
    parts = {
        { "mote", rate = 3, box = { 960, 349, 1091, 698 }, size = 10, rgb = { 0.8, 0.5, 1 }, alpha = 0.85, wander = 16, rise = 24 },
        { "leaf", rate = 1.2, box = { 150, 60, 1900, 400 }, size = 16, rgb = { 0.5, 0.65, 0.3 }, alpha = 0.85, floor = 980, wind = 10, fall = 22 },
        { "mote", rate = 1.2, box = { 300, 300, 1750, 950 }, size = 10, rgb = { 1, 0.9, 0.7 }, alpha = 0.4, wander = 30, rise = 3 },
        { "bird", rate = 0.25, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.06, 0.05, 0.05 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.brs = {
    kind = "scene", wide = true, size = 960, base = "art_brsW_base", glow = { 1, 0.45, 0.2, 0.07 },
    flips = {
        { "art_brsW_smoke", depth = "back", loop = 16, alpha = 0.6 },
        { "art_brsW_lava", loop = 3.5, alpha = 0.9 },
    },
    lights = {
        { 1018, 902, size = 800, rgb = { 1, 0.4, 0.12 }, alpha = 0.25, period = 3 },
        { 935, 538, size = 90, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 1052, 527, size = 90, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 1171, 541, size = 90, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 1367, 623, size = 90, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 1527, 604, size = 90, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 1164, 662, size = 90, rgb = { 1, 0.55, 0.2 }, alpha = 0.65, flicker = true },
        { 669, 247, size = 70, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, flicker = true },
        { 826, 247, size = 70, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, flicker = true },
        { 1018, 240, size = 70, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, flicker = true },
        { 1236, 247, size = 70, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, flicker = true },
    },
    parts = {
        { "mote", rate = 6, box = { 218, 509, 1891, 1018 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 50 },
        { "mote", rate = 2, box = { 873, 480, 1600, 669 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 40 },
        { "mote", rate = 1.4, box = { 1012, 214, 1024, 223 }, size = 40, rgb = { 0.2, 0.17, 0.16 }, alpha = 0.5, wander = 12, rise = 34 },
    },
    textShade = 0.72,
}
ns.ART.stratholme = {
    kind = "scene", wide = true, size = 960, base = "art_sthW_base", glow = { 1, 0.6, 0.35, 0.07 },
    flips = {
        { "art_sthW_smoke", depth = "back", loop = 16, alpha = 0.6 },
        { "art_sthW_fire", loop = 2.4, alpha = 0.95 },
        { "art_sthW_plague", depth = "front", loop = 18, alpha = 0.8 },
    },
    lights = {
        { 1018, 364, size = 800, rgb = { 1, 0.5, 0.15 }, alpha = 0.3, period = 2 },
        { 1030, 735, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 393, 378, size = 200, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, flicker = true },
        { 684, 378, size = 200, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, flicker = true },
        { 1265, 356, size = 200, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, flicker = true },
        { 1673, 378, size = 180, rgb = { 1, 0.55, 0.2 }, alpha = 0.45, flicker = true },
    },
    parts = {
        { "mote", rate = 7, box = { 218, 175, 1891, 815 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 55 },
        { "mote", rate = 1.5, box = { 200, 450, 1850, 950 }, size = 10, rgb = { 0.5, 1, 0.5 }, alpha = 0.45, wander = 26, rise = 12 },
        { "bird", rate = 0.3, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.04, 0.03, 0.05 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.scholomance = {
    kind = "scene", wide = true, size = 960, base = "art_schW_base", glow = { 0.7, 0.9, 0.55, 0.06 },
    flips = {
        { "art_schW_clouds", depth = "back", loop = 24, alpha = 0.6 },
        { "art_schW_water", loop = 5, alpha = 0.75 },
        { "art_schW_mist", depth = "front", loop = 18, alpha = 0.8 },
    },
    lights = {
        { 1219, 349, size = 70, rgb = { 0.5, 1, 0.35 }, alpha = 0.6, period = 2.6 },
        { 1265, 262, size = 70, rgb = { 0.5, 1, 0.35 }, alpha = 0.6, period = 2.9 },
        { 1309, 364, size = 70, rgb = { 0.5, 1, 0.35 }, alpha = 0.6, period = 3.2 },
        { 1135, 356, size = 70, rgb = { 0.5, 1, 0.35 }, alpha = 0.6, period = 3.5 },
        { 902, 655, size = 70, rgb = { 0.5, 1, 0.35 }, alpha = 0.6, period = 3.8 },
        { 1455, 509, size = 70, rgb = { 0.5, 1, 0.35 }, alpha = 0.6, period = 4.1 },
        { 582, 662, size = 40, rgb = { 1, 0.85, 0.5 }, alpha = 0.5, flicker = true },
        { 630, 644, size = 40, rgb = { 1, 0.85, 0.5 }, alpha = 0.5, flicker = true },
        { 672, 627, size = 40, rgb = { 1, 0.85, 0.5 }, alpha = 0.5, flicker = true },
        { 716, 612, size = 40, rgb = { 1, 0.85, 0.5 }, alpha = 0.5, flicker = true },
        { 749, 601, size = 40, rgb = { 1, 0.85, 0.5 }, alpha = 0.5, flicker = true },
    },
    parts = {
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.04, 0.04, 0.03 }, alpha = 0.85 },
        { "mote", rate = 1.6, box = { 200, 350, 1850, 950 }, size = 10, rgb = { 0.6, 1, 0.5 }, alpha = 0.45, wander = 26, rise = 10 },
    },
    textShade = 0.72,
}
ns.ART.moltencore = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_mcW_base", glow = { 1, 0.45, 0.18, 0.08 },
    flips = {
        { "art_mcW_lava", loop = 3.5, alpha = 0.9 },
        { "art_mcW_falls", loop = 2, alpha = 0.9 },
    },
    lights = {
        { 1018, 582, size = 500, rgb = { 1, 0.6, 0.2 }, alpha = 0.4, period = 2.5 },
        { 1018, 582, size = 1200, rgb = { 1, 0.4, 0.12 }, alpha = 0.18, period = 3 },
        { 1018, 276, size = 180, rgb = { 1, 0.5, 0.15 }, alpha = 0.45, period = 2.2 },
    },
    parts = {
        { "mote", rate = 8, box = { 145, 291, 1891, 1018 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 55 },
        { "mote", rate = 1.5, box = { 250, 150, 1800, 650 }, size = 10, rgb = { 0.45, 0.4, 0.38 }, alpha = 0.45, wander = 30, rise = -12 },
    },
    textShade = 0.72,
}
ns.ART.onyxia = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_onyW_base", glow = { 1, 0.6, 0.35, 0.07 },
    flips = {
        { "art_onyW_smoke", depth = "back", loop = 16, alpha = 0.6 },
        { "art_onyW_lava", loop = 3.5, alpha = 0.85 },
    },
    lights = {
        { 1018, 509, size = 500, rgb = { 1, 0.8, 0.35 }, alpha = 0.3, period = 4 },
        { 1018, 262, size = 700, rgb = { 1, 0.4, 0.15 }, alpha = 0.2, period = 3 },
    },
    parts = {
        { "firefly", rate = 4, box = { 611, 524, 1600, 815 }, size = 10, rgb = { 1, 0.9, 0.5 }, alpha = 0.9, prefill = 10 },
        { "mote", rate = 3, box = { 291, 218, 1818, 873 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 35 },
    },
    textShade = 0.72,
}
ns.ART.bwl = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_bwlW_base", glow = { 1, 0.6, 0.5, 0.06 },
    flips = {
        { "art_bwlW_vats", loop = 2.2, alpha = 0.9 },
        { "art_bwlW_grates", loop = 3, alpha = 0.8 },
        { "art_bwlW_fumes", depth = "front", loop = 12, alpha = 0.6 },
    },
    lights = {
        { 1069, 225, size = 160, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 1055, 356, size = 120, rgb = { 1, 0.8, 0.45 }, alpha = 0.5, flicker = true },
        { 575, 196, size = 70, rgb = { 1, 0.55, 0.2 }, alpha = 0.6, flicker = true },
        { 1825, 196, size = 70, rgb = { 1, 0.55, 0.2 }, alpha = 0.6, flicker = true },
        { 1404, 218, size = 60, rgb = { 1, 0.55, 0.2 }, alpha = 0.5, flicker = true },
        { 480, 560, size = 110, rgb = { 0.5, 1, 0.35 }, alpha = 0.5, period = 2.4 },
        { 1033, 538, size = 110, rgb = { 0.5, 1, 0.35 }, alpha = 0.5, period = 2.7 },
        { 1404, 625, size = 110, rgb = { 0.5, 1, 0.35 }, alpha = 0.5, period = 2.2 },
        { 1615, 676, size = 90, rgb = { 0.5, 1, 0.35 }, alpha = 0.45, period = 3 },
        { 1193, 465, size = 500, rgb = { 1, 0.25, 0.15 }, alpha = 0.15, period = 4 },
    },
    parts = {
        { "wisp", rate = 1.4, box = { 436, 509, 1673, 698 }, size = 26, rgb = { 0.6, 1, 0.45 }, alpha = 0.4, wander = 18, rise = 28 },
        { "wisp", rate = 0.8, box = { 509, 509, 1455, 655 }, size = 24, rgb = { 0.8, 0.5, 1 }, alpha = 0.35, wander = 18, rise = 26 },
        { "mote", rate = 2, box = { 1193, 655, 1309, 1024 }, size = 9, rgb = { 1, 0.5, 0.2 }, alpha = 0.9, wander = 10, rise = 30 },
    },
    textShade = 0.72,
}
ns.ART.zulgurub = {
    kind = "scene", wide = true, size = 960, base = "art_zgW_base", glow = { 1, 0.7, 0.6, 0.06 },
    flips = {
        { "art_zgW_falls", loop = 1.8, alpha = 0.9 },
        { "art_zgW_mist", depth = "front", loop = 16, alpha = 0.6 },
        { "art_zgW_flame_0", box = { 325, 724, 373, 774 }, loop = 1.1, alpha = 1, blend = true },
        { "art_zgW_flame_1", box = { 594, 701, 642, 751 }, loop = 1.23, alpha = 1, blend = true },
    },
    lights = {
        { 349, 749, size = 150, rgb = { 1, 0.35, 0.15 }, alpha = 0.7, flicker = true },
        { 618, 726, size = 150, rgb = { 1, 0.35, 0.15 }, alpha = 0.7, flicker = true },
        { 899, 415, size = 90, rgb = { 1, 0.35, 0.15 }, alpha = 0.6, flicker = true },
        { 972, 415, size = 90, rgb = { 1, 0.35, 0.15 }, alpha = 0.6, flicker = true },
        { 1204, 647, size = 90, rgb = { 1, 0.35, 0.15 }, alpha = 0.6, flicker = true },
        { 1316, 640, size = 90, rgb = { 1, 0.35, 0.15 }, alpha = 0.6, flicker = true },
        { 1585, 647, size = 90, rgb = { 1, 0.35, 0.15 }, alpha = 0.6, flicker = true },
        { 887, 233, size = 200, rgb = { 1, 0.3, 0.2 }, alpha = 0.45, period = 3 },
    },
    parts = {
        { "mote", rate = 1.5, box = { 343, 734, 355, 742 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 612, 711, 624, 719 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "leaf", rate = 1.2, box = { 150, 80, 1900, 380 }, size = 18, rgb = { 0.45, 0.7, 0.3 }, alpha = 0.85, floor = 980, wind = 10, fall = 24 },
        { "bird", rate = 0.3, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.08, 0.05, 0.05 }, alpha = 0.85 },
        { "mote", rate = 2, box = { 1135, 844, 1251, 865 }, size = 12, rgb = { 1, 1, 1 }, alpha = 0.5, wander = 20, rise = 28 },
    },
    textShade = 0.72,
}
ns.ART.ruinsaq = {
    kind = "scene", wide = true, size = 960, base = "art_raqW_base", glow = { 1, 0.82, 0.55, 0.06 },
    flips = {
        { "art_raqW_storm", depth = "back", loop = 16, alpha = 0.6 },
        { "art_raqW_sand", depth = "front", loop = 10, alpha = 0.65 },
    },
    lights = {
        { 663, 151, size = 420, rgb = { 1, 0.9, 0.6 }, alpha = 0.4, period = 6 },
        { 1100, 407, size = 260, rgb = { 1, 0.75, 0.35 }, alpha = 0.3, period = 4 },
    },
    parts = {
        { "mote", rate = 2.6, box = { 150, 300, 1900, 980 }, size = 11, rgb = { 1, 0.85, 0.6 }, alpha = 0.5, wander = 55, rise = 3 },
        { "bird", rate = 0.3, box = { 300, 60, 1750, 300 }, size = 28, rgb = { 0.12, 0.08, 0.05 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.templeaq = {
    grand = 0.7, arrival = { 1025, 582, size = 1100, rgb = { 1, 0.7, 0.25 }, alpha = 0.6 },
    kind = "scene", wide = true, size = 960, base = "art_taqW_base", glow = { 1, 0.72, 0.42, 0.06 },
    flips = {
        { "art_taqW_storm", depth = "back", loop = 16, alpha = 0.55 },
        { "art_taqW_sand", depth = "front", loop = 10, alpha = 0.6 },
    },
    lights = {
        { 1025, 618, size = 240, rgb = { 1, 0.75, 0.3 }, alpha = 0.5, period = 3.5 },
        { 1025, 356, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 2.3 },
        { 1018, 262, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 2.5 },
        { 673, 538, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 2.6999999999999997 },
        { 473, 429, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 2.9 },
        { 215, 545, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 3.0999999999999996 },
        { 218, 727, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 3.3 },
        { 1367, 538, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 3.5 },
        { 1520, 385, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 3.7 },
        { 1539, 545, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 3.9 },
        { 1455, 655, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 4.1 },
        { 465, 531, size = 75, rgb = { 1, 0.62, 0.15 }, alpha = 0.6, period = 4.3 },
    },
    parts = {
        { "mote", rate = 2.6, box = { 250, 300, 1800, 950 }, size = 11, rgb = { 1, 0.85, 0.6 }, alpha = 0.5, wander = 55, rise = 3 },
        { "mote", rate = 3, box = { 200, 200, 1850, 900 }, size = 8, rgb = { 0.12, 0.08, 0.05 }, alpha = 0.8, wander = 60, rise = 0 },
    },
    textShade = 0.72,
}
ns.ART.naxxramas = {
    indoor = true,
    grand = 0.7, arrival = { 1047, 815, size = 1000, rgb = { 0.45, 1, 0.45 }, alpha = 0.6 },
    kind = "scene", wide = true, size = 960, base = "art_naxW_base", glow = { 0.55, 0.9, 0.7, 0.07 },
    flips = {
        { "art_naxW_runes", loop = 4, alpha = 0.95 },
        { "art_naxW_mist", depth = "front", loop = 18, alpha = 0.8 },
    },
    lights = {
        { 1047, 822, size = 450, rgb = { 0.45, 1, 0.45 }, alpha = 0.3, period = 3.5 },
        { 1222, 422, size = 220, rgb = { 0.7, 0.85, 1 }, alpha = 0.3, period = 6 },
        { 669, 233, size = 90, rgb = { 0.45, 1, 0.45 }, alpha = 0.65, flicker = true },
        { 938, 480, size = 90, rgb = { 0.45, 1, 0.45 }, alpha = 0.65, flicker = true },
        { 851, 480, size = 90, rgb = { 0.45, 1, 0.45 }, alpha = 0.65, flicker = true },
        { 1265, 480, size = 90, rgb = { 0.45, 1, 0.45 }, alpha = 0.65, flicker = true },
        { 640, 218, size = 60, rgb = { 0.45, 1, 0.45 }, alpha = 0.5, flicker = true },
        { 698, 218, size = 60, rgb = { 0.45, 1, 0.45 }, alpha = 0.5, flicker = true },
    },
    parts = {
        { "mote", rate = 3, box = { 684, 742, 1425, 931 }, size = 10, rgb = { 0.45, 1, 0.45 }, alpha = 0.85, wander = 14, rise = 26 },
        { "mote", rate = 1, box = { 250, 200, 1800, 900 }, size = 9, rgb = { 0.7, 0.9, 0.8 }, alpha = 0.35, wander = 30, rise = 4 },
    },
    textShade = 0.72,
}
ns.ART.hallofthanes = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_hotW_base", glow = { 1, 0.82, 0.55, 0.06 },
    flips = {
        { "art_hotW_pool", loop = 5, alpha = 0.8 },
    },
    lights = {
        { 266, 422, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1808, 422, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 630, 495, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1425, 495, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 780, 545, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1258, 545, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 927, 596, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1120, 596, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 701, 163, size = 70, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 1617, 163, size = 70, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 873, 364, size = 70, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 1159, 364, size = 70, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 1023, 509, size = 300, rgb = { 1, 0.75, 0.4 }, alpha = 0.2, period = 5 },
    },
    parts = {
        { "mote", rate = 1.5, box = { 260, 402, 272, 410 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 1802, 402, 1814, 410 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 624, 475, 636, 483 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 1419, 475, 1431, 483 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.2, box = { 300, 150, 1750, 900 }, size = 9, rgb = { 1, 0.85, 0.6 }, alpha = 0.35, wander = 30, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.lordaeron = {
    kind = "scene", wide = true, size = 960, base = "art_rolW_base", glow = { 0.85, 0.9, 0.85, 0.05 },
    flips = {
        { "art_rolW_shafts", depth = "back", loop = 10, alpha = 0.5 },
        { "art_rolW_fog", depth = "front", loop = 18, alpha = 0.75 },
    },
    lights = {
        { 1025, 553, size = 160, rgb = { 1, 0.85, 0.5 }, alpha = 0.3, period = 5 },
    },
    parts = {
        { "mote", rate = 1.4, box = { 300, 150, 1750, 900 }, size = 9, rgb = { 0.9, 0.92, 0.95 }, alpha = 0.4, wander = 30, rise = 2 },
        { "bird", rate = 0.3, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.04, 0.04, 0.04 }, alpha = 0.85 },
        { "leaf", rate = 0.8, box = { 150, 60, 1900, 400 }, size = 14, rgb = { 0.45, 0.55, 0.3 }, alpha = 0.8, floor = 980, wind = 14, fall = 20 },
    },
    textShade = 0.72,
}
ns.ART.excavation = {
    kind = "scene", wide = true, size = 960, base = "art_excW_base", glow = { 0.8, 0.87, 0.9, 0.05 },
    flips = {
        { "art_excW_rain", depth = "front", loop = 1, alpha = 0.5, wx = "rain", wxBase = 0.35 },
        { "art_excW_mist", depth = "front", loop = 18, alpha = 0.65 },
    },
    lights = {
        { 310, 381, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.55, flicker = true },
        { 679, 390, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.55, flicker = true },
        { 1815, 560, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.55, flicker = true },
        { 1513, 371, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.55, flicker = true },
        { 1840, 361, size = 60, rgb = { 1, 0.8, 0.4 }, alpha = 0.55, flicker = true },
    },
    parts = {
        { "bird", rate = 0.2, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.06, 0.06, 0.06 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.drowned = {
    kind = "scene", wide = true, size = 960, base = "art_drcW_base", glow = { 0.85, 0.97, 0.95, 0.05 },
    flips = {
        { "art_drcW_shafts", depth = "back", loop = 9, alpha = 0.5 },
        { "art_drcW_falls", loop = 1.6, alpha = 0.9 },
        { "art_drcW_sea", loop = 4, alpha = 0.85 },
    },
    lights = {
        { 611, 175, size = 500, rgb = { 1, 0.92, 0.7 }, alpha = 0.25, period = 6 },
    },
    parts = {
        { "bird", rate = 0.4, box = { 300, 100, 1750, 380 }, size = 22, rgb = { 0.95, 0.95, 0.95 }, alpha = 0.8 },
        { "mote", rate = 3, box = { 655, 815, 1673, 931 }, size = 13, rgb = { 1, 1, 1 }, alpha = 0.5, wander = 30, rise = 35 },
    },
    textShade = 0.72,
}
ns.ART.kroldok = {
    kind = "scene", wide = true, size = 960, base = "art_krdW_base", glow = { 1, 0.88, 0.7, 0.05 },
    flips = {
        { "art_krdW_river", loop = 2.4, alpha = 0.85 },
    },
    lights = {
        { 1167, 735, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 1455, 604, size = 140, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 436, 880, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.55, flicker = true },
        { 1658, 793, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.55, flicker = true },
        { 822, 429, size = 80, rgb = { 1, 0.6, 0.2 }, alpha = 0.5, flicker = true },
    },
    parts = {
        { "mote", rate = 2, box = { 1152, 713, 1181, 727 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 45 },
        { "mote", rate = 2, box = { 1440, 582, 1469, 596 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 45 },
        { "mote", rate = 1.4, box = { 762, 228, 774, 237 }, size = 34, rgb = { 0.3, 0.3, 0.3 }, alpha = 0.5, wander = 12, rise = 32 },
        { "mote", rate = 1.4, box = { 1129, 185, 1140, 193 }, size = 34, rgb = { 0.3, 0.3, 0.3 }, alpha = 0.5, wander = 12, rise = 32 },
        { "mote", rate = 1.4, box = { 1373, 236, 1385, 244 }, size = 30, rgb = { 0.3, 0.3, 0.3 }, alpha = 0.45, wander = 12, rise = 30 },
        { "mote", rate = 1.4, box = { 1667, 752, 1679, 761 }, size = 26, rgb = { 0.4, 0.4, 0.4 }, alpha = 0.35, wander = 12, rise = 28 },
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.12, 0.1, 0.1 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.alcaz = {
    kind = "scene", wide = true, size = 960, base = "art_alcW_base", glow = { 0.75, 0.82, 0.9, 0.06 },
    flips = {
        { "art_alcW_rain", depth = "front", loop = 1, alpha = 0.5, wx = "rain", wxBase = 0.45 },
        { "art_alcW_sea", loop = 4, alpha = 0.8 },
        { "art_alcW_surf", loop = 2, alpha = 0.6 },
    },
    lights = {
        { 902, 509, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 938, 560, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 1316, 531, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 1469, 545, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 301, 650, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 364, 650, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
        { 647, 604, size = 50, rgb = { 1, 0.8, 0.45 }, alpha = 0.55, flicker = true },
    },
    parts = {
        { "mote", rate = 3, box = { 1309, 655, 1745, 756 }, size = 14, rgb = { 1, 1, 1 }, alpha = 0.55, wander = 30, rise = 40 },
        { "bird", rate = 0.2, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.06, 0.06, 0.06 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.blackmaw = {
    kind = "scene", wide = true, size = 960, base = "art_bmhW_base", glow = { 1, 0.75, 0.5, 0.06 },
    flips = {
        { "art_bmhW_flame_0", box = { 1033, 729, 1081, 777 }, loop = 1.1, alpha = 1, blend = true },
        { "art_bmhW_flame_1", box = { 1202, 733, 1250, 781 }, loop = 1.23, alpha = 1, blend = true },
    },
    lights = {
        { 1057, 753, size = 140, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 1226, 757, size = 140, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 497, 873, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1476, 873, size = 90, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1076, 611, size = 320, rgb = { 1, 0.6, 0.3 }, alpha = 0.3, period = 3 },
    },
    parts = {
        { "mote", rate = 1.5, box = { 1051, 739, 1063, 747 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1.5, box = { 1220, 743, 1232, 751 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 45 },
        { "mote", rate = 1, box = { 489, 851, 506, 861 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 35 },
        { "mote", rate = 1, box = { 1468, 851, 1485, 861 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 12, rise = 35 },
        { "leaf", rate = 2.2, box = { 100, 40, 1900, 500 }, size = 20, rgb = { 0.9, 0.4, 0.15 }, alpha = 0.9, floor = 980, wind = 14, fall = 24 },
    },
    textShade = 0.72,
}
ns.ART.shapers = {
    grand = 0.6, arrival = { 1302, 204, size = 1000, rgb = { 0.55, 0.85, 1 }, alpha = 0.5 },
    kind = "scene", wide = true, size = 960, base = "art_shpW_base", glow = { 0.85, 0.95, 1, 0.05 },
    flips = {
        { "art_shpW_runes", loop = 4, alpha = 0.9 },
        { "art_shpW_steam", depth = "front", loop = 16, alpha = 0.6 },
    },
    lights = {
        { 1302, 204, size = 260, rgb = { 0.55, 0.85, 1 }, alpha = 0.35, period = 4 },
        { 436, 145, size = 700, rgb = { 1, 0.92, 0.7 }, alpha = 0.15, period = 7 },
    },
    parts = {
        { "firefly", rate = 1.4, box = { 218, 145, 1818, 945 }, size = 12, rgb = { 0.6, 0.85, 1 }, alpha = 0.6 },
        { "leaf", rate = 1, box = { 100, 60, 1900, 400 }, size = 18, rgb = { 0.45, 0.7, 0.3 }, alpha = 0.85, floor = 980, wind = 10, fall = 22 },
        { "bird", rate = 0.3, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.1, 0.1, 0.06 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.barrow = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_barW_base", glow = { 0.6, 0.9, 1, 0.07 },
    flips = {
        { "art_barW_shafts", depth = "back", loop = 10, alpha = 0.55 },
        { "art_barW_water", loop = 5, alpha = 0.8 },
    },
    lights = {
        { 545, 756, size = 70, rgb = { 0.5, 0.95, 1 }, alpha = 0.6, period = 2.4 },
        { 1545, 764, size = 70, rgb = { 0.5, 0.95, 1 }, alpha = 0.6, period = 2.6999999999999997 },
        { 1396, 887, size = 70, rgb = { 0.5, 0.95, 1 }, alpha = 0.6, period = 3.0 },
        { 1025, 87, size = 70, rgb = { 0.5, 0.95, 1 }, alpha = 0.6, period = 3.3 },
    },
    parts = {
        { "firefly", rate = 3, box = { 200, 150, 1850, 900 }, size = 14, rgb = { 0.5, 0.95, 1 }, alpha = 0.85, prefill = 10 },
        { "wisp", rate = 0.8, box = { 655, 611, 1382, 815 }, size = 28, rgb = { 0.5, 0.95, 1 }, alpha = 0.35, wander = 24, rise = 10 },
    },
    textShade = 0.72,
}
ns.ART.allitown = {
    kind = "scene", wide = true, size = 960, base = "art_atW_base", glow = { 1, 0.88, 0.65, 0.05 },
    flips = {
        { "art_atW_haze", depth = "back", loop = 18, alpha = 0.45 },
    },
    lights = {
        { 420, 680, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 300, 728, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 592, 280, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 1700, 660, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 1830, 700, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 860, 260, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 1100, 330, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.5, flicker = true },
        { 680, 632, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.6, flicker = true },
        { 1508, 652, size = 70, rgb = { 1, 0.75, 0.4 }, alpha = 0.6, flicker = true },
        { 880, 40, size = 900, rgb = { 1, 0.85, 0.55 }, alpha = 0.12, period = 8 },
    },
    parts = {
        { "mote", rate = 1.4, box = { 174, 364, 186, 372 }, size = 28, rgb = { 0.75, 0.75, 0.78 }, alpha = 0.35, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 662, 156, 674, 164 }, size = 24, rgb = { 0.75, 0.75, 0.78 }, alpha = 0.35, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 246, 228, 258, 236 }, size = 24, rgb = { 0.75, 0.75, 0.78 }, alpha = 0.35, wander = 12, rise = 28 },
        { "mote", rate = 1.4, box = { 1934, 296, 1946, 304 }, size = 26, rgb = { 0.75, 0.75, 0.78 }, alpha = 0.35, wander = 12, rise = 28 },
        { "bird", rate = 0.35, box = { 300, 100, 1750, 380 }, size = 26, rgb = { 0.12, 0.1, 0.1 }, alpha = 0.85 },
        { "leaf", rate = 1, box = { 100, 40, 1900, 400 }, size = 16, rgb = { 0.5, 0.65, 0.3 }, alpha = 0.85, floor = 980, wind = 12, fall = 22 },
        { "firefly", rate = 1.2, box = { 200, 550, 1850, 950 }, size = 18, rgb = { 1, 0.9, 0.5 }, alpha = 0.8, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.72,
}
ns.ART.hordetown = {
    kind = "scene", wide = true, size = 960, base = "art_htW_base", glow = { 1, 0.65, 0.45, 0.06 },
    flips = {
        { "art_htW_flame_0", box = { 1000, 540, 1104, 690 }, loop = 1.2, alpha = 1, blend = true },
    },
    lights = {
        { 1052, 640, size = 280, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1184, 453, size = 150, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 530, 871, size = 80, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1122, 849, size = 80, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 1382, 559, size = 80, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
        { 651, 475, size = 80, rgb = { 1, 0.6, 0.2 }, alpha = 0.6, flicker = true },
    },
    parts = {
        { "mote", rate = 4, box = { 1040, 560, 1064, 580 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 14, rise = 55 },
        { "mote", rate = 1.4, box = { 1170, 383, 1182, 391 }, size = 30, rgb = { 0.4, 0.38, 0.38 }, alpha = 0.45, wander = 12, rise = 30 },
        { "mote", rate = 1.6, box = { 150, 450, 1900, 980 }, size = 12, rgb = { 1, 0.7, 0.45 }, alpha = 0.4, wander = 45, rise = 3 },
        { "bird", rate = 0.3, box = { 300, 60, 1750, 300 }, size = 28, rgb = { 0.1, 0.06, 0.05 }, alpha = 0.85 },
    },
    textShade = 0.72,
}
ns.ART.nelftown = {
    nightArt = true,
    kind = "scene", wide = true, size = 960, base = "art_ntW_base", glow = { 0.65, 0.7, 1, 0.07 },
    flips = {
        { "art_ntW_well", loop = 5, alpha = 0.85 },
        { "art_ntW_mist", depth = "front", loop = 18, alpha = 0.6 },
    },
    lights = {
        { 200, 270, size = 90, rgb = { 0.6, 0.85, 1 }, alpha = 0.6, period = 2.4 },
        { 486, 331, size = 90, rgb = { 0.6, 0.85, 1 }, alpha = 0.6, period = 2.6 },
        { 1502, 257, size = 90, rgb = { 0.6, 0.85, 1 }, alpha = 0.6, period = 2.8 },
        { 1918, 288, size = 90, rgb = { 0.6, 0.85, 1 }, alpha = 0.6, period = 3.0 },
        { 298, 891, size = 90, rgb = { 0.6, 0.85, 1 }, alpha = 0.6, period = 3.2 },
        { 1229, 802, size = 90, rgb = { 0.6, 0.85, 1 }, alpha = 0.6, period = 3.4 },
        { 551, 673, size = 90, rgb = { 0.6, 0.85, 1 }, alpha = 0.6, period = 3.6 },
        { 1460, 691, size = 90, rgb = { 0.6, 0.85, 1 }, alpha = 0.6, period = 3.8 },
        { 994, 719, size = 260, rgb = { 0.6, 0.85, 1 }, alpha = 0.5, period = 3.5 },
    },
    parts = {
        { "firefly", rate = 3, box = { 150, 100, 1900, 950 }, size = 16, rgb = { 0.6, 0.9, 1 }, alpha = 0.85, prefill = 10 },
        { "wisp", rate = 0.8, box = { 940, 680, 1050, 740 }, size = 30, rgb = { 0.6, 0.85, 1 }, alpha = 0.4, wander = 18, rise = 22 },
        { "leaf", rate = 0.8, box = { 100, 40, 1900, 400 }, size = 14, rgb = { 0.65, 0.5, 0.9 }, alpha = 0.8, floor = 980, wind = 8, fall = 20 },
    },
    textShade = 0.72,
}
ns.ART.allinn = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_aiW_base", glow = { 1, 0.8, 0.55, 0.06 },
    flips = {
        { "art_aiW_flame_0", box = { 570, 540, 700, 680 }, loop = 1.2, alpha = 1, blend = true },
    },
    lights = {
        { 604, 600, size = 260, rgb = { 1, 0.6, 0.2 }, alpha = 0.65, flicker = true },
        { 1200, 153, size = 170, rgb = { 1, 0.75, 0.4 }, alpha = 0.6, flicker = true },
        { 447, 821, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 928, 696, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 1430, 706, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 1942, 780, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 872, 508, size = 60, rgb = { 1, 0.75, 0.4 }, alpha = 0.55, flicker = true },
        { 1024, 500, size = 900, rgb = { 1, 0.7, 0.4 }, alpha = 0.12, period = 5 },
    },
    parts = {
        { "mote", rate = 2, box = { 595, 560, 615, 575 }, size = 9, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 40 },
        { "mote", rate = 1, box = { 300, 200, 1750, 900 }, size = 9, rgb = { 1, 0.85, 0.6 }, alpha = 0.35, wander = 30, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.hordeinn = {
    indoor = true,
    kind = "scene", wide = true, size = 960, base = "art_hiW_base", glow = { 1, 0.72, 0.48, 0.06 },
    flips = {
        { "art_hiW_shafts", depth = "back", loop = 10, alpha = 0.5 },
        { "art_hiW_flame_0", box = { 985, 680, 1130, 820 }, loop = 1.2, alpha = 1, blend = true },
    },
    lights = {
        { 1058, 760, size = 300, rgb = { 1, 0.6, 0.2 }, alpha = 0.7, flicker = true },
        { 1040, 80, size = 300, rgb = { 1, 0.9, 0.75 }, alpha = 0.25, period = 6 },
    },
    parts = {
        { "mote", rate = 3, box = { 1045, 700, 1070, 715 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 14, rise = 50 },
        { "mote", rate = 1.4, box = { 1054, 675, 1066, 683 }, size = 34, rgb = { 0.7, 0.68, 0.65 }, alpha = 0.35, wander = 12, rise = 30 },
        { "mote", rate = 1, box = { 300, 200, 1750, 900 }, size = 9, rgb = { 1, 0.8, 0.55 }, alpha = 0.35, wander = 30, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.caverns = {
    indoor = true,
    grand = 0.6, arrival = { 1100, 600, size = 1100, rgb = { 1, 0.85, 0.45 }, alpha = 0.55 },
    kind = "scene", wide = true, size = 960, base = "art_cotW_base", glow = { 1, 0.85, 0.55, 0.06 },
    flips = {
        { "art_cotW_sand", loop = 5, alpha = 0.85 },
    },
    lights = {
        { 1100, 940, size = 700, rgb = { 1, 0.85, 0.45 }, alpha = 0.35, period = 4 },
        { 606, 306, size = 120, rgb = { 1, 0.9, 0.6 }, alpha = 0.4, period = 3.2 },
        { 1505, 742, size = 120, rgb = { 1, 0.9, 0.6 }, alpha = 0.4, period = 3.6 },
    },
    parts = {
        { "mote", rate = 5, box = { 500, 300, 1600, 1000 }, size = 10, rgb = { 1, 0.88, 0.5 }, alpha = 0.8, prefill = 15, wander = 30, rise = 30 },
        { "firefly", rate = 1.5, box = { 300, 150, 1800, 900 }, size = 10, rgb = { 1, 0.9, 0.6 }, alpha = 0.7 },
    },
    textShade = 0.72,
}
ns.ART.hyjalsummit = {
    nightArt = true,
    grand = 0.6, arrival = { 1100, 300, size = 1100, rgb = { 0.7, 0.6, 1 }, alpha = 0.55 },
    kind = "scene", wide = true, size = 960, base = "art_hsW_base", glow = { 0.7, 0.65, 1, 0.07 },
    flips = {
        { "art_hsW_mist", depth = "front", loop = 18, alpha = 0.65 },
    },
    lights = {
        { 1395, 756, size = 240, rgb = { 0.5, 1, 0.9 }, alpha = 0.55, period = 3 },
        { 1004, 591, size = 70, rgb = { 0.7, 0.85, 1 }, alpha = 0.55, period = 2.6 },
        { 1722, 580, size = 70, rgb = { 0.7, 0.85, 1 }, alpha = 0.55, period = 2.9 },
        { 1100, 300, size = 700, rgb = { 0.7, 0.6, 1 }, alpha = 0.15, period = 5 },
    },
    parts = {
        { "wisp", rate = 1, box = { 1340, 700, 1450, 760 }, size = 30, rgb = { 0.5, 1, 0.9 }, alpha = 0.45, wander = 20, rise = 26 },
        { "firefly", rate = 2.5, box = { 150, 80, 1900, 900 }, size = 16, rgb = { 0.6, 1, 0.9 }, alpha = 0.85, prefill = 8 },
        { "leaf", rate = 1.2, box = { 100, 40, 1900, 400 }, size = 16, rgb = { 0.7, 0.5, 1 }, alpha = 0.8, floor = 980, wind = 8, fall = 20 },
    },
    textShade = 0.72,
}
ns.ART.badlands = {
    kind = "scene", wide = true, size = 960, base = "art_blW_base", glow = { 1, 0.55, 0.25, 0.06 },
    flips = { { "art_blW_dust", depth = "front", loop = 13, alpha = 0.75 } },
    lights = {
        { 1024, 230, size = 1000, rgb = { 1, 0.6, 0.3 }, alpha = 0.13, period = 7 },
        { 1418, 676, size = 90, rgb = { 1, 0.7, 0.3 }, alpha = 0.6, flicker = true },
    },
    parts = {
        { "bird", rate = 0.35, box = { 200, 90, 1850, 380 }, size = 30, rgb = { 0.12, 0.07, 0.05 }, alpha = 0.85 },
        { "mote", rate = 2, box = { 250, 520, 1800, 950 }, size = 12, rgb = { 1, 0.7, 0.45 }, alpha = 0.45, wander = 45, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.dark_portal = {
    kind = "scene", wide = true, size = 960, base = "art_dpW_base", glow = { 0.4, 1, 0.3, 0.07 },
    flips = {
        { "art_dpW_vortex", box = { 930, 326, 1124, 634 }, loop = 8, alpha = 1, blend = true },
        { "art_dpW_haze", depth = "front", loop = 15, alpha = 0.7 },
    },
    lights = {
        { 1026, 480, size = 620, rgb = { 0.4, 1, 0.3 }, alpha = 0.4, period = 3 },
        { 1026, 650, size = 300, rgb = { 0.45, 1, 0.3 }, alpha = 0.25, period = 2.2 },
        { 1024, 200, size = 1000, rgb = { 1, 0.4, 0.15 }, alpha = 0.12, period = 6 },
    },
    parts = {
        { "mote", rate = 4, prefill = 8, box = { 940, 340, 1110, 620 }, size = 14, rgb = { 0.5, 1, 0.35 }, alpha = 0.9, wander = 18, rise = 35 },
        { "mote", rate = 2.5, box = { 250, 150, 1800, 600 }, size = 10, rgb = { 0.45, 0.4, 0.38 }, alpha = 0.5, wander = 30, rise = -14 },
        { "mote", rate = 1.5, box = { 300, 650, 1750, 950 }, size = 10, rgb = { 1, 0.45, 0.15 }, alpha = 0.8, wander = 14, rise = 40 },
    },
    textShade = 0.72,
}
ns.ART.hinterlands = {
    kind = "scene", wide = true, size = 960, base = "art_hlW_base", glow = { 0.85, 1, 0.8, 0.05 },
    flips = {
        { "art_hlW_water", loop = 2.2, alpha = 0.9 },
        { "art_hlW_mist", depth = "front", loop = 20, alpha = 0.75 },
    },
    lights = {
        { 900, 260, size = 900, rgb = { 1, 0.9, 0.7 }, alpha = 0.12, period = 7 },
        { 1404, 276, size = 110, rgb = { 1, 0.55, 0.18 }, alpha = 0.7, flicker = true },
        { 1702, 269, size = 110, rgb = { 1, 0.55, 0.18 }, alpha = 0.7, flicker = true },
        { 1404, 531, size = 90, rgb = { 1, 0.55, 0.18 }, alpha = 0.6, flicker = true },
        { 945, 690, size = 220, rgb = { 0.85, 0.95, 1 }, alpha = 0.2, period = 3 },
    },
    parts = {
        { "mote", rate = 1.2, box = { 1395, 255, 1412, 262 }, size = 26, rgb = { 0.5, 0.48, 0.46 }, alpha = 0.35, wander = 10, rise = 26 },
        { "mote", rate = 1.2, box = { 1694, 248, 1710, 255 }, size = 26, rgb = { 0.5, 0.48, 0.46 }, alpha = 0.35, wander = 10, rise = 26 },
        { "mote", rate = 2, box = { 1390, 255, 1716, 265 }, size = 9, rgb = { 1, 0.6, 0.2 }, alpha = 0.9, wander = 6, rise = 45 },
        { "mote", rate = 2.5, box = { 900, 670, 990, 700 }, size = 12, rgb = { 0.9, 0.95, 1 }, alpha = 0.55, wander = 20, rise = 30 },
        { "bird", rate = 0.4, box = { 200, 90, 1850, 380 }, size = 30, rgb = { 0.12, 0.12, 0.12 }, alpha = 0.85 },
        { "firefly", rate = 1.2, box = { 250, 600, 1800, 950 }, size = 20, rgb = { 0.85, 1, 0.6 }, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.7,
}
ns.ART.redridge = {
    kind = "scene", wide = true, size = 960, base = "art_rrW_base", glow = { 1, 0.6, 0.3, 0.06 },
    flips = { { "art_rrW_water", loop = 5, alpha = 0.85 } },
    lights = {
        { 1024, 200, size = 900, rgb = { 1, 0.7, 0.4 }, alpha = 0.12, period = 7 },
        { 502, 647, size = 70, rgb = { 1, 0.75, 0.35 }, alpha = 0.6, flicker = true },
        { 589, 662, size = 70, rgb = { 1, 0.75, 0.35 }, alpha = 0.6, flicker = true },
        { 1236, 589, size = 70, rgb = { 1, 0.75, 0.35 }, alpha = 0.6, flicker = true },
        { 1250, 560, size = 300, rgb = { 1, 0.7, 0.35 }, alpha = 0.18, period = 4 },
    },
    parts = {
        { "mote", rate = 1.5, box = { 1120, 410, 1135, 420 }, size = 30, rgb = { 0.55, 0.5, 0.48 }, alpha = 0.35, wander = 10, rise = 28 },
        { "mote", rate = 1.5, box = { 1578, 418, 1593, 428 }, size = 30, rgb = { 0.55, 0.5, 0.48 }, alpha = 0.35, wander = 10, rise = 28 },
        { "leaf", rate = 1.8, box = { 150, 300, 1900, 600 }, floor = 950, size = 22, rgb = { 1, 0.55, 0.2 }, alpha = 0.9, wind = 18, fall = 30 },
        { "bird", rate = 0.3, box = { 200, 80, 1850, 360 }, size = 28, rgb = { 0.15, 0.1, 0.08 }, alpha = 0.85 },
        { "firefly", rate = 1.2, box = { 300, 600, 1800, 950 }, size = 22, rgb = { 1, 0.85, 0.45 }, night = true, dayRate = 0, dayAlpha = 0 },
    },
    textShade = 0.7,
}
ns.ART.durotar = {
    kind = "scene", wide = true, size = 960, base = "art_duW_base", glow = { 1, 0.5, 0.2, 0.07 },
    flips = {
        { "art_duW_dust", depth = "front", loop = 14, alpha = 0.75 },
        { "art_duW_flag", box = { 995, 236, 1190, 430 }, loop = 1.5, alpha = 1, blend = true },
    },
    lights = {
        { 1024, 190, size = 900, rgb = { 1, 0.75, 0.4 }, alpha = 0.14, period = 6 },
        { 1069, 712, size = 160, rgb = { 1, 0.5, 0.15 }, alpha = 0.7, flicker = true },
        { 1283, 737, size = 170, rgb = { 1, 0.5, 0.15 }, alpha = 0.7, flicker = true },
    },
    parts = {
        { "mote", rate = 3, box = { 1055, 690, 1085, 705 }, size = 11, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 8, rise = 60 },
        { "mote", rate = 3, box = { 1268, 712, 1298, 727 }, size = 11, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 8, rise = 60 },
        { "bird", rate = 0.35, box = { 200, 90, 1850, 380 }, size = 30, rgb = { 0.12, 0.08, 0.06 }, alpha = 0.85 },
        { "mote", rate = 1.5, box = { 250, 550, 1800, 950 }, size = 11, rgb = { 1, 0.75, 0.5 }, alpha = 0.4, wander = 40, rise = 3 },
    },
    textShade = 0.72,
}
ns.ART.ironforge = {
    arrival = { 1145, 640, size = 1100, rgb = { 1, 0.55, 0.15 }, alpha = 0.9 },
    kind = "scene", capital = true, wide = true, size = 960, base = "art_ifW_base", glow = { 1, 0.55, 0.2, 0.06 },
    flips = {
        { "art_ifW_heat", depth = "front", loop = 6, alpha = 0.7 },
        { "art_ifW_snow", depth = "front", loop = 3, alpha = 0.75 },
    },
    lights = {
        { 1145, 640, size = 420, rgb = { 1, 0.55, 0.18 }, alpha = 0.45, period = 2.4 },
        { 576, 751, size = 170, rgb = { 1, 0.5, 0.15 }, alpha = 0.75, flicker = true },
        { 867, 697, size = 140, rgb = { 1, 0.5, 0.15 }, alpha = 0.65, flicker = true },
        { 1217, 706, size = 140, rgb = { 1, 0.5, 0.15 }, alpha = 0.65, flicker = true },
        { 1085, 773, size = 170, rgb = { 1, 0.5, 0.15 }, alpha = 0.75, flicker = true },
        { 901, 565, size = 80, rgb = { 1, 0.5, 0.15 }, alpha = 0.55, flicker = true },
        { 1300, 556, size = 80, rgb = { 1, 0.5, 0.15 }, alpha = 0.55, flicker = true },
    },
    parts = {
        { "mote", rate = 3, prefill = 8, box = { 556, 725, 596, 740 }, size = 12, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 60 },
        { "mote", rate = 3, prefill = 8, box = { 1065, 748, 1105, 762 }, size = 12, rgb = { 1, 0.6, 0.2 }, alpha = 0.95, wander = 10, rise = 60 },
        { "mote", rate = 1.5, box = { 850, 675, 885, 688 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.9, wander = 8, rise = 50 },
        { "mote", rate = 1.5, box = { 1200, 684, 1235, 697 }, size = 10, rgb = { 1, 0.6, 0.2 }, alpha = 0.9, wander = 8, rise = 50 },
        { "snow", rate = 6, prefill = 30, box = { 150, 60, 1900, 950 }, size = 11, rgb = { 0.95, 0.97, 1 }, wind = 40, fall = 50 },
    },
    textShade = 0.72,
}
-- The Great Forge and The Black Anvil: bigger, heavier, slower swing, twice the sparks, and the banner shakes
ns.ART.forge_grand = {}
for k, v in pairs(ns.ART.forge) do ns.ART.forge_grand[k] = v end
ns.ART.forge_grand.size, ns.ART.forge_grand.cycle, ns.ART.forge_grand.sparks = 410, 2.4, 40
ns.ART.forge_grand.bloom, ns.ART.forge_grand.shock, ns.ART.forge_grand.shake = 230, 1.45, 4

-- Smithing and mining places that get their own look + the forge art.
-- { name, status, epithet, weather, kind ("forge" or "mine"), indoors }
for _, r in ipairs(ns.FORGE_PLACES) do
    local base = (r[5] == "forge") and ns.FORGE_LOOK or ns.MINE_LOOK
    local lk = { name = r[1], s = r[2], spin = 0 }
    for k, v in pairs(base) do lk[k] = v end
    local key = NormalizeZone(r[1])
    if not LOOKS[key] then EXTRA_ORDER[#EXTRA_ORDER + 1] = r[1] end
    LOOKS[key] = lk
    ZONE_LORE[key] = { r[3], r[4], r[6] == 1 }
end

-- Which looks use painted art instead of a line emblem
for artKey, names in pairs(ns.ART_ASSIGN) do
    for _, n in ipairs(names) do
        local lk = LOOKS[NormalizeZone(n)]
        local general = ns.ART[artKey] and ns.ART[artKey].kind == "scene" and not ns.ART[artKey].capital
        if lk and not (general and ns.CAPITALS and ns.CAPITALS[n]) then
            lk.art = artKey; lk.artTint = ns.ART_TINT and ns.ART_TINT[n]
        end
    end
end
-- city districts show their capital's painting (without the grand arrival) until they get their own
for d, cap in pairs(ns.DISTRICTS or {}) do
    local lk, cl = LOOKS[NormalizeZone(d)], LOOKS[NormalizeZone(cap)]
    if lk and cl and cl.art and not lk.art then
        lk.art, lk.artTint, lk.district = cl.art, cl.artTint, true
    end
end

local artBack = Tex(artMid, "BORDER", 1, "glow", "ADD")
local artMist = Tex(artMid, "BORDER", 2, nil, "ADD")
local artBase = Tex(artMid, "BORDER", 3, nil, "BLEND")
local artEyes = { Tex(artMid, "ARTWORK", 1, "glow", "ADD"), Tex(artMid, "ARTWORK", 1, "glow", "ADD") }
local artFire = Tex(artMid, "ARTWORK", 2, nil, "BLEND")      -- solid flames
local artFireGlow = Tex(artMid, "ARTWORK", 3, nil, "ADD")    -- the same flames, as light
local artShade = Tex(shadeHost, "ARTWORK", 4, "glow", "BLEND")  -- dark wash so text reads over the art
artShade:SetPoint("CENTER", artShade:GetParent(), "TOP", 0, -150)
local ART_TEX = { artBack, artMist, artBase, artEyes[1], artEyes[2], artFire, artFireGlow, artShade }

-- forge layers
local fgBase   = Tex(artMid, "BORDER", 3, nil, "BLEND")
local fgCoal   = Tex(artMid, "ARTWORK", 1, nil, "ADD")
local fgBar    = Tex(artMid, "ARTWORK", 1, nil, "ADD")
local fgHammer = Tex(artMid, "ARTWORK", 2, nil, "BLEND")
local fgRune   = Tex(artMid, "ARTWORK", 3, nil, "ADD")
local fgBloom  = Tex(artMid, "ARTWORK", 3, "glow", "ADD")
local fgShock  = Tex(artMid, "ARTWORK", 3, "ripple", "ADD")
local FORGE_TEX = { fgBase, fgCoal, fgBar, fgHammer, fgRune, fgBloom, fgShock }
local fgSparks = {}
for i = 1, 44 do
    local t = Tex(artMid, "ARTWORK", 3, "streak", "ADD")
    t:Hide()
    fgSparks[i] = { tex = t, alive = false }
end
-- arcane layers
local AC = { motes = {}, glints = {} }
AC.back    = Tex(artMid, "BORDER", 1, "glow", "ADD")
AC.base    = Tex(artMid, "BORDER", 3, nil, "BLEND")
AC.flow    = Tex(artMid, "ARTWORK", 1, nil, "ADD")
AC.flow2   = Tex(artMid, "ARTWORK", 1, nil, "ADD")
AC.runes   = Tex(artMid, "ARTWORK", 1, nil, "ADD")
AC.crystal = Tex(artMid, "ARTWORK", 2, nil, "ADD")
AC.chase   = Tex(artMid, "ARTWORK", 2, "glow", "ADD")
AC.list = { AC.back, AC.base, AC.flow, AC.flow2, AC.runes, AC.crystal, AC.chase }
for i = 1, 28 do
    local t = Tex(artMid, "ARTWORK", 3, "mote", "ADD"); t:Hide()
    AC.motes[i] = { tex = t, alive = false }
end
for i = 1, 8 do
    local t = Tex(artMid, "ARTWORK", 3, "spark", "ADD"); t:Hide()
    AC.glints[i] = t
end
AC.kick, AC.spawn, AC.glow = 0, 0, 0
-- karazhan layers
local KZ = { wglow = {} }
KZ.back   = Tex(artMid, "BORDER", 1, "glow", "ADD")
KZ.base   = Tex(artMid, "BORDER", 3, nil, "BLEND")
KZ.moon   = Tex(artMid, "BORDER", 4, nil, "ADD")
KZ.mist   = Tex(artMid, "ARTWORK", 1, nil, "ADD")
KZ.mist2  = Tex(artMid, "ARTWORK", 1, nil, "ADD")
KZ.win    = Tex(artMid, "ARTWORK", 2, nil, "ADD")
KZ.flash  = Tex(artMid, "ARTWORK", 2, nil, "ADD")
KZ.raven  = Tex(artMid, "ARTWORK", 4, nil, "BLEND")
KZ.raven2 = Tex(artMid, "ARTWORK", 5, nil, "BLEND")
KZ.list = { KZ.back, KZ.base, KZ.moon, KZ.mist, KZ.mist2, KZ.win, KZ.flash, KZ.raven, KZ.raven2 }
for i = 1, 10 do
    local t = Tex(artMid, "ARTWORK", 3, "glow", "ADD"); t:Hide()
    KZ.wglow[i] = t
end
for _, t in ipairs(KZ.list) do t:Hide() end
-- hourglass layers
local HG = { gems = {}, grains = {} }
HG.back    = Tex(artMid, "BORDER", 1, "glow", "ADD")
HG.base    = Tex(artMid, "BORDER", 3, nil, "BLEND")
HG.runes   = Tex(artMid, "ARTWORK", 1, nil, "ADD")
HG.sand    = Tex(artMid, "ARTWORK", 1, nil, "ADD")
HG.stream  = Tex(artMid, "ARTWORK", 2, nil, "ADD")
HG.stream2 = Tex(artMid, "ARTWORK", 2, nil, "ADD")
HG.pool    = Tex(artMid, "ARTWORK", 2, "glow", "ADD")
HG.chase   = Tex(artMid, "ARTWORK", 2, "glow", "ADD")
HG.list = { HG.back, HG.base, HG.runes, HG.sand, HG.stream, HG.stream2, HG.pool, HG.chase }
for i = 1, 6 do
    local t = Tex(artMid, "ARTWORK", 3, "glow", "ADD"); t:Hide()
    HG.gems[i] = t
end
for i = 1, 30 do
    local t = Tex(artMid, "ARTWORK", 3, "mote", "ADD"); t:Hide()
    HG.grains[i] = { tex = t, alive = false }
end
for _, t in ipairs(HG.list) do t:Hide() end
-- gadgetzan layers
local GZ = { wglow = {} }
GZ.back   = Tex(artMid, "BORDER", 1, "glow", "ADD")
GZ.base   = Tex(artMid, "BORDER", 3, nil, "BLEND")
GZ.rays   = Tex(artMid, "BORDER", 4, nil, "ADD")
GZ.rays2  = Tex(artMid, "BORDER", 4, nil, "ADD")
GZ.sun    = Tex(artMid, "BORDER", 4, "glow", "ADD")
GZ.sails  = Tex(artMid, "ARTWORK", 1, nil, "BLEND")
GZ.flag   = Tex(artMid, "ARTWORK", 1, nil, "BLEND")
GZ.flag2  = Tex(artMid, "ARTWORK", 2, nil, "BLEND")
GZ.smoke  = Tex(artMid, "ARTWORK", 1, nil, "BLEND")
GZ.smoke2 = Tex(artMid, "ARTWORK", 2, nil, "BLEND")
GZ.win    = Tex(artMid, "ARTWORK", 2, nil, "ADD")
GZ.sand   = Tex(artMid, "ARTWORK", 3, nil, "ADD")
GZ.sand2  = Tex(artMid, "ARTWORK", 3, nil, "ADD")
GZ.list = { GZ.back, GZ.base, GZ.rays, GZ.rays2, GZ.sun, GZ.sails, GZ.flag, GZ.flag2, GZ.smoke, GZ.smoke2, GZ.win, GZ.sand, GZ.sand2 }
for i = 1, 6 do
    local t = Tex(artMid, "ARTWORK", 2, "glow", "ADD"); t:Hide()
    GZ.wglow[i] = t
end
for _, t in ipairs(GZ.list) do t:Hide() end
-- general scene layers
local SC = { flips = {}, pool = {} }
SC.back = Tex(artMid, "BORDER", 1, "glow", "ADD")
SC.base = Tex(artMid, "BORDER", 3, nil, "BLEND")
SC.lit = Tex(artMid, "BORDER", 4, nil, "ADD"); SC.lit:Hide()   -- lightning lighting up the painting
SC.wx = { Tex(artMid, "ARTWORK", 4, nil, "ADD"), Tex(artMid, "ARTWORK", 4, nil, "ADD") }   -- real weather over the painting
SC.wx[1]:Hide(); SC.wx[2]:Hide()
for i = 1, 8 do
    SC.flips[i] = { Tex(artMid, "ARTWORK", math.min(i, 3), nil, "ADD"), Tex(artMid, "ARTWORK", math.min(i, 3), nil, "ADD") }
    SC.flips[i][1]:Hide(); SC.flips[i][2]:Hide()
end
for i = 1, 56 do
    local t = Tex(artMid, "ARTWORK", 4, "mote", "ADD"); t:Hide()
    SC.pool[i] = { tex = t, alive = false }
end
SC.lights = {}
SC.beamR = Tex(artMid, "ARTWORK", 3, nil, "ADD"); SC.beamL = Tex(artMid, "ARTWORK", 3, nil, "ADD")
SC.beamR:Hide(); SC.beamL:Hide()
SC.spin = Tex(artMid, "ARTWORK", 2, nil, "BLEND"); SC.spin:Hide()   -- something that turns: windmill sails
-- capital arrival: a burst of rays, a flash, and a flare at the city's heart
SC.burst  = Tex(artMid, "ARTWORK", 5, "rays", "ADD"); SC.burst:Hide()
SC.flare  = Tex(artMid, "ARTWORK", 5, "glow", "ADD"); SC.flare:Hide()
SC.arrive = Tex(artMid, "ARTWORK", 5, "glow", "ADD"); SC.arrive:Hide()
for i = 1, 14 do SC.lights[i] = Tex(artMid, "ARTWORK", 2, "glow", "ADD"); SC.lights[i]:Hide() end
SC.back:Hide(); SC.base:Hide()
for _, t in ipairs(AC.list) do t:Hide() end
for _, t in ipairs(ART_TEX) do t:Hide() end
for _, t in ipairs(FORGE_TEX) do t:Hide() end
local art = nil
-- ambient wings: the painting's own colours, blurred out across the banner behind it
local artWing = Tex(artMid, "BACKGROUND", 3, nil, "BLEND"); artWing:Hide()
-- back layer: wings and the soft glows behind each painting; front layer: everything that flies
for _, t in ipairs({ artWing, artBack, artMist, AC.back, KZ.back, HG.back, GZ.back, SC.back }) do t:SetParent(hostBack) end
for _, list in ipairs({ fgSparks, AC.motes, HG.grains, SC.pool }) do
    for _, p in ipairs(list) do p.tex:SetParent(hostFront) end
end
KZ.raven:SetParent(hostFront); KZ.raven2:SetParent(hostFront)
local forgeCycle, impT = -1, -100

local function ArtPoint(a, sx, sy)
    -- square art is a 1024x1024 source; wide art (a.wide) is 2048x1024
    local cw = a.cw or 1024
    local k = a.size / cw
    return (sx - cw / 2) * k, EMBLEM_Y + (512 - sy) * k
end

local function HideArt()
    art = nil
    artWing:Hide()
    for _, t in ipairs(ART_TEX) do t:Hide() end
    for _, t in ipairs(FORGE_TEX) do t:Hide() end
    for _, s in ipairs(fgSparks) do s.alive = false; s.tex:Hide() end
    for _, t in ipairs(AC.list) do t:Hide() end
    for _, m in ipairs(AC.motes) do m.alive = false; m.tex:Hide() end
    for _, t in ipairs(AC.glints) do t:Hide() end
    for _, t in ipairs(KZ.list) do t:Hide() end
    for _, t in ipairs(KZ.wglow) do t:Hide() end
    for _, t in ipairs(HG.list) do t:Hide() end
    for _, t in ipairs(HG.gems) do t:Hide() end
    for _, m in ipairs(HG.grains) do m.alive = false; m.tex:Hide() end
    for _, t in ipairs(GZ.list) do t:Hide() end
    for _, t in ipairs(GZ.wglow) do t:Hide() end
    SC.back:Hide(); SC.base:Hide(); SC.lit:Hide()
    for _, pair in ipairs(SC.flips) do pair[1]:Hide(); pair[2]:Hide() end
    SC.wx[1]:Hide(); SC.wx[2]:Hide()
    for _, p in ipairs(SC.pool) do p.alive = false; p.tex:Hide() end
    for _, l in ipairs(SC.lights) do l:Hide() end
    SC.beamR:Hide(); SC.beamL:Hide()
    SC.burst:Hide(); SC.flare:Hide(); SC.arrive:Hide(); SC.spin:Hide()
end

local function SetupArcane(a)
    local k = a.size / 1024
    for _, pair in ipairs({ { AC.base, a.base }, { AC.flow, a.flow }, { AC.flow2, a.flow }, { AC.runes, a.runes }, { AC.crystal, a.crystal } }) do
        pair[1]:SetTexture(MEDIA .. pair[2]); pair[1]:SetSize(a.size, a.size)
        pair[1]:SetPoint("CENTER", pair[1]:GetParent(), "TOP", 0, EMBLEM_Y)
    end
    AC.back:SetSize(a.size * 1.3, a.size * 1.3)
    AC.back:SetPoint("CENTER", AC.back:GetParent(), "TOP", ArtPoint(a, a.centre[1], a.centre[2]))
    AC.chase:SetSize(150 * k, 150 * k)
    for _, t in ipairs(AC.list) do t:SetVertexColor(1, 1, 1, 0); t:Show() end
    for i, t in ipairs(AC.glints) do
        local s = a.shards[i]
        if s then
            t:SetSize(56 * k, 56 * k)
            t:SetPoint("CENTER", t:GetParent(), "TOP", ArtPoint(a, s[1], s[2]))
            t:SetVertexColor(1, 0.9, 1, 0); t:Show()
        end
    end
    artShade:SetVertexColor(0, 0, 0, 0); artShade:Show()
    AC.kick, AC.spawn, AC.glow = 0, 0, 0
end

local function UpdateArcane(a, t, dt)
    local k = a.size / 1024
    local e = EaseOut((t - 0.15) / 1.4)
    local breathe = 0.5 + 0.5 * math.sin(t * PI2 / 2.4)
    local gr, gg, gb = a.glow[1], a.glow[2], a.glow[3]
    AC.base:SetVertexColor(1, 1, 1, 0.7 * e)
    AC.back:SetVertexColor(gr, gg, gb, (0.14 + 0.10 * breathe) * e)
    -- tendrils: 32-frame loop flowing inward, blended between neighbouring frames so it never steps
    local pos = (t * a.flowFrames / a.flowLoop) % a.flowFrames
    local f0 = math.floor(pos); local mix = pos - f0
    local f1 = (f0 + 1) % a.flowFrames
    local nc, nr = a.flowCols, a.flowRows
    local fa = 0.95 * EaseOut((t - 0.3) / 1.2)
    AC.flow:SetTexCoord((f0 % nc) / nc, (f0 % nc + 1) / nc, math.floor(f0 / nc) / nr, (math.floor(f0 / nc) + 1) / nr)
    AC.flow2:SetTexCoord((f1 % nc) / nc, (f1 % nc + 1) / nc, math.floor(f1 / nc) / nr, (math.floor(f1 / nc) + 1) / nr)
    AC.flow:SetVertexColor(1, 1, 1, fa * (1 - mix))
    AC.flow2:SetVertexColor(1, 1, 1, fa * mix)
    AC.runes:SetVertexColor(1, 1, 1, (0.25 + 0.25 * breathe) * e)
    -- a light circling the ring
    local cxp, cyp = ArtPoint(a, a.centre[1], a.centre[2])
    local ang = t * PI2 / 5
    AC.chase:SetPoint("CENTER", AC.chase:GetParent(), "TOP", cxp + math.cos(ang) * a.ringR * k, cyp + math.sin(ang) * a.ringR * k)
    AC.chase:SetVertexColor(gr, gg, gb, 0.8 * e)
    -- motes spiral in from the ring and are absorbed by the crystal
    AC.spawn = AC.spawn + dt * 9
    while AC.spawn >= 1 do
        AC.spawn = AC.spawn - 1
        for _, m in ipairs(AC.motes) do
            if not m.alive then
                m.alive, m.age, m.life = true, 0, 1.4 + math.random() * 0.8
                m.a, m.r0 = math.random() * PI2, (350 + math.random() * 50) * k
                m.tex:SetSize(28 * k, 28 * k); m.tex:Show()
                break
            end
        end
    end
    for _, m in ipairs(AC.motes) do
        if m.alive then
            m.age = m.age + dt
            local u = m.age / m.life
            if u >= 1 then
                m.alive = false; m.tex:Hide()
                AC.kick = math.min(1, AC.kick + 0.16)
            else
                local p = u ^ 1.6
                local r = m.r0 * (1 - p) + 144 * k * p
                local th = m.a + 1.3 * u
                m.tex:SetPoint("CENTER", m.tex:GetParent(), "TOP", cxp + math.cos(th) * r, cyp + math.sin(th) * r)
                -- fade in at the ring, brighten on the way in, melt into the crystal at the end
                local fade = math.min(1, u / 0.2) * math.min(1, (1 - u) / 0.15)
                m.tex:SetVertexColor(0.85, 0.7, 1, (0.35 + 0.65 * u) * fade * e)
            end
        end
    end
    AC.kick = AC.kick * (1 - math.min(1, dt * 1.2))
    -- the flare eases toward the absorbed energy instead of jumping
    AC.glow = AC.glow + (AC.kick - AC.glow) * math.min(1, dt * 4)
    AC.crystal:SetVertexColor(1, 1, 1, (0.12 + 0.18 * breathe + 0.45 * AC.glow) * e)
    for i, tg in ipairs(AC.glints) do
        if tg:IsShown() then
            local tw = (0.5 + 0.5 * math.sin(t * 2.2 + i * 1.7)) ^ 4
            tg:SetVertexColor(1, 0.9, 1, 0.9 * tw * e)
        end
    end
    artShade:SetSize(math.max(titleW + 220, 560), 230)
    artShade:SetVertexColor(0, 0, 0, a.textShade * EaseOut((t - 0.2) / 1.0))
end

-- a flipbook cell's texcoords
local function Cell(f, cols, rows)
    local c, r = f % cols, math.floor(f / cols)
    local iu, iv = 0.012 / cols, 0.012 / rows   -- inset so neighbouring frames never bleed in as thin lines
    return c / cols + iu, (c + 1) / cols - iu, r / rows + iv, (r + 1) / rows - iv
end

function KZ.Setup(a)
    local k = a.size / (a.cw or 1024)
    for _, pair in ipairs({ { KZ.base, a.base }, { KZ.flash, a.base }, { KZ.mist, a.mist }, { KZ.mist2, a.mist }, { KZ.moon, a.moon }, { KZ.win, a.windows } }) do
        pair[1]:SetTexture(MEDIA .. pair[2]); pair[1]:SetSize(a.size, a.ah or a.size)
        pair[1]:SetPoint("CENTER", pair[1]:GetParent(), "TOP", 0, EMBLEM_Y)
    end
    KZ.back:SetSize(a.moonR * 6 * k, a.moonR * 6 * k)
    KZ.back:SetPoint("CENTER", KZ.back:GetParent(), "TOP", ArtPoint(a, a.moonC[1], a.moonC[2]))
    KZ.raven:SetTexture(MEDIA .. a.raven); KZ.raven2:SetTexture(MEDIA .. a.raven)
    for _, t in ipairs(KZ.list) do t:SetVertexColor(1, 1, 1, 0); t:Show() end
    for i, t in ipairs(KZ.wglow) do
        local w = a.wins[i]
        if w then
            t:SetSize(46 * k, 46 * k)
            t:SetPoint("CENTER", t:GetParent(), "TOP", ArtPoint(a, w[1], w[2]))
            t:SetVertexColor(a.fel[1], a.fel[2], a.fel[3], 0); t:Show()
        end
    end
    artShade:SetVertexColor(0, 0, 0, 0); artShade:Show()
    KZ.bolt, KZ.lap0 = 3 + math.random() * 3, math.random() * PI2
end

function KZ.Update(a, t, dt)
    local e = EaseOut((t - 0.15) / 1.6)
    local breathe = 0.5 + 0.5 * math.sin(t * PI2 / 5)
    -- lightning: a double flash every few seconds, lighting the tower's silhouette
    if t > KZ.bolt + 1 then KZ.bolt = t + 5 + math.random() * 6 end
    local bt = t - KZ.bolt
    local fl = 0
    if bt > 0 then fl = math.exp(-bt * 12) + ((bt > 0.18) and 0.7 * math.exp(-(bt - 0.18) * 10) or 0) end
    KZ.base:SetVertexColor(1, 1, 1, 0.92 * e)
    KZ.flash:SetVertexColor(0.7, 0.8, 1, 0.45 * fl * e)
    KZ.moon:SetVertexColor(1, 1, 1, (0.45 + 0.2 * breathe + 0.35 * fl) * e)
    KZ.back:SetVertexColor(0.45, 0.55, 0.9, (0.10 + 0.06 * breathe + 0.2 * fl) * e)
    -- ghost mist: a long seamless loop, blended between neighbouring frames
    local pos = (t * a.mistFrames / a.mistLoop) % a.mistFrames
    local f0 = math.floor(pos); local mix = pos - f0
    local f1 = (f0 + 1) % a.mistFrames
    local ma = 0.75 * EaseOut((t - 0.2) / 1.5)
    KZ.mist:SetTexCoord(Cell(f0, a.mistCols, a.mistRows)); KZ.mist:SetVertexColor(1, 1, 1, ma * (1 - mix))
    KZ.mist2:SetTexCoord(Cell(f1, a.mistCols, a.mistRows)); KZ.mist2:SetVertexColor(1, 1, 1, ma * mix)
    -- the windows: candle flicker, and now and then the fel stirs and they all burn green
    local felP = math.max(0, math.sin(t * PI2 / 7 - 1.2)) ^ 6
    KZ.win:SetVertexColor(1, 1, 1, (0.55 + 0.45 * felP) * e)
    for i, g in ipairs(KZ.wglow) do
        if g:IsShown() then
            local fk = 0.5 + 0.22 * math.sin(t * 6.3 + i * 2.1) + 0.14 * math.sin(t * 11.7 + i * 0.7) + 0.08 * math.sin(t * 2.3 + i)
            g:SetVertexColor(a.fel[1], a.fel[2], a.fel[3], (0.35 * fk + 0.6 * felP) * e)
        end
    end
    -- the raven circles the tower, smaller and fainter on the far side of its loop
    local th = KZ.lap0 + t * PI2 / a.ravenLap
    local cx, cy = ArtPoint(a, a.moonC[1], a.moonC[2])
    local near = 0.5 - 0.5 * math.sin(th)
    local sc = 0.62 + 0.38 * near
    local face = -math.sin(th)                      -- moving left = facing left, as painted
    local sz = a.ravenSize * sc
    local wf = math.max(0.3, math.abs(face))        -- narrows as it banks round the ends of the loop
    -- flaps in bursts, gliding between them; frames are blended so the wingbeat is smooth
    local burst = (0.5 + 0.5 * math.cos(t * PI2 / 3.6)) ^ 2
    local fpos = 3.5 - 3.5 * burst * math.cos(t * PI2 * 2.4)
    local r0 = math.floor(fpos); local rm = fpos - r0
    local r1 = math.min(a.ravenFrames - 1, r0 + 1)
    local ra = 0.95 * (0.7 + 0.3 * near) * EaseOut((t - 0.6) / 1.2)
    local bob = math.sin(t * PI2 * 2.4) * 2 * sc * burst
    local lit = 0.75 + 0.25 * fl
    for idx, rt in ipairs({ KZ.raven, KZ.raven2 }) do
        local l, r, tp, bm = Cell(idx == 1 and r0 or r1, a.ravenCols, a.ravenRows)
        if face > 0 then rt:SetTexCoord(r, l, tp, bm) else rt:SetTexCoord(l, r, tp, bm) end
        rt:SetSize(sz * wf, sz)
        rt:ClearAllPoints()
        rt:SetPoint("CENTER", rt:GetParent(), "TOP", cx + math.cos(th) * a.ravenRX, cy + 8 + math.sin(th) * a.ravenRY + bob)
        rt:SetVertexColor(lit, lit, lit, idx == 1 and ra or ra * rm)
    end
    artShade:SetSize(math.max(titleW + 220, 560), 230)
    artShade:SetVertexColor(0, 0, 0, a.textShade * EaseOut((t - 0.2) / 1.0))
end

function HG.Setup(a)
    local k = a.size / 1024
    for _, pair in ipairs({ { HG.base, a.base }, { HG.sand, a.sand }, { HG.runes, a.runes } }) do
        pair[1]:SetTexture(MEDIA .. pair[2]); pair[1]:SetSize(a.size, a.size)
        pair[1]:SetPoint("CENTER", pair[1]:GetParent(), "TOP", 0, EMBLEM_Y)
    end
    local c = a.streamBox
    for _, st in ipairs({ HG.stream, HG.stream2 }) do
        st:SetTexture(MEDIA .. a.stream)
        st:SetSize((c[3] - c[1]) * k, (c[4] - c[2]) * k)
        st:SetPoint("CENTER", st:GetParent(), "TOP", ArtPoint(a, (c[1] + c[3]) / 2, (c[2] + c[4]) / 2))
    end
    HG.back:SetSize(a.size * 1.25, a.size * 1.25)
    HG.back:SetPoint("CENTER", HG.back:GetParent(), "TOP", 0, EMBLEM_Y)
    HG.chase:SetSize(130 * k, 130 * k)
    HG.pool:SetSize(150 * k, 70 * k)
    HG.pool:SetPoint("CENTER", HG.pool:GetParent(), "TOP", ArtPoint(a, a.neck[1], a.pileY))
    for _, t in ipairs(HG.list) do t:SetVertexColor(1, 1, 1, 0); t:Show() end
    for i, g in ipairs(HG.gems) do
        local p = a.gems[i]
        if p then
            g:SetSize(70 * k, 70 * k)
            g:SetPoint("CENTER", g:GetParent(), "TOP", ArtPoint(a, p[1], p[2]))
            g:SetVertexColor(1, 0.6, 0.15, 0); g:Show()
        end
    end
    for _, m in ipairs(HG.grains) do m.alive = false; m.tex:Hide() end
    artShade:SetVertexColor(0, 0, 0, 0); artShade:Show()
    HG.spawn, HG.drift = 0, 0
end

function HG.Update(a, t, dt)
    local k = a.size / 1024
    local e = EaseOut((t - 0.15) / 1.5)
    local breathe = 0.5 + 0.5 * math.sin(t * PI2 / 3)
    HG.base:SetVertexColor(1, 1, 1, 0.9 * e)
    HG.back:SetVertexColor(1, 0.65, 0.25, (0.10 + 0.06 * breathe) * e)
    HG.sand:SetVertexColor(1, 1, 1, (0.25 + 0.2 * breathe) * e)
    HG.runes:SetVertexColor(1, 1, 1, (0.3 + 0.3 * (0.5 + 0.5 * math.sin(t * PI2 / 4.5))) * e)
    HG.pool:SetVertexColor(1, 0.75, 0.3, (0.25 + 0.15 * math.sin(t * 9)) * e)
    -- the falling stream: a seamless loop, blended between neighbouring frames
    local pos = (t * a.streamFrames / a.streamLoop) % a.streamFrames
    local f0 = math.floor(pos); local mix = pos - f0
    local f1 = (f0 + 1) % a.streamFrames
    local sa = EaseOut((t - 0.3) / 0.8)
    HG.stream:SetTexCoord(Cell(f0, a.streamCols, a.streamRows)); HG.stream:SetVertexColor(1, 1, 1, sa * (1 - mix))
    HG.stream2:SetTexCoord(Cell(f1, a.streamCols, a.streamRows)); HG.stream2:SetVertexColor(1, 1, 1, sa * mix)
    -- light running round the clock ring, like a hand sweeping the hours
    local ang = math.pi / 2 - t * PI2 / 8
    HG.chase:SetPoint("CENTER", HG.chase:GetParent(), "TOP", (a.ringC[1] - 512) * k + math.cos(ang) * a.ringR * k, EMBLEM_Y + (512 - a.ringC[2]) * k + math.sin(ang) * a.ringR * k)
    HG.chase:SetVertexColor(1, 0.7, 0.3, 0.75 * e)
    -- the amber gems pulse one after another, top to bottom
    for i, g in ipairs(HG.gems) do
        if g:IsShown() then
            local p = (0.5 + 0.5 * math.sin(t * PI2 / 3 - i * 0.9)) ^ 3
            g:SetVertexColor(1, 0.6, 0.15, (0.15 + 0.55 * p) * e)
        end
    end
    -- grains: some fall through the neck onto the pile, some drift outward and fade like lost moments
    local nx, ny = ArtPoint(a, a.neck[1], a.neck[2])
    local _, py = ArtPoint(a, a.neck[1], a.pileY)
    local cx0, cy0 = 0, EMBLEM_Y
    HG.spawn = HG.spawn + dt * 10
    HG.drift = HG.drift + dt * 5
    for _, m in ipairs(HG.grains) do
        if not m.alive then
            if HG.spawn >= 1 then
                HG.spawn = HG.spawn - 1
                m.alive, m.kind, m.age = true, 1, 0
                m.x, m.y, m.vy = nx + (math.random() - 0.5) * 3 * k, ny, -20 * k
                m.tex:SetSize(10 * k, 10 * k); m.tex:Show()
            elseif HG.drift >= 1 then
                HG.drift = HG.drift - 1
                local ang2 = math.random() * PI2
                local r0 = (140 + math.random() * 120) * k
                m.alive, m.kind, m.age, m.life = true, 2, 0, 2.5 + math.random() * 2
                m.x, m.y = cx0 + math.cos(ang2) * r0, cy0 + math.sin(ang2) * r0
                m.vx, m.vy = math.cos(ang2) * 14 * k, math.sin(ang2) * 14 * k + 6 * k
                m.tex:SetSize(16 * k, 16 * k); m.tex:Show()
            end
        end
        if m.alive then
            m.age = m.age + dt
            local alpha
            if m.kind == 1 then
                m.vy = m.vy - 900 * k * dt
                m.y = m.y + m.vy * dt
                if m.y <= py then m.alive = false; m.tex:Hide() end
                alpha = math.min(1, m.age / 0.08)
            else
                local u = m.age / m.life
                if u >= 1 then m.alive = false; m.tex:Hide() end
                m.x, m.y = m.x + m.vx * dt, m.y + m.vy * dt
                alpha = 0.8 * math.min(1, u / 0.2) * math.min(1, (1 - u) / 0.35)
            end
            if m.alive then
                m.tex:SetPoint("CENTER", m.tex:GetParent(), "TOP", m.x, m.y)
                m.tex:SetVertexColor(1, 0.8, 0.4, alpha * e)
            end
        end
    end
    HG.spawn, HG.drift = math.min(HG.spawn, 2), math.min(HG.drift, 2)
    artShade:SetSize(math.max(titleW + 220, 560), 230)
    artShade:SetVertexColor(0, 0, 0, a.textShade * EaseOut((t - 0.2) / 1.0))
end

-- place a texture over a box of the 1024px source painting
local function PlaceBox(tex, a, b)
    local k = a.size / (a.cw or 1024)
    tex:SetSize((b[3] - b[1]) * k, (b[4] - b[2]) * k)
    tex:SetPoint("CENTER", tex:GetParent(), "TOP", ArtPoint(a, (b[1] + b[3]) / 2, (b[2] + b[4]) / 2))
end

-- two textures blended between neighbouring flipbook frames, so loops never step
local function Flip(t1, t2, a, t, frames, loop, alpha, overlay)
    local pos = (t * frames / loop) % frames
    local f0 = math.floor(pos); local mix = pos - f0
    t1:SetTexCoord(Cell(f0, 8, frames / 8)); t2:SetTexCoord(Cell((f0 + 1) % frames, 8, frames / 8))
    -- additive layers crossfade; painted (blended) layers keep the first frame solid and fade the next one over it
    t1:SetVertexColor(1, 1, 1, overlay and alpha or alpha * (1 - mix))
    t2:SetVertexColor(1, 1, 1, alpha * mix)
end

function GZ.Setup(a)
    local k = a.size / (a.cw or 1024)
    for _, pair in ipairs({ { GZ.base, a.base }, { GZ.rays, a.rays }, { GZ.rays2, a.rays }, { GZ.sand, a.sand }, { GZ.sand2, a.sand }, { GZ.win, a.windows } }) do
        pair[1]:SetTexture(MEDIA .. pair[2]); pair[1]:SetSize(a.size, a.ah or a.size)
        pair[1]:SetPoint("CENTER", pair[1]:GetParent(), "TOP", 0, EMBLEM_Y)
    end
    for _, ft in ipairs({ GZ.flag, GZ.flag2 }) do ft:SetTexture(MEDIA .. a.flag); PlaceBox(ft, a, a.flagBox) end
    for _, st in ipairs({ GZ.smoke, GZ.smoke2 }) do st:SetTexture(MEDIA .. a.smoke); PlaceBox(st, a, a.smokeBox) end
    GZ.sails:SetTexture(MEDIA .. a.sails)
    GZ.sails:SetSize(a.sailsSize * k, a.sailsSize * k)
    GZ.sails:SetPoint("CENTER", GZ.sails:GetParent(), "TOP", ArtPoint(a, a.hub[1], a.hub[2]))
    GZ.sun:SetSize(300 * k, 300 * k)
    GZ.sun:SetPoint("CENTER", GZ.sun:GetParent(), "TOP", ArtPoint(a, a.sunC[1], a.sunC[2]))
    GZ.back:SetSize(a.size * 1.2, (a.ah or a.size) * 1.0)
    GZ.back:SetPoint("CENTER", GZ.back:GetParent(), "TOP", ArtPoint(a, a.sunC[1], a.sunC[2]))
    for _, t in ipairs(GZ.list) do t:SetVertexColor(1, 1, 1, 0); t:Show() end
    for i, g in ipairs(GZ.wglow) do
        local w = a.wins[i]
        if w then
            g:SetSize(40 * k, 40 * k)
            g:SetPoint("CENTER", g:GetParent(), "TOP", ArtPoint(a, w[1], w[2]))
            g:SetVertexColor(1, 0.6, 0.2, 0); g:Show()
        end
    end
    artShade:SetVertexColor(0, 0, 0, 0); artShade:Show()
    GZ.spin = math.random() * PI2
end

function GZ.Update(a, t, dt)
    local e = EaseOut((t - 0.15) / 1.5)
    -- a sandstorm thickens the blowing sand, speeds the windmill and the flag, and swallows the town
    local storm = (mood.kind == "sand") and (0.5 + 0.5 * (mood.i or 1)) or 0
    local breathe = 0.5 + 0.5 * math.sin(t * PI2 / 4)
    local gr, gg, gb = SC.Grade(a)
    GZ.base:SetVertexColor(gr, gg, gb, 0.92 * e * (1 - 0.35 * storm))
    GZ.back:SetVertexColor(1, 0.6, 0.25, (0.10 + 0.05 * breathe) * e)
    GZ.sun:SetVertexColor(1, 0.85, 0.5, (0.30 + 0.15 * breathe) * e * (1 - 0.5 * storm))
    Flip(GZ.rays, GZ.rays2, a, t, 32, a.raysLoop, 0.8 * e * (1 - 0.6 * storm))
    Flip(GZ.sand, GZ.sand2, a, t * (1 + storm), 32, a.sandLoop, (0.55 + 0.45 * storm) * EaseOut((t - 0.3) / 1.2))
    Flip(GZ.flag, GZ.flag2, a, t * (1 + 0.6 * storm), 32, a.flagLoop, e, true)
    Flip(GZ.smoke, GZ.smoke2, a, t, 32, a.smokeLoop, 0.85 * e, true)
    -- the windmill turns steadily, faster in a gale
    GZ.spin = GZ.spin - dt * PI2 / a.spinTime * (1 + 1.5 * storm)
    GZ.sails:SetRotation(GZ.spin)
    GZ.sails:SetVertexColor(1, 1, 1, e * (1 - 0.35 * storm))
    -- lamplight in the windows
    local fk = 0.75 + 0.15 * math.sin(t * 5.1) + 0.1 * math.sin(t * 13.3)
    GZ.win:SetVertexColor(1, 1, 1, 0.6 * fk * e)
    for i, g in ipairs(GZ.wglow) do
        if g:IsShown() then
            local f = 0.5 + 0.25 * math.sin(t * 6.1 + i * 2.3) + 0.15 * math.sin(t * 10.7 + i)
            g:SetVertexColor(1, 0.6, 0.2, 0.45 * f * e)
        end
    end
    artShade:SetSize(math.max(titleW + 220, 560), 230)
    artShade:SetVertexColor(0, 0, 0, a.textShade * EaseOut((t - 0.2) / 1.0))
end

-- ===== general scenes: one engine for every landscape painting =====
-- a scene is a painting plus looping layers (flips) and particles (parts), all described as data
local SC_NIGHT = { night = 1, dusk = 0.5, dawn = 0.35, day = 0 }

local SPAWN = {}
function SPAWN.leaf(p, s, first)
    p.x = s.box[1] + math.random() * (s.box[3] - s.box[1])
    p.y = s.box[2] + math.random() * (s.box[4] - s.box[2])
    p.vx, p.vy = (s.wind or 12) * (0.6 + 0.8 * math.random()), (s.fall or 30) * (0.7 + 0.6 * math.random())
    p.life, p.sway, p.ph = 4 + math.random() * 3, 10 + math.random() * 14, math.random() * PI2
    p.spin, p.rot = (math.random() - 0.5) * 4, math.random() * PI2
end
function SPAWN.snow(p, s, first)
    local w = s.box[3] - s.box[1]
    p.x = s.box[1] - w * 0.25 + math.random() * w * 1.1
    p.y = first and (s.box[2] + math.random() * (s.box[4] - s.box[2])) or (s.box[2] - 10)
    local depth = 0.5 + math.random()
    p.vx, p.vy = (s.wind or 30) * depth, (s.fall or 60) * depth
    p.life, p.sway, p.ph = 99, 4 + math.random() * 6, math.random() * PI2
    p.scale = depth
end
function SPAWN.firefly(p, s, first)
    p.ax = s.box[1] + math.random() * (s.box[3] - s.box[1])
    p.ay = s.box[2] + math.random() * (s.box[4] - s.box[2])
    p.life, p.ph, p.f1, p.f2 = 3.5 + math.random() * 3, math.random() * PI2, 0.6 + math.random() * 0.8, 0.5 + math.random() * 0.7
    p.amp, p.rise = (s.wander or 18) * (0.6 + 0.8 * math.random()), s.rise or 6
end
SPAWN.wisp = SPAWN.firefly
SPAWN.mote = SPAWN.firefly
function SPAWN.bird(p, s, first)
    p.dir = (math.random() < 0.5) and 1 or -1
    p.x = (p.dir > 0) and s.box[1] or s.box[3]
    p.y = s.box[2] + math.random() * (s.box[4] - s.box[2])
    p.vx, p.life, p.ph = p.dir * (70 + math.random() * 35), 99, math.random() * PI2
    p.scale = 0.7 + math.random() * 0.5
end

local PART_TEX = { leaf = "leaf", snow = "mote", firefly = "mote", wisp = "glow", mote = "mote", bird = "art_kara_raven" }

local function SceneSpawn(s, first)
    for _, p in ipairs(SC.pool) do
        if not p.alive then
            p.alive, p.age, p.spec = true, 0, s
            SPAWN[s[1]](p, s, first)
            p.tex:SetTexture(MEDIA .. PART_TEX[s[1]])
            p.tex:SetBlendMode(s[1] == "bird" and "BLEND" or "ADD")
            p.tex:SetTexCoord(0, 1, 0, 1); p.tex:SetRotation(0)
            p.tex:Show()
            return
        end
    end
end

-- the painting itself reacts to the hour and the weather
SC.TIME_G  = { night = { 0.52, 0.60, 0.86 }, dusk = { 0.96, 0.74, 0.66 }, dawn = { 0.92, 0.82, 0.88 } }
SC.TIME_GN = { night = { 0.90, 0.92, 1.00 }, dusk = { 0.96, 0.88, 0.90 }, dawn = { 0.95, 0.90, 0.95 } }
SC.WX_G = { rain = { 0.80, 0.84, 0.92 }, storm = { 0.62, 0.66, 0.80 }, fog = { 0.84, 0.87, 0.92 }, sand = { 1.0, 0.80, 0.58 }, snow = { 0.97, 0.98, 1.0 } }
function SC.Grade(a)
    local r, g, b, lights = 1, 1, 1, 1
    if not a or a.indoor then return r, g, b, lights end
    local ph = mood.phase
    if not (ZoneTitleBannerDB and ZoneTitleBannerDB.noDayNight) then
        local tg = (a.nightArt and SC.TIME_GN or SC.TIME_G)[ph]
        if tg then r, g, b = tg[1], tg[2], tg[3] end
        if not a.nightArt then lights = 1 + (({ night = 0.8, dusk = 0.4, dawn = 0.25 })[ph or ""] or 0) end
    end
    local wg = mood.kind and SC.WX_G[mood.kind]
    if wg then
        local w = math.min(1, 0.45 + (mood.i or 0))
        r, g, b = r * (1 + (wg[1] - 1) * w), g * (1 + (wg[2] - 1) * w), b * (1 + (wg[3] - 1) * w)
        if mood.kind == "rain" or mood.kind == "storm" then lights = lights * 0.9 end
    end
    return r, g, b, lights
end

-- how much of a weather kind is falling right now (0 when it isn't); storms count as rain
function SC.WxAmt(k)
    local m = mood.kind
    if m == k or (k == "rain" and m == "storm") then return math.min(1, 0.5 + 0.6 * (mood.i or 0)) end
    return 0
end
SC.WX_LAYER = { rain = { "art_wx_rain", loop = 0.9, alpha = 0.5 }, storm = { "art_wx_rain", loop = 0.7, alpha = 0.7 }, sand = { "art_wx_sand", loop = 7, alpha = 0.75 } }
SC.WX_SNOW = { "snow", rate = 6, prefill = 30, size = 9, rgb = { 0.95, 0.97, 1 }, alpha = 0.9, wind = 35, fall = 60 }

function SC.Setup(a, tint, district)
    SC.grand = (a.capital or a.grand) and not district   -- the grand arrival only plays on entering the city itself
    SC.grandK = a.capital and 1 or (a.grand or 0)       -- big zones get a softer version of it
    SC.tint = tint
    SC.base:SetTexture(MEDIA .. a.base); SC.base:SetSize(a.size, a.ah or a.size)
    SC.base:SetPoint("CENTER", SC.base:GetParent(), "TOP", 0, EMBLEM_Y)
    SC.base:SetVertexColor(1, 1, 1, 0); SC.base:Show()
    SC.lit:SetTexture(MEDIA .. a.base); SC.lit:SetSize(a.size, a.ah or a.size)
    SC.lit:ClearAllPoints(); SC.lit:SetPoint("CENTER", SC.lit:GetParent(), "TOP", 0, EMBLEM_Y)
    SC.lit:SetVertexColor(1, 1, 1, 0); SC.lit:Show()
    SC.back:SetSize(a.size * 1.2, (a.ah or a.size) * 1.2)
    SC.back:SetPoint("CENTER", SC.back:GetParent(), "TOP", 0, EMBLEM_Y)
    SC.back:SetVertexColor(1, 1, 1, 0); SC.back:Show()
    for i, pair in ipairs(SC.flips) do
        local fl = a.flips and a.flips[i]
        for _, tx in ipairs(pair) do
            if fl then
                -- each layer can sit at its own depth: skies behind the painting, mist and fog in front of it
                tx:SetParent((fl.depth == "back" and hostBack) or (fl.depth == "front" and hostFront) or artMid)
                tx:SetTexture(MEDIA .. fl[1]); tx:SetBlendMode(fl.blend and "BLEND" or "ADD")
                tx:ClearAllPoints()
                if fl.box then
                    local k, b = a.size / (a.cw or 1024), fl.box
                    tx:SetSize((b[3] - b[1]) * k, (b[4] - b[2]) * k)
                    tx:SetPoint("CENTER", tx:GetParent(), "TOP", ArtPoint(a, (b[1] + b[3]) / 2, (b[2] + b[4]) / 2))
                else
                    tx:SetSize(a.size, a.ah or a.size); tx:SetPoint("CENTER", tx:GetParent(), "TOP", 0, EMBLEM_Y)
                end
                tx:SetVertexColor(1, 1, 1, 0); tx:Show()
            else
                tx:Hide()
            end
        end
    end
    if a.spin then
        local k = a.size / (a.cw or 1024)
        SC.spin:SetTexture(MEDIA .. a.spin.file)
        SC.spin:SetSize(a.spin.size * k, a.spin.size * k)
        SC.spin:ClearAllPoints(); SC.spin:SetPoint("CENTER", SC.spin:GetParent(), "TOP", ArtPoint(a, a.spin[1], a.spin[2]))
        SC.spin:SetVertexColor(1, 1, 1, 0); SC.spin:Show()
    else
        SC.spin:Hide()
    end
    if a.beam then
        SC.beamR:SetTexture(MEDIA .. a.beam.file); SC.beamL:SetTexture(MEDIA .. a.beam.file)
        SC.beamR:SetTexCoord(0, 1, 0, 1); SC.beamL:SetTexCoord(1, 0, 0, 1)
        SC.beamR:ClearAllPoints(); SC.beamL:ClearAllPoints()
        local bx, by = ArtPoint(a, a.beam[1], a.beam[2])
        SC.beamR:SetPoint("LEFT", SC.beamR:GetParent(), "TOP", bx, by); SC.beamL:SetPoint("RIGHT", SC.beamL:GetParent(), "TOP", bx, by)
        SC.beamR:Show(); SC.beamL:Show()
    else
        SC.beamR:Hide(); SC.beamL:Hide()
    end
    for _, p in ipairs(SC.pool) do p.alive = false; p.tex:Hide() end
    SC.acc = {}
    -- the real weather: rain, storms and sandstorms sweep over the painting, snow falls in front of it.
    -- A painting with its own layer for that weather (Wetlands rain) uses that instead.
    SC.parts = a.parts or {}
    SC.wxL = nil
    local wk = (not a.indoor) and mood.kind
    local own = false
    for _, fl in ipairs(a.flips or {}) do
        if fl.wx and wk and SC.WxAmt(fl.wx) > 0 then own = true end
    end
    if wk and SC.WX_LAYER[wk] and not own then
        SC.wxL = SC.WX_LAYER[wk]
        for _, tx in ipairs(SC.wx) do
            tx:SetParent(hostFront); tx:SetTexture(MEDIA .. SC.wxL[1]); tx:ClearAllPoints()
            tx:SetSize(a.size, a.ah or a.size); tx:SetPoint("CENTER", tx:GetParent(), "TOP", 0, EMBLEM_Y)
            tx:SetVertexColor(1, 1, 1, 0); tx:Show()
        end
    else
        SC.wx[1]:Hide(); SC.wx[2]:Hide()
    end
    if wk == "snow" then
        local w = a.cw or 1024
        SC.wxSnow = SC.wxSnow or {}
        for kk, v in pairs(SC.WX_SNOW) do SC.wxSnow[kk] = v end
        SC.wxSnow.box = { w * 0.07, 60, w * 0.93, 900 }
        SC.wxSnow.rate = SC.WX_SNOW.rate * (0.5 + (mood.i or 0))
        SC.parts = {}
        for _, s in ipairs(a.parts or {}) do SC.parts[#SC.parts + 1] = s end
        SC.parts[#SC.parts + 1] = SC.wxSnow
    end
    for i, l in ipairs(SC.lights) do
        local d = a.lights and a.lights[i]
        if d then
            local k = a.size / (a.cw or 1024)
            l:SetSize(d.size * k, d.size * k)
            l:SetPoint("CENTER", l:GetParent(), "TOP", ArtPoint(a, d[1], d[2]))
            l:SetVertexColor(1, 1, 1, 0); l:Show()
        else
            l:Hide()
        end
    end
    -- start with the air already full of snow, so it doesn't begin empty
    for _, s in ipairs(SC.parts) do
        SC.acc[s] = 0
        if s.prefill then for _ = 1, s.prefill do SceneSpawn(s, true) end end
    end
    if SC.grand then
        SC.burst:ClearAllPoints(); SC.burst:SetPoint("CENTER", SC.burst:GetParent(), "TOP", 0, EMBLEM_Y + 20)
        SC.flare:ClearAllPoints(); SC.flare:SetPoint("CENTER", SC.flare:GetParent(), "TOP", 0, EMBLEM_Y + 10)
        SC.flare:SetSize((a.ah or a.size) * 2.2, (a.ah or a.size) * 1.4)
        for _, tx in ipairs({ SC.burst, SC.flare, SC.arrive }) do tx:SetVertexColor(1, 1, 1, 0); tx:Show() end
        local ar = a.arrival
        if ar then
            local k = a.size / (a.cw or 1024)
            SC.arrive:ClearAllPoints(); SC.arrive:SetPoint("CENTER", SC.arrive:GetParent(), "TOP", ArtPoint(a, ar[1], ar[2]))
            SC.arrive:SetSize(ar.size * k, ar.size * k)
        end
    else
        SC.burst:Hide(); SC.flare:Hide(); SC.arrive:Hide()
    end
    artShade:SetVertexColor(0, 0, 0, 0); artShade:Show()
end

function SC.Update(a, t, dt)
    -- capitals: the arrival swells around the one-second mark, then settles
    local bell = SC.grand and (SC.grandK or 1) * math.exp(-((t - 1.0) / 0.75) ^ 2) or 0
    if SC.grand then
        local c = (a.arrival and a.arrival.rgb) or { 1, 0.9, 0.7 }
        local u = Clamp01(t / 2.8)
        local bs = (a.ah or a.size) * (0.7 + 1.1 * EaseOut(u))
        SC.burst:SetSize(bs * 1.6, bs)
        SC.burst:SetRotation(t * 0.12)
        local gk = SC.grandK or 1
        SC.burst:SetVertexColor(c[1], c[2], c[3], gk * 0.55 * math.sin(math.pi * u) * (1 - u * 0.3))
        SC.flare:SetVertexColor(c[1], c[2], c[3], gk * 0.45 * math.exp(-((t - 0.45) / 0.35) ^ 2))
        SC.arrive:SetVertexColor(c[1], c[2], c[3], gk * ((a.arrival and a.arrival.alpha or 0.8) * bell + 0.12 * EaseOut((t - 1.5) / 2)))
    end
    local k = a.size / (a.cw or 1024)
    local e = EaseOut((t - 0.15) / 1.5)
    local night = SC_NIGHT[mood.phase] or 0
    local tr, tg, tb = 1, 1, 1
    if SC.tint then tr, tg, tb = SC.tint[1], SC.tint[2], SC.tint[3] end
    local gr, gg, gb, glights = SC.Grade(a)
    SC.grade = { gr, gg, gb }
    if a.spin then
        if a.spin.rock then   -- a broken windmill creaks back and forth instead of turning
            SC.spin:SetRotation(math.sin(t * PI2 / (a.spin.period or 6)) * a.spin.rock * PI2 / 360)
        else
            SC.spin:SetRotation(-t * PI2 / (a.spin.period or 10))
        end
        SC.spin:SetVertexColor(tr * gr, tg * gg, tb * gb, 0.95 * e)
    end
    SC.base:SetVertexColor(tr * gr, tg * gg, tb * gb, 0.92 * e)
    if a.indoor then SC.lit:Hide() else
        SC.lit:SetVertexColor(0.75, 0.8, 1, 0.5 * (mood.flash or 0) * e)
    end
    local g = a.glow
    if g then SC.back:SetVertexColor(g[1], g[2], g[3], (g[4] or 0.1) * e) end
    -- looping layers, blended between neighbouring frames
    for i, fl in ipairs(a.flips or {}) do
        local pair = SC.flips[i]
        local vis = fl.alpha * EaseOut((t - 0.3) / 1.2)
        if fl.night then vis = vis * night end
        if fl.day then vis = vis * (1 - night * fl.day) end
        if fl.part then vis = vis * (1 - 0.65 * bell) end
        if fl.surge then vis = vis * (1 + 1.4 * bell) end
        if fl.wx then vis = vis * ((fl.wxBase or 0) + (1 - (fl.wxBase or 0)) * SC.WxAmt(fl.wx)) end
        local ft = t
        if SC.grand and fl.blend then ft = t + 2.4 * (1 - math.exp(-t * 1.3)) end   -- banners whip up on arrival
        local pos = (ft * 32 / fl.loop) % 32
        local f0 = math.floor(pos); local mix = pos - f0
        local c = fl.rgb or { 1, 1, 1 }
        pair[1]:SetTexCoord(Cell(f0, 8, 4)); pair[2]:SetTexCoord(Cell((f0 + 1) % 32, 8, 4))
        local cr, cg, cb = c[1], c[2], c[3]
        if fl.blend then cr, cg, cb = cr * gr, cg * gg, cb * gb end   -- painted pieces (banners) take the same grade
        pair[1]:SetVertexColor(cr, cg, cb, fl.blend and vis or vis * (1 - mix))
        pair[2]:SetVertexColor(cr, cg, cb, vis * mix)
    end
    if SC.wxL then
        local L = SC.wxL
        local amt = SC.WxAmt(L == SC.WX_LAYER.sand and "sand" or "rain")
        local vis = L.alpha * amt * EaseOut((t - 0.3) / 1.2)
        local pos = (t * 32 / L.loop) % 32
        local f0 = math.floor(pos); local mix = pos - f0
        SC.wx[1]:SetTexCoord(Cell(f0, 8, 4)); SC.wx[2]:SetTexCoord(Cell((f0 + 1) % 32, 8, 4))
        SC.wx[1]:SetVertexColor(gr, gg, gb, vis * (1 - mix)); SC.wx[2]:SetVertexColor(gr, gg, gb, vis * mix)
    end
    -- lighthouse beam: sweeps round, long when side-on, flaring the lamp as it faces you
    SC.flash = 0
    local bm = a.beam
    if bm then
        local k = a.size / (a.cw or 1024)
        local ang = t * PI2 / (bm.period or 6)
        local c = math.cos(ang)
        SC.flash = math.max(0, math.sin(ang)) ^ 10 * 1.2
        local ba = (bm.alpha or 0.7) * e
        SC.beamR:SetSize(math.max(1, bm.len * k * math.max(0, c)), bm.width * k)
        SC.beamL:SetSize(math.max(1, bm.len * k * math.max(0, -c)), bm.width * k)
        SC.beamR:SetVertexColor(bm.rgb[1], bm.rgb[2], bm.rgb[3], ba * math.min(1, math.max(0, c) * 3))
        SC.beamL:SetVertexColor(bm.rgb[1], bm.rgb[2], bm.rgb[3], ba * math.min(1, math.max(0, -c) * 3))
    end
    for i, d in ipairs(a.lights or {}) do
        local l, c = SC.lights[i], d.rgb
        if l then
            local pl = 0.5 + 0.5 * math.sin(t * PI2 / (d.period or 3) + i)
            if d.flicker then pl = 0.55 + 0.25 * math.sin(t * 7.3 + i) + 0.12 * math.sin(t * 17.9) + 0.08 * math.sin(t * 3.1) end
            l:SetVertexColor(c[1], c[2], c[3], math.min(1, d.alpha * glights) * (0.55 + 0.45 * pl + (d.beamFlash and SC.flash or 0)) * e * (1 + 1.6 * bell))
        end
    end
    -- particles
    for _, s in ipairs(SC.parts or a.parts or {}) do
        local rate = s.rate
        if s.night then rate = rate * ((s.dayRate or 0.3) + (1 - (s.dayRate or 0.3)) * night) end
        SC.acc[s] = (SC.acc[s] or 0) + dt * rate
        while SC.acc[s] >= 1 do SC.acc[s] = SC.acc[s] - 1; SceneSpawn(s) end
    end
    for _, p in ipairs(SC.pool) do
        if p.alive then
            local s, kind = p.spec, p.spec[1]
            p.age = p.age + dt
            local x, y, alpha, size = p.x, p.y, 1, s.size
            local c = s.rgb or { 1, 1, 1 }
            if kind == "leaf" then
                p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
                p.rot = p.rot + p.spin * dt
                x = p.x + math.sin(p.age * 1.4 + p.ph) * p.sway
                y = p.y
                alpha = math.min(1, p.age / 0.5) * math.min(1, (p.life - p.age) / 0.8)
                p.tex:SetRotation(p.rot)
                if p.age >= p.life or y > (s.floor or 900) then p.alive = false end
            elseif kind == "snow" then
                p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
                x, y = p.x + math.sin(p.age * 1.7 + p.ph) * p.sway, p.y
                size = s.size * p.scale
                alpha = math.min(1, p.age / 0.4) * math.min(1, (s.box[4] - y) / 60) * (0.45 + 0.4 * p.scale)
                if y > s.box[4] or x > s.box[3] + 40 then p.alive = false end
            elseif kind == "bird" then
                p.x = p.x + p.vx * dt
                x, y = p.x, p.y + math.sin(p.age * 1.3 + p.ph) * 8
                size = s.size * p.scale
                local fpos = 3.5 + 3.5 * math.sin(p.age * PI2 * 2.2 + p.ph)
                local l, r, tp, bm = Cell(math.floor(fpos + 0.5) % 8, 4, 2)
                if p.dir > 0 then p.tex:SetTexCoord(r, l, tp, bm) else p.tex:SetTexCoord(l, r, tp, bm) end
                local edge = math.min(x - s.box[1], s.box[3] - x)
                alpha = math.max(0, math.min(1, edge / 60))
                if x < s.box[1] - 5 or x > s.box[3] + 5 then p.alive = false end
            else
                -- fireflies, wisps and motes wander and blink
                local u = p.age / p.life
                x = p.ax + math.sin(p.age * p.f1 + p.ph) * p.amp
                y = p.ay + math.cos(p.age * p.f2 + p.ph * 1.3) * p.amp * 0.6 - p.rise * p.age
                local blink = (kind == "firefly") and (0.35 + 0.65 * (0.5 + 0.5 * math.sin(p.age * 2.6 + p.ph)) ^ 2) or 1
                alpha = blink * math.min(1, u / 0.2) * math.min(1, (1 - u) / 0.3)
                if s.night then alpha = alpha * ((s.dayAlpha or 0.4) + (1 - (s.dayAlpha or 0.4)) * night) end
                if u >= 1 then p.alive = false end
            end
            if p.alive then
                -- ambient particles (wide spawn areas) spread out across the wings; ones tied to a torch or fountain stay put
                if s.wide == nil then s.wide = (s.box[3] - s.box[1]) >= 500 end
                if s.wide and not a.wide and not (ZoneTitleBannerDB and ZoneTitleBannerDB.noWings) then x = 512 + (x - 512) * 2.6 end
                p.tex:SetSize(size * k, size * k)
                p.tex:SetPoint("CENTER", p.tex:GetParent(), "TOP", ArtPoint(a, x, y))
                p.tex:SetVertexColor(c[1], c[2], c[3], (s.alpha or 1) * alpha * e)
            else
                p.tex:Hide()
            end
        end
    end
    artShade:SetSize(math.max(titleW + 220, 560), 230)
    artShade:SetVertexColor(0, 0, 0, a.textShade * EaseOut((t - 0.2) / 1.0))
end

local function SetupForge(a)
    local k = a.size / 1024
    fgBase:SetTexture(MEDIA .. a.base); fgBase:SetSize(a.size, a.size)
    fgBase:SetPoint("CENTER", fgBase:GetParent(), "TOP", 0, EMBLEM_Y)
    for _, pair in ipairs({ { fgCoal, a.coal }, { fgBar, a.bar } }) do
        pair[1]:SetTexture(MEDIA .. pair[2]); pair[1]:SetSize(a.size, a.size)
        pair[1]:SetPoint("CENTER", pair[1]:GetParent(), "TOP", 0, EMBLEM_Y)
    end
    -- the hammer and rune images are centred on the grip, so rotating them swings the hammer from the grip
    for _, pair in ipairs({ { fgHammer, a.hammer }, { fgRune, a.rune } }) do
        pair[1]:SetTexture(MEDIA .. pair[2]); pair[1]:SetSize(a.size, a.size)
        pair[1]:SetPoint("CENTER", pair[1]:GetParent(), "TOP", ArtPoint(a, a.pivot[1], a.pivot[2]))
    end
    fgBloom:SetSize(a.bloom, a.bloom)
    fgBloom:SetPoint("CENTER", fgBloom:GetParent(), "TOP", ArtPoint(a, a.impact[1], a.impact[2]))
    fgShock:SetPoint("CENTER", fgShock:GetParent(), "TOP", ArtPoint(a, a.impact[1], a.impact[2]))
    for _, t in ipairs(FORGE_TEX) do t:SetVertexColor(1, 1, 1, 0); t:Show() end
    artShade:SetVertexColor(0, 0, 0, 0); artShade:Show()
    forgeCycle, impT = -1, -100
end

local function SetupArt(key, lk)
    local a = ns.ART[key]
    if not a then HideArt(); return end
    HideArt()
    art = a
    -- art size relative to the text (set in the options window); everything else scales from a.size
    local sc = (ZoneTitleBannerDB and ZoneTitleBannerDB.artScale) or 0.62
    if not a._s0 then a._s0 = { size = a.size, ravenSize = a.ravenSize, ravenRX = a.ravenRX, ravenRY = a.ravenRY, bloom = a.bloom } end
    if a.wide then sc = sc / 0.62 end   -- wide paintings span the banner at the default art size
    -- fit the screen: at the default size a painting never takes more than 55% of the screen's width or
    -- 40% of its height, whatever the resolution or UI scale (the Art size option still scales from there)
    do
        local rel = banner:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local sw, sh = UIParent:GetWidth() / rel, UIParent:GetHeight() / rel
        local w0 = a._s0.size * (a.wide and 1 or 0.62)
        local h0 = a.wide and w0 / 2 or w0
        if w0 > 0 and sw > 0 and sh > 0 then sc = sc * math.min(1, 0.55 * sw / w0, 0.40 * sh / h0) end
        ns.artFitW = 0.75 * sw
    end
    for f0, v in pairs(a._s0) do a[f0] = v * sc end
    a.cw = a.wide and 2048 or 1024
    a.ah = a.wide and a.size / 2 or a.size
    if a.base and not a.wide and not (ZoneTitleBannerDB and ZoneTitleBannerDB.noWings) then
        artWing:SetTexture(MEDIA .. a.base .. "_wing")
        artWing:SetSize(math.min(math.max(a.size * 3.6, 900), ns.artFitW or 900), a.size * 0.95)
        artWing:ClearAllPoints(); artWing:SetPoint("CENTER", artWing:GetParent(), "TOP", 0, EMBLEM_Y)
        artWing:SetVertexColor(1, 1, 1, 0); artWing:Show()
    end
    if a.kind == "forge" then SetupForge(a); return end
    if a.kind == "arcane" then SetupArcane(a); return end
    if a.kind == "kara" then KZ.Setup(a); return end
    if a.kind == "hourglass" then HG.Setup(a); return end
    if a.kind == "gadgetzan" then GZ.Setup(a); return end
    if a.kind == "scene" then SC.Setup(a, lk and lk.artTint, lk and lk.district); return end
    local k = a.size / 1024
    artBase:SetTexture(MEDIA .. a.base)
    artBase:SetSize(a.size, a.size)
    artBase:SetPoint("CENTER", artBase:GetParent(), "TOP", 0, EMBLEM_Y)
    if a.mist then artMist:SetTexture(MEDIA .. a.mist); artMist:SetSize(a.size, a.size) end
    local c = a.fireCrop
    for _, ft in ipairs({ artFire, artFireGlow }) do
        ft:SetTexture(MEDIA .. a.fire)
        ft:SetSize((c[3] - c[1]) * k, (c[4] - c[2]) * k)
        ft:SetPoint("CENTER", ft:GetParent(), "TOP", ArtPoint(a, (c[1] + c[3]) / 2, (c[2] + c[4]) / 2))
    end
    for i, e in ipairs(a.eyes) do
        artEyes[i]:SetSize(a.eyeSize * k, a.eyeSize * k)
        artEyes[i]:SetPoint("CENTER", artEyes[i]:GetParent(), "TOP", ArtPoint(a, e[1], e[2]))
    end
    artBack:SetSize(a.backSize * k, a.backSize * k)
    artBack:SetPoint("CENTER", artBack:GetParent(), "TOP", ArtPoint(a, 512, a.backY))
    for _, t in ipairs(ART_TEX) do t:SetVertexColor(1, 1, 1, 0); t:Show() end
    if not a.mist then artMist:Hide() end
    artShade:SetVertexColor(0, 0, 0, 0)
end

-- hammer angle (degrees, + = counter-clockwise) over one cycle; the head meets the bar at u = 0.60
ns.SWING = { { 0, -30 }, { 0.45, -38 }, { 0.60, 13 }, { 0.64, 9 }, { 0.68, 13 }, { 0.85, -10 }, { 1.0, -30 } }
local function SwingAngle(u)
    for i = 2, #ns.SWING do
        local u0, a0, u1, a1 = ns.SWING[i - 1][1], ns.SWING[i - 1][2], ns.SWING[i][1], ns.SWING[i][2]
        if u <= u1 then
            local f = (u - u0) / (u1 - u0)
            if u0 == 0.45 then f = f ^ 2.2 else f = 0.5 - 0.5 * math.cos(math.pi * f) end
            return a0 + (a1 - a0) * f
        end
    end
    return ns.SWING[#ns.SWING][2]
end

local function UpdateForge(a, t, dt)
    local e = EaseOut((t - 0.15) / 1.4)
    local scale = a.size / 320
    -- the strike cycle starts after the banner has faded in
    local ct = t - 0.6
    local u = (ct >= 0) and ((ct % a.cycle) / a.cycle) or 0
    local cyc = (ct >= 0) and math.floor(ct / a.cycle) or -1
    if ct >= 0 and u >= 0.60 and cyc ~= forgeCycle then
        forgeCycle, impT = cyc, t
        -- spark burst from the point of impact
        local ix, iy = ArtPoint(a, a.impact[1], a.impact[2])
        local made = 0
        for _, s in ipairs(fgSparks) do
            if not s.alive and made < a.sparks then
                made = made + 1
                local ang = math.rad(15 + math.random() * 150)
                local sp = (150 + math.random() * 230) * scale
                s.alive, s.age, s.life = true, 0, 0.45 + math.random() * 0.55
                s.x, s.y = ix, iy
                s.vx, s.vy = math.cos(ang) * sp, math.sin(ang) * sp
                s.w = (12 + math.random() * 10) * scale
                s.tex:SetSize(s.w, 3 * scale)
                s.tex:Show()
            end
        end
    end
    local since = t - impT
    local imp = (since >= 0 and since < 1.5) and math.exp(-since / 0.22) or 0

    fgBase:SetVertexColor(1, 1, 1, 0.66 * e)
    fgCoal:SetVertexColor(1, 1, 1, (0.20 + 0.45 * imp + 0.06 * math.sin(t * 5)) * e)
    fgBar:SetVertexColor(1, 1, 1, (0.22 + 1.0 * imp) * e)
    local rad = math.rad(ct >= 0 and SwingAngle(u) or -30)
    fgHammer:SetRotation(rad); fgRune:SetRotation(rad)
    fgHammer:SetVertexColor(1, 1, 1, 0.92 * e)
    fgRune:SetVertexColor(1, 1, 1, (0.30 + 0.55 * imp) * e)
    fgBloom:SetVertexColor(1, 0.85, 0.5, 0.9 * imp)
    if since >= 0 and since < 0.35 then
        local p = since / 0.35
        local r = (40 + 220 * p) * a.shock * scale
        fgShock:SetSize(r, r * 0.28)
        fgShock:SetVertexColor(1, 0.9, 0.7, 0.9 * (1 - p))
    else
        fgShock:SetVertexColor(1, 0.9, 0.7, 0)
    end
    -- sparks: fly out, arc down under gravity, cool from yellow to red
    for _, s in ipairs(fgSparks) do
        if s.alive then
            s.age = s.age + dt
            if s.age >= s.life then
                s.alive = false; s.tex:Hide()
            else
                s.vy = s.vy - 900 * scale * dt
                s.x, s.y = s.x + s.vx * dt, s.y + s.vy * dt
                local fl = 1 - s.age / s.life
                s.tex:SetRotation(math.atan2(s.vy, s.vx))
                s.tex:SetVertexColor(1, 0.35 + 0.5 * fl, 0.15 + 0.25 * fl, fl)
                s.tex:SetPoint("CENTER", s.tex:GetParent(), "TOP", s.x, s.y)
            end
        end
    end
    -- grand forges: the banner jolts on each hit
    if a.shake > 0 and since >= 0 and since < 0.2 then
        local amp = a.shake * (1 - since / 0.2)
        shakeX = shakeX + (math.random() - 0.5) * 2 * amp
        shakeY = shakeY + (math.random() - 0.5) * 1.4 * amp
    end
    artShade:SetSize(math.max(titleW + 220, 560), 230)
    artShade:SetVertexColor(0, 0, 0, a.textShade * EaseOut((t - 0.2) / 1.0))
end

local function UpdateArt(t, dt)
    if not art then return end
    local a = art
    if artWing:IsShown() then
        local gr, gg, gb = SC.Grade(a)
        artWing:SetVertexColor(gr, gg, gb, 0.95 * EaseOut((t - 0.1) / 1.4))
    end
    if a.kind == "forge" then UpdateForge(a, t, dt or 0); return end
    if a.kind == "arcane" then UpdateArcane(a, t, dt or 0); return end
    if a.kind == "kara" then KZ.Update(a, t, dt or 0); return end
    if a.kind == "hourglass" then HG.Update(a, t, dt or 0); return end
    if a.kind == "gadgetzan" then GZ.Update(a, t, dt or 0); return end
    if a.kind == "scene" then SC.Update(a, t, dt or 0); return end
    local e = EaseOut((t - 0.15) / 1.6)
    local pulse = 0.5 + 0.5 * math.sin(t * PI2 / 1.6)       -- the pulsing green glow
    local gr, gg, gb = a.glow[1], a.glow[2], a.glow[3]

    -- skull: fades and settles in, faintly lit green by its own fire
    local s = a.size * (0.9 + 0.1 * e)
    artBase:SetSize(s, s)
    artBase:SetVertexColor(1 - 0.10 * pulse, 1, 1 - 0.10 * pulse, a.baseAlpha * e)
    artBack:SetVertexColor(gr, gg, gb, (0.16 + 0.14 * pulse) * e)

    -- drifting mist (only for art that has a separate mist layer)
    if a.mist then
        artMist:SetPoint("CENTER", artMist:GetParent(), "TOP", 6 * math.sin(t * 0.9), EMBLEM_Y + 3 * math.sin(t * 0.6))
        artMist:SetVertexColor(1, 1, 1, (0.55 + 0.2 * math.sin(t * 1.3)) * e)
    end

    -- dark wash behind the title and info lines, sized to the text
    artShade:SetSize(math.max(titleW + 220, 560), 230)
    artShade:SetVertexColor(0, 0, 0, (a.textShade or 0) * EaseOut((t - 0.2) / 1.0))

    -- eye glow pulses
    for i = 1, 2 do artEyes[i]:SetVertexColor(gr, gg, gb, (0.30 + 0.45 * pulse) * EaseOut((t - 0.4) / 1.2)) end

    -- fire flipbook: 16 painted frames played as a loop
    local fr = math.floor(t * a.fireFPS) % a.fireFrames
    local col, row = fr % a.fireCols, math.floor(fr / a.fireCols)
    local n = a.fireCols
    local fa = EaseOut((t - 0.35) / 1.0)
    artFire:SetTexCoord(col / n, (col + 1) / n, row / n, (row + 1) / n)
    artFire:SetVertexColor(1, 1, 1, 0.85 * fa)
    artFireGlow:SetTexCoord(col / n, (col + 1) / n, row / n, (row + 1) / n)
    artFireGlow:SetVertexColor(1, 1, 1, (0.45 + 0.25 * pulse) * fa)
end

ns.SetupArt, ns.HideArt, ns.UpdateArt = SetupArt, HideArt, UpdateArt
end

-- === PLAYBACK ===========================================================
local state, clock, outT = "IDLE", 0, 0
local lastShownTitle = ""
local shown = nil

local holdOverride = nil
local function GetHoldDuration()
    if holdOverride then return holdOverride end
    if ZoneTitleBannerDB and ZoneTitleBannerDB.holdDuration then
        return ZoneTitleBannerDB.holdDuration
    end
    return 4.4
end

banner:SetScript("OnUpdate", function(_, dt)
    if state == "IDLE" then return end
    if dt > 0.1 then dt = 0.1 end
    clock = clock + dt
    UpdateParticles(dt)
    UpdateFlair(clock)
    UpdateMood(clock)
    -- slow camera: the art layers push in and pan, each at its own depth (text stays put)
    if ns.artHosts then
        local a = ns.camArt and ns.ART[ns.camArt]
        local on = a and not (ZoneTitleBannerDB and ZoneTitleBannerDB.noCamera)
        local total = INTRO + GetHoldDuration() + 1.6
        local u = Clamp01(clock / total)
        local push, pan, ang = 0, 0, 0
        if on then
            push = (a.camZoom or 0.07) * u
            if state == "OUT" then local o = Clamp01(outT / 1.6); push = push + 0.04 * o * o * (3 - 2 * o) end
            pan = (a.camPan or 14) * u
            ang = a.camAngle or ((#ns.camArt * 47) % 360) * math.pi / 180
        end
        -- shiftX (source pixels) slides a painting sideways so its focal point sits under the title
        local sa = ns.camArt and ns.ART[ns.camArt]
        local shift = (sa and sa.shiftX and sa.size and sa.cw) and sa.shiftX * sa.size / sa.cw or 0
        -- art opacity (Options: Art opacity) so the world stays visible behind the painting; text is untouched
        local op = (ZoneTitleBannerDB and ZoneTitleBannerDB.artAlpha) or 0.6
        ns.shadeHost:SetAlpha(op)
        for _, hd in ipairs(ns.artHosts) do
            local h, d = hd[1], hd[2]
            local sc = 1 + push * d
            h:SetAlpha(op)
            h:SetScale(sc)
            h:ClearAllPoints()
            h:SetPoint("TOP", banner, "TOP", (shift + math.cos(ang) * pan * d) / sc, ((1 - sc) / sc) * EMBLEM_Y + math.sin(ang) * pan * 0.5 * d / sc)
        end
    end
    ns.UpdateArt(clock, dt)
    UpdateText(clock)
    if state == "SHOW" and clock >= INTRO + GetHoldDuration() then
        state, outT = "OUT", 0
    end
    if state == "OUT" then
        -- a slow, eased dissolve while the camera keeps moving through the scene
        outT = outT + dt
        local k = Clamp01(outT / 1.6)
        banner:SetAlpha(1 - k * k * (3 - 2 * k))
        if k >= 1 then
            state = "IDLE"
            banner:Hide()
            ClearParticles()
        end
    end
end)

ns.PHASE_LABEL = { dawn = "First Light", day = "Afternoon", dusk = "Dusk", night = "Dead of Night" }
local function WeatherLine(zoneName, lore, preview, dot, phaseOv, kindOv)
    local hour, minute = GetGameTime()
    hour = hour or 12
    minute = minute or 0
    local ampm = (hour >= 12) and "PM" or "AM"
    local dispHour = hour % 12
    if dispHour == 0 then dispHour = 12 end
    local phase, weather = GetAtmosphericStatus(zoneName, hour, lore)
    if preview then weather = (lore and lore[2]) or weather end
    if phaseOv then phase = ns.PHASE_LABEL[phaseOv] or phase end
    if kindOv and ns.LIVE_LABELS[kindOv] then weather = ns.LIVE_LABELS[kindOv][3] end
    return string.format("%d:%02d %s (%s)", dispHour, minute, ampm, phase) .. dot .. weather
end

local function Play(lk, title, epithetText, l1, l2, m, hold)
    look = lk
    holdOverride = hold
    if ns.quiet then holdOverride = 2.2 end
    if not hold and not ns.quiet and lk.art and not lk.district and ns.ART[lk.art] and ns.ART[lk.art].capital then
        holdOverride = ((ZoneTitleBannerDB and ZoneTitleBannerDB.holdDuration) or 4.4) + 2.5
    end
    tR, tG, tB = HexRGB(lk.t)
    cR, cG, cB = HexRGB(lk.c)
    aR, aG, aB = HexRGB(lk.a)

    ClearParticles()
    -- big soft fog/smoke puffs fight the painted art (which has its own mist), so skip them there
    local artOn = lk.art and ns.ART[lk.art]
    if not ns.quiet and not (artOn and (lk.fx == "fog" or lk.fx == "smoke" or lk.fx == "steam")) then AddEmitter(lk.fx, lk.p) end
    ApplyMood(m)                              -- time of day + weather colour grading and extras
    ApplyWeatherOverlay(m.kind, m.i)
    emblem:SetTexture(MEDIA .. "emblem_" .. lk.emb)
    emblem:SetRotation(0)
    if ns.quiet then
        ns.HideArt()
        ns.camArt = nil
        emblem:Hide()                          -- quiet banner: just the name
    elseif lk.art and ns.ART[lk.art] then
        ns.SetupArt(lk.art, lk)
        ns.camArt = lk.art
        emblem:Hide()                          -- painted art replaces the line emblem
    else
        ns.HideArt()
        ns.camArt = nil
        emblem:Show()
    end
    ShowFlair(ns.quiet and "none" or lk.fl)

    LayoutTitle(title)
    epithet:SetText(epithetText)
    epithet:SetTextColor(aR, aG, aB)
    line1:SetText(l1)
    line2:SetText(l2)
    line1:SetTextColor(0.92, 0.87, 0.77)
    line2:SetTextColor(0.92, 0.87, 0.77)

    for _ = 1, 30 do UpdateParticles(0.1) end   -- pre-warm so particles are already drifting
    clock, state = 0, "SHOW"
    banner:SetAlpha(1)
    UpdateText(0)
    UpdateFlair(0)
    banner:Show()
end

local lastAlertKind, lastAlertAt = nil, -1000

local function TriggerZoneBanner(forcePreview, previewName, phaseOv, kindOv)
    if not previewName and ZoneTitleBannerDB and ZoneTitleBannerDB.disabled and not forcePreview then return end

    local zoneName, subZone, statusText, sr, sg, sb, lk
    local hour = GetGameTime()
    local m = { phase = phaseOv or PhaseFor(hour), outdoor = true, kind = kindOv, i = kindOv and 0.9 or 0 }
    if previewName then
        lk = FindLook(previewName)
        if not lk then
            print("|cffffd100ZoneTitleBanner:|r No zone matches \"" .. previewName .. "\".")
            return
        end
        zoneName, subZone = lk.name, ""
        local st = ns.STATUS[lk.s] or ns.STATUS.C
        statusText = st[1]
        sr, sg, sb = HexRGB(st[2])
    else
        zoneName = GetRealZoneText() or GetZoneText() or ""
        if zoneName == "" then zoneName = "Azeroth" end
        subZone = GetSubZoneText() or ""
        local t = (subZone ~= "" and subZone ~= zoneName) and subZone or zoneName
        if not forcePreview and t == lastShownTitle then return end
        lastShownTitle = t
        -- Quiet mode (default on): never during combat; the full painting only for a new zone, a dungeon or
        -- a city; walking between subzones of the same zone shows just the name; places seen in the last
        -- 10 minutes don't show again.
        ns.quiet = nil
        if not forcePreview and not (ZoneTitleBannerDB and ZoneTitleBannerDB.loud) then
            if (InCombatLockdown and InCombatLockdown()) or (UnitAffectingCombat and UnitAffectingCombat("player")) then return end
            ns.seen = ns.seen or {}
            local now = GetTime()
            if ns.seen[t] and now - ns.seen[t] < 600 then return end
            ns.seen[t] = now
            local inInst = IsInInstance and IsInInstance()
            if zoneName == ns.lastFullZone and not inInst then ns.quiet = true end
            ns.lastFullZone = zoneName
        end
        local pvpType = (C_PvP and C_PvP.GetZonePVPInfo and C_PvP.GetZonePVPInfo()) or (GetZonePVPInfo and GetZonePVPInfo()) or "none"
        local r, g, b, _, label = GetZoneTheme(pvpType)
        sr, sg, sb, statusText = r, g, b, label
        lk = GetLook(subZone, zoneName)
        -- No day/night or weather effects under a roof or inside a dungeon
        m.outdoor = not ((IsIndoors and IsIndoors()) or (IsInInstance and IsInInstance()))
        if m.outdoor then
            local kind, _, _, i = GetLiveWeather()
            m.kind, m.i = kind, i or 0
            lastAlertKind = kind     -- this banner already shows the weather, no separate alert needed
        end
    end

    local title = (subZone ~= "" and subZone ~= zoneName) and subZone or zoneName
    local lore = GetZoneLore(subZone, zoneName)
    local dot = "  |cff" .. Hex(HexRGB(lk.a)) .. "•|r  "
    local status = "|cff" .. Hex(sr, sg, sb) .. statusText .. "|r"
    local l1 = (subZone ~= "" and subZone ~= zoneName) and (zoneName .. dot .. status) or status
    local l2 = WeatherLine(zoneName, lore, previewName ~= nil, dot, phaseOv, kindOv)
    local ep = "~  " .. ((lore and lore[1]) or "Lands Yet Unwritten") .. "  ~"
    shown = { zoneName = zoneName, lore = lore, preview = previewName ~= nil, dot = dot }
    Play(lk, title, ep, l1, l2, m)
end

-- === WEATHER ALERTS: a short banner when a storm starts while you're out exploring ===
ns.ALERT_LOOKS = {
    sand  = { name = "", s = "C", t = "#ffe0a0", c = "#e0a040", a = "#e8c890", p = "#f0d090", fx = "sand", ent = "wind",  emb = "sun",       fl = "haze",      spin = 160 },
    rain  = { name = "", s = "C", t = "#d8ecff", c = "#4a8ad0", a = "#a8c4e0", p = "#cde8ff", fx = "rain", ent = "drop",  emb = "waves",     fl = "ripple",    spin = 0 },
    storm = { name = "", s = "C", t = "#e0e4ff", c = "#6a6ad0", a = "#b0b4e0", p = "#d8e4ff", fx = "rain", ent = "stamp", emb = "spiral",    fl = "lightning", spin = 30 },
    snow  = { name = "", s = "C", t = "#eef6ff", c = "#7ab0ff", a = "#c0d8f0", p = "#ffffff", fx = "snow", ent = "frost", emb = "snowflake", fl = "glint",     spin = 140 },
    fog   = { name = "", s = "C", t = "#dde2e8", c = "#8a96a8", a = "#c0c8d0", p = "#c8d0d8", fx = "fog",  ent = "smoke", emb = "moon",      fl = "none",      spin = 0 },
}
ns.ALERT_TEXT = {
    sand = "The winds rise over %s", rain = "Rain sweeps across %s", storm = "A storm breaks over %s",
    snow = "Snow begins to fall on %s", fog = "Fog rolls into %s",
}
ns.ALERT_DEFAULT_LABEL = { sand = "Sandstorm", rain = "Rain", storm = "Thunderstorm", snow = "Snowfall", fog = "Fog" }

local function ShowWeatherAlert(kind, label, i, zoneName)
    local lk = ns.ALERT_LOOKS[kind]
    if not lk then return end
    zoneName = zoneName or GetRealZoneText() or "Azeroth"
    local hour, minute = GetGameTime()
    hour, minute = hour or 12, minute or 0
    local dispHour = hour % 12
    if dispHour == 0 then dispHour = 12 end
    local phase = GetAtmosphericStatus(zoneName, hour, nil)
    local dot = "  |cff" .. Hex(HexRGB(lk.a)) .. "•|r  "
    local l2 = string.format("%d:%02d %s (%s)", dispHour, minute, (hour >= 12) and "PM" or "AM", phase)
    local m = { phase = PhaseFor(hour), outdoor = true, kind = kind, i = i or 0.7 }
    shown = { zoneName = zoneName, lore = nil, preview = true, dot = dot }
    Play(lk, label or ns.ALERT_DEFAULT_LABEL[kind], "~  " .. string.format(ns.ALERT_TEXT[kind], zoneName) .. "  ~", zoneName, l2, m, 3)
end

local function WeatherAlertCheck()
    if ZoneTitleBannerDB and ZoneTitleBannerDB.noAlerts then return end
    local kind, label, _, i = GetLiveWeather()
    if not kind or kind == "clear" then lastAlertKind = nil; return end
    if (IsIndoors and IsIndoors()) or (IsInInstance and IsInInstance()) then return end
    if kind == lastAlertKind then return end
    if (i or 0) < 0.45 and kind ~= "storm" then return end          -- only for proper weather, not a light drizzle
    if InCombatLockdown and InCombatLockdown() then return end
    if banner:IsShown() then return end
    if GetTime() - lastAlertAt < 120 then return end                  -- at most one alert every 2 minutes
    lastAlertKind, lastAlertAt = kind, GetTime()
    ShowWeatherAlert(kind, label, i)
end
C_Timer.NewTicker(5, WeatherAlertCheck)

-- Called on WEATHER_CHANGED: update the weather line and the weather particles in place.
local function RefreshLiveWeather()
    if not (shown and banner:IsShown() and not shown.preview and state ~= "OUT") then return end
    line2:SetText(WeatherLine(shown.zoneName, shown.lore, false, shown.dot))
    if not mood.outdoor then return end
    local kind, _, _, i = GetLiveWeather()
    ApplyWeatherOverlay(kind, i or 0)
end

local tourTicker, tourIdx = nil, 0
-- every place that has painted art, alphabetically
function ns.ArtPlaces()
    local list, seen = {}, {}
    for _, src in ipairs({ ORDER, EXTRA_ORDER }) do
        for _, n in ipairs(src) do
            local lk = LOOKS[NormalizeZone(n)]
            if lk and lk.art and ns.ART and ns.ART[lk.art] and not seen[n] then
                seen[n] = true; list[#list + 1] = n
            end
        end
    end
    table.sort(list)
    return list
end

local function ToggleTour(which)
    if which == "" then which = nil end
    if tourTicker then
        local prev = ns.tourKind
        tourTicker:Cancel()
        tourTicker = nil
        ns.tourKind, ns.tourText = nil, nil
        if ns.RefreshOptions then ns.RefreshOptions() end
        if which == nil or which == "stop" or which == prev then return end
    elseif which == "stop" then
        return
    end
    local list, label, every = ORDER, "zones", 7
    if which == "art" then
        list, label, every = ns.ArtPlaces(), "places with painted art", 10
    elseif which == "all" then
        list = {}
        for _, n in ipairs(ORDER) do list[#list + 1] = n end
        for _, n in ipairs(EXTRA_ORDER) do list[#list + 1] = n end
        label = "zones, districts, towns, dungeons, raids and battlegrounds"
    elseif which == "places" then
        list, label = EXTRA_ORDER, "districts, towns, dungeons, raids and battlegrounds"
    end
    tourIdx = 0
    ns.tourKind = which or "zones"
    local function Step()
        tourIdx = tourIdx % #list + 1
        ns.tourText = tourIdx .. " / " .. #list .. ":  " .. list[tourIdx]
        if ns.RefreshOptions then ns.RefreshOptions() end
        TriggerZoneBanner(true, list[tourIdx])
    end
    Step()
    tourTicker = C_Timer.NewTicker(every, Step)
    print("|cffffd100ZoneTitleBanner:|r Touring " .. #list .. " " .. label .. ", " .. every .. "s each. Stop it from the minimap menu.")
end

local function ApplyPosition()
    local y = (ZoneTitleBannerDB and ZoneTitleBannerDB.yOffset) or DEFAULT_Y
    banner:ClearAllPoints()
    banner:SetPoint("TOP", UIParent, "TOP", 0, y)
end
local function ApplyScale()
    banner:SetScale((ZoneTitleBannerDB and ZoneTitleBannerDB.scale) or 1)
end

-- === MINIMAP BUTTON =====================================================
local mmBtn = CreateFrame("Button", "ZoneTitleBanner_MinimapBtn", Minimap)
mmBtn:SetSize(31, 31)
mmBtn:SetFrameStrata("MEDIUM")
mmBtn:SetFrameLevel(8)
mmBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
mmBtn:RegisterForDrag("LeftButton")
mmBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

local mmBg = mmBtn:CreateTexture(nil, "BACKGROUND")
mmBg:SetSize(22, 22)
mmBg:SetPoint("CENTER")
mmBg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
mmBg:SetVertexColor(0.08, 0.07, 0.10, 1)

local mmIcon = Tex(mmBtn, "ARTWORK", 0, "emblem_shield")
mmIcon:SetSize(18, 18)
mmIcon:SetPoint("CENTER")
mmIcon:SetVertexColor(1.0, 0.84, 0.36, 1)

local mmOverlay = mmBtn:CreateTexture(nil, "OVERLAY")
mmOverlay:SetSize(53, 53)
mmOverlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
mmOverlay:SetPoint("TOPLEFT", mmBtn, "TOPLEFT", 0, 0)

local function UpdateMinimapBtnPosition()
    local angle = (ZoneTitleBannerDB and ZoneTitleBannerDB.mmAngle) or 215
    local rad = math.rad(angle)
    mmBtn:ClearAllPoints()
    mmBtn:SetPoint("CENTER", Minimap, "CENTER", math.cos(rad) * 80, math.sin(rad) * 80)
end

mmBtn:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
        local mx, my = Minimap:GetCenter()
        local cx, cy = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        cx, cy = cx / scale, cy / scale
        ZoneTitleBannerDB = ZoneTitleBannerDB or {}
        ZoneTitleBannerDB.mmAngle = math.deg(math.atan2(cy - my, cx - mx))
        UpdateMinimapBtnPosition()
    end)
end)
mmBtn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
mmBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("ZoneTitleBanner", 1.0, 0.82, 0.25)
    GameTooltip:AddLine("Left-Click: Show this zone's banner", 0.9, 0.9, 0.9)
    GameTooltip:AddLine("Right-Click: Options & testing", 0.7, 0.85, 1.0)
    GameTooltip:AddLine("Drag: Move around the minimap", 0.6, 0.6, 0.6)
    GameTooltip:Show()
end)
mmBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local function PrintZoneBannerCommands()
    print("|cffffd100=== ZoneTitleBanner — Commands ===|r")
    print("  |cffffd100/zonebanner test|r — Show the banner for where you are.")
    print("  |cffffd100/zonebanner preview <zone>|r — Show any zone's banner, e.g. /zonebanner preview dalaran")
    print("  |cffffd100/zonebanner tour|r — Play every zone's banner in turn (again to stop).")
    print("  |cffffd100/zonebanner tour places|r — Tour districts, towns, dungeons, raids and battlegrounds.  |cffffd100tour all|r — everything.")
    print("  |cffffd100/zonebanner font <name>|r — Title font: morpheus, friz, skurri or arial.")
    print("  |cffffd100/zonebanner time <seconds>|r — How long the banner stays (Current: " .. GetHoldDuration() .. "s).")
    print("  |cffffd100/zonebanner toggle|r — Turn automatic banners on or off.")
    print("  |cffffd100/zonebanner pos <yOffset>|r — Move it up or down (Default: " .. DEFAULT_Y .. ").")
    print("  |cffffd100/zonebanner scale <0.5-2.0>|r — Resize it (Current: " .. ((ZoneTitleBannerDB and ZoneTitleBannerDB.scale) or 1) .. ").")
    print("  |cffffd100/zonebanner music|r — Your own sandstorm music for Tanaris (test, stop, time, on/off).")
    print("  |cffffd100/zonebanner preview <zone> night sand|r — Preview with a time of day and/or weather.")
    print("  |cffffd100/zonebanner alert sand|r — Preview a weather alert.  |cffffd100alerts on/off|r, |cffffd100daynight on/off|r — toggles.")
    print("  |cffffd100/zonebanner weather|r — Show what the live weather API is reporting.")
    print("  |cffffd100/zonebanner reset|r — Reset position, size, time and the minimap button.")
end

mmBtn:SetScript("OnClick", function(_, button)
    if button == "RightButton" then
        if ns.ToggleOptions then ns.ToggleOptions() else PrintZoneBannerCommands() end
    else
        TriggerZoneBanner(true)
    end
end)

-- === EVENTS =============================================================
f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        ZoneTitleBannerDB = ZoneTitleBannerDB or {}
        if (ZoneTitleBannerDB.layout or 0) < 3 then
            -- The borderless banner sits differently, so drop the old box-era position once.
            ZoneTitleBannerDB.yOffset = nil
            ZoneTitleBannerDB.layout = 3
        end
        ApplyPosition()
        ApplyScale()
        ApplyTitleFont()
        UpdateMinimapBtnPosition()
        C_Timer.After(1.5, function()
            lastShownTitle = ""
            TriggerZoneBanner(false)
            MusicCheck()
        end)
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- combat: get out of the way fast (Quiet mode)
        if not (ZoneTitleBannerDB and ZoneTitleBannerDB.loud) and state ~= "IDLE" then
            state, outT = "OUT", 1.0
        end
    elseif event == "WEATHER_CHANGED" then
        RefreshLiveWeather()
        MusicCheck()
        WeatherAlertCheck()
    else
        TriggerZoneBanner(false)
        MusicCheck()
    end
end)

-- === SLASH COMMANDS =====================================================
SLASH_ZONEBANNER1 = "/zonebanner"
SlashCmdList["ZONEBANNER"] = function(msg)
    local raw = strtrim(msg or "")
    local cmd, arg = strsplit(" ", raw, 2)
    cmd = string.lower(cmd or "")
    arg = strtrim(arg or "")
    ZoneTitleBannerDB = ZoneTitleBannerDB or {}

    if cmd == "test" then
        TriggerZoneBanner(true)
    elseif cmd == "preview" then
        if arg == "" then
            print("|cffffd100ZoneTitleBanner:|r Usage: |cffffffff/zonebanner preview <zone> [dawn/day/dusk/night] [rain/storm/snow/sand/fog]|r")
            print("   e.g. /zonebanner preview tanaris night sand")
        else
            local PHASES = { dawn = true, day = true, dusk = true, night = true }
            local KINDS = { rain = true, storm = true, snow = true, sand = true, fog = true }
            local words = {}
            for w in string.gmatch(arg, "%S+") do words[#words + 1] = w end
            local phaseOv, kindOv
            while #words > 1 do
                local w = string.lower(words[#words])
                if PHASES[w] and not phaseOv then phaseOv = w
                elseif KINDS[w] and not kindOv then kindOv = w
                else break end
                table.remove(words)
            end
            TriggerZoneBanner(true, table.concat(words, " "), phaseOv, kindOv)
        end
    elseif cmd == "alert" then
        local k = string.lower(arg)
        if ns.ALERT_LOOKS[k] then
            ShowWeatherAlert(k, nil, 0.9)
        else
            print("|cffffd100ZoneTitleBanner:|r Usage: |cffffffff/zonebanner alert <rain/storm/snow/sand/fog>|r — preview a weather alert")
        end
    elseif cmd == "alerts" then
        ZoneTitleBannerDB.noAlerts = (string.lower(arg) == "off")
        print("|cffffd100ZoneTitleBanner:|r Weather alerts " .. (ZoneTitleBannerDB.noAlerts and "|cffff5555OFF|r." or "|cff55ff77ON|r."))
    elseif cmd == "daynight" then
        ZoneTitleBannerDB.noDayNight = (string.lower(arg) == "off")
        print("|cffffd100ZoneTitleBanner:|r Day/night colours " .. (ZoneTitleBannerDB.noDayNight and "|cffff5555OFF|r." or "|cff55ff77ON|r."))
    elseif cmd == "tour" then
        ToggleTour(string.lower(arg))
    elseif cmd == "font" then
        local key = string.lower(arg)
        if ns.TITLE_FONTS[key] then
            ZoneTitleBannerDB.font = key
            ApplyTitleFont()
            TriggerZoneBanner(true)
            print("|cffffd100ZoneTitleBanner:|r Title font set to |cffffffff" .. key .. "|r.")
        else
            print("|cffffd100ZoneTitleBanner:|r Usage: |cffffffff/zonebanner font <morpheus||friz||skurri||arial>|r (Current: " .. (ZoneTitleBannerDB.font or "morpheus") .. ")")
        end
    elseif cmd == "time" then
        local sec = tonumber(arg)
        if sec and sec >= 1.0 and sec <= 15.0 then
            ZoneTitleBannerDB.holdDuration = sec
            print("|cffffd100ZoneTitleBanner:|r Hold duration set to |cffffffff" .. sec .. "s|r.")
        else
            print("|cffffd100ZoneTitleBanner:|r Usage: |cffffffff/zonebanner time <1.0 - 15.0>|r")
        end
    elseif cmd == "toggle" then
        ZoneTitleBannerDB.disabled = not ZoneTitleBannerDB.disabled
        print("|cffffd100ZoneTitleBanner:|r Automatic zone banners " .. (ZoneTitleBannerDB.disabled and "|cffff5555DISABLED|r." or "|cff55ff77ENABLED|r."))
    elseif cmd == "pos" then
        local y = tonumber(arg)
        if y then
            ZoneTitleBannerDB.yOffset = y
            ApplyPosition()
            TriggerZoneBanner(true)
            print("|cffffd100ZoneTitleBanner:|r Vertical offset set to |cffffffff" .. y .. "|r.")
        else
            print("|cffffd100ZoneTitleBanner:|r Usage: |cffffffff/zonebanner pos <0 to -400>|r")
        end
    elseif cmd == "scale" then
        local s = tonumber(arg)
        if s and s >= 0.5 and s <= 2.0 then
            ZoneTitleBannerDB.scale = s
            ApplyScale()
            TriggerZoneBanner(true)
            print("|cffffd100ZoneTitleBanner:|r Scale set to |cffffffff" .. s .. "|r.")
        else
            print("|cffffd100ZoneTitleBanner:|r Usage: |cffffffff/zonebanner scale <0.5 - 2.0>|r")
        end
    elseif cmd == "music" then
        local sub, val = strsplit(" ", arg, 2)
        sub = string.lower(sub or "")
        local ms = MusicSettings()
        if sub == "test" then
            StartCustomMusic(MUSIC_TRIGGERS[1])
        elseif sub == "stop" then
            StopCustomMusic()
            print("|cffffd100ZoneTitleBanner:|r Music stopped.")
        elseif sub == "time" then
            local sec = tonumber(val)
            if sec and sec >= 0 and sec <= 3600 then
                ms.duration = sec
                print("|cffffd100ZoneTitleBanner:|r Music plays for |cffffffff" .. (sec == 0 and "the whole visit" or (sec .. "s")) .. "|r.")
            else
                print("|cffffd100ZoneTitleBanner:|r Usage: |cffffffff/zonebanner music time <seconds>|r (0 = until you leave the zone)")
            end
        elseif sub == "off" or sub == "on" then
            ms.disabled = (sub == "off")
            if ms.disabled then StopCustomMusic() end
            print("|cffffd100ZoneTitleBanner:|r Custom music " .. (ms.disabled and "|cffff5555OFF|r." or "|cff55ff77ON|r."))
        else
            local t = MUSIC_TRIGGERS[1]
            local d = ms.duration or t.duration
            print("|cffffd100ZoneTitleBanner:|r Custom music is " .. (ms.disabled and "|cffff5555OFF|r" or "|cff55ff77ON|r") .. ": " .. t.file .. " in " .. t.zone .. " during a sandstorm, for " .. (d == 0 and "the whole visit" or (d .. "s")) .. ".")
            print("   /zonebanner music test — play it now")
            print("   /zonebanner music stop — stop it")
            print("   /zonebanner music time <seconds> — how long it plays (0 = until you leave)")
            print("   /zonebanner music on || off — enable or disable")
        end
    elseif cmd == "weather" then
        if not (C_Weather and C_Weather.GetCurrentWeather) then
            print("|cffffd100ZoneTitleBanner:|r C_Weather isn't available on this client; using zone atmosphere text.")
        else
            local ok, a, b, c = pcall(C_Weather.GetCurrentWeather)
            print("|cffffd100ZoneTitleBanner:|r Raw C_Weather.GetCurrentWeather() ->", ok and "" or "ERROR", tostring(a), tostring(b), tostring(c))
            if ok and type(a) == "table" then
                for k, v in pairs(a) do print("   ", tostring(k), "=", tostring(v)) end
            end
            local kind, label = GetLiveWeather()
            print("   Interpreted as:", tostring(kind), tostring(label))
        end
    elseif cmd == "reset" then
        ZoneTitleBannerDB.holdDuration = 4.4
        ZoneTitleBannerDB.yOffset = nil
        ZoneTitleBannerDB.scale = 1
        ZoneTitleBannerDB.disabled = false
        ZoneTitleBannerDB.mmAngle = 215
        ApplyPosition()
        ApplyScale()
        UpdateMinimapBtnPosition()
        print("|cffffd100ZoneTitleBanner:|r Reset position, size, time and minimap button.")
    else
        PrintZoneBannerCommands()
    end
end

-- === OPTIONS WINDOW (right-click the minimap button) =====================
do  -- self-contained: its locals don't count toward the main chunk's limit
local W_OPT, ROWS = 330, 9
local opt = CreateFrame("Frame", "ZoneTitleBannerOptions", UIParent)
opt:SetSize(W_OPT, 640)
opt:SetPoint("CENTER", UIParent, "CENTER", 260, 0)
opt:SetFrameStrata("DIALOG")
opt:SetMovable(true); opt:EnableMouse(true); opt:SetClampedToScreen(true)
opt:RegisterForDrag("LeftButton")
opt:SetScript("OnDragStart", opt.StartMoving)
opt:SetScript("OnDragStop", opt.StopMovingOrSizing)
opt:Hide()
tinsert(UISpecialFrames, "ZoneTitleBannerOptions")   -- Escape closes it

local bg = opt:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.04, 0.035, 0.05, 0.92)
for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", nil, 1 }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, 1 }, { "TOPLEFT", "BOTTOMLEFT", 1 }, { "TOPRIGHT", "BOTTOMRIGHT", 1 } }) do
    local l = opt:CreateTexture(nil, "BORDER")
    l:SetColorTexture(0.85, 0.68, 0.3, 0.8)
    l:SetPoint(e[1]); l:SetPoint(e[2])
    if e[3] then l:SetWidth(1) else l:SetHeight(1) end
end

local function Label(text, y, size, r, g, b)
    local fs = opt:CreateFontString(nil, "OVERLAY")
    fs:SetFont(BODY_FONT, size or 11, "")
    fs:SetPoint("TOPLEFT", opt, "TOPLEFT", 14, y)
    fs:SetTextColor(r or 1, g or 0.82, b or 0.3)
    fs:SetText(text)
    return fs
end
local function Button(text, x, y, w, onClick)
    local b = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
    b:SetSize(w, 22)
    b:SetPoint("TOPLEFT", opt, "TOPLEFT", x, y)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

local title = opt:CreateFontString(nil, "OVERLAY")
title:SetFont(TITLE_FONT, 18, "")
title:SetPoint("TOP", opt, "TOP", 0, -10)
title:SetTextColor(1, 0.85, 0.4)
title:SetText("ZoneTitleBanner")
local close = CreateFrame("Button", nil, opt, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", opt, "TOPRIGHT", 2, 2)

-- what the preview buttons show: a chosen place (nil = where you are), a time of day, a weather
local sel = { place = nil, phase = nil, kind = nil }
local function Preview()
    TriggerZoneBanner(true, sel.place, sel.phase, sel.kind)
end

-- --- Testing ---------------------------------------------------------
Label("TEST", -40, 12)
local tourArt, tourZones, tourPlaces
Button("Show where I am", 14, -58, 148, function() sel.place = nil; Preview() end)
tourArt = Button("Tour all painted art", 168, -58, 148, function()
    ToggleTour(ns.tourKind == "art" and "stop" or "art")
end)
tourZones = Button("Tour all zones", 14, -84, 148, function()
    ToggleTour(ns.tourKind == "zones" and "stop" or "zones")
end)
tourPlaces = Button("Tour towns & places", 168, -84, 148, function()
    ToggleTour(ns.tourKind == "places" and "stop" or "places")
end)
local tourInfo = Label("", -112, 10, 0.75, 0.85, 1)

-- the list of every place with painted art; click one to preview it
Label("PAINTED ART  (click to preview)", -130, 11)
local listBg = opt:CreateTexture(nil, "ARTWORK")
listBg:SetColorTexture(1, 1, 1, 0.04)
listBg:SetPoint("TOPLEFT", opt, "TOPLEFT", 14, -146)
listBg:SetSize(W_OPT - 28, ROWS * 18 + 4)
local artList, offset, rows = {}, 0, {}
local RefreshList
for i = 1, ROWS do
    local r = CreateFrame("Button", nil, opt)
    r:SetSize(W_OPT - 36, 18)
    r:SetPoint("TOPLEFT", opt, "TOPLEFT", 18, -148 - (i - 1) * 18)
    r.text = r:CreateFontString(nil, "OVERLAY")
    r.text:SetFont(BODY_FONT, 11, "")
    r.text:SetPoint("LEFT")
    r.text:SetJustifyH("LEFT")
    local hl = r:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); hl:SetColorTexture(1, 0.85, 0.4, 0.15)
    r:SetScript("OnClick", function(self)
        if self.place then
            sel.place = self.place
            if ns.tourKind then ToggleTour("stop") end
            Preview()
            RefreshList()
        end
    end)
    rows[i] = r
end
local scrollHint = Label("", -148 - ROWS * 18 - 4, 9, 0.6, 0.6, 0.6)
RefreshList = function()
    for i, r in ipairs(rows) do
        local n = artList[offset + i]
        r.place = n
        r.text:SetText(n or "")
        if n and n == sel.place then r.text:SetTextColor(1, 0.85, 0.4) else r.text:SetTextColor(0.9, 0.9, 0.9) end
    end
    scrollHint:SetText(#artList .. " places  -  scroll with the mouse wheel  (" .. (offset + 1) .. "-" .. math.min(offset + ROWS, #artList) .. ")")
end
opt:EnableMouseWheel(true)
opt:SetScript("OnMouseWheel", function(_, delta)
    offset = math.max(0, math.min(#artList - ROWS, offset - delta * 3))
    RefreshList()
end)

-- time of day and weather for the preview
local y0 = -148 - ROWS * 18 - 22
Label("TIME OF DAY", y0, 11)
local phaseBtns, kindBtns = {}, {}
for i, ph in ipairs({ "auto", "dawn", "day", "dusk", "night" }) do
    phaseBtns[ph] = Button(ph:gsub("^%l", string.upper), 14 + (i - 1) * 61, y0 - 16, 58, function()
        sel.phase = (ph ~= "auto") and ph or nil
        Preview(); ns.RefreshOptions()
    end)
end
Label("WEATHER", y0 - 44, 11)
for i, kd in ipairs({ "clear", "rain", "storm", "snow", "sand", "fog" }) do
    kindBtns[kd] = Button(kd:gsub("^%l", string.upper), 14 + (i - 1) * 51, y0 - 60, 49, function()
        sel.kind = (kd ~= "clear") and kd or nil
        Preview(); ns.RefreshOptions()
    end)
end
Button("Show a weather alert", 14, y0 - 86, 148, function()
    local k = sel.kind or "rain"
    if ns.ALERT_LOOKS[k] then ShowWeatherAlert(k, nil, 0.9) end
end)
Button("Replay preview", 168, y0 - 86, 148, function() Preview() end)

-- --- Settings --------------------------------------------------------
local y1 = y0 - 120
Label("SETTINGS", y1, 12)
local function DB() ZoneTitleBannerDB = ZoneTitleBannerDB or {}; return ZoneTitleBannerDB end
local autoB, dnB, alertB, musicB, fontB, holdT, sizeT
autoB = Button("", 14, y1 - 18, 148, function() DB().disabled = not DB().disabled; ns.RefreshOptions() end)
dnB = Button("", 168, y1 - 18, 148, function() DB().noDayNight = not DB().noDayNight; Preview(); ns.RefreshOptions() end)
alertB = Button("", 14, y1 - 44, 148, function() DB().noAlerts = not DB().noAlerts; ns.RefreshOptions() end)
musicB = Button("", 168, y1 - 44, 148, function()
    local ms = MusicSettings(); ms.disabled = not ms.disabled
    if ms.disabled then StopCustomMusic() end
    ns.RefreshOptions()
end)
Button("Play Tanaris music", 14, y1 - 70, 148, function() StartCustomMusic(MUSIC_TRIGGERS[1]) end)
Button("Stop music", 168, y1 - 70, 148, function() StopCustomMusic() end)
local FONTS = { "morpheus", "friz", "skurri", "arial" }
local quietB = Button("", 168, y1 - 96, 148, function() DB().loud = not DB().loud; ns.RefreshOptions() end)
ns.quietB = quietB
fontB = Button("", 14, y1 - 96, 148, function()
    local cur = DB().font or "morpheus"
    local nxt = FONTS[1]
    for i, k in ipairs(FONTS) do if k == cur then nxt = FONTS[i % #FONTS + 1] end end
    DB().font = nxt; ApplyTitleFont(); Preview(); ns.RefreshOptions()
end)
local camB, wingB
camB = Button("", 14, y1 - 122, 148, function() DB().noCamera = not DB().noCamera; Preview(); ns.RefreshOptions() end)
wingB = Button("", 168, y1 - 122, 148, function() DB().noWings = not DB().noWings; Preview(); ns.RefreshOptions() end)
holdT = Label("", y1 - 154, 11, 0.9, 0.9, 0.9)
Button("-", 200, y1 - 150, 26, function() DB().holdDuration = math.max(1, (GetHoldDuration() * 10 - 5) / 10); ns.RefreshOptions() end)
Button("+", 230, y1 - 150, 26, function() DB().holdDuration = math.min(15, (GetHoldDuration() * 10 + 5) / 10); ns.RefreshOptions() end)
sizeT = Label("", y1 - 180, 11, 0.9, 0.9, 0.9)
Button("-", 200, y1 - 176, 26, function() DB().scale = math.max(0.5, ((DB().scale or 1) * 10 - 1) / 10); ApplyScale(); Preview(); ns.RefreshOptions() end)
Button("+", 230, y1 - 176, 26, function() DB().scale = math.min(2, ((DB().scale or 1) * 10 + 1) / 10); ApplyScale(); Preview(); ns.RefreshOptions() end)
local artT = Label("", y1 - 206, 11, 0.9, 0.9, 0.9)
Button("-", 200, y1 - 202, 26, function() DB().artScale = math.max(0.3, ((DB().artScale or 0.62) * 100 - 6) / 100); Preview(); ns.RefreshOptions() end)
Button("+", 230, y1 - 202, 26, function() DB().artScale = math.min(1.2, ((DB().artScale or 0.62) * 100 + 6) / 100); Preview(); ns.RefreshOptions() end)
ns.artT = artT
local opT = Label("", y1 - 232, 11, 0.9, 0.9, 0.9)
Button("-", 200, y1 - 228, 26, function() DB().artAlpha = math.max(0.2, ((DB().artAlpha or 0.6) * 100 - 10) / 100); Preview(); ns.RefreshOptions() end)
Button("+", 230, y1 - 228, 26, function() DB().artAlpha = math.min(1, ((DB().artAlpha or 0.6) * 100 + 10) / 100); Preview(); ns.RefreshOptions() end)
ns.opT = opT
Label("Height on screen", y1 - 258, 11, 0.9, 0.9, 0.9)
Button("Up", 200, y1 - 254, 50, function() DB().yOffset = math.min(0, ((DB().yOffset or DEFAULT_Y) + 20)); ApplyPosition(); Preview() end)
Button("Down", 254, y1 - 254, 50, function() DB().yOffset = math.max(-500, ((DB().yOffset or DEFAULT_Y) - 20)); ApplyPosition(); Preview() end)
Button("Reset all settings", 14, y1 - 284, 302, function()
    local db = DB()
    db.holdDuration, db.yOffset, db.scale, db.disabled, db.mmAngle = 4.4, nil, 1, false, 215
    db.noDayNight, db.noAlerts, db.font, db.artScale, db.noCamera, db.noWings, db.artAlpha = nil, nil, nil, nil, nil, nil, nil
    ApplyPosition(); ApplyScale(); ApplyTitleFont(); UpdateMinimapBtnPosition()
    ns.RefreshOptions()
end)
opt:SetHeight(-(y1 - 284) + 34)

local function OnOff(b, label, on)
    b:SetText(label .. ":  " .. (on and "|cff55ff77ON|r" or "|cffff5555OFF|r"))
end
function ns.RefreshOptions()
    if not opt:IsShown() then return end
    local db = DB()
    tourArt:SetText(ns.tourKind == "art" and "|cffff8866Stop the art tour|r" or ("Tour all painted art (" .. #artList .. ")"))
    tourZones:SetText(ns.tourKind == "zones" and "|cffff8866Stop zone tour|r" or "Tour all zones")
    tourPlaces:SetText(ns.tourKind == "places" and "|cffff8866Stop places tour|r" or "Tour towns & places")
    tourInfo:SetText(ns.tourText and ("Now showing  " .. ns.tourText) or ("Preview: " .. (sel.place or "where you are")))
    for ph, b in pairs(phaseBtns) do
        b:SetText(((sel.phase or "auto") == ph and "|cffffd100" or "") .. ph:gsub("^%l", string.upper))
    end
    for kd, b in pairs(kindBtns) do
        b:SetText(((sel.kind or "clear") == kd and "|cffffd100" or "") .. kd:gsub("^%l", string.upper))
    end
    OnOff(autoB, "Auto banners", not db.disabled)
    OnOff(dnB, "Day / night", not db.noDayNight)
    OnOff(alertB, "Weather alerts", not db.noAlerts)
    OnOff(musicB, "Tanaris music", not MusicSettings().disabled)
    OnOff(camB, "Camera drift", not db.noCamera)
    OnOff(wingB, "Wide wings", not db.noWings)
    fontB:SetText("Font: " .. (db.font or "morpheus"))
    OnOff(ns.quietB, "Quiet mode", not db.loud)
    holdT:SetText(string.format("Banner stays for  %.1fs", GetHoldDuration()))
    sizeT:SetText(string.format("Banner size  %.1fx", db.scale or 1))
    ns.artT:SetText(string.format("Art size  %d%%", math.floor((db.artScale or 0.62) * 100 + 0.5)))
    if ns.opT then ns.opT:SetText(string.format("Art opacity  %d%%", math.floor((db.artAlpha or 0.6) * 100 + 0.5))) end
    RefreshList()
end

function ns.ToggleOptions()
    if opt:IsShown() then opt:Hide(); return end
    artList = ns.ArtPlaces()
    offset = math.max(0, math.min(offset, #artList - ROWS))
    opt:Show()
    ns.RefreshOptions()
end
end
