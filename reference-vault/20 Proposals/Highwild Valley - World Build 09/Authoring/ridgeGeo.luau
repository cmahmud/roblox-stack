-- Highwild 09. Coordinates are absolute X, ground Y, Z. Do not duplicate local identifiers downstream.
local rhV = Vector3.new
local rhRoads = {
 -- 1 eastern ice escarpment upper route, toward Stag Lodge
 {rhV(336,252,-205),rhV(365,252,-209),rhV(400,245,-253),rhV(392,230,-309),rhV(446,212,-364),rhV(493,203,-388),rhV(500,188,-446),rhV(468,188,-488),rhV(456,188,-540),rhV(315,188,-540)},
 -- 2 snowy foot route, kept on south flank of railway before dropping under it
 {rhV(315,188,-540),rhV(290,188,-538),rhV(260,174,-511),rhV(225,158,-512),rhV(195,144,-544),rhV(170,144,-581),rhV(147,144,-612),rhV(36,144,-612)},
 -- 3 high pass hamlet to castle. Stay to south of overhead rail.
 {rhV(36,144,-612),rhV(16,144,-595),rhV(-25,156,-583),rhV(-53,168,-580),rhV(-87,184,-595),rhV(-109,184,-626),rhV(-206,184,-626)},
 -- 4 western valley trail, slopes of obsidian and scoria
 {rhV(-206,184,-626),rhV(-253,177,-648),rhV(-302,164,-648),rhV(-362,140,-616),rhV(-404,135,-574),rhV(-472,147,-573),rhV(-514,153,-605),rhV(-577,140,-592),rhV(-600,132,-533),rhV(-645,120,-495),rhV(-655,112,-430),rhV(-607,108,-362),rhV(-547,120,-339),rhV(-500,136,-338),rhV(-447,146,-300)},
 -- 5 Coalheart Kiln southwest gallery from den apron to cinder highway
 {rhV(-242,274.5,-151),rhV(-252,274,-135),rhV(-286,263,-124),rhV(-327,243,-130),rhV(-346,226,-165),rhV(-379,207,-188),rhV(-418,191,-182),rhV(-464,176,-199),rhV(-473,160,-240),rhV(-447,146,-300)},
 -- 6 lower highland road to Build06 Rainshadow trail. Zero reliance on vehicles/truss stops.
 {rhV(-155,15.3,239),rhV(-180,16,238),rhV(-220,23,219),rhV(-267,32,221),rhV(-307,44,185),rhV(-355,55,167),rhV(-411,68,181),rhV(-458,79,149),rhV(-478,82,108),rhV(-452,80,77),rhV(-460,92,23),rhV(-498,105,-24),rhV(-534,115,-59),rhV(-560,123,-104),rhV(-555,126,-168),rhV(-518,140,-215),rhV(-473,160,-240)},
 -- 7 river ravine south of castle. Timber crossing X−42..34 at Y176
 {rhV(-206,184,-626),rhV(-218,179,-588),rhV(-189,162,-545),rhV(-147,153,-532),rhV(-103,158,-545),rhV(-72,176,-518),rhV(-42,176,-510),rhV(34,176,-510),rhV(84,161,-483),rhV(136,139,-475),rhV(166,135,-503),rhV(195,144,-544)},
 -- 8 lower pass across wooded gorge to red crags
 {rhV(-189,162,-545),rhV(-207,140,-501),rhV(-259,119,-470),rhV(-310,103,-457),rhV(-336,87,-422),rhV(-384,92,-406),rhV(-403,110,-373),rhV(-395,128,-328),rhV(-447,146,-300)},
 -- 9 through gully, climbs to the north on the lee of Pinion Wood
 {rhV(-310,103,-457),rhV(-294,109,-499),rhV(-315,129,-553),rhV(-349,130,-566),rhV(-362,140,-616)},
 -- 10 snowy high lake route behind rail: join hamlet from north and lodge from east.
 {rhV(36,144,-612),rhV(36,144,-654),rhV(57,146,-689),rhV(120,158,-725),rhV(197,160,-696),rhV(254,165,-702),rhV(314,179,-680),rhV(372,179,-692),rhV(430,188,-664),rhV(462,185,-618),rhV(456,188,-540)},
 -- 11 west vent summit lookout
 {rhV(-655,112,-430),rhV(-688,130,-463),rhV(-689,153,-520),rhV(-673,181,-582),rhV(-634,201,-619),rhV(-579,219,-653),rhV(-535,223,-655)},
 -- 12 lower ravine and crossing below the river bridge
 {rhV(-147,153,-532),rhV(-126,134,-495),rhV(-91,119,-482),rhV(-59,103,-504),rhV(-31,103,-543),rhV(-4,101,-564),rhV(20,105,-561),rhV(41,113,-555),rhV(54,124,-529),rhV(71,139,-519),rhV(84,161,-483)}
}
-- Endpoint platforms plus shoulders. [left, right, north, south, level].
local rhPads={
 {350,418,-552,-471,188},{44,141,-624,-535,144},{-196,-88,-738,-614,184},
 {293,337,-569,-497,188},{107,186,-643,-598,144},{-98,-56,-642,-606,184},
 {-245,-203,-612,-576,184},{-519,-477,-588,-552,148},
 {320,352,-222,-181,252},{-551,-518,-669,-642,223},
}
local rhTransit={
 {rhV(336,252,-205),rhV(315,188,-517)},
 {rhV(315,188,-552),rhV(164,144,-624)},
 {rhV(130,144,-624),rhV(-78,184,-624)},
 {rhV(-224,184,-594),rhV(-498,148,-570)},
}
local rhRill={rhV(0,204,-410),rhV(12,182,-446),rhV(-7,142,-477),rhV(-15,125,-498),rhV(6,100,-534)}
local function rhProject(x,z,a,b)
 local vx,vz=b.X-a.X,b.Z-a.Z
 local u=math.clamp(((x-a.X)*vx+(z-a.Z)*vz)/(vx*vx+vz*vz),0,1)
 local dx,dz=x-a.X-u*vx,z-a.Z-u*vz
 return dx*dx+dz*dz,a.Y+(b.Y-a.Y)*u,u
