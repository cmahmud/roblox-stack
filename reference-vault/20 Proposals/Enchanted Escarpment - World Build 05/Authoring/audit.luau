local c=game:GetService("CollectionService")
local r={count=0,hidden=0,mesh=0,groups={},tags={},oldScripts={},terrain={}}
for _,p in workspace:GetDescendants() do
 if p:IsA("BasePart") and not p:IsA("Terrain") then
  r.count+=1;if p.CanCollide and p.Transparency>=.95 then r.hidden+=1 end
  if p:IsA("MeshPart") then r.mesh+=1 end
 end
end
for _,p in workspace["CC05 Expansion"]:GetChildren() do r.groups[p.Name]=#p:GetDescendants() end
for _,n in {"Sway","Glow","Ripple","Spin","Bob","Fall"} do
 local bad=0;local ps=c:GetTagged("CC05"..n)
 for _,p in ps do if not p:IsA("BasePart") or p.CanCollide or not p.Anchored then bad+=1 end end
 r.tags[n]={count=#ps,bad=bad}
end
for _,p in game:GetService("StarterPlayer").StarterPlayerScripts:GetChildren() do table.insert(r.oldScripts,p.Name) end
local prm=RaycastParams.new()
for _,p in {{48,157},{100,141},{0,-183},{145,230},{145,-250},{-220,-178},{18,-160},{-96,17},{-123,17},{-155,17}} do
 local h=workspace:Raycast(Vector3.new(p[1],280,p[2]),Vector3.new(0,-325,0),prm)
 table.insert(r.terrain,{x=p[1],z=p[2],y=h and h.Position.Y or nil,mat=h and h.Material.Name or nil,part=h and h.Instance.Name or nil})
end
return r
