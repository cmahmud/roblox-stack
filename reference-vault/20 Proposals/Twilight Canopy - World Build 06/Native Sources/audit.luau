local R=game:GetService("CollectionService")
local T=workspace.Terrain
local L=game:GetService("Lighting")
local data={build=workspace:GetAttribute("CCWorldBuild"),solar=L.ClockTime,parts=0,hidden=0,groups={},scripts={},novelTags={},terrain={}}
for _,p in workspace:GetDescendants() do
 if p:IsA("BasePart") and not p:IsA("Terrain") then data.parts+=1;if p.CanCollide and p.Transparency>=.95 then data.hidden+=1 end end
end
for _,p in workspace["CC06 Twilight"]:GetChildren() do data.groups[p.Name]=#p:GetDescendants() end
for _,n in {"CC05Sway","CC05Fall","CC05Glow","CC06Leaf","CC06Rustle","CC06Spore"} do data.novelTags[n]=#R:GetTagged(n) end
for _,s in ipairs(game:GetDescendants()) do if s:IsA("LuaSourceContainer") then table.insert(data.scripts,s.Name) end end
local p=RaycastParams.new();p.FilterDescendantsInstances={T};p.FilterType=Enum.RaycastFilterType.Include;p.IgnoreWater=false
for _,pt in {{-48,344},{48,368},{-117,232},{150,310},{0,0},{110,418},{365,402},{-305,-222},{103,-226}} do
 local hit=workspace:Raycast(Vector3.new(pt[1],313,pt[2]),Vector3.new(0,-358,0),p)
 table.insert(data.terrain,{x=pt[1],z=pt[2],y=hit and hit.Position.Y or nil,type=hit and hit.Material.Name or nil})
end
return data
