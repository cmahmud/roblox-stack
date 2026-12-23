-- Edit-time native geography. Build04 remains a frozen source.
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==5 and game.PlaceId==0 and game.GameId==0)
local T=W.Terrain
local V,C,M,P=Vector3.new,CFrame.new,Enum.Material,Color3.fromRGB
local new=W:FindFirstChild("CC05 Expansion") or Instance.new("Folder",W)
new.Name="CC05 Expansion"
if AUTHOR_MODE=="init" then
local folders={}
local function layer(n)
 local f=Instance.new("Folder",new); f.Name=n;folders[n]=f;return f
end
local paths=layer("Land routes")
local cliffs=layer("Stratified foothills")
local old=assert(W:FindFirstChild("CC04Land"))
for _,f in old:GetChildren() do
 local prefix=f.Name:sub(1,2)
 for _,p in f:GetChildren() do
  if p:IsA("BasePart") then
   local x,z=p.Position.X,p.Position.Z
   local n=p.Name
   local erase=(prefix=="04" and (n=="Old red sandstone" or n=="Tilted cap" or n=="Crown frost" or n=="Heather cap"))
    or (prefix=="05" and (math.abs(x)>101 or z>100 or z< -87))
    or (x < -66 and x > -185 and z >= -66 and z <= 45 and (prefix=="02" or prefix=="06"))
    or (prefix=="06" and z>101)
   if erase then p:Destroy() end
  end
 end
end
local function part(parent,n,size,cf,c,mat,solid,class)
 local q=Instance.new(class or "Part");q.Name=n;q.Size=size;q.CFrame=cf;q.Color=c;q.Material=mat;q.Anchored=true
 q.CanCollide=solid;q.CanQuery=solid;q.CanTouch=false;q.TopSurface=Enum.SurfaceType.Smooth;q.BottomSurface=Enum.SurfaceType.Smooth;q.Parent=parent
 return q
end
local grass=P(58,107,54);local loam=P(123,78,56);local edge=P(147,99,70);local plank=P(128,83,54)
-- Open the old southern ford into a real lake inlet without erasing its walkable sides.
for _,f in old:GetChildren() do
 if f.Name:sub(1,2)=="01" then
  local q=f:FindFirstChild("Creek gravel")
  if q then q.Size=V(q.Size.X,q.Size.Y,196);q.Position=V(q.Position.X,q.Position.Y,-10) end
 elseif f.Name:sub(1,2)=="03" then
  for _,q in f:GetChildren() do
   if string.sub(q.Name,1,11)=="Dappled foo" then
    local k=q:Clone(); k.Parent=f
    q.Size=V(84,q.Size.Y,q.Size.Z);q.Position=V(-50,q.Position.Y,q.Position.Z)
    k.Size=V(90,k.Size.Y,k.Size.Z);k.Position=V(53,k.Position.Y,k.Position.Z)
   end
  end
 end
end
local function shelf(n,x1,x2,z1,z2,y,b)
 part(cliffs,n,V(x2-x1,y-b,z2-z1),C((x1+x2)/2,(y+b)/2,(z1+z2)/2),loam,M.Ground,true)
 part(cliffs,n.." emerald top",V(x2-x1,.6,z2-z1),C((x1+x2)/2,y-.3,(z1+z2)/2),grass,M.Grass,true)
end
shelf("Hamlet forecourt",-96,-70,-63,40,2,-6)
shelf("Hamlet smithy terrace",-138,-119,-60,40,23,-10)
shelf("Hamlet loft terrace",-176,-150,-60,40,51,-12)
local function ribbon(n,a,b,w,c,mat)
 local cf=CFrame.lookAt((a+b)/2,b)
 return part(paths,n,V(w,1.02,(b-a).Magnitude+.85),cf*C(0,-.51,0),c,mat,true)
end
local crestRoute={V(57,17.1,-73),V(57,16.2,-87),V(58,11,-105),V(56,5.3,-124),V(46,2,-143),V(46,2,-164)}
for i=2,#crestRoute do
 local a,b=crestRoute[i-1],crestRoute[i]
 ribbon("East headwater trail "..i,a,b,10,grass,M.Grass)
 local radius=math.floor((a-b).Magnitude/4)
 for j=1,radius do
  local k=a:Lerp(b,j/(radius+1))
  local q=part(paths,"Old peach path marker",V(.13,2.65,2.65),C(k+V(0,.08,0))*CFrame.Angles(0,0,math.pi/2),P(205,140,97),M.Cobblestone,false);q.Shape=Enum.PartType.Cylinder
 end
 for j=1,2 do
  local k=a:Lerp(b,j/3);local h=math.max(1,k.Y+10)
  part(paths,"Headwater stone trestle",V(2,h,2.15),C(k.X+3.7,k.Y-h/2,k.Z),edge,M.Sandstone,true)
  part(paths,"Headwater stone trestle",V(2,h,2.15),C(k.X-3.7,k.Y-h/2,k.Z),edge,M.Sandstone,true)
 end
