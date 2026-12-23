return function(parent)
 local g=workspace:FindFirstChild("CC04Land")
 local flora=g and g:FindFirstChild("05 • Bluff flora")
 if not flora then return {changed=0} end
 local n=0
 for _,p in flora:GetDescendants() do
  if p:IsA("BasePart") and not p.CanCollide and p.Name=="Paper leaves" and p.Position.X>=40 and p.Position.X<=60 and p.Position.Z>=88 and p.Position.Z<=108 and p.Color.B>p.Color.G and p.Material==Enum.Material.Grass then
   p.Material=Enum.Material.SmoothPlastic;n+=1
  end
 end
 return {changed=n}
end
