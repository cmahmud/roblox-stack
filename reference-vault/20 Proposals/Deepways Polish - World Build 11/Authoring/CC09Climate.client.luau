local function blendNumber(a, b, t)
	return a + (b - a) * t
end
-- Highwild environmental weather. This client owns only its overlays and local material color; native collision and server routes never change.
local R = game:GetService("RunService")
local W, T, L = workspace, workspace.Terrain, game:GetService("Lighting")
local V, RGB = Vector3.new, Color3.fromRGB
local player = game:GetService("Players").LocalPlayer
local folder = Instance.new("Folder", W)
folder.Name = "CC09 Regional Climate"
local rng = Random.new(992041)
local flakes = {}
for i = 1, 78 do
	local p = Instance.new("Part")
	p.Name = "Weather mote"
	p.Shape = Enum.PartType.Ball
	p.Anchored = true
	p.CanTouch = false
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = V(0.11, 0.10, 0.11)
	p.Transparency = 1
	p.Parent = folder
	flakes[i] = { p, rng:NextNumber(), rng:NextNumber(), rng:NextNumber(), rng:NextNumber(0.72, 1.37) }
end
local grade = Instance.new("ColorCorrectionEffect", L)
grade.Name = "CC09 regional air"
local normal = T:GetMaterialColor(Enum.Material.Grass)
local winter = RGB(142, 157, 145)
local autumn = RGB(139, 118, 79)
local spring = RGB(102, 149, 77)
local snow, ash, wind = 0, 0, 0
local color = normal
local phaseAcc, update, driftX, driftZ = 0, 0, 0, 0
local lastGrass = normal
local lastActive = 0
local function smooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function band(n, lo, hi, fade)
	return smooth((n - lo) / fade) * smooth((hi - n) / fade)
end
local function tick(dt)
	local cam = W.CurrentCamera
	if not cam then
		return
	end
	phaseAcc += dt
	update += dt
	if phaseAcc < 0.047 then
		return
	end
	local frame = math.min(phaseAcc, 0.2)
	phaseAcc = 0
	local rain = W:FindFirstChild("CC07 local light drizzle")
	local base = W:FindFirstChild("CC08 Local Atmosphere")
	local t = math.max(0, W:GetServerTimeNow() - (W:GetAttribute("CC07WorldEpoch") or W:GetServerTimeNow()))
	local season = base and base:GetAttribute("Season") or "Summer"
	local p = cam.CFrame.Position
	local exposed = not (rain and rain:GetAttribute("Sheltered") == true)
	local wet = rain and rain:GetAttribute("RainStrength") or 0
	local phase = (t / 233) % 1
	local heavy = smooth((phase - 0.52) / 0.07) * smooth((0.89 - phase) / 0.13)
	local cold = band(p.X, -100, 775, 110) * band(p.Z, -930, -335, 112) * smooth((p.Y - 65) / 68)
	local ember = band(p.X, -850, -322, 125) * band(p.Z, -860, 72, 105) * smooth((p.Y - 77) / 40)
	if R:IsStudio() then
		local e = W:GetAttribute("CC09PreviewFront")
		if e == "Blizzard" then
			cold, heavy, ember = 1, 1, 0
		end
		if e == "Ashfall" then
			ember, heavy, cold = 1, 1, 0
		end
	end
	local ns = math.max(cold * (0.20 + 0.78 * heavy), season == "Winter" and wet * 0.55 or 0)
	local na = ember * (0.06 + 0.69 * heavy)
	local vel = math.clamp(heavy * 0.55 + wet * 0.36, 0, 1)
	local k = math.min(1, frame * (R:IsStudio() and 2.7 or 0.52))
	snow = blendNumber(snow, ns, k)
	ash = blendNumber(ash, na, k)
	wind = blendNumber(wind, vel, k)
	local reduced = W:GetAttribute("CCReducedMotion") == true or player:GetAttribute("CCReducedMotion") == true
	local strength = math.max(snow, ash)
	local active = 0
	driftX = (driftX + frame * (7 + wind * 12)) % 64
	driftZ = (driftZ + frame * 4.2) % 64
	local count = if exposed and not reduced then math.floor(#flakes * strength) else 0
	for i = 1, math.max(count, lastActive) do
		local item = flakes[i]
		local mote, x, z, timeShift, rate = table.unpack(item)
		local show = i <= count
		if show then
			local u = (t * rate / (snow >= ash and 3.6 or 5.6) + timeShift) % 1
			local wx2 = (28 + x * 64 + driftX - p.X) % 64 - 32
			local wz2 = (28 + z * 64 + driftZ - p.Z) % 64 - 32
			mote.Position = V(p.X + wx2 + 0.48 * math.sin(t * 5 + i), p.Y + 17 - 32 * u, p.Z + wz2)
			mote.Material = (snow >= ash or i % 4 ~= 0) and Enum.Material.SmoothPlastic or Enum.Material.Neon
			mote.Color = snow >= ash and RGB(209, 223, 231) or (i % 4 == 0 and RGB(251, 170, 97) or RGB(180, 143, 123))
			mote.Transparency = 1
				- math.sin(math.pi * u)
					* (0.32 + 0.40 * strength)
					* smooth((32 - math.max(math.abs(wx2), math.abs(wz2))) / 4)
			active += 1
		else
			mote.Transparency = 1
		end
	end
	lastActive = count
	if update >= 0.19 then
		update %= 0.19
		local target = season == "Winter" and normal:Lerp(winter, 0.59)
			or season == "Autumn" and normal:Lerp(autumn, 0.43)
			or season == "Spring" and normal:Lerp(spring, 0.36)
			or normal
		color = color:Lerp(target, R:IsStudio() and 0.23 or 0.035)
		if
			math.abs(lastGrass.R - color.R) + math.abs(lastGrass.G - color.G) + math.abs(lastGrass.B - color.B) > 0.002
		then
			T:SetMaterialColor(Enum.Material.Grass, color)
			lastGrass = color
		end
		grade.TintColor = RGB(255, 255, 255):Lerp(RGB(198, 223, 239), snow * 0.38):Lerp(RGB(237, 192, 156), ash * 0.31)
		grade.Saturation = -snow * 0.17 - ash * 0.10
		grade.Contrast = -snow * 0.052 + ash * 0.025
		grade.Brightness = -snow * 0.017 - ash * 0.014
		folder:SetAttribute("Snow", snow)
		folder:SetAttribute("Ash", ash)
		folder:SetAttribute("Wind", wind)
		folder:SetAttribute("Outdoors", exposed)
		folder:SetAttribute("Visible", active)
		folder:SetAttribute("Front", snow > 0.53 and "Snow squall" or ash > 0.39 and "Ashfall" or "Clear")
		folder:SetAttribute("Grass", color)
	end
end
R.Heartbeat:Connect(tick)