end
local function rhGap(x,z,p)
 return math.max(0,p[1]-x,x-p[2],p[3]-z,z-p[4])
end
local function ridgeAvoid(x,z,margin)
 local m=margin or 3
 for _,p in rhPads do if rhGap(x,z,p)<m+4 then return true end end
 for _,r in rhRoads do for i=2,#r do if rhProject(x,z,r[i-1],r[i])<(m+9)^2 then return true end end end
 for _,r in rhTransit do if rhProject(x,z,r[1],r[2])<(m+17)^2 then return true end end
 for i=2,#rhRill do if rhProject(x,z,rhRill[i-1],rhRill[i])<(m+10)^2 then return true end end
 return (x-6)^2+(z+534)^2<(m+21)^2 or (x+544)^2+(z+730)^2<(m+52)^2
end
-- Local, native high-country terrain for the Build 09 copy only. One 144-stud
-- strip per edit invocation. No instances inserted into the main placemap.
assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning() and workspace:GetAttribute("CCWorldHighwild")==9,"Highwild Edit copy only")
assert(AUTHOR_MODE=="voxels" and type(AUTHOR_X)=="number" and AUTHOR_X%144==0 and AUTHOR_X>=-864 and AUTHOR_X<=576,"invalid Highwild strip")
local T,M=workspace.Terrain,Enum.Material
local min,max,sqrt,abs,floor,clamp=math.min,math.max,math.sqrt,math.abs,math.floor,math.clamp
local function smooth(t)
 t=clamp(t,0,1); return t*t*(3-2*t)
end
local function mix(a,b,t) return a+(b-a)*t end
local function step(h,n)
 local base=floor(h/n)
 return (base+smooth((h/n-base-.35)/.52))*n