end
ribbon("Walk from core to hamlet",V(-69,1.04,24),V(-82,2,24),10,grass,M.Grass)
local rim={V(79,1,63),V(112,1,66),V(145,2,82),V(161,4,114),V(168,7,155),V(157,12,194),V(134,17,232),V(91,17,249),V(47,15,254),V(-6,12,240),V(-42,7,211),V(-62,3,160),V(-62,1,109)}
for i=2,#rim do
 local a,b=rim[i-1],rim[i]
 ribbon("Lake shore circuit "..i,a,b,10,grass,M.Grass)
 for j=1,math.floor((b-a).Magnitude/4) do
  local s=a:Lerp(b,j/(math.floor((b-a).Magnitude/4)+1))
  local q=part(paths,"Lake shore clay stepping disc",V(.13,2.1,2.1),C(s+V(0,.08,0))*CFrame.Angles(0,0,math.pi/2),P(211,148,105),M.Cobblestone,false);q.Shape=Enum.PartType.Cylinder
 end
end
end
local grass=P(58,107,54)
local crestRoute={V(57,17.1,-73),V(57,16.2,-87),V(58,11,-105),V(56,5.3,-124),V(46,2,-143),V(46,2,-164)}
local rim={V(79,1,63),V(112,1,66),V(145,2,82),V(161,4,114),V(168,7,155),V(157,12,194),V(134,17,232),V(91,17,249),V(47,15,254),V(-6,12,240),V(-42,7,211),V(-62,3,160),V(-62,1,109)}
local function lerp(a,b,t) return a+(b-a)*t end
local peaks={
 {-220,-178,230,175,150,.86},{-97,-247,175,115,115,.82},{21,-278,202,103,105,.82},
 {145,-248,270,152,124,.85},{215,-180,185,107,111,.88},{269,-101,224,121,110,.79},
 {322,16,153,102,130,.75},{271,143,183,121,117,.80},{230,259,125,135,110,.81},
 {120,308,100,154,100,.82},{-110,285,124,121,102,.82},{-215,171,184,116,144,.80},
 {-250,31,202,99,148,.82},{-264,-86,169,119,135,.79},{-165,-112,126,78,82,.78}
}
local function ell(x,z,cx,cz,rx,rz)
 return math.sqrt(((x-cx)/rx)^2+((z-cz)/rz)^2)
end
local function seg(x,z,a,b)
 local u,v=b.X-a.X,b.Z-a.Z
 local f=math.clamp(((x-a.X)*u+(z-a.Z)*v)/(u*u+v*v),0,1)
 return (x-a.X-u*f)^2+(z-a.Z-v*f)^2,lerp(a.Y,b.Y,f)
end
local function pathgrade(x,z,route,radius)
 local m,h=math.huge,nil
 for i=2,#route do
  local d,y=seg(x,z,route[i-1],route[i]);if d<m then m,h=d,y end
 end
 return m<radius^2 and h or nil
