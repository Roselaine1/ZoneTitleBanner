-- Zone Title Banner: the painted art, as data (moved out of ZoneTitle.lua, whose art engine
-- draws it). Each entry: the painting, its flip-books, lights and moving parts; see CLAUDE.md.
local _, ns = ...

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
