-- Wildlight. Physical routes never move. One pooled client rainfall field per player.
local W, L, R = workspace, game:GetService("Lighting"), game:GetService("RunService")
local U, V, F, H = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.lookAt
local T = W.Terrain
local P = game:GetService("Players").LocalPlayer
local atmosphere = L:WaitForChild((L:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", L)).Name)
local cloud = T:FindFirstChildOfClass("Clouds")
local sky = L:FindFirstChildOfClass("Sky")
local function color(r, g, b)
	return U(r, g, b)
end
local knots = {
	-- hour, world fill, exterior fill, air, shadow air, brightness, exposure, water tint.
	{
		0,
		color(122, 123, 151),
		color(132, 138, 170),
		color(142, 154, 196),
		color(83, 87, 142),
		1.88,
		0.23,
		color(32, 69, 98),
	},
	{
		5,
		color(122, 117, 153),
		color(136, 132, 165),
		color(160, 161, 198),
		color(104, 103, 145),
		1.98,
		0.27,
		color(39, 78, 110),
	},
	{
		8,
		color(161, 145, 153),
		color(188, 164, 164),
		color(227, 204, 200),
		color(143, 124, 157),
		2.5,
		0.32,
		color(47, 114, 122),
	},
	{
		13,
		color(162, 153, 151),
		color(189, 177, 168),
		color(221, 224, 215),
		color(112, 130, 147),
		2.75,
		0.23,
		color(50, 121, 126),
	},
	{
		17.5,
		color(156, 137, 163),
		color(166, 155, 179),
		color(216, 193, 218),
		color(121, 115, 156),
		2.53,
		0.33,
		color(47, 110, 119),
	},
	{
		20,
		color(140, 134, 162),
		color(151, 147, 179),
		color(174, 168, 206),
		color(100, 101, 155),
		2.13,
		0.34,
		color(39, 92, 115),
	},
	{
		24,
		color(122, 123, 151),
		color(132, 138, 170),
		color(142, 154, 196),
		color(83, 87, 142),
		1.88,
		0.23,
		color(32, 69, 98),
	},
}
local function mix(a, b, u)
	return a + (b - a) * u
end
local function clamp(x)
	return math.clamp(x, 0, 1)
end
local function sm(t)
	t = clamp(t)
	return t * t * (3 - 2 * t)
end
local function palette(t)
	for i = 2, #knots do
		local a, b = knots[i - 1], knots[i]
		if t <= b[1] then
			return a, b, sm((t - a[1]) / (b[1] - a[1]))
		end
	end
	return knots[1], knots[2], 0
end
local rainFolder = Instance.new("Folder", W)
rainFolder.Name = "CC07 local light drizzle"
local rain = {}
local rng = Random.new(558520)
for i = 1, 58 do
	local d = Instance.new("Part")
	d.Name = "Rain · no collision"
	d.Anchored = true
	d.CanCollide = false
	d.CanQuery = false
	d.CanTouch = false
	d.Color = U(154, 179, 201)
	d.Material = Enum.Material.Glass
	d.CastShadow = false
	d.Size = V(0.055, 0.055, rng:NextNumber(0.62, 1.24))
	d.Transparency = 1
	d.Parent = rainFolder
	rain[i] = { d, rng:NextNumber(-37, 37), rng:NextNumber(-37, 37), rng:NextNumber(0, 1), rng:NextNumber(1.0, 1.6) }
end
local protect = RaycastParams.new()
protect.IgnoreWater = true
protect.RespectCanCollide = true
local deep = RaycastParams.new()
deep.IgnoreWater = true
deep.FilterType = Enum.RaycastFilterType.Include
deep.FilterDescendantsInstances = { T }
-- Snow reflects blue sky rather than pure white. Local, one-time material color only.
local icefield = T:GetMaterialColor(Enum.Material.Snow)
T:SetMaterialColor(Enum.Material.Snow, icefield:Lerp(U(164, 185, 201), 0.62))
local alpineEV = 0
local fixed = 0
local frame = 0
local sample = nil
local written = 0
local oldCount = 0
local loadAt = W:GetServerTimeNow()
local function getEpoch()
	return W:GetAttribute("CC07WorldEpoch") or loadAt
end
R.Heartbeat:Connect(function(dt)
	local cam = W.CurrentCamera
	if not cam then
		return
	end
	fixed += dt
	frame += dt
	if fixed >= 0.14 or not sample then
		fixed %= 0.14
		local seconds = math.max(0, W:GetServerTimeNow() - getEpoch())
		local hour = (17.5 + seconds * 0.020) % 24 -- 20 real minutes, dusk at join.
		local cloudPhase = (seconds / 431) % 1
		-- Windows of cloud shadow / mist / light rain; leave most cycles clear.
		local veil = sm((cloudPhase - 0.22) / 0.13) * sm((0.72 - cloudPhase) / 0.18)
		local storm = sm((cloudPhase - 0.39) / 0.07) * sm((0.63 - cloudPhase) / 0.09)
		if R:IsStudio() then
			local override = W:GetAttribute("CC07PreviewClock")
			local weather = W:GetAttribute("CC07PreviewWeather")
			if type(override) == "number" then
				hour = override % 24
			end
			if weather == "clear" then
				storm = 0
				veil = 0
			elseif weather == "mist" or weather == "overcast" then
				storm = 0
				veil = 0.9
			elseif weather == "rain" then
				storm = 0.94
				veil = 0.85
			end
		end
		local eventPhase = seconds % 720
		local magical = sm((eventPhase - 504) / 11) * sm((585 - eventPhase) / 12)
		if R:IsStudio() then
			local event = W:GetAttribute("CC08PreviewEvent")
			if type(event) == "string" then
				magical = if event == "Magical storm" then 1 else 0
			end
		end
		if magical > 0 then
			storm = math.max(storm, 0.83 * magical)
			veil = math.max(veil, 0.92 * magical)
		end
		local a, b, s = palette(hour)
		L.ClockTime = hour
		L.Ambient = a[2]:Lerp(b[2], s):Lerp(U(143, 140, 160), veil * 0.09)
		L.OutdoorAmbient = a[3]:Lerp(b[3], s):Lerp(U(153, 159, 172), veil * 0.17)
		L.Brightness = mix(a[6], b[6], s) - 0.15 * veil
		-- Taper sun on the high eastern snowfield only; not the cave, lodges, night, or western ridge.
		local pos = cam.CFrame.Position
		local slope = sm((pos.X + 62) / 195) * sm((-pos.Z - 318) / 117) * sm((pos.Y - 83) / 90)
		local sun = sm((hour - 5.8) / 3) * sm((18.4 - hour) / 2.8)
		local interior = sample and sample.roofed and 0.24 or 1
		alpineEV += (0.55 * slope * sun * interior - alpineEV) * 0.24
		L.ExposureCompensation = mix(a[7], b[7], s) + 0.04 * veil - alpineEV
		if R:IsStudio() then
			rainFolder:SetAttribute("AlpineEV", alpineEV)
		end
		L.EnvironmentDiffuseScale = 0.34 + 0.10 * veil
		L.EnvironmentSpecularScale = 0.31 + 0.16 * storm
		atmosphere.Color = a[4]:Lerp(b[4], s):Lerp(U(184, 192, 209), veil * 0.21)
		atmosphere.Decay = a[5]:Lerp(b[5], s)
		atmosphere.Density = 0.202 + 0.079 * veil
		atmosphere.Haze = 0.86 + 1.05 * veil
		atmosphere.Glare = 0.025 * (1 - veil)
		if cloud then
			cloud.Cover = 0.34 + 0.51 * veil
			cloud.Density = 0.34 + 0.35 * veil
			cloud.Color = a[4]:Lerp(b[4], s):Lerp(U(177, 186, 200), veil * 0.60)
		end
		if sky then
			sky.StarCount = math.floor(2320 * (1 - 0.78 * veil))
		end
		T.WaterColor = a[8]:Lerp(b[8], s):Lerp(U(77, 109, 129), storm * 0.19)
		T.WaterReflectance = 0.40 + 0.075 * veil
		T.WaterWaveSpeed = 10 + 3 * storm
		T.WaterWaveSize = 0.118 + 0.10 * storm
		local eye = cam.CFrame.Position
		-- Wind and rain never play inside closed roofs. Decorations aren't roofs.
		local roof = W:Raycast(eye + V(0, 0.25, 0), V(0, 57, 0), protect)
		-- Deepways: the tallest rock vaults clear 57 studs. Extend to 150
		-- only for native ceilings in this lower band, never a high track.
		if
			not roof
			and eye.Y >= -4
			and eye.Y < 58
			and eye.X >= -740
			and eye.X <= 612
			and eye.Z >= -860
			and eye.Z <= -322
		then
			roof = W:Raycast(eye + V(0, 0.25, 0), V(0, 150, 0), deep)
		end
		local underwater = eye.Y < -4.15
			and eye.Y >= -50
			and eye.X >= -42
			and eye.X <= 171
			and eye.Z >= 88
			and eye.Z <= 234
		local sheltered = roof ~= nil or underwater
		sample = { strength = storm, roofed = sheltered, hour = hour, overcast = veil }
		rainFolder:SetAttribute("Hour", hour)
		rainFolder:SetAttribute("Veil", veil)
		rainFolder:SetAttribute("RainStrength", storm)
		rainFolder:SetAttribute("Sheltered", sheltered)
	end
	if frame < 0.038 then
		return
	end
	frame %= 0.038
	local near = cam.CFrame.Position
	local strength = sample.strength
	local climate = W:FindFirstChild("CC09 Regional Climate")
	local snowing = climate and (climate:GetAttribute("Snow") or 0) > 0.48
	local show = strength > 0.035
		and not snowing
		and not sample.roofed
		and W:GetAttribute("CCReducedMotion") ~= true
		and P:GetAttribute("CCReducedMotion") ~= true
	local active = 0
	if show then
		local time = W:GetServerTimeNow()
		-- World-locked field wraps invisibly at the perimeter; no six-stud jumps.
		local trackY = near.Y
		local stages = math.floor(58 * strength)
		for i, s in rain do
			if i <= stages then
				local u = (time / s[5] + s[4]) % 1
				local dx = (s[2] + u * 5 - near.X + 37) % 74 - 37
				local dz = (s[3] + u * 3 - near.Z + 37) % 74 - 37
				local pos = V(near.X + dx, trackY + 28 - 53 * u, near.Z + dz)
				s[1].CFrame = H(pos, pos + V(0.58, -3.1, 0.38))
				local fade = sm(u / 0.19) * sm((1 - u) / 0.20) * sm((37 - math.max(math.abs(dx), math.abs(dz))) / 6)
				s[1].Transparency = 1 - fade * 0.60 * strength
				if s[1].Transparency < 0.92 then
					active += 1
				end
			elseif i <= oldCount then
				s[1].Transparency = 1
			end
		end
		written = active
		oldCount = stages
	elseif oldCount ~= 0 then
		for _, s in rain do
			s[1].Transparency = 1
		end
		written = 0
		oldCount = 0
	end
	if rainFolder:GetAttribute("VisibleStreaks") ~= written then
		rainFolder:SetAttribute("VisibleStreaks", written)
	end
end)
