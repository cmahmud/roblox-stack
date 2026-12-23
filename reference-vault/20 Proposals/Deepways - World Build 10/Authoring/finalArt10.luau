local W = workspace
assert(W:GetAttribute("CCWorldDeepways") == 10 and game.PlaceId == 0 and not game:GetService("RunService"):IsRunning())
local shrine = W["CC10 Deepways"].cistern["Ochre Cistern"]
local well = shrine["Old well"]
assert(well and not well:GetAttribute("MovedClear"))
well:PivotTo(well:GetPivot() + Vector3.new(0, 0, -4.1))
well:SetAttribute("MovedClear", true)
local T = shrine["Vault court"]
local p = T["Eroded carved lintel"]
for _, sg in { -1, 1 } do
	local part = Instance.new("Part")
	part.Name = "Lintel suspension strap"
	part.Size = Vector3.new(0.15, 2.35, 0.58)
	part.Material = Enum.Material.Metal
	part.Color = Color3.fromRGB(150, 104, 66)
	part.CFrame =
		CFrame.lookAt(p.Position + Vector3.new(sg * 4.9, 2.30, -0.48), p.Position + Vector3.new(sg * 4.9, 2.30, -1.48))
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = T
end
return { oldWell = "moved clear of the sheltered arcade column", mounts = 2 }
