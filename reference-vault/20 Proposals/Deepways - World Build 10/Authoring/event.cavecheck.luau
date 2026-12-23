-- Play-only Client preview: forced precipitation inside a tall cavern and above the surface.
local w, v = workspace, Vector3.new
assert(
	game:GetService("RunService"):IsStudio()
		and game:GetService("RunService"):IsClient()
		and w:GetAttribute("CCWorldDeepways") == 10
)
local c = w.CurrentCamera
local old, t, clock, sky, season =
	c.CFrame,
	c.CameraType,
	w:GetAttribute("CC07PreviewClock"),
	w:GetAttribute("CC07PreviewWeather"),
	w:GetAttribute("CC08PreviewEvent")
local function test()
	local drizzle = w["CC07 local light drizzle"]
	local field = w["CC09 Regional Climate"]
	local base = w["CC08 Local Atmosphere"]
	local data = {}
	local cast = RaycastParams.new()
	cast.IgnoreWater = true
	cast.FilterType = Enum.RaycastFilterType.Include
	cast.FilterDescendantsInstances = { w.Terrain }
	c.CameraType = Enum.CameraType.Scriptable
	w:SetAttribute("CC07PreviewWeather", "rain")
	w:SetAttribute("CC08PreviewEvent", "Magical storm")
	local function read(key, eye)
		c.CFrame = CFrame.lookAt(eye, eye + v(1, 0, -0.19))
		task.wait(0.78)
		local hit = w:Raycast(eye + v(0, 0.25, 0), v(0, 150, 0), cast)
		data[key] = {
			distance = hit and hit.Distance or "open",
			sheltered = drizzle:GetAttribute("Sheltered"),
			rain = drizzle:GetAttribute("RainStrength"),
			streaks = drizzle:GetAttribute("VisibleStreaks"),
			outdoors = field:GetAttribute("Outdoors"),
			motes = field:GetAttribute("Visible"),
			drops = base:GetAttribute("Droplets"),
			sky = base:GetAttribute("Event"),
		}
	end
	read("village", v(100, 15, -680))
	read("crystal", v(335, 15, -656))
	read("vault", v(-86, 15, -696))
	read("outside", v(-9, 261, 54))
	return data
end
local ok, result = pcall(test)
c.CFrame = old
c.CameraType = t
w:SetAttribute("CC07PreviewWeather", sky)
w:SetAttribute("CC08PreviewEvent", season)
if not ok then
	error(result)
end
return result
