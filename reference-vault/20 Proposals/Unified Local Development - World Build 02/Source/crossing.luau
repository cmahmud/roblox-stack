-- Crossing Timbers / CUTWATER WALK. Local Edit-only construction stage, never a running script.
-- Original composition, not old map geometry. Brown square rails over water (2017),
-- all multi-level paths, maple stands and the workshop are original design; no old topology claimed.
assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Requires a stopped local copy")
local W=workspace
local island=W:FindFirstChild("CC Expansion")
assert(island and island:GetAttribute("NativeOriginalWorld"),"Missing Build 01")
local north=island:FindFirstChild("Crossing perimeter north closed collision plane",true)
assert(north and north.CanCollide and math.abs(north.Position.Z+56)<0.025,"Missing original rail or stage already installed")
local prior=north.Parent
local east=prior:FindFirstChild("Crossing perimeter east closed collision plane")
assert(east and east.CanCollide and math.abs(east.Position.X-164)<.025,"Crossing east rail not pristine")
assert(not W:FindFirstChild("CCWorld02Heritage"),"Already installed")
local V,C,A,H=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local Y=V(0,1,0)
local M=Enum.Material
local oak,slate,stone,metal,green,plain=M.Wood,M.Slate,M.Concrete,M.Metal,M.Grass,M.SmoothPlastic
local coal,cream,ochre,teal,red="293334","F0DCAB","CB873D","225B56","A34427"
local root02=Instance.new("Model");root02.Name="CCWorld02Heritage"
local function group(name,note)
 local g=Instance.new("Model");g.Name=name;g.Parent=root02
 if note then g:SetAttribute("EvidenceScope",note) end
 return g
end
local cut=group("01 / Arrival sightline and controlled portals")
local deep=group("02 / Walnut crossing","CT17: broad dark square-post deck above blue water; proposed rise and turn")
local orchard=group("03 / Dyers' Common","Original social court and joinery. Maple stands reinterpret CT17 colour masses.")
local high=group("04 / Cinder viaduct","Original upper lookout and lower apron. CT18/19 footage is not ID-verified.")
local bluff=group("05 / Bracken rise","Original high turf, springhead, hoist and waterfall")
local low=group("06 / Sluice gallery","Original continuous return walk and sheltered side route")
local shore=group("07 / Rock toes and shore planting")
local count,solidCount=0,0
local function part(g,n,cf,size,c,m,solid,class)
 local p=Instance.new(class or "Part")
 p.Name=n;p.Anchored=true;p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false
 p.Size=size;p.CFrame=typeof(cf)=="Vector3" and C(cf) or cf
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
 p.Color=H(c);p.Material=m or plain;p.Parent=g
 count+=1
 if solid then solidCount+=1 end
 return p
end
local function box(g,n,x,y,z,w,h,d,c,m,solid)
 return part(g,n,V(x,y,z),V(w,h,d),c,m,solid)
end
local function area(g,n,x0,x1,z0,z1,y,t,c,m,solid)
 return box(g,n,(x0+x1)/2,y-t/2,(z0+z1)/2,x1-x0,t,z1-z0,c,m,solid)
end
local function beam(g,n,a,b,w,t,c,m,solid)
 return part(g,n,CFrame.lookAt(a:Lerp(b,.5),b),V(w,t,(a-b).Magnitude+.045),c,m,solid)
end
local function disc(g,n,x,y,z,r,h,c,m)
 local p=part(g,n,C(x,y,z)*A(0,0,math.pi/2),V(h,2*r,2*r),c,m)
 p.Shape=Enum.PartType.Cylinder;return p
end
local function knot(g,n,cf,r,h,c)
 local p=part(g,n,cf,V(h,2*r,2*r),c,metal)
 p.Shape=Enum.PartType.Cylinder;return p
end
local function light(g,x,y,z,s,colour)
 box(g,"Lantern lintel",x,y+.8*s,z,1.02*s,.2*s,1.02*s,coal,metal)
 box(g,"Hanging oil glass",x,y,z,.74*s,1.4*s,.74*s,colour or "FFD886",M.Neon).CastShadow=false
 box(g,"Burner plate",x,y-.81*s,z,.9*s,.19*s,.9*s,coal,metal)
 for _,i in ipairs({-1,1}) do
  box(g,"Lamp corner strap",x+i*.36*s,y,z+.38*s,.065*s,1.5*s,.085*s,coal,metal)
 end
