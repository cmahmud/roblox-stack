-- Optional one-shot Studio Client QA only, not packaged as runtime content.
-- Seek the local scenery clock, return it to its previous value on success or error.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId == 0 and workspace:GetAttribute("CCWorldHighwild") == 9)
local root = workspace["CC08 Deepwild"].elder.Elders
local extra = workspace["CC09 Highwild"].dragons
local prev = extra:GetAttribute("PreviewSecond")
local CHECK = {
	maxWristGap = 0,
	allRoles = 0,
	hunts = 0,
	sleeps = 0,
	clashes = 0,
	challenge = 0,
	counter = 0,
	disengage = 0,
	permutations = {},
	frames = 0,
}
local actors = { root.Caldera, root.Hoarfrost, root.Cumulon }
local function seek(t)
	extra:SetAttribute("PreviewSecond", t)
	run.Heartbeat:Wait()
	run.Heartbeat:Wait()
	CHECK.frames += 1
	for _, m in actors do
		assert(m:GetAttribute("WingJoints") == 6, "No enhanced rig")
		for _, wing in { m.LeftWing, m.RightWing } do
			local a, b = wing.Shoulder, wing["Leading edge"]
			local v = a.CFrame * Vector3.new(0, 0, -a.Size.Z / 2 + 0.055)
			local w = b.CFrame * Vector3.new(0, 0, b.Size.Z / 2 - 0.055)
			local dx = (v - w).Magnitude
			assert(dx < 0.015, "Unexpected wing disconnect " .. m.Name .. " gap: " .. dx)
			CHECK.maxWristGap = math.max(dx, CHECK.maxWristGap)
		end
	end
end
local function expect(m, state)
	local v = m:GetAttribute("State")
	assert(v == state, m.Name .. " expected " .. state .. " saw " .. tostring(v))
end
local function test()
	for i = 0, 2 do
		local a, b, c = actors[i + 1], actors[(i + 1) % 3 + 1], actors[(i + 2) % 3 + 1]
		local t = 76 * i
		seek(t + 21.96)
		expect(a, "Challenge")
		expect(b, "Recoil")
		CHECK.challenge += 1
		seek(t + 23.82)
		expect(b, "Counter")
		expect(a, "Recoil")
		CHECK.counter += 1
		seek(t + 26.38)
		local w = a.LeftWing.Thumb.Position - a.RightWing.Thumb.Position
		seek(t + 26.8)
		expect(a, "Clashing")
		expect(b, "Clashing")
		assert(a:GetAttribute("Rival") == b.Name and b:GetAttribute("Rival") == a.Name)
		assert(extra.Reedglass.Break5.Transparency < 0.9)
		assert(a.Mist.Sigh4.Transparency < 0.6 and b.Mist.Sigh4.Transparency < 0.6)
		local delta = (w - (a.LeftWing.Thumb.Position - a.RightWing.Thumb.Position)).Magnitude
		assert(delta > 0.02, "Wings are rigid")
		CHECK.clashes += 1
		seek(t + 29.64)
		expect(a, "Disengage")
		expect(b, "Disengage")
		CHECK.disengage += 1
		seek(t + 35)
		expect(c, "Hunting")
		seek(t + 36)
		expect(c, "Snap")
		local fish = extra.Reedglass.Fish
		assert(fish.Transparency < 0.25)
		local trout = (fish.Position - c.Skull.Snout.Position).Magnitude
		assert(trout < 6, "Trout not at jaw")
		CHECK.hunts += 1
		seek(t + 58)
		expect(a, "Sleeping")
		expect(b, "Sleeping")
		assert(a.Skull.Iris.Transparency > 0.96 and b.Skull.Iris.Transparency > 0.96)
		assert(fish.Transparency == 1 and extra.Reedglass.Break4.Transparency == 1)
		CHECK.sleeps += 2
		CHECK.allRoles += 3
		CHECK.permutations[i + 1] =
			{ lead = a.Name, counter = b.Name, hunter = c.Name, troutDistance = trout, wingTravel = delta }
	end
end
local ok, err = pcall(test)
extra:SetAttribute("PreviewSecond", prev)
run.Heartbeat:Wait()
CHECK.restored = extra:GetAttribute("PreviewSecond") == prev
CHECK.passed = ok
if not ok then
	CHECK.error = tostring(err)
end
return CHECK
