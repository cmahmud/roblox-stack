-- Synthetic regression for a sliding breakwater. Never loads an existing place.
local v = Vector3.new
local function solid(name, xyz, size)
    local p = Instance.new("Part")
    p.Name, p.Anchored = name, true
    p.Position, p.Size = xyz, size
    p.Parent = workspace
    return p
end

local floor = solid("Course", v(0,-1,0), v(96,2,48))
local gate = solid("Floodgate", v(0,8,0), v(6,16,60))
local start, target = v(-30,3,0), v(30,3,0)
headless.camera = {center = v(0,4,0), height = 80, yaw = 25, pitch = 58}

local function route()
    local path = game:GetService("PathfindingService"):CreatePath({
        AgentRadius = 2, AgentHeight = 6, AgentCanJump = false, WaypointSpacing = 5,
    })
    path:ComputeAsync(start, target)
    return path.Status, path:GetWaypoints()
end

local sight = workspace:Raycast(start, target-start)
assert(sight and sight.Instance == gate and math.abs(sight.Position.X+3) < 0.01, "closed analytic first hit must be at x=-3")
local status, nodes = route()
assert(status == Enum.PathStatus.NoPath and #nodes == 0, "closed passage leaked a route")
print("closed NoPath", #nodes, "hit x", sight.Position.X)
-- MUTATION_POINT
task.wait(0.25)
-- Open only the lower part of the floodgate. Its lower edge is now z=-7.
gate.Position = v(0,8,23)
assert(workspace:Raycast(start, target-start).Instance == gate, "shortcut should still be blocked")
local detour, path = route()
assert(detour == Enum.PathStatus.Success and #path >= 3, "must find a detour")
-- At the x=0 plane, the center must clear the gate by at least the 2-stud planner radius.
local intersection, distance = nil, 0
local prev = start
for _, point in path do
    local here = point.Position
    if prev.X < 0 and here.X >= 0 then
        intersection = prev.Z - prev.X * (here.Z-prev.Z)/(here.X-prev.X)
    end
    distance += (here-prev).Magnitude
    prev = here
end
assert(intersection and intersection <= -8.99 and intersection >= -22.01 and distance > 60, "route must clear lower lip without leaving deck")

local avatar = game:GetService("Players"):CreateHumanoidModelFromDescription(
    Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
avatar.Name = "SyntheticWalker"
avatar.Parent = workspace
avatar:PivotTo(CFrame.new(start))
for n, point in path do
    avatar.Humanoid:MoveTo(point.Position)
    assert(avatar.Humanoid.MoveToFinished:Wait(), "walker blocked at waypoint "..n)
end
local miss = (avatar:GetPivot().Position-target).Magnitude
assert(miss < 1, "stand within one stud of goal")
assert(avatar.Humanoid.FloorMaterial == floor.Material, "lost floor contact")
print("detour", #path, "distance", distance, "crossing z", intersection, "finish error", miss, "virtual s", time())
-- Remove the obstacle and walker, check that the index and route both refresh.
avatar:Destroy()
gate:Destroy()
task.wait(0.25)
assert(workspace:Raycast(start, target-start) == nil, "stale gate or walker")
local clear, direct = route()
assert(clear == Enum.PathStatus.Success and #direct > 0)
for _, point in direct do
    assert(math.abs(point.Position.Z)<0.01, "unnecessary turn on clear deck")
end
print("clear", #direct, "waypoints; line of sight restored")
