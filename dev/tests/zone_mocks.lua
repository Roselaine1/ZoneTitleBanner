-- What Zone Title Banner asks the game for, on top of tests/mocks.lua.
ZONE, SUBZONE, INDOORS, INSTANCE = "Elwynn Forest", "", false, "none"
GetZoneText = function() return ZONE end
GetRealZoneText = function() return ZONE end
GetSubZoneText = function() return SUBZONE end
GetMinimapZoneText = function() return SUBZONE ~= "" and SUBZONE or ZONE end
IsIndoors = function() return INDOORS end
IsInInstance = function() return INSTANCE ~= "none", INSTANCE end
GetGameTime = function() return 21, 30 end
C_PvP = { GetZonePVPInfo = function() return "friendly" end }
GetZonePVPInfo = C_PvP.GetZonePVPInfo
C_Weather = { GetCurrentWeather = function() return nil end }
strtrim = function(s) return (s or ""):match("^%s*(.-)%s*$") end
WidgetMethods.GetUnboundedStringWidth = function(s) return #(tostring(rawget(s, "_text") or "")) * 7 end
WidgetMethods.GetVertexColor = function(s) local c = rawget(s, "_vc") or { 1, 1, 1, 1 }; return c[1], c[2], c[3], c[4] end
WidgetMethods.SetVertexColor = function(s, r, g, b, a) s._vc = { r, g, b, a or 1 } end
