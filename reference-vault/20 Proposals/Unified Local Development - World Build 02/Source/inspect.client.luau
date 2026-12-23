-- Read-only inspection via Studio MCP execute_luau Client in Play; never install in the place.
local fx = assert(workspace:FindFirstChild("CCLocalWeather02"), "No client weather")
local state = fx:GetAttributes()
local L = game:GetService("Lighting")
local E = assert(fx:FindFirstChildWhichIsA("ParticleEmitter", true))
local hud = game.Players.LocalPlayer.PlayerGui.CCSkyHUD.Effects
local aurora = 0
for _, b in ipairs(fx["Polar horizon"]:GetChildren()) do
	if b:IsA("Beam") and b.Enabled then
		aurora += 1
	end
end
state.actualHour = L.ClockTime
state.haze = L:FindFirstChildOfClass("Atmosphere").Haze
state.rain = E.Enabled
state.rate = E.Rate
state.lens = fx["Signal sweep"]["Fresnel glow"].Enabled
state.sweep = fx["Signal sweep"]["Sea beam"].Enabled
state.polar = aurora
state.HUD = hud.Text
state.visible = hud.Visible
state.fits = hud.TextFits
state.X = hud.AbsolutePosition.X + math.floor(hud.AbsoluteSize.X * 0.5)
state.Y = hud.AbsolutePosition.Y + math.floor(hud.AbsoluteSize.Y * 0.5)
return state
