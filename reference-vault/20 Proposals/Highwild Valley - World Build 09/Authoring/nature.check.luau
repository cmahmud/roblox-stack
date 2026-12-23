-- Read-only Client. For visible animation test aim at the meltwater ravine before sampling.
local w = workspace
local n = w["CC09 Highwild"].nature
local t = n["Highwild crossings"]
local fa = w["CC07 Wildlight"].wildlife.WildwoodFauna07
local out = {
	fir = 0,
	snag = 0,
	sedge = 0,
	foam = 0,
	parts = 0,
	badCollision = 0,
	geese = 0,
	weather = fa:GetAttribute("Response09"),
	shelter = fa:GetAttribute("Shelter09"),
	season = t:GetAttribute("Season"),
	wind = t:GetAttribute("Wind"),
	rocks = 0,
}
local sample = {}
for _, p in n:GetDescendants() do
	if not p:IsA("BasePart") then
		continue
	end
	local trunk = p.Name == "Serrated cedar" or p.Name == "Burned heart"
	if not p.Anchored or p.CanTouch or p.CanCollide ~= trunk or p.CanQuery ~= trunk then
		out.badCollision += 1
	end
	out.parts += 1
	if p.Name == "Serrated cedar" then
		out.fir += 1
	elseif p.Name == "Burned heart" then
		out.snag += 1
	elseif p.Name == "Waterworn lip" then
		out.rocks += 1
	elseif p.Name == "Saddle" then
		out.geese += 1
	elseif p.Name == "Rock sedge" then
		out.sedge += 1
	elseif p.Name == "Whitewater" then
		out.foam += 1
	end
	if
		p.Name == "Saddle"
		or p.Name == "Primaries L"
		or p.Name == "Wind pennon"
		or p.Name == "Whitewater"
		or p.Name == "Rock sedge"
	then
		table.insert(sample, { p, p.CFrame })
	end
end
out.inMotion = { birds = 0, wings = 0, foam = 0, leaves = 0 }
local before = t:GetAttribute("Inkcap")
local b = t:GetAttribute("Snowcap")
local dt = task.wait(0.67)
out.sampleSeconds = dt
for _, row in sample do
	local p, c = row[1], row[2]
	if not p.Parent or (p.Position - c.Position).Magnitude < 0.001 then
		continue
	end
	local kind = p.Name == "Saddle" and "birds"
		or p.Name == "Primaries L" and "wings"
		or p.Name == "Whitewater" and "foam"
		or "leaves"
	out.inMotion[kind] += 1
end
if before then
	out.inkcapDelta = (t:GetAttribute("Inkcap") - before).Magnitude
	out.snowcapDelta = (t:GetAttribute("Snowcap") - b).Magnitude
end
out.fullCount = t:GetAttribute("MigrantCount")
local deer = fa:FindFirstChild("Bramble")
if deer then
	out.deerHead = tostring(deer.Head:GetPivot().LookVector)
end
return out
