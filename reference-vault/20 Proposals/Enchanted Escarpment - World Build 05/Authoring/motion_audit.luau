local C=game:GetService("CollectionService")
local out,f={},{}
task.wait(.38)
for _,k in {"Sway","Glow","Fall","Spin","Ripple","Bob"} do
 local r={total=0,moved=0,bad=0};out[k]=r
 for _,p in C:GetTagged("CC05"..k) do
  if p:IsA("BasePart") and p:IsDescendantOf(workspace) then
   r.total+=1
   if not p.Anchored or p.CanCollide then r.bad+=1 end
   f[p]={r,p.CFrame,p.Size,p.Transparency} end
 end
end
task.wait(.68)
for p,a in pairs(f) do if p.CFrame~=a[2] or p.Size~=a[3] or p.Transparency~=a[4] then a[1].moved+=1 end end
return out
