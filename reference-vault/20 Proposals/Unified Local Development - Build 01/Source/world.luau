-- Local integrated Studio ART/DESIGN scene. Original authored parts; no instances requiring cloud IDs.
local W = workspace
local pier = W:FindFirstChild("Signal Pier | Separate Environment Art Test")
assert(pier and pier:GetAttribute("PerimeterReviewV1"), "Requires the repaired Signal Pier review baseline")
assert(game.PlaceId == 0 and game.GameId == 0, "Local Studio development file only")
assert(not W:FindFirstChild("CC Expansion"), "CC Expansion already exists")
local V = Vector3.new
local C = CFrame.new
local H = Color3.fromHex
local wood = Enum.Material.Wood
local stone = Enum.Material.Slate
local brick = Enum.Material.Brick
local grass = Enum.Material.Grass
local iron = Enum.Material.Metal
local smooth = Enum.Material.SmoothPlastic
local dark, mid, warm = "4B352B", "784E37", "A6673D"
local ink, ivory, teal, green = "202B30", "E1C897", "285B49", "427346"
local ox = "A74336"
local out = Instance.new("Model")
out.Name = "CC Expansion"
local function sub(parent, name)
 local a = Instance.new("Model"); a.Name = name; a.Parent = parent; return a
end
local function box(g,n,c,s,col,m,solid,alpha,kind)
 local a = Instance.new(kind or "Part")
 a.Name=n; a.CFrame=typeof(c)=="CFrame" and c or C(c);a.Size=s
 a.Color=H(col);a.Material=m or smooth;a.Anchored=true;a.CanCollide=solid~=false
 a.CanTouch=false;a.CanQuery=solid~=false;a.Transparency=alpha or 0
 a.CastShadow=(alpha or 0)<1
 a.TopSurface=Enum.SurfaceType.Smooth;a.BottomSurface=Enum.SurfaceType.Smooth
 a.Parent=g; return a
end
local function beam(g,n,a,b,w,h,c,m,solid)
 local run=b-a
 return box(g,n,CFrame.lookAt((a+b)*.5,b),V(w,h,run.Magnitude+.035),c,m,solid)
end
local function slab(g,n,x0,x1,z0,z1,y,h,c,m)
 return box(g,n,V((x0+x1)*.5,y-h*.5,(z0+z1)*.5),V(x1-x0,h,z1-z0),c,m)
end
local function sign(g,name,x,y,z,w,h,rotation,background,label)
 local s=box(g,name,C(x,y,z)*CFrame.Angles(0,math.rad(rotation),0),V(w,h,.24),background,wood,false)
 local surf=Instance.new("SurfaceGui")
 surf.Face=Enum.NormalId.Front;surf.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;surf.PixelsPerStud=43;surf.LightInfluence=.18
 surf.MaxDistance=82;surf.Parent=s
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(.94,.88);t.Position=UDim2.fromScale(.03,.06)
 t.BackgroundTransparency=1;t.Text=label;t.TextScaled=true;t.TextColor3=H("F5EED8")
 t.Font=Enum.Font.GothamBold;t.Parent=surf
 return s
