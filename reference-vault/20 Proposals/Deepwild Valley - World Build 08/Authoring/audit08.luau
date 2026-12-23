local W=workspace
local r={place=game.PlaceId,game=game.GameId,v=W:GetAttribute("CCWorldDeepwild"),parts=0,hiddenSolids=0,groups={},prompts=0}
for _,o in W:GetDescendants() do
 if o:IsA("BasePart") and o~=W.Terrain then
  r.parts+=1
  if o.CanCollide and o.Transparency>=.95 then r.hiddenSolids+=1 end
 elseif o:IsA("ProximityPrompt") and o:IsDescendantOf(W["CC08 Deepwild"].transit) then r.prompts+=1 end
end
for _,g in W["CC08 Deepwild"]:GetChildren() do
 local m={parts=0,colliders=0,seats=0}
 for _,p in g:GetDescendants() do
  if p:IsA("BasePart") then
    m.parts+=1
    if p.CanCollide then m.colliders+=1 end
    if p:IsA("Seat") and not p.Disabled then m.seats+=1 end
  end
 end
 r.groups[g.Name]=m
end
assert(r.place==0 and r.game==0 and r.v==8 and r.hiddenSolids==0 and r.prompts==0 and r.groups.transit.seats==8)
return r
