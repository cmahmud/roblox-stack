-- Play camera polish: remove one crown intrusion; tone down the noisy vertical
-- grass texture and the metal roof's white glare; give the end of the high walk
-- a clear, light silhouette. All edits limited to new non-colliding decoration.
assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning())
local t=assert(workspace:FindFirstChild("CCWorld02Heritage"))
assert(not t:GetAttribute("ViewPolished"), "Already installed")
local upper=assert(t:FindFirstChild("04 / Cinder viaduct"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local canopy,roof,trim={},{},nil
local n=0
for _,p in ipairs(t:GetDescendants()) do
 if p:IsA("BasePart") then
  n+=1
  if p.Name=="Faceted foliage" and not p.CanCollide then
   table.insert(canopy,p)
   if (p.Position-V(138.994,14.95,-92.982)).Magnitude<.05 then trim=p end
  elseif p.Name=="Shingled ridge" and not p.CanCollide then
   table.insert(roof,p)
  end
 end
end
assert(n==t:GetAttribute("AuthoredPartCount") and trim and #canopy==120 and #roof==20,"Unexpected tree or roof signature; do not mutate")
local n0=n
local function part(name,size,cf,c)
 local p=Instance.new("Part")
 p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
 p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
 p.Color=Color3.fromHex(c);p.Material=Enum.Material.Fabric;p.Parent=upper
 n+=1
end
-- Maintain a gap from the near edge of the lookout rail even at oblique angles.
trim.Position+=V(0,.12,2.38)
trim.Size*=V(.83,1,.83)
for _,p in ipairs(canopy) do
 p.Material=Enum.Material.SmoothPlastic
 local k=math.sin(p.Position.X*1.15+p.Position.Z*.45)
 p.Size*=V(.94+.028*k,.985,.95-.025*k)
 p.CFrame*=A(.052*k,0,.072*k)
end
for _,p in ipairs(roof) do p.Material=Enum.Material.SmoothPlastic end
local function line(y)
 return V(116.97,22.31-.76*math.sin(y*math.pi),-105.66+y*10.32)
end
for i=1,6 do
 local u,v=line((i-1)/6),line(i/6)
 part("Signal halyard",V(.095,.095,(v-u).Magnitude+.044),CFrame.lookAt((v+u)/2,v),"473B2B")
end
for i=1,5 do
 local m=line(i/6)
 local shade=({"CC5B38","EFCD79","236F65","EFCD79","CC5B38"})[i]
 for j=1,3 do
  local pos=m+V(-.064*j,.20-.4*j,.062*j)
  part("Windward signal cloth",V(.112,.418,1.23-.24*j),C(pos)*A(.041,0,-.136),shade)
 end
end
t:SetAttribute("AuthoredPartCount",n);t:SetAttribute("ViewPolished",true)
return {foliage=#canopy,recut=trim.Position.Z,roof=#roof,signalDetails=n-n0,parts=n}