end
-- Saddle shapes, cut buttresses and staggered snowfields. Each summit has its
-- own chisel angle and crown width. No thin spike grid, disconnected platforms
-- or ring of mountain meshes.
local spines={
 {-790,-399,353,147,205,.19,.14},{-752,-625,359,150,192,-.17,.10},
 {-674,-789,336,151,127,-.26,.15},{-473,-810,383,137,124,.13,.12},
 {-323,-786,352,185,155,.16,.08},{-147,-851,311,113,156,-.21,.20},
 {-12,-793,334,138,144,-.22,.14},{122,-845,415,191,146,.19,.10},
 {254,-784,363,144,108,.12,.08},{399,-837,408,180,165,-.31,.13},
 {548,-723,379,131,146,.33,.11},{601,-553,427,156,199,.08,.10},
 {599,-322,350,178,173,-.19,.11},{533,-198,311,141,135,.23,.17},
 {487,-81,233,138,138,-.16,.12},{-683,-267,274,130,151,-.29,.13},
 {-743,-40,334,188,191,-.12,.12},{-585,82,249,129,134,.34,.17},
 {-536,-250,206,67,88,.17,.11},{-409,-449,228,113,118,.07,.23},
 {-254,-392,227,82,125,-.19,.18},{-110,-411,239,117,124,.12,.22},
 {45,-396,250,95,97,.22,.17},{201,-393,262,131,136,-.29,.15},
 {409,-465,222,98,102,.1,.16},{262,-605,210,71,77,-.08,.18},
}
local function natural(x,z)
 local n=math.noise((x-551)/85,(z+724)/61)
 local u=math.noise((x+437)/36,(z+329)/47)
 local b=math.noise((x-115)/19,(z+15)/21)
 local cold=smooth((x+98+24*n)/158)
 local ash=smooth((-316-x+32*u)/117)*smooth((87-z)/224)
 local field=112+cold*37+max(0,-z-670)*.24+23*n+8*u+2*b
 local crag=0
 for _,p in spines do
  local dx=x-p[1]+n*14+u*5
  local dz=z-p[2]-u*8+n*8
  local a,b=abs(dx+p[6]*dz)/p[4],abs(dz-p[6]*dx)/p[5]
  local d=max(a,b,(a+b)*.63)
  if d<1 then
    crag=max(crag,mix(field,p[3],min(1,(1-d)/(1-p[7]))^.88))
  end
 end
 local surface=max(field,crag)
 local exposed=crag>field+24
 local y=mix(surface,step(surface,exposed and 18 or 9),exposed and .83 or .42)+u*3+b*1.6
 local volcanic=false
 if x< -423 and z< -598 and z>-859 then
   local vx=(x+544)/99; local vz=(z+730)/87
   local r=sqrt(vx*vx+vz*vz)+.042*u+.038*n
   if r<1.19 then
     local cone=190+89*smooth((r-.30)/.32)+12*n+6*b
     if r<.36 then cone=187+min(6,12*r)+2*u;volcanic=true end
     y=mix(y,cone,1-smooth((r-.62)/.58))
   end
 end
 -- Tributaries below the higher divide, not cylindrical pits.
 local rift=min(
  abs(x+236+math.sin(z/58)*39+11*n) + max(0,z+414,-z-712)*.8,
  abs(z+480+math.sin(x/51)*44+13*u) + max(0,x+175,-x-585),
  abs(x-159-math.sin(z/85)*29+u*11) + max(0,z+399,-z-582)
 )
 y=mix(y,min(y,73+14*n+7*u),1-smooth((rift-5)/44))
 local shore=nil
 if x>130 and x<269 and z< -612 and z> -710 then
  local r=sqrt(((x-203)/33)^2+((z+663)/18)^2)+.08*n
  y=mix(y,122+19*smooth((r-.36)/.74),1-smooth((r-1)/.56))
  if r<1.12 then shore=136 end
 end
 y=mix(y,-44,smooth(max((-x-796)/68,(x-655)/65,(-z-879)/81,(z-170)/74)))
 return y,cold,ash,volcanic,exposed,shore,n,u,b
end
local roads={}
for id,r in rhRoads do
 for i=2,#r do
  local a,b=r[i-1],r[i]
  if not (id==7 and i==8) then
   table.insert(roads,{a,b,min(a.X,b.X)-54,max(a.X,b.X)+54,min(a.Z,b.Z)-54,max(a.Z,b.Z)+54,id,i})
  end
 end
end
local function lane(x,z,group)
 local d2,height,route,index=1e6,0,0,0
 for _,s in group do
  if x>=s[3] and x<=s[4] and z>=s[5] and z<=s[6] then
   local f,h=rhProject(x,z,s[1],s[2]); if f<d2 then d2,height,route,index=f,h,s[7],s[8] end
  end
 end
 return sqrt(d2),height,route,index
