-- Build 04 final local infill. Lands extend completely to visible cliff faces;
-- close the drop slots between rotated bluffs, without installing wall volumes.
local W = workspace
assert(game.PlaceId == 0 and game.GameId == 0 and not game:GetService("RunService"):IsRunning())
assert(W:GetAttribute("CCWorldBuild") == 4)
local land = assert(W:FindFirstChild("CC04Land"))
assert(land:GetAttribute("LocalField") == "Knuckle04" and not land:FindFirstChild("09 • Passage approaches"))
local g = Instance.new("Folder")
g.Name = "09 • Passage approaches"
local V, C, P, M = Vector3.new, CFrame.new, Color3.fromRGB, Enum.Material
local function contour(n, cf, size)
	local p = Instance.new("Part")
	p.Name = n
	p.Anchored = true
	p.CanCollide = true
	p.CanTouch = false
	p.Material = M.Grass
	p.Color = P(62, 116, 50)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Parent = g
end
local function shelf(n, x1, x2, z1, z2, y)
	contour(n, C((x1 + x2) / 2, (y - 4) / 2, (z1 + z2) / 2), V(x2 - x1, y + 4, z2 - z1))
end
-- Turf laid in two shallow notches, not an invisible floor. Retains unaltered
-- survey and leaves a free 18-stud-wide water mouth into the narrow creek.
shelf("West lily bank", -12.15, -9.0, -68.2, -62.9, 0.81)
shelf("East lily bank", 9, 12.15, -68.2, -62.9, 0.80)
g.Parent = land
return { parts = #g:GetChildren(), nativeVisibleGround = true }
