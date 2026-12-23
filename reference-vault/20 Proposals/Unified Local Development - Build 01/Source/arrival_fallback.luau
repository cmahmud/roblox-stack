local x=workspace:FindFirstChild("CC Expansion");assert(x and x:FindFirstChild("PierArrival"))
assert(not x:FindFirstChild("PierFallback"))
local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={x};q.IgnoreWater=true;q.RespectCanCollide=true
local land=workspace:Raycast(Vector3.new(12,1.20,15),Vector3.new(0,-2,0),q)
assert(land and land.Instance:IsDescendantOf(root) and math.abs(land.Position.Y-.8)<.06,"Fallback not dry")
local p=Instance.new("Part");p.Name="PierFallback";p.Size=Vector3.one;p.Position=Vector3.new(12,3.83,15);p.Transparency=1;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=x;return p.Name
