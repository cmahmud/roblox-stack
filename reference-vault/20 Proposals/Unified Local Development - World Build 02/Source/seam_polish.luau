-- Optional normalization of the NEW artist pass only. Detect identical endpoints
-- before removing the second purely decorative post. The collision seam is separate.
assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning())
local t=assert(workspace:FindFirstChild("CCWorld02Heritage"))
assert(t:GetAttribute("GeometryRevision")=="Cutwater 02.1" and t:GetAttribute("AuthoredPartCount")==1692)
local items={}
local total=0
for _,v in ipairs(t:GetDescendants()) do
 if v:IsA("BasePart") then total+=1 end
 if v.Name=="Mortised post" or v.Name=="Weather cap" then
  assert(v:IsA("Part") and v.Anchored and not v.CanCollide and not v.CanTouch and not v.CanQuery and #v:GetChildren()==0)
  table.insert(items,v)
 end
end
assert(total==1692)
-- Deterministic tie break: favour the heavy nameplate timbers on the two crossings.
local function rank(x)
 local k=x.Parent.Name:sub(1,2)
 return if k=="02" then 1 elseif k=="04" then 2 else 3
end
table.sort(items,function(a,b)
 if rank(a)~=rank(b) then return rank(a)<rank(b) end
 if a.Position.X~=b.Position.X then return a.Position.X<b.Position.X end
 if a.Position.Y~=b.Position.Y then return a.Position.Y>b.Position.Y end
 return a.Position.Z<b.Position.Z
end)
local keep,spare={},{}
for _,v in ipairs(items) do
 local duplicate=false
 for _,k in ipairs(keep) do
  if v.Name==k.Name and v.Size==k.Size and (v.Position-k.Position).Magnitude<.27 then
   duplicate=true;break
  end
 end
 table.insert(duplicate and spare or keep,v)
end
assert(#spare==75,"Expected 34 exact and 41 near-overlapping endpoints, no mutation")
for _,v in ipairs(spare) do v:Destroy() end
-- Center any orphan cap left by 0.24 stud endpoint overlap.
for _,v in ipairs(keep) do
 if v.Name=="Weather cap" then
  for _,p in ipairs(keep) do
   if p.Name=="Mortised post" and (p.Position+Vector3.yAxis*1.35-v.Position).Magnitude<.27 then
    v.Position=p.Position+Vector3.yAxis*1.35;break
   end
  end
 end
end
t:SetAttribute("AuthoredPartCount",total-#spare)
t:SetAttribute("GeometryRevision","Cutwater 02.2")
return {removedDecorativeEndpoints=#spare,retained=total-#spare}

