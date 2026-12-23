-- Deepways 10 | Cooperative mechanisms, no requests or remotes from clients.
-- The two secret doors open only once and stay open; visitors cannot be locked in.
local Players = game:GetService("Players")
local Tween = game:GetService("TweenService")
local district = workspace:WaitForChild("CC10 Deepways"):WaitForChild("village")
local reg = district:WaitForChild("Vesper Registry")
local mill = district:WaitForChild("Tide Mill")
local last = {}
local function reveal(g)
	local offset = g:GetAttribute("Slide")
	for _, piece in g:GetChildren() do
		if piece:IsA("BasePart") then
			piece.CanCollide = false
			piece.CanQuery = false
			Tween:Create(
				piece,
				TweenInfo.new(1.27, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ CFrame = piece.CFrame + offset }
			):Play()
		end
	end
end
local function illuminate(p, on)
	p.Material = on and Enum.Material.Neon or Enum.Material.Metal
	p.Color = Color3.fromHex(on and "FDCC60" or "BF7641")
end
local function step(plate, now)
	if plate == reg.Sundial then
		if reg:GetAttribute("BookcaseOpen") then
			return
		end
		reg:SetAttribute("BookcaseOpen", true)
		reg:SetAttribute("BooksAt", now)
		illuminate(plate, true)
		reveal(reg.Dawn)
		reveal(reg.Dusk)
	elseif plate == reg.Cord then
		if not reg:GetAttribute("BookcaseOpen") or now - (reg:GetAttribute("BellAt") or -1e8) < 3.5 then
			return
		end
		reg:SetAttribute("BellAt", now)
		if not reg:GetAttribute("BelfryOpen") then
			reg:SetAttribute("BelfryOpen", true)
			illuminate(plate, true)
			reveal(reg.Shutter)
		end
	elseif plate == mill.Switch then
		if now - (mill:GetAttribute("PoweredAt") or -1e8) < 2 then
			return
		end
		local active = not mill:GetAttribute("Running")
		mill:SetAttribute("Running", active)
		mill:SetAttribute("PoweredAt", now)
		illuminate(plate, active)
	end
end
local plates = { reg.Sundial, reg.Cord, mill.Switch }
local function plateUnderfoot(root)
	for _, plate in plates do
		local v = plate.CFrame:PointToObjectSpace(root.Position)
		if
			v.Y > 0.24
			and v.Y < 5.05
			and math.abs(v.X) < plate.Size.X * 0.5 + 0.21
			and math.abs(v.Z) < plate.Size.Z * 0.5 + 0.21
		then
			return plate
		end
	end
	return nil
end
Players.PlayerRemoving:Connect(function(pl)
	last[pl] = nil
end)
while district.Parent do
	local now = workspace:GetServerTimeNow()
	for _, pl in Players:GetPlayers() do
		local c = pl.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local plate
		if root and h and h.Health > 0 and not h.Sit then
			plate = plateUnderfoot(root)
		end
		if last[pl] ~= plate then
			last[pl] = plate
			if plate then
				step(plate, now)
			end
		end
	end
	task.wait(0.059)
end
