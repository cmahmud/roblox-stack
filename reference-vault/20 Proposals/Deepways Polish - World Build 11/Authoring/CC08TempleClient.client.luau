-- Per-player clues and wisps: visitors share the passage but never compete for a light.
local tween = game:GetService("TweenService")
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
	-- Keep a readable solid core instead of an overexposed neon square.
	sun.Material = Enum.Material.SmoothPlastic
	local jade, honey = H("4CADA1"), H("D99A45")
	local plaque = hall.Whisper.Paint.Legend
	local verse = "One foot on the sun wakes\nfour fleeting stars."
	local relief = m:WaitForChild("Orchard relief")
	local hub = relief.Heartstone["Sun die"]
	local hubHome = hub:GetAttribute("Origin")
	local shown, carried = nil, -1
	local motions = {}
	local function slide(p, delta, duration, instant)
		local current = motions[p]
		if current then
			current:Cancel()
		end
		local cf = p:GetAttribute("Origin") + delta
		if instant then
			p.CFrame = cf
		else
			local move = tween:Create(
				p,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ CFrame = cf }
			)
			motions[p] = move
			move:Play()
		end
	end
	local lastStep, wasOpen, lastScore = -1, false, 0
	local lastNote = -100
	local changed = 0
	local function makeMarker()
		local marker = Instance.new("BillboardGui")
		marker.ResetOnSpawn = false
		marker.Name = "Wisp guide"
		marker.Size = UDim2.fromOffset(112, 40)
		marker.StudsOffsetWorldSpace = V(0, 3.55, 0)
		marker.MaxDistance = 26
		marker.AlwaysOnTop = false
		marker.Enabled = false
		marker.Parent = me:WaitForChild("PlayerGui")
		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.fromScale(1, 1)
		arrow.TextScaled = true
		arrow.Text = ""
		arrow.Font = Enum.Font.GothamBold
		arrow.TextColor3 = H("FFE29A")
		arrow.TextStrokeTransparency = 0.23
		arrow.BackgroundTransparency = 1
		arrow.Parent = marker
		return marker, arrow
	end
	local marker, arrow = makeMarker()
	while m.Parent do
		-- A reset normally preserves the marker. If PlayerGui was rebuilt, bind
		-- exactly once to its replacement without resetting the bell or any win.
		if not marker:IsDescendantOf(me) then
			marker:Destroy()
			marker, arrow = makeMarker()
		end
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
				bell.Color = on and tile:GetAttribute("Ink") or H("493D44")
				bell.Material = on and Enum.Material.Neon or Enum.Material.Metal
				for _, stroke in relief["Die" .. i]:GetChildren() do
					stroke.Color = on and H("2B262E") or H("CFAF78")
					stroke.Material = on and Enum.Material.SmoothPlastic or Enum.Material.Neon
				end
				if lastStep == -1 or (i <= lastStep) ~= on then
					slide(relief["Tongue" .. i], V(0, on and 2 or 0, 0), 0.37, lastStep == -1)
				end
			end
			lastStep = step
			wasOpen = open
			lastScore = score
		end
		local won = attr("Wins", 0) > 0
		if shown ~= won then
			for _, s in { -1, 1 } do
				slide(relief["Leaf" .. s], V(won and s * 4.48 or 0, 0, 0), 1.53, shown == nil)
			end
			shown = won
		end
		local timer = math.max(0, math.ceil(attr("Deadline", 0) - now))
		local msg = goal > 0 and ("The heart keeps time.\n" .. score .. " / 4      " .. timer .. " s")
			or (
				score == 4 and "The herons return.\nThe sun waits for another footfall."
				or (note == "Lights faded" and "Stars fade. One foot on the sun\nwakes them again." or verse)
			)
		if plaque.Text ~= msg then
			plaque.Text = msg
		end
		if goal > 0 then
			local chase = score .. " / 4    " .. timer .. " s\n▼"
			if arrow.Text ~= chase then
				arrow.Text = chase
			end
		end
		if carried ~= goal then
			carried = goal
			for i = 1, 4 do
				local flow = relief.Runnels["Flow" .. i]
				flow.Material = i == goal and Enum.Material.Neon or Enum.Material.Metal
				flow.Color = i == goal and H("F1DCA6") or H("BA854B")
			end
		end
		-- The idle sun lifts out of its rays, then sinks as the foot engages it.
		hub.CFrame = hubHome + V(0, goal == 0 and (0.195 + 0.16 * math.sin(now * 2.42)) or 0, 0)
		local a = (now - lastNote)
		local sway = 0.055 * math.sin(now * 1.21) + 0.57 * math.exp(-1.46 * a) * math.sin(a * 6.4)
		local cf = hinge * A(0, 0, sway)
		for p, offset in toll do
			p.CFrame = cf * offset
		end
		sun.CFrame = F(sunPosition + V(0, 0.48 * math.sin(now * 1.18), 0)) * A(0, now * 0.95, math.pi * 0.25)
		local after = score == 4 and math.max(0, 1 - (now - changed) / 2.6) or 0
		sun.PointLight.Brightness = 0.94 + 0.11 * math.sin(now * 1.6) + 0.45 * after
		sun.Color = jade:Lerp(honey, math.min(1, after * 2))
		for i = 1, 4 do
			local p = pts["Wisp" .. i]
			local lit = i == goal or after > 0
			local glint = p.Glint
			glint.Transparency = lit and 0 or 1
			p.Enamel.Material = lit and Enum.Material.Neon or Enum.Material.Marble
			if lit then
				local phase = now * 2.64 + i * 0.68
				glint.CFrame = F(
					p.Position
						+ V(0.31 * math.cos(phase), 1.62 + 0.34 * math.sin(phase) + 1.6 * after, 0.15 * math.sin(phase))
				) * A(0.4, phase, 0.78)
				if goal == i then
					marker.Adornee = p
				end
			end
		end
		marker.Enabled = head ~= nil and goal > 0 and timer > 0
		task.wait(near < 48 and 0.033 or 0.11)
	end
	for _, move in motions do
		move:Cancel()
	end
	marker:Destroy()
end
while temple.Parent do
	if not root or not root.Parent then
		root = temple:WaitForChild("Rainbell")
	end
	bind(root)
end
