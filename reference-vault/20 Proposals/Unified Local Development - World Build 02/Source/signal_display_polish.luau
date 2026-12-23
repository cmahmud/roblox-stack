local hall=assert(workspace.CCWorld02Signal:FindFirstChild("03 | Three Arches · accessory gallery"))
local n=0
for _,p in ipairs(hall:GetChildren()) do
 if p:IsA("BasePart") and p.Name=="Inset blue wall lining" then
  p.Color=Color3.fromHex(p.Position.X<33 and "789182" or "5E817C")
  p.Material=Enum.Material.SmoothPlastic
  n+=1
 end
end
assert(n==4)
return {galleryBaysImproved=n,collisionUnchanged=true}
