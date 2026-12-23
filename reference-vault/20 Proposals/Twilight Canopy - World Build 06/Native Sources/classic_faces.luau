return function(parent)
 local v,f,c,m=Vector3.new,CFrame.new,Color3.fromRGB,Enum.Material
 local terrain=workspace.Terrain
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={terrain};params.IgnoreWater=true
 local palette={c(101,83,93),c(116,92,95),c(133,104,99),c(95,83,101),c(125,100,94),c(108,88,100)}
 local rng=Random.new(112017)
 local specs={
 {-159,-118,33,46,30,19},{-188,-103,34,40,42,-9},{-217,-105,42,50,33,-15},{-204,-156,53,57,40,17},
 {-151,-224,45,53,33,-16},{-119,-238,32,43,29,13},{-91,-251,39,49,34,0},{-49,-240,29,38,34,12},
 {-38,-294,41,45,25,-9},{7,-295,54,43,25,4},{62,-300,38,46,35,-16},
 {155,-267,48,46,24,9},{190,-261,34,53,32,-4},{226,-209,34,50,33,15},{226,-151,40,38,33,-11},
 {212,-120,40,32,32,14},{202,-78,35,27,29,-12},{281,91,57,45,28,12},{259,168,37,53,42,-9},
 {-205,47,36,34,34,10},{-204,83,50,38,25,17},{-205,120,34,44,32,-10},{-225,145,43,52,24,-14},
 {-266,286,44,47,43,14},{-246,350,41,48,51,9},{-237,397,34,34,42,-11},{-235,436,39,31,34,10},
 {256,337,51,44,34,17},{245,395,43,50,40,-15},{184,457,47,58,27,13},{-113,458,38,55,35,-16}
 }
 local function add(n,b,z,sz,color,material,kind)
  local a=Instance.new(kind or "Part")
  a.Name=n;a.Size=sz;a.CFrame=b*f(0,z,0);a.Anchored=true;a.CanCollide=true;a.CanQuery=true;a.CanTouch=false
  a.TopSurface=Enum.SurfaceType.Smooth;a.BottomSurface=Enum.SurfaceType.Smooth;a.Color=color;a.Material=material;a.Parent=parent;return a
 end
 for i,s in ipairs(specs) do
  local x,z,w,d,h,rot=table.unpack(s)
  local g=workspace:Raycast(v(x,310,z),v(0,-351,0),params)
  if g and g.Position.Y>8 then
   local floor=g.Position.Y - 26 - math.min(w,d)*.22
   local y=g.Position.Y + h*.42
   local shape=f(x,0,z)*CFrame.Angles(0,math.rad(rot),0)
   local color=palette[(i-1)%#palette+1]
   add("Stratum · grounded fracture",shape,(floor+y)/2,v(w,y-floor,d),color,m.Slate)
   add("Stratum · fractured lip",shape*f(-w*.12,0,d*.07),y-1.2,v(w*.78,3.2,d*.92),color:Lerp(c(191,161,145),.20),m.Sandstone)
   local wy=y+h*.48
   add("Stratum · higher split",shape*f(w*.10,0,-d*.03),wy-h*.24,v(w*.67,h*.54,d*.72),color:Lerp(c(138,110,108),.22),m.Sandstone)
   local angle=rng:NextNumber(-.16,.18)
   local drift=(i%3-1)*3.5
   add("Rocky side faceting",shape*f(w*.32,0,d*.34)*CFrame.Angles(0,angle,0),y-11,v(w*.44,math.min(27,y-floor),d*.44),color:Lerp(c(154,133,129),.12),m.Rock,"WedgePart")
   if i%3~=0 then
    add("Thin heath cap",shape*f(w*.10+drift,0,-d*.035),wy+.4,v(w*.61,1.68,d*.67),c(65,86,65),m.Grass)
   end
  end
 end
 return #parent:GetChildren()
end
