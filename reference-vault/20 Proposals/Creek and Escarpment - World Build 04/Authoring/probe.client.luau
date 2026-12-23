-- Optional Studio client probe from a normal spawn. No edits.
local rig = workspace.CCWorld04Mill
local rotor = rig.Rotor
local ribbon = rig.NorthFalls.Streak
local axle = rig.AxleWalk.shaft
local bad = 0
for _, p in ipairs(rig:GetDescendants()) do
	if
		p:IsA("BasePart")
		and (
			p.Anchored ~= true
			or p.CanTouch
			or p.CanCollide ~= (p.Parent == rig.AxleWalk)
			or p.CanQuery ~= p.CanCollide
			or p.Transparency == 1 and p.CanCollide
		)
	then
		bad += 1
	end
end
local old = rotor:GetPivot()
local orig = ribbon.Position
local bearing = axle.CFrame
local now = workspace:GetServerTimeNow()
task.wait(0.75)
local latest = rotor:GetPivot()
local _, angle = old:ToObjectSpace(latest):ToAxisAngle()
return {
	bad = bad,
	pivotTravel = (old.Position - latest.Position).Magnitude,
	angle = angle,
	dt = workspace:GetServerTimeNow() - now,
	flow = (orig - ribbon.Position).Magnitude,
	axleFixed = bearing == axle.CFrame,
	visibleSolid = #rig.AxleWalk:GetChildren(),
	wheelCount = #rotor:GetChildren(),
	fallCount = #rig.NorthFalls:GetChildren(),
}