end
local function rail(g,n,ax,az,bx,bz,y,style)
 local a,b=V(ax,0,az),V(bx,0,bz)
 local distance=(b-a).Magnitude
 local material=wood
 for _,lv in ipairs({.98,2.20}) do
  local off=V(0,y+lv,0);beam(g,n.." visible handrail",a+off,b+off,.27,.23,mid,material)
 end
 local steps=math.max(1,math.ceil(distance/5.5))
 for i=0,steps do
  -- Shared corners come from the next span's initial post; no double collision.
  if i<steps then
   local q=a:Lerp(b,i/steps)+V(0,y,0)
   box(g,n.." square post",q+V(0,1.18,0),V(.68,2.37,.68),mid,wood)
   box(g,n.." stepped cap",q+V(0,2.42,0),V(.86,.15,.86),warm,wood)
  end
 end
 if style~="soft" then
  -- The invisible planes close the gap above the classic low timber rails in the dev fixture.
  beam(g,n.." closed collision plane",a+V(0,y+7,0),b+V(0,y+7,0),.23,16,"112229",smooth,true).Transparency=1
  g:GetChildren()[#g:GetChildren()].CastShadow=false
 end
end
local function ring(g,n,x0,x1,z0,z1,y)
 rail(g,n.." north",x0,z0,x1,z0,y);rail(g,n.." east",x1,z0,x1,z1,y)
 rail(g,n.." south",x1,z1,x0,z1,y);rail(g,n.." west",x0,z1,x0,z0,y)
end
local function plankDeck(g,n,x0,x1,z0,z1,y)
 -- Solid floor first; decorative deck boards neither add step lips nor own collision.
 slab(g,n.." contiguous floor",x0,x1,z0,z1,y,.34,dark,wood)
 slab(g,n.." stringer course",x0,x1,z0,z1,y-.31,.48,mid,wood)
 local cols={"875839","9A6740","895735","95613C","825333"}
 local step=1.32
 for z=z0+.66,z1-.58,step do
  for xx=x0,x1-.02,8.3 do
   local last=math.min(x1,xx+8.3)-.037
   if last>xx then box(g,n.." running plank",V((xx+last)*.5,y+.014,z),V(last-xx,.054,math.min(1.278,z1-z+.60)),cols[(math.floor((z-z0)/step)+math.floor((xx-x0)/8.3))%5+1],wood,false) end
  end
 end
end
local function bench(g,name,x,y,z,ang,col)
 local origin=C(x,y,z)*CFrame.Angles(0,math.rad(ang),0)
 local function r(n,px,py,pz,s,colour,m)
  return box(g,name.." "..n,origin*C(px,py,pz),s,colour,m)
 end
 for _,sx in ipairs({-1.8,1.8}) do
  r("frame",sx,.59,0,V(.26,1.18,1.28),ink,iron)
  r("back support",sx,1.00,-.52,V(.25,2.05,.22),ink,iron)
 end
 for j=0,2 do r("seat",0,1.27,-.43+j*.43,V(4.50,.15,.37),col or warm,wood) end
 for j=0,1 do r("back",0,1.63+j*.31,-.63,V(4.5,.24,.16),col or warm,wood) end
end
local function shrub(g,x,y,z,sc,col)
 box(g,"Coping planter",V(x,y+.35,z),V(2.5*sc,.7,2.15*sc),mid,wood)
 box(g,"Set-back soil",V(x,y+.72,z),V(2.30*sc,.18,1.94*sc),"574334",smooth,false)
 for _,d in ipairs({{-.55,.28,-.20},{.47,.34,.15},{.05,.67,-.10}}) do
  local a=box(g,"Faceted foliage",V(x+d[1]*sc,y+.70+d[2]*sc,z+d[3]*sc),V(1.35*sc,1.12*sc,1.24*sc),col or green,grass,false)
  a.Shape=Enum.PartType.Ball
 end
end
local function tree(g,x,y,z,scale)
 box(g,"Grounded oak trunk",V(x,y+1.45*scale,z),V(.57*scale,2.9*scale,.65*scale),"60422A",wood)
 for _,d in ipairs({{0,3.1,0,2.6},{.63,3.7,.16,2.15},{-.52,3.8,-.37,1.92},{.05,4.45,.06,1.75}}) do
  local o=box(g,"Round crown foliage",V(x+d[1]*scale,y+d[2]*scale,z+d[3]*scale),V(d[4]*scale,1.8*scale,d[4]*scale),d[1]<0 and "28593A" or "427846",grass,false)
  o.Shape=Enum.PartType.Ball
 end
end
local function lantern(g,x,y,z)
 box(g,"Lamp iron stem",V(x,y+1.55,z),V(.19,3.1,.19),ink,iron,false)
 box(g,"Lamp amber lens",V(x,y+3.12,z),V(.54,.68,.54),"F3CE84",smooth,false)
 box(g,"Lamp expanded hood",V(x,y+3.53,z),V(.68,.16,.68),ink,iron,false)
end
local function marker(n,x,y,z,id)
 local a=box(out,n,V(x,y,z),V(1.1,1,1.1),"FFFFFF",smooth,false,1)
 if id then a:SetAttribute("DiscoveryId",id) end
 return a
end

-- 01 · Existing harbour gains a housed archive courtyard outside the old eastern guard.
local east=sub(out,"01 • East promenade and chart room")
local ey=.8
plankDeck(east,"Eastern continuous promenade",38.13,72.25,-28.4,24.25,ey)
rail(east,"North head",38.65,-28.13,72,-28.13,ey)
rail(east,"Eastern outer edge",72,-28.13,72,24,ey)
rail(east,"South head",72,24,38.65,24,ey)
for _,z in ipairs({-26,-16,-6,4,14,22}) do
 box(east,"Quay pile pairs",V(71.4,-.9,z),V(.7,3.4,.7),dark,wood)
end
-- Step-free green shoulders sit behind curbs, never replace the north-south strip X39..49.
for _,a in ipairs({{64.30,70.70,-27,-20},{64.15,70.8,11.5,22.3},{61.5,67.8,-7.3,-2.05}}) do
 slab(east,"Planting bed mahogany curb",a[1]-.29,a[2]+.29,a[3]-.29,a[4]+.29,1.05,.48,mid,wood)
 slab(east,"Planting bed clipped earth and green",a[1],a[2],a[3],a[4],1.15,.19,"3D633A",grass)
end
for _,q in ipairs({{66.3,-24,.9},{69,-22,.75},{67.6,17,1.12},{66,20,.82},{64.2,-4.60,.74}}) do tree(east,q[1],1.15,q[2],q[3]) end
for _,q in ipairs({{60.1,13.7,1.04},{61.4,19.3,.85},{66.5,10.4,.85},{55,-25.35,.80}}) do shrub(east,q[1],ey,q[2],q[3]) end
bench(east,"Open-side pair A",57.5,ey,9.4,20)
bench(east,"Open-side pair B",63.1,ey,9.2,155)
bench(east,"Quay outlook seat",67.1,ey,1,90)
lantern(east,49.15,ey,15);lantern(east,49.15,ey,-17.9);lantern(east,66.7,ey,-15)
-- Thin stone threshold stays below a 0.2-stud step. Open west entry, flush floor.
local house=sub(east,"Quay chart room")
local x0,x1,z0,z1=51.25,64.0,-19.15,-8.05
slab(house,"Chart room recessed stone sill",x0,x1,z0,z1,.92,.16,ivory,stone)
for _,q in ipairs({{x0+.38,z0+.38},{x0+.38,z1-.38},{x1-.38,z0+.38},{x1-.38,z1-.38}}) do
 box(house,"Brick pier",V(q[1],3.45,q[2]),V(.76,5.08,.76),"8A4937",brick)
 box(house,"Cream impost",V(q[1],5.99,q[2]),V(.87,.19,.87),ivory,stone)
end
box(house,"East wall",V(x1-.27,3.37,(z0+z1)*.5),V(.48,4.92,z1-z0-.55),"9A5240",brick)
for _,z in ipairs({z0+.3,z1-.3}) do
 box(house,"Half wall raised sill",V((x0+x1)*.5,1.64,z),V(x1-x0-.90,1.32,.52),"9A5240",brick)
 box(house,"Deep cap sill",V((x0+x1)*.5,2.31,z),V(x1-x0-.78,.18,.72),ivory,stone)
 for _,x in ipairs({x0+3.9,x0+8.55}) do
  box(house,"Tall recessed dark mullion",V(x,4.11,z-.03),V(.12,3.58,.17),teal,wood)
 end
end
for _,z in ipairs({z0-.35,z1+.35}) do
 box(house,"Outer cream cornice",V((x0+x1)*.5,5.95,z),V(x1-x0+.83,.34,.44),ivory,stone)
end
local ridge=(z0+z1)*.5
for i=0,15 do
 local x=x0-.42+i*.9
 beam(house,"Chart room slate sloping rib N",V(x,6.22,z0-.61),V(x,8.50,ridge),.91,.23,"37584D",smooth)
 beam(house,"Chart room slate sloping rib S",V(x,8.50,ridge),V(x,6.22,z1+.61),.91,.23,"3F6454",smooth)
end
box(house,"Low clay ridgeline",V((x0+x1)*.5,8.59,ridge),V(x1-x0+1.35,.16,.36),ox,smooth)
box(house,"Façade lintel",V(x0+.1,5.65,ridge),V(.28,.33,10.18),teal,wood)
sign(house,"Name of chart room",x0-.07,5.50,ridge,4.5,.68,90,teal,"CHART ROOM")
for i=0,2 do
 local z=ridge+(i-1)*2.70
 box(house,"Map case pedestal",V(61,1.27,z),V(1.74,.74,1.33),mid,wood)
 box(house,"Cream mat holding historical chart",C(61,1.86,z)*CFrame.Angles(0,0,math.rad(9)),V(1.55,.11,1.19),ivory,smooth,false)
end
sign(east,"Main promenade directional plaque",45.35,3.53,21.7,6,1.02,180,teal,"EAST PROMENADE")
box(east,"Map plaque post",V(45.35,2.04,21.7),V(.24,2.47,.24),mid,wood)
sign(east,"Visitors harbour sign",61.4,3.22,-26.63,6.2,.88,180,teal,"VISITING BERTH")
box(east,"Visitors sign support",V(61.4,1.96,-26.64),V(.25,2.4,.25),mid,wood)
-- A separated visiting landing, physically not dependent on the west berth.
plankDeck(east,"Visitor berth wing",53.0,64.0,-40.05,-28.15,ey)
rail(east,"Visitor landing west return",53,-28.2,53,-39.8,ey)
rail(east,"Visitor landing north closed head",53,-39.8,64,-39.8,ey)
rail(east,"Visitor landing east return",64,-39.8,64,-28.2,ey)
-- North-head rail where the visitor wing connects is safely replaced by two portions.
for _,a in ipairs(east:GetChildren()) do
 if string.sub(a.Name,1,10)=="North head" then a:Destroy() end
end
rail(east,"North shoulder west",38.65,-28.13,53,-28.13,ey)
rail(east,"North shoulder east",64,-28.13,72,-28.13,ey)

-- 02 · Crossing Timbers. Original bridge, derived motifs only, isolated from the main pier.
local crossing=sub(out,"02 • Heritage - Crossing Timbers")
slab(crossing,"Rough island foundation",116,166,-58,-11,-1.08,2.72,"4A5854",stone)
slab(crossing,"Two-tone earth bank",117.55,164.45,-56.6,-12.4,-.27,1,"775540",brick)
slab(crossing,"Continuous playable grass",117.7,164.3,-56.5,-12,ey,1.1,"487748",grass)
ring(crossing,"Crossing perimeter",118,164,-56,-12.24,ey)
-- Accessible ground loop peels toward the river edge; no ascent required.
slab(crossing,"Arrival timber landing",118.1,132.75,-29,-13,.84,.11,warm,wood)
slab(crossing,"Crossing lower pale footpath",120.5,128,-51,-28,.88,.16,"AF9D77",stone)
slab(crossing,"Crossing accessible overlook",121,145,-49,-42,.90,.16,"AC9167",stone)
slab(crossing,"Low return footpath",145.2,153.8,-44,-20,.88,.16,"A28A65",stone)
slab(crossing,"Landing return board",128,153.8,-26,-18,.88,.16,warm,wood)
-- Elevated walk with a 12.5% direct incline, duplicated with a lower accessible view.
local a,b,c,d=V(133.8,ey+.02,-40.8),V(133.8,2.65,-25.9),V(154,2.65,-25.9),V(154,ey+.02,-40.8)
local function walkSpan(n,p,q,width)
 local cf=CFrame.lookAt((p+q)*.5,q)
 local thick=.3
 box(crossing,n.." actual walk surface",cf*C(0,-thick*.5,0),V(width,thick,(q-p).Magnitude+.10),mid,wood)
 local side=cf.RightVector
 for _,s in ipairs({-1,1}) do
  local off=side*(s*(width*.5-.035))
  for _,lv in ipairs({.78,2.04}) do
   beam(crossing,n.." rail",p+off+V(0,lv,0),q+off+V(0,lv,0),.27,.25,mid,wood)
  end
  local steps=math.ceil((q-p).Magnitude/4.8)
  for j=0,steps do
   local loc=p:Lerp(q,j/steps)+off
   box(crossing,n.." old square post",loc+V(0,1.18,0),V(.55,2.36,.61),dark,wood)
   box(crossing,n.." warm post tenon cap",loc+V(0,2.40,0),V(.71,.14,.72),warm,wood)
  end
 end
end
walkSpan("Ascending trestle",a,b,6.4)
walkSpan("Raised timber crossing",b,c,7.25)
walkSpan("Descending trestle",c,d,6.4)
box(crossing,"Trestle junction board A",V(133.8,2.5,-25.9),V(6.04,.3,7.16),mid,wood)
box(crossing,"Trestle junction board B",V(154,2.5,-25.9),V(6.04,.3,7.16),mid,wood)
for _,px in ipairs({136.5,142.8,149.0,153.0}) do
 for _,pz in ipairs({-29.0,-22.8}) do
  box(crossing,"Trestle reinforced footing",V(px,1.45,pz),V(.67,1.28,.64),dark,wood)
 end
 beam(crossing,"Oxide timber cross brace",V(px,.91,-28.8),V(px,2.41,-22.95),.34,.32,"A35D3F",wood)
end
for _,q in ipairs({{120,-53,1},{125,-54,.75},{158,-51,1.05},{160,-40,.72},{161,-14,.82},{123,-34,.70},{126,-38,.64}}) do tree(crossing,q[1],ey,q[2],q[3]) end
for _,q in ipairs({{128,-45},{144,-44},{155,-14}}) do lantern(crossing,q[1],ey,q[2]) end
bench(crossing,"Timbers overlook",140,ey,-47,180,"916644")
sign(crossing,"Crossing wayfinder",127.2,3.2,-17.5,7.9,1.15,180,teal,"CROSSING TIMBERS")
box(crossing,"Crossing sign post",V(127.2,2.0,-17.5),V(.33,2.52,.33),mid,wood)

-- 03 · Parasol Court; a low, distinct 2021-anchored social space, no copied assets.
local parasol=sub(out,"03 • Heritage - Parasol Court")
slab(parasol,"Court rocky island plinth",83.2,139.85,39.5,88.85,-1.03,2.4,"565F5C",stone)
slab(parasol,"Court sandstone foundation",85,138,41.1,87.2,.38,1.55,"988065",stone)
slab(parasol,"Dry court slab",85.6,137.4,41.6,86.7,ey,.48,"99998F",stone)
ring(parasol,"Parasol perimeter",85.85,137.15,41.85,86.45,ey)
local tiles={"B5B3A5","818B87"}
for ix=0,13 do
 for iz=0,11 do
  local xx,zz=88.30+ix*3.38,44.10+iz*3.37
  box(parasol,"Fine-joint stone paving",V(xx,.818,zz),V(3.347,.036,3.337),tiles[((ix+iz)%2)+1],stone,false)
 end
end
for _,r in ipairs({{87.4,96.5,78,84.75},{127.3,135.4,75,85},{122.4,135.5,43.9,50.6}}) do
 slab(parasol,"Court planted stone coping",r[1]-.22,r[2]+.22,r[3]-.22,r[4]+.22,1.08,.43,ivory,stone)
 slab(parasol,"Court planted turf",r[1],r[2],r[3],r[4],1.14,.30,"50754A",grass)
end
for _,q in ipairs({{91,81,.9},{134,81,1.05},{131,47,.8},{127,48,.84}}) do tree(parasol,q[1],1.14,q[2],q[3]) end
local function umbrella(g,x,z,paint)
 box(g,"Parasol iron post",V(x,ey+2.47,z),V(.20,4.96,.20),ink,iron)
 box(g,"Table planked top",V(x,ey+1.25,z),V(3.0,.15,3.0),warm,wood)
 box(g,"Weighted footing",V(x,ey+.12,z),V(.88,.24,.88),ivory,stone)
 for i=0,11 do
  local f=i*math.pi/6
  local apex=V(x,ey+4.88,z)
  local edge=V(x+math.cos(f)*3.32,ey+3.92,z+math.sin(f)*3.32)
  local colour=i%2==0 and paint or "E8DCBB"
  beam(g,"Striped canvas panel",apex,edge,1.54,.13,colour,Enum.Material.Fabric,false)
  box(g,"Panel outer hem",C(edge)*CFrame.Angles(0,-f,0),V(.66,.11,1.50),colour,Enum.Material.Fabric,false)
 end
end
umbrella(parasol,99,62,"A04738");umbrella(parasol,122.8,68.6,"B58A36")
for _,q in ipairs({{99,64.7,0},{99,59.3,180},{122.8,71.4,0},{122.8,65.8,180}}) do bench(parasol,"Conversation bench",q[1],ey,q[2],q[3],"8D5E43") end
for _,q in ipairs({{90,50,.85},{134,58,.85},{112,78,1.1}}) do shrub(parasol,q[1],ey,q[2],q[3]) end
sign(parasol,"Court arrival board",100.4,3.34,46.9,7.7,1.11,0,teal,"PARASOL COURT")
box(parasol,"Court sign board support",V(100.4,1.99,46.9),V(.3,2.42,.3),mid,wood)
sign(parasol,"Local historical plaque",111,2.36,76,6.1,.85,180,teal,"SHADE AND COMPANY")
box(parasol,"Court plaque support",V(111,1.49,76),V(.20,1.38,.20),mid,wood)

-- Foot-height independent marker values: these are character root arrival heights, not floor positions.
marker("PierArrival",1,3.83,15)
marker("CrossingArrival",122.2,3.84,-21.1)
marker("ParasolArrival",106.50,3.80,50.15)
marker("Discover_Crossing",136.5,2.00,-45.6,"crossing")
marker("Discover_Parasol",110.80,2.0,74.28,"parasol")
marker("Discover_Fountain",-4.40,2.04,-24.15,"fountain")
marker("Discover_Archive",57.25,2.10,-12.89,"archive")
marker("RegularBerth",-18.45,2.05,9.65)
marker("SpecialBerth",58.7,2.03,-34.75)
marker("EastPortalSouth",38.65,3.83,12.5)
marker("EastPortalNorth",38.65,3.83,-14.5)
out:SetAttribute("NativeOriginalWorld",true)
out:SetAttribute("PortalOpenings","x=38.65; z=-19.5..-9.5; z=7.5..17.5; floor y=0.8")
out:SetAttribute("ExternalAssets",0)
-- Parent must apply world_open_gates.luau only after both landings and dry clearance verify.
out.Parent=W
return "CC Expansion built: chart room, guarded east loop; Crossing Timbers and Parasol Court; eleven local markers. Original pier untouched."