end
local function plaque(g,x,y,z,theta,w,h,text,bg)
 local p=part(g,"Carved wayfinding",C(x,y,z)*A(0,theta,0),V(w,h,.18),bg or teal,oak)
 local s=Instance.new("SurfaceGui");s.Face=Enum.NormalId.Front;s.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
 s.PixelsPerStud=38;s.MaxDistance=56;s.LightInfluence=.28;s.Parent=p
 local l=Instance.new("TextLabel");l.Size=UDim2.fromScale(.93,.82);l.Position=UDim2.fromScale(.035,.09)
 l.BackgroundTransparency=1;l.Text=text;l.TextColor3=H(cream);l.TextScaled=true;l.Font=Enum.Font.SourceSansBold;l.Parent=s
end
local function shield(g,a,b)
 -- Independent translucent-free collision seam; extends vertically even on a graded span.
 local center=(a.Y+b.Y)/2+4.14
 local ap,bp=V(a.X,center,a.Z),V(b.X,center,b.Z)
 local f=beam(g,"Dry edge / jump stop",ap,bp,.24,8.88+math.abs(b.Y-a.Y),coal,plain,true)
 f.Size+=V(0,0,.24)
 f.Transparency=1;f.CastShadow=false
end
local tr={dark={"513427","6B432B","9A6438"},rust={"77351C","A8532C","DE8C47"},tan={"7D562E","AA7540","DDA965"},stone={"5D6155","716856","CEB788"}}
local function edge(g,a,b,key,spacing)
 local c=tr[key];local steps=math.max(1,math.ceil((a-b).Magnitude/(spacing or 5.9)))
 local full=key=="dark" or key=="rust"
 shield(g,a,b)
 beam(g,"Squared guard rail",a+Y*2.22,b+Y*2.22,.34,.33,c[2],oak)
 beam(g,"Low through rail",a+Y*.49,b+Y*.49,.19,.21,c[1],oak)
 for i=0,steps do
  local q=a:Lerp(b,i/steps)
  part(g,"Mortised post",q+Y*1.28,V(.62,2.63,.62),c[1],oak)
  if full or i%2==0 then part(g,"Weather cap",q+Y*2.63,V(.70,.12,.70),c[3],oak) end
 end
end
local function rail(g,x1,z1,x2,z2,y,key)
 edge(g,V(x1,y,z1),V(x2,y,z2),key or "tan",6.4)
end
local function court(g,n,x1,x2,z1,z2,y,c,m)
 area(g,n.." / stone core",x1,x2,z1,z2,y-.42,y+4,"605E50",slate,true)
 area(g,n.." / earth",x1-.12,x2+.12,z1-.12,z2+.12,y-.20,.62,"805739",M.Ground)
 area(g,n.." / floor",x1-.14,x2+.14,z1-.14,z2+.14,y,.32,c,m,true)