end
local function field(x,z)
 local warp=math.noise(x/45+19,z/49+50)*16 + math.noise(x/23,z/31+100)*5
 local d=ell(x,z,48,156,84,67)+math.noise(x/41+47,z/35)*.14
 local plunge=ell(x,z,0,-179,40,30)
 local inner=math.sqrt((x/270)^2+((z-7)/270)^2)
 local y=3 + math.noise(x/67,z/52+91)*6 + math.noise(x/34,z/34)*4
 y-=math.max(0,inner-1.01)*116
 local mountain=0
 for _,p in peaks do
  local q=ell(x+warp,z-warp*.6,p[1],p[2],p[4],p[5])
  if q<1 then mountain=math.max(mountain,p[3]*(1-q)^p[6]) end
 end
 y+=mountain
 if (math.abs(x) < 76 and z > -94 and z < 91) then
  y=-5
 elseif z>-94 and z<82 and math.abs(x)<110 then
  y=math.min(y,1.05)
 end
 -- Cut a ragged low east approach through the southern foothills.
 if x>=103 and x<=213 and z>=-34 and z<=77 then
  local taper=math.clamp((x-194)/24,0,1)
  y=lerp(math.clamp(y,1.5,10+math.noise(x/25,z/30)*11),y,taper)
 end
 -- Ravine under the routes is real, accessible topography, not a wall.
 if x> -181 and x< -75 and z>=-67 and z<=45 then
  y=math.min(y,-6+math.noise(x/23,z/19)*4)
 end
 if x> -154 and x < -83 and z>47 and z<123 then
  y=math.min(y,2 + math.noise(x/40,z/25)*3)
 end
 -- Let the creek empty through the old natural arch onto the enlarged lake.
 if z>=86 and z<98 and math.abs(x)<8 then y=-11 end
 if d<1.005 and z>=90 then
  y=math.min(y,-7.9 - (1-d)^1.1*23)
 elseif d<1.23 and z>=88 then
  y=math.min(y,lerp(-5,5,math.clamp((d-1.005)/.225,0,1)))
 end
 if z>78 and z<93 and x>10 and x<107 then y=math.min(y,1.05) end
 if math.abs(x)<53 and z>=-229 and z<=-160 then 
  local deep=plunge<.99 and (-9-(1-plunge)*22) or .3
  y=math.min(y, (math.abs(x)>=39 and z>-204) and math.max(deep,-1) or deep)
 end
 if math.abs(x)<19 and z< -230 and z> -266 then y=math.min(y,94+(z+230)*.55) end
 local h=pathgrade(x,z,rim,11) or pathgrade(x,z,crestRoute,8.8)
 if h then y=math.min(y,h-.42) end
 -- Central Water is already native in the source place; preserve it where this writer doesn't own the old creek.
 local outlet = z>=-177 and z< -79 and math.abs(x-math.sin((z+169)/24)*10)<(8.0+1.8*math.noise(z/21,18))
 if outlet then y=math.min(y,-9) end
 local water=outlet or d<1.013 and z>=91 or (plunge<1.05 and z>=-201 and z<=-150) or (z>=88 and z<98 and math.abs(x)<8)
 return y,water
end
T:SetMaterialColor(M.Grass,grass)
T:SetMaterialColor(M.Rock,P(111,91,82))
T:SetMaterialColor(M.Ground,P(125,88,60))
T:SetMaterialColor(M.Slate,P(104,100,103))
T:SetMaterialColor(M.Sand,P(184,142,94))
T.WaterColor=P(35,111,110);T.WaterTransparency=.24;T.WaterReflectance=.26;T.WaterWaveSize=.125;T.WaterWaveSpeed=11
local function voxelBlock(x0,z0,nx,nz)
 local y0,ny=-40,89
 local reg=Region3.new(V(x0,y0,z0),V(x0+nx*4,y0+ny*4,z0+nz*4))
 local ma,oc=T:ReadVoxels(reg,4)
 for i=1,nx do
  for k=1,nz do
   local x,z=x0+4*i-2,z0+4*k-2
   if not (math.abs(x)<23 and z> -80 and z<89) then
    local y,water=field(x,z)
    local dy1=math.abs(y-field(x+6,z));local dy2=math.abs(y-field(x,z+6));local rough=math.max(dy1,dy2)
    local snowline=167+math.noise(x/95+6,z/77)*30
    for j=1,ny do
     local floor=y0+(j-1)*4
     local f=math.clamp((y-floor)/4,0,1)
     local m=M.Air
     if f>0 then
      local near=floor+4>=y-2.2
      if near and y>snowline and rough<14 then m=M.Snow
      elseif near and y< -2 and y>=-12 and water then m=M.Sand
      elseif near and y>0 and y<107 and rough<6.1 then m=M.Grass
      elseif floor>y-8 and rough<11 then m=M.Ground
      else m=(rough>10 and math.noise(x/33,floor/42,z/35)>.12) and M.Slate or M.Rock end
     elseif water and floor < -4 then
      m=M.Water;f=math.clamp((-4-floor)/4,0,1)
     end
     ma[i][j][k]=m;oc[i][j][k]=f
    end
   end
  end
 end
 T:WriteVoxels(reg,4,ma,oc)
end
local axes={-384,-288,-192,-96,0,96,192,288}
if AUTHOR_MODE=="voxels" then
 assert(table.find(axes,AUTHOR_X));for z0=-352,320,96 do voxelBlock(AUTHOR_X,z0,24,24) end
end
-- Expose the shared surface function to the decorators via actual Studio collision.
local function groundAt(x,z)
 local p=RaycastParams.new();p.IgnoreWater=false
 local h=W:Raycast(V(x,270,z),V(0,-310,0),p)
 if not h or h.Material==M.Water or h.Position.Y<0 or h.Position.Y>37 then return nil end
 if math.abs(math.abs(x)-91)<6 or pathgrade(x,z,rim,7) or pathgrade(x,z,crestRoute,7) then return nil end
 return h.Position.Y
end

