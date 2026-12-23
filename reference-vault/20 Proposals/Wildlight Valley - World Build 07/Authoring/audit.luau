local W,T,R=workspace,workspace.Terrain,game:GetService("RunService")
local root=assert(W:FindFirstChild("CC07 Wildlight"))
local out={world=W:GetAttribute("CCWorldWildlight"),old=W:GetAttribute("CCWorldBuild"),parts=0,hidden=0,groups={},clock=game.Lighting.ClockTime,water=T.WaterReflectance,sources={},trapCaps=0}
for _,p in W:GetDescendants() do
 if p:IsA("BasePart") and not p:IsA("Terrain") then
  out.parts+=1
  if p.CanCollide and p.Transparency>=.95 then out.hidden+=1 end
 end
end
for _,p in root:GetChildren() do
 local a={parts=0,solids=0};
 for _,o in p:GetDescendants() do if o:IsA("BasePart") then a.parts+=1;if o.CanCollide then a.solids+=1 end end end
 out.groups[p.Name]=a
end
for _,p in game:GetDescendants() do if p:IsA("LuaSourceContainer") then table.insert(out.sources,p.Name) end end
return out
