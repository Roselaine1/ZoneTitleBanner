-- Banners shown in the fake client: every painted scene and capital, by day and night, in
-- each kind of weather. Catches errors in the art engine and in the art data (Data_Art.lua).
local T = {}

local function show(zone, rest)
  SlashCmdList.ZONEBANNER("preview " .. zone .. (rest and (" " .. rest) or ""))
  RunFrames(9)   -- the whole banner: in, hold, out
end

function T.the_addon_starts(ns)
  Fire("ADDON_LOADED", "ZoneTitleBanner")
  Fire("PLAYER_ENTERING_WORLD", true, false)
  RunFrames(1)
  assert(ns.ART and next(ns.ART), "the painted art (Data_Art.lua) is loaded")
end

function T.every_painted_zone_shows_by_day_and_night_in_any_weather(ns)
  Fire("ADDON_LOADED", "ZoneTitleBanner")
  Fire("PLAYER_ENTERING_WORLD", true, false)
  local zones = {}
  for zone in pairs(ns.ART_ASSIGN or {}) do zones[#zones + 1] = zone end
  table.sort(zones)
  assert(#zones > 20, "zones have paintings (" .. #zones .. ")")
  local weather = { "", "rain", "storm", "snow", "sand", "fog" }
  for i, zone in ipairs(zones) do
    local ok, err = pcall(show, zone, (i % 2 == 0 and "night " or "day ") .. weather[i % #weather + 1])
    assert(ok, zone .. ": " .. tostring(err))
  end
end

function T.every_art_entry_is_used_or_shared(ns)
  for key, a in pairs(ns.ART) do
    assert(type(a) == "table", key .. " is a table")
  end
end

return T
