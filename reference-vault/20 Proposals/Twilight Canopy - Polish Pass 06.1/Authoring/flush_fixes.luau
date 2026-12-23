return function(parent)
 local W=workspace
 local f=W["CC05 Expansion"]["Stratified foothills"]
 local n={terraces=0,stumps=0,shoreFlags=0,sill=0,riverTurf=0}
 for _,k in {"Hamlet forecourt","Hamlet smithy terrace","Hamlet loft terrace"} do
  local core=assert(f:FindFirstChild(k));local grass=assert(f:FindFirstChild(k.." emerald top"))
  assert(core:IsA("BasePart") and grass:IsA("BasePart") and core.CanCollide and grass.CanCollide)
  local top=core.Position.Y+core.Size.Y*.5
  local gtop=grass.Position.Y+grass.Size.Y*.5
  if math.abs(top-gtop)<.002 then
   core.Size-=Vector3.new(0,.60,0);core.Position-=Vector3.new(0,.30,0);n.terraces+=1
  end
 end
 for _,p in W["CC06 Twilight"].canopy:GetDescendants() do
  if p:IsA("BasePart") and p.Name=="Heartwood stump" and math.abs(p.Position.Y+p.Size.Y*.5-15)<.005 then
   p.Size-=Vector3.new(0,.08,0);p.Position-=Vector3.new(0,.04,0);n.stumps+=1
  end
 end
 for _,p in W["CC05 Expansion"].falls:GetDescendants() do
  if p:IsA("BasePart") and p.Name=="Flagged shore" and not p.CanCollide then p.Position+=Vector3.new(0,.04,0);n.shoreFlags+=1 end
 end
 local sill=W["CC06 Twilight"]["Grounded passages"]:FindFirstChild("Old Lakeglass sill to cavern")
 if sill and math.abs(sill.Position.Y-1.173)<.005 then sill.Position+=Vector3.new(0,.047,0);n.sill=1 end
 for _,p in W.CC04Land:GetDescendants() do
  if p:IsA("BasePart") and p.Name=="River bend turf" and p.Position.X>30 and p.Position.X<100 and p.Position.Z>65 and p.Position.Z<90 and math.abs(p.Position.Y+p.Size.Y*.5-.98)<.005 then
   p.Position+=Vector3.new(0,.043,0);n.riverTurf+=1
  end
 end
 return n
end