end
local function plan(x,z,group)
 local d,target,road,seg=lane(x,z,group)
 local padGap,padLevel=900,0
 for _,p in rhPads do
  local g=rhGap(x,z,p);if g<padGap then padGap,padLevel=g,p[5] end
 end
 local railGap,railLevel=900,0
 for n,r in rhTransit do
  local t,h,q=rhProject(x,z,r[1],r[2])
  if t<railGap*railGap then
   railGap=sqrt(t)
   railLevel=h
  end
 end
 -- Legacy slopes are untouched below each den, apart from the two explicit
 -- approach cuts. The central valley, lake, old village and grotto are out.
 local edge=max((-z-328)/53,min((-x-400)/70,(234-z)/99),min((x-409)/62,(88-z)/130))
 local amount=smooth(edge)
 local footprint=1-smooth((d-11)/33)
 if road==5 and seg<=3 then
   footprint*=smooth((-x-250)/43)
 end
 if road==6 and seg==2 then footprint*=smooth((-x-152)/16) end
 amount=max(amount,footprint,1-smooth((padGap-2)/17),1-smooth((railGap-14)/16))
 if x>275 and x<322 and z> -223 and z< -164 then amount*=smooth((x-309)/11) end
 if x>261 and x<318 and z> -242 and z<=-223 then amount*=smooth((x-304)/14) end
 if amount<=0 then return nil end
 local y,cold,ash,volcanic,exposed,water,n,u,b=natural(x,z)
 if d<54 then
  local factor=1-smooth((d-9.5)/(27+3*n))
  y=mix(y,target+u*.33,factor)
 end
 if padGap<33 then
   local factor=1-smooth((padGap-2.5)/23)
   if d<=10 and padGap>3 and abs(padLevel-target)>1 then
    factor=1-smooth((padGap-2)/13)
   end
   y=mix(y,padLevel,factor)
 end
 if x> -59 and x<54 and z> -568 and z< -382 then
   local dc,hc=1000,0
   for i=2,#rhRill do local f,h=rhProject(x,z,rhRill[i-1],rhRill[i]);if f<dc*dc then dc,hc=sqrt(f),h end end
   local radius=sqrt((x-6)^2+(z+534)^2)
   if z<-475 then y=mix(y,min(y,104+u),1-smooth((radius-17)/14)) end
   if dc<32 then y=mix(y,hc+max(0,dc-5)*.59,1-smooth((dc-6)/21)) end
   if radius<23 then
    y=mix(y,86+18*smooth((radius-9)/10),1-smooth((radius-19)/4))
    if radius<19 then water=100 end
   end
 end
 if railGap<29 then
  local allowance=5.8*(1-smooth((padGap-1)/8))
  y=mix(y,min(y,railLevel+allowance),1-smooth((railGap-14)/15))
 end
 if water and (d<12 or padGap<4 or y>=water) then water=nil end
 local rock=(ash>.54 and (u>.24 and M.Rock or M.Basalt)) or (cold>.56 and (n>.23 and M.Limestone or M.Slate)) or (n>.24 and M.Slate or M.Rock)
 local top=rock
 if volcanic then top=M.CrackedLava
 elseif d<5.1+b*.7 then
  top=if ash>.54 then M.Sandstone elseif cold>.55 then M.Pavement else M.Ground
 elseif padGap<3 then top=(cold>.52 and M.Snow or ash>.56 and M.Basalt or M.Grass)
 elseif water then top=cold>.6 and M.Glacier or M.Cobblestone
 elseif cold>.6 or y>330 then
  top=if exposed and u<-.11 then M.Glacier else M.Snow
 elseif ash>.6 then
  if u>.32 and y<198 and z< -188 and x< -490 then top=M.CrackedLava
  elseif b+n*.8>.14 then top=M.Rock
  elseif b<-.26 then top=M.Sandstone end
 elseif not exposed then top=if n+u<-.2 then M.LeafyGrass else M.Grass
 elseif n+u>.08 then top=M.Grass end
 return {height=y,depth=if d<6 then 4 elseif exposed then 4.7 else 7,rock=rock,top=top,water=water,amount=amount}
end
local function block(x0,z0)
 local nx,nz,ny=36,40,126
 local bottom=-48
 local group={}
 for _,s in roads do
  if s[4]>=x0 and s[3]<=x0+144 and s[6]>=z0 and s[5]<=z0+160 then table.insert(group,s) end
 end
 local any=false
 local plans=table.create(nx)
 for i=1,nx do
  plans[i]=table.create(nz)
  for k=1,nz do
   local p=plan(x0+i*4-2,z0+k*4-2,group)
   plans[i][k]=p
   if p then any=true end
  end
 end
 if not any then return end
 local reg=Region3.new(rhV(x0,bottom,z0),rhV(x0+144,bottom+4*ny,z0+160))
 local ch=T:ReadVoxelChannels(reg,4,{"SolidMaterial","SolidOccupancy","LiquidOccupancy"})
 for i=1,nx do
  local mat,solid,liq=ch.SolidMaterial[i],ch.SolidOccupancy[i],ch.LiquidOccupancy[i]
  for k=1,nz do
   local p=plans[i][k]
   if p then
    local y=p.height
    if p.amount<.99999 then
     local old=bottom
     for j=ny,1,-1 do if solid[j][k]>.01 then old=bottom+(j-1+solid[j][k])*4;break end end
     y=mix(old,y,p.amount)
    end
    local cap=p.water or -512
    for j=1,ny do
     local base=bottom+(j-1)*4
     local f=clamp((y-base)*.25,0,1)
     mat[j][k]=if f<.003 then M.Air elseif y-base<=p.depth then p.top else p.rock
     solid[j][k]=if f<.003 then 0 else f
     liq[j][k]=if base<cap and f<.999 then 1 else 0
    end
   end
  end
 end
 T:WriteVoxelChannels(reg,4,{SolidMaterial=ch.SolidMaterial,SolidOccupancy=ch.SolidOccupancy,LiquidOccupancy=ch.LiquidOccupancy})
end
for z=-960,160,160 do block(AUTHOR_X,z) end

