-- Deepways 10. Read-only, use native Play client once near a grove and once in Reedglass.
local scene = workspace["CC10 Deepways"].living
local r = {
	trees = 0,
	parts = 0,
	flags = 0,
	ferns = 0,
	loaches = 0,
	moths = 0,
	movedFish = 0,
	tailedFish = 0,
	movedMoths = 0,
	beatingWings = 0,
	movedFans = 0,
	movedLeaf = 0,
}
local actor, leaves = {}, {}
for _, p in scene:GetDescendants() do
	if p:IsA("BasePart") then
		r.parts += 1
		local trunk = p.Name == "Heartwood"
		if not p.Anchored or p.CanCollide ~= trunk or p.CanQuery ~= trunk or p.CanTouch then
			r.flags += 1
		end
		if trunk then
			r.trees += 1
		end
		if p.Name == "Bracken" then
			r.ferns += 1
		end
		if p:GetAttribute("Breeze10") then
			table.insert(leaves, { p, p.CFrame })
		end
	elseif p:IsA("Model") and p:GetAttribute("Float10") then
		local fish = p:GetAttribute("Float10") == "loach"
		local body = p[fish and "Flank" or "Thorax"]
		local joint = p[fish and "Scull" or "Left"]
		if fish then
			r.loaches += 1
		else
			r.moths += 1
		end
		table.insert(actor, { body, joint, body.CFrame, body.CFrame:ToObjectSpace(joint.CFrame), fish })
	end
end
r.interval = task.wait(0.63)
for _, q in actor do
	local b, j, c, d, fish = table.unpack(q)
	if b.Parent and j.Parent then
		if (b.Position - c.Position).Magnitude > 0.018 then
			local n = fish and "movedFish" or "movedMoths"
			r[n] += 1
		end
		if (b.CFrame:ToObjectSpace(j.CFrame).Position - d.Position).Magnitude > 0.0002 then
			local n = fish and "tailedFish" or "beatingWings"
			r[n] += 1
		end
	end
end
for _, q in leaves do
	local p, cf = table.unpack(q)
	if p.Parent and (p.Position - cf.Position).Magnitude > 0.001 then
		local n = p.Name == "Grotto fan" and "movedFans" or "movedLeaf"
		r[n] += 1
	end
end
for _, name in { "FishVisible10", "MothVisible10", "LeavesVisible10", "Season10", "Squall10", "Reduced10" } do
	r[name] = scene:GetAttribute(name)
end
return r
