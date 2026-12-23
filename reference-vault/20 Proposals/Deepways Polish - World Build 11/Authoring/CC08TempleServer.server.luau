-- Rainbell is intentionally cooperative: each visitor can solve the gate, and it stays open.
-- Server samples the feet of living walkers. No remotes, click detectors or held keys.
local players = game:GetService("Players")
local tween = game:GetService("TweenService")
local temp = workspace:WaitForChild("CC08 Deepwild"):WaitForChild("temple"):WaitForChild("Rainbell")
local pads = temp.Pads
local order = { "Rain", "Root", "Bloom" }
local rng = Random.new()
local data = {}
local function set(p, key, v)
	p:SetAttribute("Rainbell" .. key, v)
end
local function sync(p, s)
	set(p, "Step", s.step)
	set(p, "Score", s.score)
	set(p, "Deadline", s.endAt)
	set(p, "Target", s.target)
	set(p, "Wins", s.wins)
	set(p, "Note", s.note)
end
local function blank(wins)
	return { step = 0, last = "", score = 0, endAt = 0, target = 0, wins = wins or 0, note = "" }
end
local function reveal()
	if temp:GetAttribute("Open") then
		return
	end
	temp:SetAttribute("Open", true)
	for _, p in temp.Gate:GetChildren() do
		p.CanCollide = false
		p.CanQuery = false
		tween
			:Create(
				p,
				TweenInfo.new(1.06, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ CFrame = p.CFrame + Vector3.new(p:GetAttribute("Delta"), 0, 0) }
			)
			:Play()
	end
end
local function hit(pos, obj)
	local delta = pos - obj.Position
	return delta.Y > 0.35
		and delta.Y < 5.2
		and math.abs(delta.X) <= obj.Size.X * 0.5
		and math.abs(delta.Z) <= obj.Size.Z * 0.5
end
local function sample(pos)
	for _, o in pads:GetChildren() do
		if hit(pos, o) then
			return o.Name
		end
	end
	return ""
end
local function touch(s, n, now)
	if not temp:GetAttribute("Open") then
		if n ~= "Rain" and n ~= "Root" and n ~= "Bloom" then
			return
		end
		if n == order[s.step + 1] then
			s.step += 1
			s.note = ""
			if s.step == 3 then
				reveal()
			end
		else
			s.step = n == "Rain" and 1 or 0
			s.note = s.step == 0 and "The bells fall still" or ""
		end
	elseif n == "Heartstone" and s.target == 0 then
		s.score = 0
		s.endAt = now + 20
		s.note = ""
		s.target = rng:NextInteger(1, 4)
	elseif s.target ~= 0 and n == "Wisp" .. s.target then
		s.score += 1
		if s.score == 4 then
			s.wins += 1
			s.note = "The garden sings"
			s.target = 0
			s.endAt = 0
		else
			s.target = (s.target - 1 + rng:NextInteger(1, 3)) % 4 + 1
		end
	end
end
players.PlayerRemoving:Connect(function(p)
	data[p] = nil
end)
while temp.Parent do
	local now = workspace:GetServerTimeNow()
	for _, p in players:GetPlayers() do
		local c = p.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local s = data[p]
		if not h or h.Health <= 0 or not r or (r.Position - pads.Bloom.Position).Magnitude > 49 then
			if s then
				data[p] = nil
				sync(p, blank(s.wins))
			end
			continue
		end
		if not s then
			s = blank(p:GetAttribute("RainbellWins"))
			data[p] = s
			sync(p, s)
		end
		if s.target ~= 0 and now >= s.endAt then
			s.target = 0
			s.endAt = 0
			s.note = "Lights faded"
			sync(p, s)
		end
		local n = not h.Sit and sample(r.Position) or ""
		if s.last ~= n then
			s.last = n
			if n ~= "" then
				touch(s, n, now)
				sync(p, s)
			end
		end
	end
	task.wait(0.067)
end
