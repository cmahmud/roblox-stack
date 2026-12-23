-- QA only, run on the isolated Studio Play client. One staging reposition at
-- the north lake mouth, then regular Humanoid input. No state/velocity hacks.
local Run = game:GetService("RunService")
local P = game:GetService("Players")
local V = Vector3.new
assert(
	Run:IsStudio()
		and Run:IsClient()
		and Run:IsRunning()
		and game.PlaceId == 0
		and game.GameId == 0
		and workspace:GetAttribute("CCWorldDeepwild") == 8
)
assert(#P:GetPlayers() == 1, "Solo Studio QA required")
local me = P.LocalPlayer
local c = assert(me.Character)
local h = assert(c:FindFirstChildOfClass("Humanoid"))
local q = assert(c:FindFirstChild("HumanoidRootPart"))
assert(h.Health > 0 and not h.SeatPart and not h.Sit and not q.Anchored, "A living unseated avatar is required")
local path = {
	V(88, -10, 140),
	V(100, -18, 140),
	V(112, -24, 140),
	V(130, -24, 140),
	V(150, -24, 140),
	V(150, -24, 158),
	V(150, -24, 176),
	V(132, -24, 176),
	V(112, -24, 176),
	V(100, -18, 176),
	V(88, -10, 176),
	V(88, -6, 176),
}
local trace =
	{ legs = {}, states = {}, expected = #path - 1, swimFrames = 0, staging = 1, complete = false, distance = 0 }
local key = "CC08SoloGrottosSwimQA"
local function arr(v)
	return { v.X, v.Y, v.Z }
end
local t0 = os.clock()
local deadline = t0 + 25
local done = false
local i = 2
local prev = nil
local function release(reason)
	if done then
		return
	end
	done = true
	Run:UnbindFromRenderStep(key)
	if c == me.Character and h.Parent and h.Health > 0 then
		h:Move(V(0, 0, 0), false)
	end
	trace.reason = reason
	trace.time = os.clock() - t0
	trace.complete = reason == "finished" and trace.swimFrames > 0 and #trace.legs == trace.expected
	if q.Parent then
		trace.last = arr(q.Position)
	end
end
c:PivotTo(CFrame.lookAt(path[1], path[2] + V(0, 8, 0)))
task.wait(0.16)
local legStart = os.clock()
local function step()
	if done then
		return
	end
	if c ~= me.Character or not q.Parent or not h.Parent or h.Health <= 0 or h.SeatPart or h.Sit then
		release("character changed")
		return
	end
	if os.clock() > deadline then
		release("timeout")
		return
	end
	local pos = q.Position
	local state = h:GetState().Name
	trace.states[state] = (trace.states[state] or 0) + 1
	if state == "Swimming" then
		trace.swimFrames += 1
	end
	if prev then
		trace.distance += (pos - prev).Magnitude
	end
	prev = pos
	local toward = path[i] - pos
	if toward.Magnitude < 2.08 then
		table.insert(trace.legs, {
			number = i - 1,
			position = arr(pos),
			residual = toward.Magnitude,
			state = state,
			seconds = os.clock() - legStart,
		})
		i += 1
		if i > #path then
			release("finished")
			return
		end
		legStart = os.clock()
		toward = path[i] - pos
	end
	if os.clock() - legStart > 4.4 or toward.Magnitude > 34 then
		trace.target = arr(path[i])
		release("stalled or displaced")
		return
	end
	h:Move(toward.Unit, false)
end
Run:BindToRenderStep(key, Enum.RenderPriority.Input.Value + 2, function()
	local ok, err = pcall(step)
	if not ok then
		release(tostring(err))
	end
end)
repeat
	task.wait(0.05)
until done or os.clock() > deadline
if not done then
	release("timeout")
end
return trace
