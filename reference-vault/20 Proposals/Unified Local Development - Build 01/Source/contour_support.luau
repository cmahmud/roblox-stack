local g=root["10 | Durable world artwork"]:FindFirstChild("Distant grass shelves | locally saved scenery")
assert(g and not g:GetAttribute("SupportedContourV2"))
local n=0
for _,cap in ipairs(g:GetChildren()) do
 if cap.Name=="Cut stone shelf" then
  local h=math.max(1,cap.Position.Y*.65)
  local o=Instance.new("Part");o.Name="Native rock behind turf ledge"
  o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false
  o.Material=Enum.Material.Concrete;o.Color=cap.Color
  o.Size=Vector3.new(cap.Size.X*.91,h,cap.Size.Z*.90)
  o.CFrame=cap.CFrame*CFrame.new(0,-h*.5-.13,-.32)
  o.Parent=g
  for _,side in ipairs({-.30,.29}) do
   local w=Instance.new("WedgePart");w.Name="Broken support bevel to green cap"
   w.Anchored=true;w.CanCollide=false;w.CanTouch=false;w.CanQuery=false
   w.Material=Enum.Material.Concrete;w.Color=cap.Color:Lerp(Color3.fromRGB(101,115,100),.155)
   w.Size=Vector3.new(cap.Size.X*.42,h*.68,cap.Size.Z*.39)
   w.CFrame=cap.CFrame*CFrame.new(cap.Size.X*side,-h*.38,cap.Size.Z*.355)*CFrame.Angles(0,math.pi,0)
   w.Parent=g
  end
  n+=1
 end
end
assert(n==20);g:SetAttribute("SupportedContourV2",true)
return {supportedTerraces=n}