end
local function walk(g,n,a,b,width,key)
 local length=(a-b).Magnitude
 local cf=CFrame.lookAt((a+b)/2,b)
 local side=cf.RightVector
 local c=tr[key]
 local board=part(g,n.." / continuous floor",cf*C(0,-.175,0),V(width,.35,length+.09),c[1],oak,true)
 board:SetAttribute("CTPath",true)
 local nb=math.ceil(length/(key=="dark" and 1.31 or 1.8))
 local tint={c[2],c[2],c[2],c[1],c[2],c[2],c[2]}
 for i=0,nb-1 do
  local k=cf*C(0,.012,length/2-length*(i+.5)/nb)
  local p=part(g,n.." / cross-grain board",k,V(width-.09,.069,length/nb-.032),tint[i%#tint+1],oak)
  if i%7==3 then p.Color=H(c[2]):Lerp(H(c[1]),.28) elseif i%9==2 then p.Color=H(c[2]):Lerp(H(c[3]),.17) end
 end
 for _,sg in ipairs({-1,1}) do
  local off=sg*side*(width/2-.09)
  edge(g,a+off,b+off,key)
  beam(g,n.." / side stringer",a+off-Y*.33,b+off-Y*.33,.45,.59,c[1],oak)
 end
end
local function support(g,x,z,h,crossX,key,extent,raking)
 local c=tr[key]
 local t=crossX and V(extent,0,0) or V(0,0,extent)
 local q=V(x,h,z)
 beam(g,"Sill under the stringer",q-t*1.23-.89*Y,q+t*1.23-.89*Y,.76,.66,c[2],oak)
 for _,s in ipairs({-1,1}) do
  local u=q+t*s
  box(g,"Driven post",u.X,(h-4.6)/2,u.Z,.88,h+3,.88,c[1],oak)
  if h>4 then
   box(g,"Iron shoe",u.X,.04,u.Z,1.18,1.05,1.18,"413E35",metal)
   box(g,"Tie band",u.X,h-1.47,u.Z,1.03,.21,1.03,"302E27",metal)
   beam(g,"Tenoned brace",u-3.65*Y,u-s*t*.63-1.15*Y,.46,.47,c[2],oak)
  end
 end
 if raking then beam(g,"Raking stay",V(x,0,z)-t,q+t-2.4*Y,.36,.36,c[2],oak) end
end
local function tree(g,x,y,z,scale,style,k)
 local tones=({fall={"9A3E26","C4512D","E77B31"},sun={"BC6D20","DD9828","F0BA3C"},ash={"315432","51823C","759844"},pine={"214D40","2B6A4E","4A8954"}})[style]
 local e=V(x,y,z)
 local cf=C(e)*A(0,k,0)
 local function near(xx,yy,zz)return cf:PointToWorldSpace(V(xx,yy,zz)*scale)end
 local start,top=near(0,-.21,0),near(.46,5.4,.3)
 beam(g,"Forked maple trunk",start,top,.91*scale,1.04*scale,"603C2A",oak,true)
 for _,j in ipairs({-1,1}) do
  beam(g,"Shoulder bough",near(.24,3.5,.11),near(j*2.2,6.85,j*.4),.48*scale,.58*scale,"70462E",oak)
 end
 for i,q in ipairs({{-1.52,6.5,-.8,4.6,3.15,4.8},{1.64,7.5,.93,4.9,3.56,4.87},{-.70,9,.12,4.72,2.75,4.38},{-2,7.56,1.84,3.1,2.46,2.4},{.14,10.16,.48,3.1,1.46,2.96}}) do
  local turn=(i%2==0 and .28 or -.17)+k*.18
  part(g,"Faceted foliage",C(near(q[1],q[2],q[3]))*A(.04,k+turn,(i-3)*.031),V(q[4],q[5],q[6])*scale,tones[({1,2,2,3,3})[i]],green)
 end
end
local function crag(x,z,w,d,y,yaw,rockColor,grassColor)
 local cf=C(x,y,z)*A(0,yaw,0)
 local h=y+4.2
 part(shore,"Waterline buttress",cf*C(0,-h/2,0),V(w,h,d),rockColor,slate)
 part(shore,"Stone ledge",cf*C(w*.25,-h*.59,d*.29)*A(0,math.pi,0),V(w*.69,h*.78,d*.92),rockColor,slate,false,"WedgePart")
 if grassColor then part(shore,"Cantilevered turf",cf*C(0,-.12,0),V(w+.11,.44,d+.12),grassColor,green) end
end

-- Protect the old boardwalk until both new floors are verified. No west-dock edits.
local parked,relocate={},{}
local movedTrees=0
local treeMoves={{120,-53,133.8,-52.5},{125,-54,139.25,-54.1},{123,-34,119.32,-32.5},{126,-38,129.12,-37.2}}
for _,p in ipairs(prior:GetChildren()) do
 if p:IsA("BasePart") then
  if p.Name:match("^Crossing perimeter north ") or p.Name:match("^Crossing perimeter east ") then
   table.insert(parked,p)
  elseif p.Name=="Grounded oak trunk" or p.Name=="Round crown foliage" then
   for _,t in ipairs(treeMoves) do
    if math.abs(p.Position.X-t[1])<.8 and math.abs(p.Position.Z-t[2])<.8 then
     table.insert(relocate,{p,p.CFrame+V(t[3]-t[1],0,t[4]-t[2])});movedTrees+=1
    end
   end
  elseif p.Name=="Crossing wayfinder" or p.Name=="Crossing sign post" then
   table.insert(relocate,{p,C(129.43,p.Position.Y,-31.4)*A(0,math.pi/2,0)})
  end
 end
end
assert(movedTrees==20 and #relocate==22 and #parked==40,"Crossing bridge fingerprint mismatch; no changes applied")
rail(cut,118,-56,119.39,-56,.80,"tan")
rail(cut,130.61,-56,164,-56,.80,"tan")
rail(cut,164,-56,164,-49.91,.8,"tan")
rail(cut,164,-39.09,164,-12.24,.8,"tan")
area(cut,"Reclaimed stone path",120.56,129.58,-56,-48.90,.887,.1,"B9A178",stone,false)
area(cut,"Sill returning to original lower path",151.12,164,-48.9,-40.75,.886,.12,"AB916D",stone,false)
-- A new walnut crossing is a balanced pair of 11.4-stud decks; the brown bridge
-- remains the centre of the arrival axis. At the crossing above, 11 studs floor-to-floor.
walk(deep,"Sawn walnut / approach",V(125,.84,-55.76),V(125,4,-78),11.4,"dark")
walk(deep,"Sawn walnut / long span",V(125,4,-78),V(125,4,-121.03),11.4,"dark")
for _,z in ipairs({-63,-74,-86,-97,-113}) do
 support(deep,125,z,math.min(4,.84+(-z-55.76)*3.16/22.24),true,"dark",5.01,false)
end
-- Distinct masonry, hanging pigment cloth and staved barrels at the north bank.
court(orchard,"Dyers' Common",118,166,-151,-121,4,"638C45",green)
rail(orchard,118,-151,166,-151,4)
rail(orchard,118,-151,118,-121,4)
rail(orchard,118,-121,119.39,-121,4)
rail(orchard,130.61,-121,149.09,-121,4)
rail(orchard,159.91,-121,166,-121,4)
rail(orchard,166,-151,166,-139.41,4)
rail(orchard,166,-128.59,166,-121,4)
area(orchard,"Main axis",119.64,130.48,-141,-120.91,4.06,.13,"A89670",M.Cobblestone,false)
area(orchard,"Dyers' walk",130.49,166.10,-139.05,-128.98,4.06,.11,"B8996A",M.Cobblestone,false)
area(orchard,"Apron path",149.14,159.86,-128.93,-120.97,4.06,.19,"B89E73",M.Cobblestone,false)
for _,t in ipairs({{122,-146,1.56,"fall",.4},{132,-145,1.23,"sun",.2},{136.2,-125,1.02,"fall",.7},{163.75,-145.8,.98,"ash",1.3}}) do
 tree(orchard,t[1],4,t[2],t[3],t[4],t[5])
end
local function seat(g,x,y,z,theta)
 local cf=C(x,y,z)*A(0,theta,0)
 for _,sx in ipairs({-2,2}) do
  part(g,"Bench trestle",cf*C(sx,.68,0),V(.34,1.34,1.53),coal,metal,true)
  part(g,"Iron slanted back",cf*C(sx,1.86,-.82)*A(-.11,0,0),V(.25,1.81,.18),coal,metal)
 end
 part(g,"Shoulder slat",cf*C(0,2.36,-.90),V(5.31,.64,.19),"995837",oak,true)
 part(g,"Seat slats",cf*C(0,1.34,0),V(5.52,.20,1.86),"AE7142",oak,true)
 for _,xoff in ipairs({-1.23,1.23}) do
  local s=part(g,"Visitor seat",cf*C(xoff,1.48,0)*A(0,math.pi,0),V(1.95,.11,1.55),"644431",oak,true,"Seat")
  s.Transparency=1;s.CastShadow=false;s.CanTouch=true
 end
end
seat(orchard,128,4,-145.6,0)
seat(orchard,142,4,-124,math.pi)
-- Open workshop: through-jointed bents and knee braces, woven valence, drying cloth,
-- changing gable colour and overhanging felt roof. Not inferred as a historical building.
local function dyeHouse()
 local g=orchard
 area(g,"Dye house stone sill",138,160.5,-149.5,-138.82,4.16,.24,"CAA675",stone,true)
 for _,z in ipairs({-148.6,-139.7}) do
  for i,x in ipairs({139,149.25,159.5}) do
   box(g,"Pale elm standard",x,8.12,z,.73,8,.73,ochre,oak,true)
   box(g,"Stone ferrule",x,4.67,z,1.11,1.1,1.11,"D2AD79",stone,true)
   for _,j in ipairs({-1,1}) do
    if (i>1 and j<0) or (i<3 and j>0) then
     beam(g,"Knee brace",V(x,9.39,z),V(x+j*2.66,11.79,z),.44,.47,"D69A52",oak)
    end
   end
   if z< -145 then
    if i<3 then
     for k=0,3 do
      local col=({"A1412D","C16A2A","E2B44E","25645A","21617B","7061A1","B54040","D56C29"})[(i-1)*4+k+1]
      local xx=x+1.47+k*2.4
      local drop=4.58+math.sin(i*6.3+k)*.85
      local f=C(xx,11.33-drop/2,z+.13)*A(.076,0,0)
      part(g,"Dyed canvas",f,V(2.15,drop,.12),col,M.Fabric)
      part(g,"Contrast selvage",f*C(0,-drop/2+.38,.079),V(2.16,.17,.06),cream,M.Fabric)
      part(g,"Draped roll",f*C(0,drop/2,0),V(2.21,.46,.46),col,M.Fabric).Shape=Enum.PartType.Cylinder
     end
    end
   end
  end
  box(g,"Through lintel",149.25,12,z,22.72,.78,.83,ochre,oak)
 end
 for _,x in ipairs({138.9,149.25,159.65}) do
  beam(g,"Sloping rafter A",V(x,11.94,-149.95),V(x,15.1,-144.15),.54,.45,cream,oak)
  beam(g,"Sloping rafter B",V(x,15.1,-144.15),V(x,11.94,-138.35),.54,.45,cream,oak)
  box(g,"Truss tie",x,11.93,-144.15,.53,.55,10.88,"D8AC6A",oak)
  box(g,"Truss upright",x,13.58,-144.15,.46,2.96,.51,"D8AC6A",oak)
 end
 for j=1,10 do
  local x=137.6+(j-.5)*2.32
  for _,sg in ipairs({-1,1}) do
   beam(g,"Shingled ridge",V(x,15.47,-144.15),V(x,12.25,-144.15+sg*6.14),2.315,.29,j%3==0 and "205957" or "214D4D",metal)
   beam(g,"Standing seam",V(x+1.1,15.62,-144.15),V(x+1.1,12.40,-144.15+sg*6.14),.14,.142,"457968",metal)
  end
 end
 box(g,"Brick ridge tiles",149.16,15.58,-144.15,23.91,.52,.78,red,oak)
 box(g,"Valence",149.25,11.95,-138.07,23.55,.62,.25,"8A3024",oak)
 plaque(g,149.25,11.9,-137.83,math.pi,8.52,1.44,"DYE HOUSE")
 light(g,139,10.29,-138.84,.77)
 light(g,159.5,10.29,-138.84,.77)
 for _,p in ipairs({{142,5.64,-145,1.36},{145,5.44,-145.15,1.19},{154.2,5.74,-144.88,1.43}}) do
  local x,y,z,r=table.unpack(p)
  disc(g,"Dye vat",x,y,z,r,(y-4.15)*2,"85502E",oak)
  for _,k in ipairs({-.63,.80}) do disc(g,"Hooped stave band",x,y+(y-4.15)*k,z,r+.036,.19,coal,metal) end
  disc(g,"Pigment",x,2*y-4.13,z,r-.12,.062,x<144 and "B44D34" or "26506D")
 end
end
dyeHouse()

-- A route over the earlier crossing. All slopes are continuous and each landing is flat.
walk(high,"East rise",V(165.87,4,-134),V(205.09,15,-134),11,"rust")
for _,x in ipairs({171,184.5,199}) do support(high,x,-134,4+(x-165.87)/39.22*11,false,"rust",4.76,x==184.5) end
walk(high,"West lookout",V(117,15,-100.5),V(205.10,15,-100.5),10.5,"rust")
rail(high,117,-105.66,117,-95.34,15,"rust")
for _,x in ipairs({117.25,134.14,145,165.3,179.2,193.5}) do
 support(high,x,-100.5,15,false,"rust",4.8,x~=117.25)
end
-- The viaduct's first viewpoint is aligned to the lower bridge, with a low sightline
-- and paired signal fins instead of another full marquee.
for _,z in ipairs({-105.62,-95.34}) do
 box(high,"Signal frame",117.19,18.61,z,.41,7.19,.41,coal,metal)
 box(high,"Frame crown",117.19,22.33,z,.79,.44,.79,cream,metal)
 beam(high,"Banner spar",V(117.2,21.71,z),V(121.8,21.71,z),.18,.18,cream,metal)
 for i=0,2 do
  part(high,"Two-tone harbour pennant",C(118.17+i*1.18,20.48+.27*i,z)*A(0,.05*i,.028*i),V(1.22,2.25-.53*i,.12),i==1 and cream or red,M.Fabric)
 end
end
-- The high bank is deliberately asymmetric, with a stone runnel descending from a
-- timber wheel house and a contrasting footpath at the foot of the bluff.
court(bluff,"Bracken ridge",205,241,-151,-93,15,"609445",green)
rail(bluff,205,-151,241,-151,15)
rail(bluff,241,-151,241,-93,15)
rail(bluff,241,-93,222.41,-93,15)
rail(bluff,211.59,-93,205,-93,15)
rail(bluff,205,-151,205,-139.41,15)
rail(bluff,205,-128.59,205,-105.66,15)
rail(bluff,205,-95.34,205,-93,15)
area(bluff,"High walk",211.78,222.2,-138.93,-92.94,15.07,.14,"BB955F",M.Cobblestone,false)
area(bluff,"Upper turn",204.88,211.80,-139.12,-128.81,15.07,.14,"A68C62",M.Cobblestone,false)
area(bluff,"Belvedere",204.87,211.74,-105.52,-95.53,15.07,.14,"AD946C",M.Cobblestone,false)
for _,t in ipairs({{208.3,-145.63,1.1,"ash",.35},{223.9,-148.33,1.36,"pine",.57},{231.7,-144,1.51,"ash",.33},{234.34,-138.81,1.02,"sun",1.6},{237,-118.6,1.42,"pine",1.8},{227.53,-97.94,1.21,"fall",.71},{236.27,-101.5,1.7,"ash",1.92}}) do
 tree(bluff,t[1],15,t[2],t[3],t[4],t[5])
end
seat(bluff,236,15,-128,-math.pi/2)
-- Wet springhead and hand-carved rotor are original observations for the visitor.
local function headrace()
 local g=bluff
 -- Rooted rock/turf fingers hold a thin curtain of water. No terrain edits.
 for j=0,4 do
  crag(200.96,-124+j*3.34,9.21+math.sin(j*2)*1.6,4.8,14.58-.21*math.abs(j-2),.102*math.cos(j),"6D715F","548244")
 end
 area(g,"Stone channel",196.45,211.07,-120.48,-111.19,15.22,1.24,"646965",slate)
 area(g,"Rising pool",196.05,210.8,-119.61,-112.22,15.34,.44,"2198A4",plain)
 for _,zz in ipairs({-120.2,-111.6}) do
  for i=0,3 do
   part(g,"Spillway cap",C(198.12+i*3.55,15.44,zz)*A(.017*i,.06*math.cos(i),0),V(3.49,.71,1.15),i%2==0 and "958872" or "887964",slate)
  end
 end
 for j=0,6 do
  local t=j/6;local z=-119.07+j*1.05
  local crest=V(196.4,15.28,z)
  local k=4.27+.35*math.cos(j*1.32)
  local heel=V(193.8+.27*math.sin(j),k,z)
  local arc=V(194.45+.14*math.sin(j),13.73,z)
  local target=V(193.20+.12*math.sin(t*10),-1.02,z)
  local c=({"58BCBF","469DAF","58AAB7","7ACED2","52A3B7","57B4BF","319BAA"})[j+1]
  beam(g,"Breaking water",crest,arc,1.095,.52,c,plain).CastShadow=false
  beam(g,"Pale fall",arc,heel,1.09,.57,c,plain).CastShadow=false
  beam(g,"Blue fall",heel,target,1.14,.51,"489DAA",plain).CastShadow=false
  if j%2==0 then
   beam(g,"Rill under light",arc+V(-.28,0,.24),heel+V(-.32,1,.31),.104,.088,"B5E0D8",plain).CastShadow=false
  end
  part(g,"Sheared foam",C(193.08-.72*math.sin(t*4),-.11,z)*A(.06,j*.13,0),V(3.6+.72*math.sin(j),.62,1.93),j%2==0 and "B0E1DD" or "8ACFD3",plain).Shape=Enum.PartType.Ball
 end
 -- The old sluice hoist is a legible silhouette from the viaduct.
 for _,zz in ipairs({-120.12,-111.6}) do
  box(g,"Hoist leg",201.25,18.06,zz,.78,6.23,.73,ochre,oak)
  box(g,"Cast collar",201.25,16.59,zz,.90,.38,.93,coal,metal)
  beam(g,"Knee",V(201.25,17.91,zz),V(198.67,20.84,zz),.41,.43,"B86734",oak)
  box(g,"Cantilever",200.44,20.88,zz,7.22,.63,.62,ochre,oak)
 end
 box(g,"Top girder",201.25,21.33,-115.86,.58,.57,10.63,"864F28",oak)
 local hub=C(201.25,18.22,-110.85)
 knot(g,"Axle",hub*A(0,math.pi/2,0),.33,2.02,coal)
 for j=0,7 do
  local f=hub*A(0,0,j*math.pi/4)
  part(g,"Spoke",f*C(0,.81,0),V(.15,1.68,.17),coal,metal)
  part(g,"Handwheel",f*C(0,1.58,0),V(1.39,.24,.27),red,metal)
 end
 knot(g,"Brass hub",hub*C(0,0,.29)*A(0,math.pi/2,0),.275,.46,ochre)
end
headrace()
walk(high,"Chestnut descent",V(217,15,-93.05),V(217,.86,-49.94),11,"rust")
for _,z in ipairs({-88,-75.5,-62,-54}) do support(high,217,z,.86+(-z-49.94)*14.14/43.11,true,"rust",4.79,z==-75.5) end
-- Lower route Y4 -> Y2, then the east landing. Geometry and gates meet edge-to-edge.
walk(low,"Sunbleached apron",V(154.5,4,-121.04),V(154.5,2,-77.97),11,"tan")
support(low,154.5,-112,3.58,true,"tan",4.84,false)
support(low,154.5,-86,2.39,true,"tan",4.84,false)
court(low,"Apron elbow",149,160,-78,-67,2,"BE894D",oak)
rail(low,149,-78,149,-67,2)
rail(low,149,-67,160,-67,2)
walk(low,"Foam walk",V(159.96,2,-72.5),V(174.54,2,-72.5),11,"tan")
court(low,"Cutwater cove",174.5,197.50,-86,-67,2,"A69370",stone)
rail(low,174.5,-86,197.5,-86,2)
rail(low,197.5,-86,197.5,-67,2)
rail(low,197.5,-67,185.41,-67,2)
rail(low,174.5,-86,174.5,-77.91,2)
walk(low,"Herring pier",V(180,2,-67.03),V(180,.86,-49.97),11,"tan")
court(low,"Trestle landing",164,233,-50,-39,.86,"986236",oak)
rail(low,164,-50,174.59,-50,.86)
rail(low,185.41,-50,211.59,-50,.86)
rail(low,222.41,-50,233,-50,.86)
rail(low,233,-50,233,-39,.86)
rail(low,233,-39,164,-39,.86)
for i=0,44 do
 box(low,"Trestle board",164.82+i*1.526,.882,-44.5,1.496,.042,10.69,i%3==0 and "A97343" or "A5683A",oak)
end
-- A sheltered pause with a glimpse of the spillway, not an added reward system.
for _,a in ipairs({{188,-84.36},{195.9,-84.36},{188,-73},{195.9,-73}}) do
 box(low,"Windbreak pole",a[1],5.65,a[2],.44,7.61,.44,teal,oak,true)
 box(low,"Brass ferrule",a[1],3.12,a[2],.56,1.64,.59,ochre,metal)
end
for i=0,7 do
 beam(low,"Weather canvas",V(186.9,8.66,-85.1+(i+.5)*1.66),V(197.1,9.82,-85.1+(i+.5)*1.66),1.655,.17,i%2==0 and cream or "2A7575",M.Fabric)
end
for _,x in ipairs({188,195.9}) do box(low,"Awning plate",x,(x==188 and 8.68 or 9.55),-78.53,.37,.46,13.98,teal,oak) end
seat(low,191.87,2,-74.3,math.pi)
light(low,195.89,7.1,-83.7,.86)
plaque(low,187.75,6.77,-78.6,math.pi/2,6.4,1.26,"CUTWATER",teal)
box(low,"Hanging rod",187.78,7.89,-78.6,.16,1.97,.16,coal,metal)
tree(low,228.6,.86,-45.6,1.15,"pine",1.7)

-- Varied stepped cliffs, not a square plinth behind each path. All are outside
-- the rail envelope, so the structural floors remain the only walk surfaces.
local rocks={"6A6A60","5C635B","767668","6B7468"}
local turfs={"5B843D","648F47","486D39"}
for j=0,6 do
 local x=119+j*7.48;local z=-154.53-1.84*math.sin(3+j*1.5);local y=3.98+3.1*math.sin(.83*j+.63)^2
 crag(x,z,11,10.2,y,.12*math.cos(j),rocks[j%4+1],turfs[j%3+1])
 if j==2 or j==6 then tree(shore,x,y,z,1.32,j==2 and "pine" or "ash",j*.4) end
end
for i=0,9 do
 local z=-95.8-i*5.65;local x=244.56+3.1*math.sin(i*1.12);local y=10.85+4.4*math.sin(.55+i*.65)^2
 crag(x,z,10.4,8.2,y,.3*math.cos(i),rocks[i%4+1],turfs[i%3+1])
 crag(x+6.4,z+2.3,9.3,10.1,y*.48,.28*math.sin(i),"616B64",i%3==1 and "547745" or nil)
end
for i=0,5 do
 local x=209+i*6.41
 crag(x,-153.7,9.76,11.4,12.5+i%3,.19*math.sin(i*4),rocks[i%4+1],turfs[i%3+1])
 crag(x-.3,-159.38,9.78,10.2,5.2+2.4*math.cos(i),-.05*i,rocks[i%4+1])
end
for i=0,4 do
 crag(226.18+i*4.78,-90.63+i*1.35,7.89,8.92,11.3-i*.92,.14*math.cos(i*2),rocks[i%4+1],turfs[i%3+1])
 crag(226.4+i*4.6,-84.71+i*1.16,7.31,8.25,6.17-i*.89,.23*math.cos(i),rocks[i%4+1])
end
for _,r in ipairs({{201,-94,10,8,6.08},{201,-102,8,12,7.72},{202,-108,11,7,9.16},{202,-141,10,11,10.09},{203,-148,7,13,10.98},{196,-150,10,10,4.19},{199,-144,9,9,6.9},{199,-128,8,10,7.54},{192,-128,12,9,4.2},{180,-129,12,9,2.6},{189,-128,11,8,5.33}}) do
 crag(r[1],r[2],r[3],r[4],r[5],.19,"696D5F","59833C")
end
for i=0,5 do
 local x=169.14+i*10.1
 crag(x,-53.91+1.23*math.sin(i*.91),9.5,8.77,math.max(.1,math.sin(i*.9+.4)*.55),.27*math.cos(i),"6A6C5A",nil)
end
for i=0,4 do
 local x=179.3+i*11
 crag(x,-37.77,9.5,8.8,math.max(.1,math.cos(i*.9+.4)*.55),.19*math.cos(i),"6A6C5A",nil)
end
-- Warm and cool masses flank the path, without copying any historic crystal or prop.
for i,t in ipairs({{113.41,-77.15,7.1,10.04,3.5,1.55,"fall"},{114.52,-86.59,6.53,9.82,4.4,1.08,"sun"},{138.78,-90.2,9.2,9.3,3.85,1.48,"sun"},{143.2,-81.4,9.6,10.4,2.89,1.32,"ash"},{140.15,-76.16,8.51,7.83,1.96,.77,"fall"},{170.7,-112.2,10.8,9.78,3.31,1.18,"ash"},{166.48,-91.67,8.67,7.4,2.76,.87,"fall"},{203.22,-65.47,10.02,14.22,5.17,1.26,"pine"},{203.7,-75.5,11.18,11.21,6.2,1.11,"sun"},{204,-86.9,10.21,9.96,4.54,.97,"ash"}}) do
 local x,z,w,d,h,s,k=table.unpack(t)
 crag(x,z,w,d,h,.06*math.cos(i*2.1),rocks[i%4+1],turfs[i%3+1])
 tree(shore,x,h,z,s,k,.67*i)
end
-- A single ground-level record of the guide in the saved place, no debug scripts.
root02:SetAttribute("GeometryRevision","Cutwater 02.1")
root02:SetAttribute("ObservedHistoricalFeatures","Broad dark square-post crossing over blue water; red and gold masses (2017 linked footage)")
root02:SetAttribute("OriginalAdditions","Viaduct, pale lower apron, maple stands, Dye House, return loop, headrace, benches and shoreline")
root02:SetAttribute("HistoricalMapClaim",false)
root02:SetAttribute("CloudDependencies",0)
root02:SetAttribute("AuthoredPartCount",count)
-- Preflight the new floors through the actual engine before permitting the two
-- original rail openings to change. Never execute external code or old scripts.
root02.Parent=W
local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={root02};rp.RespectCanCollide=true;rp.IgnoreWater=true
local dry=0
local function check(x,z,y)
 local hit=W:Raycast(V(x,y+1.7,z),-Y*3,rp)
 if not hit or hit.Normal.Y<.9 or math.abs(hit.Position.Y-y)>.15 then
  root02:Destroy()
  error(("No dry floor at %.2f / %.2f; original guards unchanged"):format(x,z))
 end
 dry+=1
end
for _,dx in ipairs({-4.45,-2,0,2,4.45}) do
 for _,dist in ipairs({0,.15,.50,1.25,2.60}) do
  check(125+dx,-56-dist,.84+(.24+dist)*3.16/22.24)
  check(164+dist,-44.5+dx,.86)
 end
end
for _,p in ipairs(parked) do
 p:SetAttribute("ReplacedByCutwater",true)
 p.Transparency=1;p.CanCollide=false;p.CanQuery=false;p.CastShadow=false
end
for _,m in ipairs(relocate) do
 m[1]:SetAttribute("Build01Pose",m[1].CFrame)
 m[1].CFrame=m[2]
end
root02:SetAttribute("PortalSamples",dry)
return {dry=dry,parts=count,solid=solidCount,oldRelocations=#relocate,oldParked=#parked}

