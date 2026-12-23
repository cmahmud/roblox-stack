return function(parent)
 local far=workspace["CC05 Expansion"].farshore
 local n={caps=0,brackets=0}
 for _,p in far:GetChildren() do
  if p:IsA("Part") and p.Shape==Enum.PartType.Cylinder and p.Name=="Spotted mushroom cap" and not p.CanCollide and math.abs(p.Position.X-123)<.05 and math.abs(p.Position.Z-244)<.05 then
   if math.abs(p.Position.Y-24.375)<.02 and p.Size.X<.52 then p.Size=Vector3.new(.90,p.Size.Y,p.Size.Z);p.Position+=Vector3.new(0,.06,0);n.caps+=1
   elseif math.abs(p.Position.Y-25.057)<.02 and p.Size.X<.42 then p.Size=Vector3.new(.58,p.Size.Y,p.Size.Z);p.Position-=Vector3.new(0,.103,0);n.caps+=1 end
  elseif p:IsA("Part") and p.Name=="Swing hook" then
   local pivot=p:GetAttribute("Center")
   if typeof(pivot)=="Vector3" and p.Position.Z>255 and p.Position.Z<262 then
    local q=Instance.new("Part");q.Name="Visible oak lantern bracket";q.Size=Vector3.new(.14,.15,1.16)
    q.CFrame=CFrame.new(pivot+Vector3.new(0,0,.49));q.Color=p.Color;q.Material=Enum.Material.Wood
    q.Anchored=true;q.CanCollide=false;q.CanQuery=false;q.CanTouch=false;q.Parent=parent;n.brackets+=1
   end
  end
 end
 return n
end
