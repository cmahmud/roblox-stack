return function(parent)
 local Far=assert(workspace["CC05 Expansion"]:FindFirstChild("farshore"))
 local seen,removed={},0
 for _,p in Far:GetChildren() do
  if p:IsA("BasePart") and not p.CanCollide and p.Name=="Gable ridge cap" then
   local k=tostring(p.CFrame).."|"..tostring(p.Size).."|"..tostring(p.Color).."|"..p.Material.Name
   if seen[k] then p:Destroy();removed+=1 else seen[k]=true end
  end
 end
 return {exactFarshoreCapsRemoved=removed}
end
