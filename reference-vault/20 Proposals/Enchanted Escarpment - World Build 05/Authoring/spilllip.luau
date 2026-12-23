return function(parent)
 local V,C,P,M=Vector3.new,CFrame.new,Color3.fromRGB,Enum.Material
 local rim={ {-24.8,91.6,-202.8,9,3.4,9,-9}, {-17.1,92.2,-203.5,6,4,8.5,7}, {-11.3,89.8,-204.0,7,2.7,7,-16}, {3.4,89.1,-204.8,10,2.6,7,6}, {14.7,91.1,-203.9,7,3.2,8,-14}, {22.9,93,-201.5,9,4.6,8,11} }
 for j,q in ipairs(rim) do
  local s=Instance.new("WedgePart");s.Name="Waterworn spillway rock";s.Size=V(q[4],q[5],q[6]);s.CFrame=C(q[1],q[2],q[3])*CFrame.Angles(0,math.rad(q[7]),0);s.Material=M.Slate;s.Color=P(91+j*2,82+j*2,80+j*2);s.Anchored=true;s.CanCollide=true;s.CanTouch=false;s.Parent=parent
 end
 return #rim
end
