-- Build 04 final local infill. Lands extend completely to visible cliff faces;
-- close the drop slots between rotated bluffs, without installing wall volumes.
local W = workspace
assert(game.PlaceId == 0 and game.GameId == 0 and not game:GetService("RunService"):IsRunning())
assert(W:GetAttribute("CCWorldBuild") == 4)
local land = assert(W:FindFirstChild("CC04Land"))
assert(land:GetAttribute("LocalField") == "Knuckle04" and not land:FindFirstChild("06 • Flank turf"))
local g = Instance.new("Folder")
g.Name = "06 • Flank turf"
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
-- Continuous sloping ground between the climbing ridge and its backing wall,
-- not an expanded barrier or a collision-only cap.
local a, b = V(-110, 33, -14), V(-110, 17, -47)
contour("West slope return", CFrame.lookAt((a + b) / 2, b) * C(0, -1.37, 0), V(19.18, 2.75, (a - b).Magnitude + 0.08))
shelf("West below brow", -120, -101, -47, -14, 16.8)
shelf("West crown return", -127, -111.95, -69, -46.9, 17.02)
shelf("Ladder crown return", -126, -114.96, -13, 46, 33.01)
shelf("Snowbank fern", -101, -92, -5, -2, 25.01)
shelf("East crown return", 101, 126, -78, -43.6, 17.08)
shelf("East far shelf", 109.85, 119, -43.7, -19, 18.05)
shelf("East sweep", 86.96, 120, -19, 9, 14.47)
shelf("Bank behind trees", 109.86, 119, 9, 27, 10.73)
shelf("Far orchard", 109.86, 119, 27, 46, 6.93)
shelf("Windward slot", -22, 25, -108, -95, 40.01)
shelf("Dappled turn", -97, 94, 104, 119, 1.03)
shelf("South country", -114, -87, 91, 105, 1.03)
g.Parent = land
return { parts = #g:GetChildren(), nativeVisibleGround = true }
