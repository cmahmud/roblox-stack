-- One shared epoch per local server, no network requests and no saved preview overrides.
local w = workspace
w:SetAttribute("CC07WorldEpoch", w:GetServerTimeNow())
-- Ensure a fast client joining during startup can wait for property replication.
w:SetAttribute("CC07WeatherCycleReady", true)
-- The state clock is read by the visual client. These memory values disappear when Play stops.
-- Portable place uses only native Lighting, Terrain, Clouds and local geometry for the weather.
