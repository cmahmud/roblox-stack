-- Per-player clues and wisps: visitors share the passage but never compete for a light.
local me = game:GetService("Players").LocalPlayer
local temple = workspace:WaitForChild("CC08 Deepwild"):WaitForChild("temple")
local root = temple:WaitForChild("Rainbell")
local padNames = { "Rain", "Root", "Bloom" }
local V, A, F, H = Vector3.new, CFrame.Angles, CFrame.new, Color3.fromHex
local function attr(k, fallback)
	local a = me:GetAttribute("Rainbell" .. k)
	return a == nil and fallback or a
end
local function bind(m)
	local pts = m:WaitForChild("Pads")
	local hall = m:WaitForChild("Night garden")
	local air = m:WaitForChild("Air")
	local hinge = F(99, 44.16, 338.94)
	local toll = {}
	for _, b in air:GetChildren() do
		if b.Name == "Toll" then
			toll[b] = hinge:ToObjectSpace(b.CFrame)
		end
	end
	local sun = air:WaitForChild("Sun")
	local sunPosition = sun.Position
	local plaque = hall.Whisper.Paint.Legend
	local clue = hall["Carved clue"].Paint.Legend
	local lastStep, wasOpen, lastScore = -1, false, 0
	local lastNote = 0
	local changed = 0
	local marker = Instance.new("BillboardGui")
	marker.Name = "Wisp guide"
	marker.Size = UDim2.fromOffset(46, 30)
	marker.StudsOffsetWorldSpace = V(0, 3, 0)
	marker.MaxDistance = 26
	marker.AlwaysOnTop = false
	marker.Enabled = false
	marker.Parent = me:WaitForChild("PlayerGui")
	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.fromScale(1, 1)
	arrow.TextScaled = true
	arrow.Text = "▼"
	arrow.Font = Enum.Font.GothamBold
	arrow.TextColor3 = H("FFE29A")
	arrow.TextStrokeTransparency = 0.23
	arrow.BackgroundTransparency = 1
	arrow.Parent = marker
	while m.Parent do
		local head = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local cc = workspace.CurrentCamera
		local near = math.min(
			head and (head.Position - pts.Bloom.Position).Magnitude or 9999,
			cc and (cc.CFrame.Position - pts.Bloom.Position).Magnitude or 9999
		)
		if near >= 135 then
			marker.Enabled = false
			task.wait(0.6)
			continue
		end
		local now = workspace:GetServerTimeNow()
		local open = m:GetAttribute("Open")
		local step = open and 3 or attr("Step", 0)
		local goal, score = attr("Target", 0), attr("Score", 0)
		local note = attr("Note", "")
		if step ~= lastStep or open ~= wasOpen or score ~= lastScore then
			if lastStep ~= -1 then
				lastNote = now
			end
			changed = now
			for i, name in padNames do
				local on = i <= step
				local tile = pts[name]
				local bell = hall["Chime" .. i]
				tile.Enamel.Material = on and Enum.Material.Neon or Enum.Material.Marble
				bell.Color = on and tile:GetAttribute("Ink") or H("524758")
				bell.Material = on and Enum.Material.Neon or Enum.Material.Metal
			end
			lastStep = step
			wasOpen = open
			lastScore = score
		end
		local cue = open and "THE WAY IS OPEN\nFollow the bells inside"
			or ((note ~= "" and note or "STEP ON THE STONES") .. "\nRAIN   >   ROOT   >   BLOOM")
		if clue.Text ~= cue then
			clue.Text = cue
		end
		local timer = math.max(0, math.ceil(attr("Deadline", 0) - now))
		local msg = goal > 0 and ("CATCH THE LIGHTS     " .. score .. "/4\n" .. timer .. " s")
			or (
				(note ~= "" and note or "CATCH FOUR LIGHTS")
				.. "\n"
				.. (score == 4 and "Step on START to play again" or "STEP ON START")
			)
		if plaque.Text ~= msg then
			plaque.Text = msg
		end
		local a = (now - lastNote)
		local sway = 0.055 * math.sin(now * 1.21) + 0.57 * math.exp(-1.46 * a) * math.sin(a * 6.4)
		local cf = hinge * A(0, 0, sway)
		for p, offset in toll do
			p.CFrame = cf * offset
		end
		sun.CFrame = F(sunPosition + V(0, 0.48 * math.sin(now * 1.18), 0)) * A(0, now * 0.95, math.pi * 0.25)
		local after = score == 4 and math.max(0, 1 - (now - changed) / 2.6) or 0
		sun.PointLight.Brightness = 1.6 + 0.21 * math.sin(now * 1.6) + 1.46 * after
		sun.Color = after > 0 and H("FFE39E") or H("7BEDD5")
		for i = 1, 4 do
			local p = pts["Wisp" .. i]
			local lit = i == goal or after > 0
			local glint = p.Glint
			glint.Transparency = lit and 0 or 1
			p.Enamel.Material = lit and Enum.Material.Neon or Enum.Material.Marble
			if lit then
				local phase = now * 2.64 + i * 0.68
				glint.CFrame = F(
					p.Position + V(
							0.31 * math.cos(phase),
							1.62 + 0.34 * math.sin(phase) + 1.6 * after,
							0.15 * math.sin(phase)
						)
				) * A(0.4, phase, 0.78)
				if goal == i then
					marker.Adornee = p
				end
			end
		end
		marker.Enabled = goal > 0 and timer > 0
		task.wait(near < 48 and 0.033 or 0.11)
	end
	marker:Destroy()
end
while temple.Parent do
	if not root or not root.Parent then
		root = temple:WaitForChild("Rainbell")
	end
	bind(root)
end
