-- Signal Pier · Lantern Steps. Authoring pass for the local Build 02 branch only.
-- Detached until all geometry exists. Replacements park only the named 10 stud gate.
assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Local Edit branch only")
local W=workspace
local P=W:FindFirstChild("Signal Pier | Separate Environment Art Test")
local E=W:FindFirstChild("CC Expansion")
assert(P and E and E:GetAttribute("EastPortalsOpen") and P:GetAttribute("PerimeterReviewV1"),"Missing surveyed east loop")
local shore=assert(E:FindFirstChild("North shoulder west closed collision plane",true),"Missing east promenade").Parent
local old=W:FindFirstChild("CCWorld02Signal")
assert(not old or old:GetAttribute("SignalAuthor")=="LanternSteps02","Unowned build object")
local gate={}
for _,v in ipairs(shore:GetChildren()) do
 if v:IsA("BasePart") and v.Name:sub(1,19)=="North shoulder west" then
  local x=v.Position.X
  if (v.Size.X>13 or (x>41 and x<51)) and math.abs(v.Position.Z+28.13)<.05 then
   assert(v.Size.X<14.46 or v.Size.Z<.3,"Unexpected east pier gate dimensions")
   table.insert(gate,v)
  end
 end
end
assert(#gate==7,"Expected 2 handrails, 1 safety sheet, 2 posts and their caps")
local V,C,R,H=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local pi=math.pi
local m=Enum.Material
local brick,metal,grass,wood,stone,slate,paint,cloth=m.Brick,m.Metal,m.Grass,m.Wood,m.Concrete,m.Slate,m.SmoothPlastic,m.Fabric
local oak,bark,walnut="98623D","4F3428","714734"
local red,oxide,ink,cream,brass,blue,green,water="B6442A","973426","183441","F2D69E","DB9B3D","25548E","155347","268EAE"
local cloud,plum,leaf,fir,shade="F9E9C5","5C3546","5A974B","33714B","254F3C"
local Q=Instance.new("Folder");Q.Name="CCWorld02Signal";Q:SetAttribute("SignalAuthor","LanternSteps02")
local n,nc=0,0
local function group(tag)
 local a=Instance.new("Model");a.Name=tag;a.Parent=Q;return a
end
local function p(g,name,at,s,col,mat,solid,kind)
 local a=Instance.new(kind or "Part");a.Name=name
 a.Anchored=true;a.Size=s;a.CFrame=at
 a.Color=H(col);a.Material=mat or paint
 a.CanCollide=solid==true;a.CanQuery=solid==true;a.CanTouch=false
 a.CastShadow=math.max(s.X,s.Y,s.Z)>1.9 and s.X*s.Y*s.Z>.8
 a.TopSurface=Enum.SurfaceType.Smooth;a.BottomSurface=Enum.SurfaceType.Smooth
 a.Parent=g;n+=1;if a.CanCollide then nc+=1 end;return a
end
local function B(g,name,x,y,z,w,h,d,col,mat,solid)
 return p(g,name,C(x,y,z),V(w,h,d),col,mat,solid)
end
local function floor(g,name,x1,x2,z1,z2,y,h,col,mat,solid)
 return B(g,name,(x1+x2)/2,y-h/2,(z1+z2)/2,x2-x1,h,z2-z1,col,mat,solid)
end
local function span(g,name,a,b,w,h,col,mat,solid)
 return p(g,name,CFrame.lookAt((a+b)*.5,b),V(w,h,(b-a).Magnitude+.018),col,mat,solid)
end
local function path(g,name,a,b,w,h,col,mat,solid)
 return p(g,name,CFrame.lookAt((a+b)*.5,b)*C(0,-h/2,0),V(w,h,(b-a).Magnitude+.06),col,mat,solid)
end
local function disc(g,name,x,y,z,d,h,col,mat,solid)
 local v=p(g,name,C(x,y,z)*R(0,0,pi/2),V(h,d,d),col,mat,solid)
 v.Shape=Enum.PartType.Cylinder;return v
end
local function ball(g,name,x,y,z,w,h,d,col,mat)
 local v=B(g,name,x,y,z,w,h,d,col,mat)
 v.Shape=Enum.PartType.Ball;return v
end
local function text(g,name,at,w,h,words,col,letter)
 local a=p(g,name,at,V(w,h,.16),col,wood)
 local f=Instance.new("SurfaceGui");f.Face=Enum.NormalId.Front;f.LightInfluence=.12;f.PixelsPerStud=43;f.MaxDistance=88
 f.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;f.Parent=a
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Position=UDim2.fromScale(.045,.06);l.Size=UDim2.fromScale(.91,.88)
 l.Font=Enum.Font.GothamBold;l.TextScaled=true;l.Text=words;l.TextColor3=H(letter or cloud);l.Parent=f
 return a
end
local function guard(g,a,b,h)
 local t=span(g,"Edge guard",a+V(0,6.55,0),b+V(0,6.55,0),.29,h or 15,ink,paint,true)
 t.Transparency=1;t.CastShadow=false
end
-- Collision strips remain continuous; art posts deliberately have a different cadence.
local function rail(g,a,b,heavy)
 local top=heavy and 2.38 or 2.07
 guard(g,a,b)
 for _,h in ipairs({.88,top}) do
  span(g,"Tenoned timber",a+V(0,h,0),b+V(0,h,0),heavy and .39 or .26,heavy and .31 or .22,heavy and walnut or oak,wood)
 end
 local count=math.ceil((b-a).Magnitude/(heavy and 5.45 or 7.5))
 for i=0,count do
  local q=a:Lerp(b,i/count)
  local d=heavy and .77 or .52
  p(g,"Square post",C(q+V(0,(top-.25)/2,0)),V(d,top+.85,d),heavy and bark or walnut,wood)
  p(g,"Rain cap",C(q+V(0,top+.36,0)),V(d+.09,.18,d+.09),heavy and oak or cream,heavy and wood or stone)
 end
end
local function angler(g,x,y,z)
 B(g,"Lower shoe",x,y+.38,z,.49,.76,.49,ink,metal)
 B(g,"Lamp standard",x,y+2.75,z,.22,5,.22,ink,metal)
 B(g,"Lamp foot",x,y+5.09,z,.85,.21,.85,brass,metal)
 B(g,"Lamp amber lens",x,y+5.66,z,.71,1.03,.71,"FFD586",paint)
 B(g,"Lantern crown",x,y+6.24,z,1.06,.18,1.06,ink,metal)
 B(g,"Rain cap",x,y+6.45,z,.71,.28,.71,green,metal)
end
local function tree(g,x,y,z,k)
 local color=({"388346","3D7745","347453","397F49"})[math.floor(math.abs(x+z))%4+1]
 B(g,"Greenheart trunk",x,y+2.48*k,z,.79*k,5.0*k,.79*k,"634631",wood,true)
 ball(g,"Clipped crown",x,y+5.46*k,z,4.68*k,4.49*k,4.21*k,color)
 ball(g,"Offset leaf mass",x-1.22*k,y+6.79*k,z+.64*k,3.11*k,3.5*k,3.21*k,leaf)
 ball(g,"Back branch",x+1.49*k,y+5.43*k,z-.76*k,3.33*k,3.13*k,3.40*k,fir)
end
local function boxwood(g,x,y,z,k)
 for i=0,2 do
  p(g,"Clipped boxwood",C(x+(i-1)*.92*k,y+(.53+.19*(i%2))*k,z+(i%2)*.32)*R(0,.12*(i-1),0),V(1.22*k,(1.15+.32*(i%2))*k,1.45*k),i%2==0 and fir or leaf,grass)
 end
end
local function seat(g,x,y,z,a)
 local f=C(x,y,z)*R(0,a,0)
 for _,i in ipairs({-1.78,1.78}) do
  p(g,"Bench trestle",f*C(i,.56,0),V(.34,1.12,1.29),ink,metal,true)
  p(g,"Seat back iron",f*C(i,.97,.59),V(.24,2.13,.24),ink,metal)
 end
 local s=p(g,"Lookout seat",f*C(0,1.14,0),V(4.78,.25,1.51),oak,wood,true,"Seat")
 s.CanTouch=true
 p(g,"Back board",f*C(0,1.94,.72),V(4.83,.62,.18),oak,wood)
end

-- A. North table and 2017/19-informed open timber approach.
local neck=group("01 | Beacon Lane · dry approach")
local plaza=group("02 | Collector Square · paving and trade clock")
local hall=group("03 | Three Arches · accessory gallery")
local market=group("04 | The Canvas Row")
local crossing=group("05 | Tidecut · double-height crossing")
local bank=group("06 | The Lamp Steps · stepped gardens")
local tavern=group("07 | Blue Heron · open sail loft")
local falls=group("08 | Glass Fall · grotto and lookout")
local FY=3.1
local function face(x,y,z) return C(x,y,z)*R(0,pi,0) end
local function join(g,a,b,w)
 path(g,"Continuous dry bridge",a,b,w,.72,bark,wood,true)
 local right=CFrame.lookAt(a,b).RightVector
 local ct=math.ceil((b-a).Magnitude/1.59)
 for j=1,ct do
  local h=V(0,.041,0)
  path(g,"Sawn deck",a:Lerp(b,(j-1)/ct)+h,a:Lerp(b,(j-.02)/ct)+h,w,.088,({"975A36","A4613B","995335","9B5D37"})[1+j%4],wood)
 end
 for _,sign in ipairs({-1,1}) do
  local off=right*((w/2-.26)*sign)
  rail(g,a+off,b+off,true)
  span(g,"Under stringer",a+off-V(0,.74,0),b+off-V(0,.74,0),.59,.64,bark,wood)
  for _,s in ipairs({.18,.82}) do
   local q=a:Lerp(b,s)+off
   B(g,"Trestle pile",q.X,(q.Y-2.16)/2,q.Z,.88,q.Y+2.12,.91,walnut,wood)
   span(g,"Braced timber",q-V(0,1.6,0),q+(b-a).Unit*((s<.5 and 1 or -1)*1.88)-V(0,.66,0),.45,.37,bark,wood)
  end
 end
end
-- Ten-stud gate landing is dry *before* the new rails take over.
floor(neck,"Dry entry",40.8,51.2,-32.4,-27.72,.8,.51,walnut,wood,true)
for _,x in ipairs({41.06,50.94}) do rail(neck,V(x,.8,-28.13),V(x,.8,-32.4),false) end
for _,a in ipairs({{38.65,41.06},{50.94,53}}) do
 rail(neck,V(a[1],.8,-28.13),V(a[2],.8,-28.13),false)
end
join(neck,V(46,.8,-32.4),V(46,FY,-54.1),10.4)
text(neck,"Market finger",face(41.26,4.74,-32.9),6.65,1.1,"COLLECTOR SQUARE",green)
B(neck,"Raised finger staff",41.07,2.92,-32.99,.29,3.71,.31,walnut,wood)
-- Larger south-facing waterfront plaza. Edge is deliberately staggered and braced.
floor(plaza,"Deep harbor masonry",-7,51.2,-96,-54,FY-.53,5.7,"765646",brick,true)
floor(plaza,"Warm concrete apron",-7,51.2,-96,-54,FY,.61,"978777",stone,true)
for i=0,7 do
 local u=-6.62+i*6.7
 B(plaza,"Weathered harbour buttress",u,.32,-53.83,1.04,5.33,1.12,walnut,wood)
 B(plaza,"Stone tie",u,2.45,-53.78,1.24,.39,1.24,cream,stone)
end
-- Subtle two-tone plaza paving under the hoof of the clock.
for i=0,9 do for j=0,5 do
 local color=(i+j)%2==0 and "B99E7C" or "C8B18C"
 B(plaza,"Limestone square",-3.36+i*5.65,FY+.015,-56.8-j*4.48,5.616,.044,4.448,color,stone)
end end
for _,z in ipairs({-64.32,-78.01}) do B(plaza,"Dark paver course",21.91,FY+.048,z,56.27,.033,.42,"705749",brick) end
for _,v in ipairs({{-6.8,-54.25,41.06,-54.25},{50.94,-54.25,50.94,-95.8},{50.94,-95.8,-6.8,-95.8},{-6.8,-95.8,-6.8,-78.25},{-6.8,-67.75,-6.8,-54.25}}) do
 rail(plaza,V(v[1],FY,v[2]),V(v[3],FY,v[4]),false)
end
-- A sculptural clock at the edge of the square, not in the passage. Four enamel faces with stylized hands.
do
 local x,z=20,-64
 disc(plaza,"Basalt dial step",x,FY+.11,z,6.1,.22,"675245",slate,true)
 disc(plaza,"Round brass plinth",x,FY+.46,z,4.8,.55,brass,metal,true)
 disc(plaza,"Stone base",x,FY+.98,z,3.4,.58,cream,stone,true)
 B(plaza,"Clock shaft",x,FY+4.09,z,1.6,5.86,1.6,green,metal,true)
 for _,y in ipairs({1.46,2.04,6.20,6.89}) do B(plaza,"Collar",x,FY+y,z,2.04,.24,2.04,brass,metal) end
 B(plaza,"Four-face clock",x,FY+8.42,z,3.42,3.39,3.42,green,metal,true)
 for i=0,3 do
  local f=C(x,FY+8.39,z)*R(0,i*pi/2,0)*C(0,0,1.72)
  for _,q in ipairs({{.055,3.14,brass},{.114,2.76,cloud}}) do
   local t=p(plaza,"Dial",f*C(0,0,q[1])*R(0,pi/2,0),V(.11,q[2],q[2]),q[3],paint)
   t.Shape=Enum.PartType.Cylinder
  end
  for _,a in ipairs({-.98,.97}) do local r=a<0 and .38 or .53;p(plaza,"Clock hand",f*R(0,0,a)*C(0,r,.208),V(.119,r*2,.06),ink,metal) end
  for j=0,3 do p(plaza,"Quarter mark",f*R(0,0,j*pi/2)*C(0,1.142,.20),V(.117,.27,.07),ink,metal) end
 end
 B(plaza,"Clock gutter",x,FY+10.22,z,4.02,.25,4.02,brass,metal)
 B(plaza,"Copper cap",x,FY+10.66,z,3.57,.69,3.57,green,metal)
 B(plaza,"Copper cap",x,FY+11.17,z,2.52,.36,2.52,green,metal)
 ball(plaza,"Finial",x,FY+11.69,z,.82,.89,.82,brass,metal)
end

-- B. An exchange built around real through-arches. Reading order on approach:
-- public clock, three open cream arches, hanging sign, exhibit silhouettes.
do
 local front,back=-79.3,-94.3
 floor(hall,"Inlaid floor",17.9,49.87,back-1,front+.88,FY+.073,.18,"AD8050",wood,true)
 for i=0,9 do B(hall,"Floor seam",19.47+3.09*i,FY+.114,-86.9,.036,.035,16,bark,wood) end
 B(hall,"Gallery back",33.95,FY+5.34,back,31.67,10.68,.65,oxide,brick,true)
 B(hall,"East gallery wall",49.39,FY+5.34,-86.78,.82,10.68,15.54,red,brick,true)
 -- The west bay remains open: a second exit and a framed view through to the sunset.
 local function pier(x,z)
  B(hall,"Arcade brick pier",x,FY+4.74,z,1.52,9.48,1.7,red,brick,true)
  for _,q in ipairs({{.56,1.04},{5.47,.52},{9.16,.41}}) do
   B(hall,"Projected impost",x,FY+q[1],z,1.91,q[2],1.98,cream,stone)
  end
 end
 for _,x in ipairs({18.9,29,39.1,49.2}) do pier(x,front) end
 pier(18.9,back)
 for _,x in ipairs({23.95,34.05,44.15}) do
  for i=0,12 do
   local a=(i+.5)*pi/13
   local at=C(x,FY+5.65,front)*R(0,0,a)
   p(hall,"Hand-set limestone arch",at*C(4.62,0,.15),V(i==6 and 1.18 or .85,1.19,1.93),i==6 and cloud or cream,stone)
   local reach=math.max(0,10.77-5.65-4.51*math.sin(a))
   if reach>.12 then B(hall,"Arcade spandrel",x+4.5*math.cos(a),FY+10.77-reach*.5,front-.11,math.max(.46,1.24*math.sin(a)),reach,1.2,red,brick) end
  end
 end
 B(hall,"Sandstone fascia",34.0,FY+10.74,-86.85,33.67,.53,17.68,cream,stone,true)
 B(hall,"Broad hipped eave",34.0,FY+11.17,-86.85,34.1,.43,18.12,green,metal,true)
 for _,z in ipairs({-78.21,-95.5}) do
  local start=V(34,FY+11.28,z)
  local stop=V(34,FY+13.89,-86.85)
  span(hall,"Folded enamel roof",start,stop,33.6,.34,"226552",metal,true)
  for i=-5,5 do
   local d=V(3.19*i,.18,0);span(hall,"Standing seam",start+d,stop+d,.123,.115,green,metal)
  end
 end
 B(hall,"Storm ridge",34,FY+13.98,-86.85,33.9,.37,.64,green,metal)
 for _,x in ipairs({17.34,50.61}) do
  for i=0,4 do
   B(hall,"Stepped end course",x,FY+11.47+i*.49,-86.85,.41,.53,16.27-i*3.2,green,wood)
  end
 end
 for j=0,10 do B(hall,"Corbel",19+j*3,FY+10.28,-78.68,.52,.54,1.6,cream,stone) end
 for _,x in ipairs({21.7,29.4,37.1,44.8}) do
  B(hall,"Inset blue wall lining",x,FY+4.64,-93.94,6.78,7.46,.21,ink,wood)
  B(hall,"Lantern cord",x,FY+9.21,-89.7,.11,2.78,.11,ink,metal)
  B(hall,"Lamp amber lens",x,FY+7.54,-89.7,.94,.98,.94,"FFCF76",paint)
  B(hall,"Pendant shade",x,FY+8.05,-89.7,1.38,.25,1.38,brass,metal)
  B(hall,"Exhibit cabinet",x,FY+1.38,-92.27,5.42,2.77,2.67,green,wood,true)
  B(hall,"Vellum mat",x,FY+2.88,-92.27,5.58,.21,2.81,cream,wood)
  B(hall,"Foot molding",x,FY+.26,-92.27,5.66,.35,2.85,bark,wood)
 end
 local function hat(x,col,band)
  disc(hall,"Brim",x,FY+3.13,-92.24,2.68,.21,col,paint)
  disc(hall,"Crown",x,FY+3.93,-92.24,1.94,1.52,col,cloth)
  disc(hall,"Ribbon",x,FY+3.48,-92.24,1.99,.31,band,cloth)
  B(hall,"Ribbon buckle",x,FY+3.48,-91.24,.41,.23,.11,brass,metal)
 end
 hat(21.7,"242334",red)
 local x=29.4
 disc(hall,"Braid",x,FY+3.24,-92.29,2.16,.45,blue,cloth)
 ball(hall,"Pilot cap",x,FY+3.92,-92.29,2.45,1.12,2.18,blue,cloth)
 B(hall,"Cap peak",x,FY+3.24,-91.23,1.94,.13,.91,ink,paint)
 B(hall,"Badge",x,FY+3.79,-91.2,.5,.37,.17,brass,metal)
 for j=-1,1,2 do
  local f=C(37.1+j*.73,FY+3.78,-92.02)*R(0,pi/2,0)
  for _,a in ipairs({{0,1.42,brass},{-.12,1.1,ink},{-.26,.89,"6EABBE"}}) do
   local t=p(hall,"Porthole goggles",f*C(a[1],0,0),V(.54,a[2],a[2]),a[3],paint)
   t.Shape=Enum.PartType.Cylinder
  end
 end
 span(hall,"Strap",V(35.65,FY+3.79,-92.38),V(38.55,FY+3.79,-92.38),.41,.39,walnut,wood)
 B(hall,"Cobalt sample chest",44.8,FY+3.9,-92.27,2.95,1.74,1.97,blue,paint)
 B(hall,"Lid",44.8,FY+4.81,-92.27,3.07,.37,2.05,"366AC6",paint)
 for _,i in ipairs({-1,1}) do B(hall,"Brass fastening",44.8+i*.98,FY+4.47,-91.22,.3,.92,.14,brass,metal) end
 span(hall,"Crate brace",V(43.56,FY+3.2,-91.21),V(46.04,FY+4.49,-91.21),.17,.36,oak,wood)
 text(hall,"Collector sign",face(34.05,FY+11.31,-77.67),14.09,1.71,"THREE ARCHES",green)
 for _,x2 in ipairs({24,44}) do B(hall,"Frieze",x2,FY+11.29,-77.76,4.68,.21,.22,brass,metal) end
end

-- C. Two differently occupied stalls; striped cloth echoes the later shoreline courts.
do
 local function booth(x,z,col,goods)
  for _,i in ipairs({-1,1}) do
   B(market,"Canopy spindle",x+4.28*i,FY+3.65,z,.27,7.29,.28,bark,wood,true)
   span(market,"Awning bracket",V(x+i*4.28,FY+4.45,z),V(x+i*4.28,FY+6.2,z-2.7),.21,.20,walnut,wood)
  end
  B(market,"Rolled batten",x,FY+7.29,z,9.83,.28,.33,walnut,wood)
  for i=-4,4 do
   local u=x+i*1.11
   local c=i%2==0 and col or cloud
   span(market,"Canvas",V(u,FY+7.18,z+.36),V(u,FY+6.14,z-3.06),1.115,.16,c,cloth)
   B(market,"Turned hem",u,FY+5.91,z-3.04,1.113,.53,.12,c,cloth)
  end
  B(market,"Trading stand",x,FY+1.46,z-1.37,8.11,2.92,2.28,col,wood,true)
  B(market,"Counter",x,FY+2.94,z-1.37,8.59,.21,2.58,oak,wood)
  for k=-1,1 do
   if goods then
    B(market,"Painted case",x+k*2.41,FY+3.56,z-1.4,1.95,1.02,1.18,({blue,oxide,green})[k+2],wood)
    B(market,"Glinting latch",x+k*2.41,FY+3.67,z-2.01,.31,.57,.12,brass,metal)
    B(market,"Document case lid",x+k*2.41,FY+4.07,z-1.4,2.07,.2,1.29,walnut,wood)
   else
    disc(market,"Millinery",x+k*2.49,FY+3.18,z-1.41,1.91,.17,bark,cloth)
    ball(market,"Felt dome",x+2.49*k,FY+3.42,z-1.41,1.54,1.14,1.43,({red,cream,plum})[k+2],cloth)
   end
  end
 end
 booth(1.12,-56.76,oxide,true);booth(11.64,-56.87,green,false)
 -- Wind-deflected line of signal flags, high enough to clear heads.
 for _,x in ipairs({-3.1,16.0}) do B(market,"Flagstaff",x,FY+5.49,-56.77,.26,10.99,.28,walnut,wood) end
 for i=0,10 do
  local a,b=i/11,(i+1)/11
  local function sail(t) return V(-3.1+19.1*t,FY+10.8-math.sin(pi*t)*1.12,-56.77) end
  span(market,"Braided cable",sail(a),sail(b),.082,.086,walnut,wood)
  local t=sail((a+b)/2)-V(0,.65,0)
  p(market,"Burgee",C(t)*R(.12,.24,.02*i-.09),V(.88,1.28,.08),({oxide,cloud,blue,brass})[i%4+1],cloth)
 end
 -- One deep shade group, not a field of identical tables.
 local x,z=5,-87.2
 disc(market,"Parasol base",x,FY+.21,z,1.49,.42,walnut,wood,true)
 B(market,"Parasol staff",x,FY+4.45,z,.24,8.86,.24,walnut,wood,true)
 disc(market,"Tea table",x,FY+1.97,z,4.12,.23,oak,wood,true)
 for j=0,11 do
  local a=j*pi/6;local e=V(math.cos(a),0,math.sin(a));local apex=V(x,FY+8.71,z)
  span(market,"Upper parasol gore",apex,apex+e*2.35-V(0,.69,0),1.23,.16,j%2==0 and red or cream,cloth)
  span(market,"Lower parasol gore",apex+e*2.35-V(0,.69,0),apex+e*4.47-V(0,1.63,0),2.33,.16,j%2==0 and red or cream,cloth)
 end
 seat(market,5,FY,-83.88,0);seat(market,5,FY,-90.61,pi)
 for _,q in ipairs({{-3,-90,1.59},{12,-91,1.24},{29,-57.54,1.31},{34.8,-56.55,.79}}) do tree(market,q[1],FY,q[2],q[3]) end
 for _,q in ipairs({{-4,-86},{12,-88},{27,-58.27},{31,-57.61},{34.56,-58.11}}) do boxwood(market,q[1],FY,q[2],1.12) end
 seat(market,31,FY,-60.47,0)
end
-- Timbers and exposed water, rising into a sightline to a second shore.
join(crossing,V(-6.73,FY,-73),V(-18,4.91,-73),11.02)
join(crossing,V(-18,4.91,-73),V(-29.22,FY,-73),11.02)
for _,x in ipairs({-14.82,-21.18}) do
 for _,z in ipairs({-77.83,-68.17}) do B(crossing,"Paired abutment",x,1.03,z,1.18,5.88,1.18,bark,wood) end
end
-- Lower apron seen beneath the high walk. Scenic only, not a second registerable dock.
floor(crossing,"Net ledge below bridge",-28.91,-21.43,-90.41,-81.11,.52,.82,walnut,wood)
for _,x in ipairs({-27.86,-22.41}) do
 for _,z in ipairs({-89.94,-81.83}) do B(crossing,"Punt mooring pile",x,.01,z,.71,4.25,.74,bark,wood) end
end
B(crossing,"Piled lobster pot",-25,1.22,-85.14,2.18,1.45,1.85,oak,wood)
B(crossing,"Trap strap",-25,1.22,-85.14,.27,1.53,1.98,ink,metal)

-- D. Lamp Steps. Reuse saved mountain backdrop rather than grading or moving it.
floor(bank,"Headland floor",-89,-29,-95.6,-57.2,FY-.31,5.28,"685849",slate,true)
floor(bank,"Grass cap",-89,-29,-95.6,-57.2,FY,.53,"4A8744",grass,true)
floor(bank,"Lamp Steps high street",-61,-29,-77.25,-68.75,FY+.048,.11,"BD9F70",stone)
floor(bank,"Way to beacon",-51,-42,-69.12,-58.09,FY+.062,.16,"B2906F",stone)
floor(bank,"Tidal landing",-55,-38,-62.41,-57.31,FY+.074,.15,oak,wood)
floor(bank,"Spillway path",-52,-43,-85.53,-76.45,FY+.054,.18,"BDA271",stone)
for _,v in ipairs({{-29.22,-67.75,-29.22,-57.48},{-29.22,-57.48,-88.7,-57.48},{-88.7,-57.48,-88.7,-95.27},{-88.7,-95.27,-29.22,-95.27},{-29.22,-95.27,-29.22,-78.25}}) do
 rail(bank,V(v[1],FY,v[2]),V(v[3],FY,v[4]),false)
end
-- Irregular basalt break shelves lean around the island; paired caps descend to beach.
for i=0,10 do
 local x=-86+i*5.18;local d=math.sin(i*1.7)
 if i<6 or i>8 then
  local f=C(x,-.33,-56.42+1.29*d)*R(0,.31*d,0)
  p(bank,"Broken boulder",f,V(7.68,4.4+d,5.39),"596467",slate)
  p(bank,"Tide ledge",f*C(0,2.25+d*.5,-.19),V(6.9,.71,4.58),i%3==0 and "41743E" or "57873C",grass)
  p(bank,"Battered toe",f*C(.53,-.14,2.45)*R(0,pi,0),V(5.91,3.58,6.04),"687075",slate,false,"WedgePart")
 end
end
for i=0,6 do
 local z=-92+i*4.96
 local f=C(-88.7+math.cos(i*1.45)*1.6,.28,z)*R(0,-.91+.5*math.cos(i),0)
 p(bank,"West shelf",f,V(8.29,3.87+math.sin(i),8.72),"535C5B",slate)
 p(bank,"West turf",f*C(0,2.00+math.sin(i)*.5,0),V(7.69,.54,8.29),fir,grass)
end
for _,q in ipairs({{-34,-62,1.18},{-58.50,-58.95,.92},{-54.1,-64.2,1.38},{-36,-89,1.67},{-32,-92,1.20},{-57,-83.1,1.39},{-76.4,-61.5,1.45},{-68.3,-61.1,.90},{-32,-81.18,.89},{-86,-59.42,1.14}}) do
 tree(bank,q[1],FY,q[2],q[3])
end
for _,q in ipairs({{-35.2,-59.72},{-37.2,-60.15},{-57,-60.89},{-55.3,-62.84},{-33,-92},{-36,-90.8},{-74,-62.3},{-62.46,-61.31},{-33,-79.61},{-58,-84.24}}) do
 boxwood(bank,q[1],FY,q[2],.91+math.abs(math.sin(q[1]))*.34)
end
seat(bank,-51.69,FY,-63.73,pi-.34)
seat(bank,-40.58,FY,-63.13,pi+.43)
-- The visitor stand is deliberately off axis so the lighthouse lens is framed between trees.
text(bank,"Light plaque",C(-53.31,FY+1.91,-59.18),4.52,.72,"WEST LIGHT",ink)
B(bank,"Cast iron plaque post",-53.31,FY+.91,-59.11,.25,1.86,.25,ink,metal)

-- E. The Blue Heron. Real roof, open trusses and broad east gable. Inside: a
-- loft bench, half-hull and a pegged sail loft table, not another shop panel.
do
 local x,z=-67,-73
 floor(tavern,"Sail loft floor",-75.2,-59,-81.51,-64.49,FY+.128,.38,oak,wood,true)
 B(tavern,"Clapboard west wall",-74.68,FY+4.69,z,.47,9.28,16.15,blue,wood,true)
 for _,sign in ipairs({-1,1}) do
  local u=z+sign*7.93
  B(tavern,"Wainscot",x,FY+1.5,u,15.72,2.92,.51,blue,wood,true)
  B(tavern,"Rain sill",x,FY+2.95,u,15.93,.28,.91,cream,wood)
  B(tavern,"Transom board",x,FY+8.33,u,15.83,1.89,.52,blue,wood,true)
  for _,a in ipairs({-74.56,-69.55,-64.33,-59.46}) do
   B(tavern,"Mast timber",a,FY+4.66,u,.61,9.09,.64,bark,wood,true)
   B(tavern,"Copper footing",a,FY+.56,u,.73,1.12,.8,green,metal)
   B(tavern,"Oak tenon",a,FY+7.41,u,.8,.39,.78,oak,wood)
  end
  for i=0,2 do
   local xx=-72.16+5.1*i
   B(tavern,"Window stay",xx,FY+5.2,u,.16,4.61,.2,cream,wood)
   B(tavern,"Painted rail",xx,FY+5.83,u,5.13,.16,.2,cream,wood)
   local pane=B(tavern,"Loft window",xx,FY+5.24,u,4.76,4.42,.1,"8DB8C3",paint,true)
   pane.Transparency=.76;pane.CastShadow=false
  end
  local a=V(x,FY+8.32,z+sign*9.66);local b=V(x,FY+13.72,z)
  span(tavern,"Pitch roof",a,b,18.3,.39,oxide,metal,true)
  for i=0,10 do
   local v=V(8.88-i*1.77,.23,0)
   span(tavern,"Folded red enamel seam",a+v,b+v,.24,.22,red,metal)
  end
  for _,xx in ipairs({-75.93,-67,-58.08}) do
   local v=V(xx-x,-.25,0)
   span(tavern,"Exposed timber rafter",a+v,b+v,.43,.56,cream,wood)
  end
  span(tavern,"Portal knee brace",V(-59.5,FY+6.04,u),V(-59.5,FY+8.86,u-2.44*sign),.42,.43,oak,wood)
 end
 B(tavern,"Ridge tile",x,FY+13.88,z,18.59,.51,.58,red,metal)
 for i=0,6 do
  for _,xx in ipairs({-74.67,-59.46}) do B(tavern,"Stepped shiplap",xx,FY+9.12+.62*i,z,.45,.64,15.87-2.21*i,i%2==1 and "244E7F" or blue,wood) end
 end
 B(tavern,"Gable lintel",-59.4,FY+8.64,z,.83,.63,16.53,cream,wood,true)
 text(tavern,"Loft sign",C(-59,FY+9.56,z)*R(0,-pi/2,0),8.93,1.62,"BLUE HERON",ink)
 B(tavern,"Hanging line",-66,FY+8.71,z,.09,3.43,.09,ink,metal)
 B(tavern,"Lamp amber lens",-66,FY+6.99,z,1.03,.88,1.03,"FBD284",paint)
 B(tavern,"Caged oil lamp",-66,FY+7.53,z,1.42,.21,1.42,ink,metal)
 B(tavern,"Loft worktop",-67,FY+2.92,-78.1,8.75,.32,2.92,walnut,wood,true)
 for _,xx in ipairs({-70.68,-63.31}) do B(tavern,"Trestle",xx,FY+1.49,-78.1,.37,2.79,2.57,oak,wood,true) end
 B(tavern,"Old chalk plan",-67,FY+3.1,-78.1,3.86,.06,2.15,cream,paint)
 for i=0,2 do
  local roll=B(tavern,"Sailcloth tube",-63.97,FY+3.37,-78.92+i*.74,1.92,.57,.57,i==1 and red or cloud,cloth)
  roll.Shape=Enum.PartType.Cylinder
 end
 -- Pinned half-hull, visible in silhouette from the entrance.
 B(tavern,"Marine blue backing",-74.39,FY+4.56,z,.25,5.83,10.37,ink,paint)
 B(tavern,"Half-hull",-74.13,FY+3.11,z,.61,.93,6.52,red,wood)
 B(tavern,"Gunwale",-74.08,FY+3.67,z,.79,.27,8.18,cream,wood)
 B(tavern,"Mast",-74.13,FY+5.31,z-.28,.17,3.46,.16,brass,metal)
 for i=0,5 do
  B(tavern,"Furled jib",-74.11,FY+4.13+i*.45,z+.98-i*.199,.12,.465,2.16-i*.39,cream,cloth)
  B(tavern,"Foresail",-74.11,FY+4.13+i*.39,z-1.56+i*.17,.12,.401,2.09-i*.34,i==1 and brass or cloud,cloth)
 end
 seat(tavern,-65.15,FY+.13,-67.29,0)
 seat(tavern,-70.76,FY+.13,-67.29,-.21)
end

-- F. The upper walk and the low smuggler's recess share the width of one span.
-- The stairs are scenery beside a generous continuous ramp.
do
 local top=10.1
 local a,b=V(-83.37,FY,-63),V(-83.37,top,-87.17)
 path(falls,"Lamp steps ramp",a,b,9.01,.86,oak,wood,true)
 for j=1,14 do
  local c=a:Lerp(b,(j-.60)/14)
  span(falls,"Ramp tread",c-V(4.48,-.061,0),c+V(4.48,.061,0),.053,.15,walnut,wood)
 end
 for _,s in ipairs({-1,1}) do
  local v=V(s*4.33,0,0);rail(falls,a+v,b+v,false)
  for i=1,4 do
   local f=a:Lerp(b,i/4)+v
   B(falls,"Step stringer post",f.X,(f.Y+FY)/2,f.Z,.65,f.Y-FY+.09,.72,walnut,wood)
  end
 end
 floor(falls,"Cliff walk",-88,-54,-95.22,-87,top,.76,walnut,wood,true)
 for i=0,20 do B(falls,"Exposed catwalk plank",-87.17+1.614*i,top+.021,-91.1,1.578,.061,8.19,i%3==0 and "8A5637" or oak,wood) end
 for _,v in ipairs({{-87.71,-87.10,-87.71,-94.98},{-87.71,-94.98,-54.25,-94.98},{-54.25,-94.98,-54.25,-87.23},{-54.25,-87.23,-79.01,-87.23}}) do
  rail(falls,V(v[1],top,v[2]),V(v[3],top,v[4]),false)
 end
 for _,xx in ipairs({-83.24,-72.7,-62,-55.6}) do
  B(falls,"Stringer",xx,top-.76,-91.10,.88,.62,8.73,bark,wood)
  for _,zz in ipairs({-88,-94}) do
   B(falls,"Upper walk pilaster",xx,6.28,zz,.72,6.42,.72,walnut,wood,true)
   span(falls,"Shelf knee",V(xx,6.56,zz),V(xx,9.18,-90.91),.48,.49,oak,wood)
  end
 end
 -- A quiet crate-and-lantern discovery on the low route, no Journal/economy hook.
 B(falls,"Salted trunk",-64.45,4.23,-92.25,4.05,2.31,2.48,blue,wood,true)
 B(falls,"Old lid",-64.45,5.45,-92.25,4.18,.32,2.63,"356DB1",wood,true)
 for _,xx in ipairs({-65.67,-63.22}) do B(falls,"Strap",xx,4.31,-92.25,.38,2.36,2.62,ink,metal) end
 B(falls,"Latch",-64.45,4.91,-90.94,.38,.62,.21,brass,metal)
 B(falls,"Lamp amber lens",-65.48,6.08,-92.23,.62,.83,.63,"FFBB60",paint)
 B(falls,"Smuggler's lamp hood",-65.48,6.62,-92.23,.87,.21,.86,ink,metal)
 text(falls,"Tide mark",face(-64.45,4.02,-90.89),1.56,.36,"NO. 021",ink)
 -- Splash pool with a safe, dry perimeter and sunken turquoise center.
 local x,z=-45.5,-90.23
 disc(falls,"Pool edge",x,FY+.33,z,10.53,.64,"526165",slate,true)
 disc(falls,"Ripple",x,FY+.69,z,9.79,.14,"21899A",paint,true)
 for j=0,12 do
  local u=pi*(j/12)
  local a=C(x+5.1*math.cos(u),FY+.66,z+5.1*math.sin(u))*R(0,-u,0)
  p(falls,"Ripple basin lip",a,V(.63,.59,1.25),j%3==0 and "9CA793" or "818778",stone)
 end
 for j=0,6 do
  local xx=-55.95+j*3.44
  local height=({5.04,8.16,10.49,9.87,10.92,7.31,4.51})[j+1]
  local zz=-95.43+math.sin(j)*.74
  local f=C(xx,FY+height/2,zz)*R(0,(j%3-1)*.145,0)
  p(falls,"Kettle crag",f,V(3.91,height,6.01),j%2==0 and "48575D" or "536561",slate,true)
  p(falls,"Velvet crest",f*C(0,height/2+.14,0),V(4.08,.56,6.32),j%2==0 and leaf or fir,grass)
 end
 for j=0,4 do
  local xx=-48.46+1.37*j
  local topY=FY+({10.27,10.09,10.29,10,10.22})[j+1]
  local q=V(xx,topY,-91.37);local d=V(xx,FY+.73,-89.73+j*.05)
  local c=({"40AFC0","53C6D4","82D1CB","2FA4BF","66BCC6"})[j+1]
  local r=span(falls,"Glass Fall",q,d,1.49,.47,c,paint);r.Transparency=.13;r.CastShadow=false
  span(falls,"Headwater",q,V(xx,topY,-96.21),1.52,.52,c,paint).CastShadow=false
  local t=ball(falls,"Foam curl",d.X,d.Y+.25,d.Z,1.83,.86+math.sin(j)*.29,1.97,"B2E1CD");t.CastShadow=false
 end
 -- Grounded turf arcs fill the gap between promenade and the existing upper shoulder.
 for i=0,8 do
  local xx=-83+i*11.81;local zz=-101.9-2.11*math.cos(i);local h=5.39+1.86*math.sin(i*1.43)
  local f=C(xx,h*.39,zz)*R(0,.085*math.cos(i),0)
  p(falls,"Sea cliff",f,V(13.32,h*1.24,13.28),"667462",slate)
  p(falls,"Green shelf",f*C(0,h*.62+.09,0),V(13.52,.9,13.51),i%2==0 and "4F8C40" or "64A045",grass)
  if i~=3 then tree(falls,xx,h*1.01+.54,zz,.99+(i%4)*.21) end
 end
end
for _,a in ipairs({{49.19,-58.65},{-4.8,-66.5},{-32.8,-67.1},{-77.16,-64.9},{-85.93,-91.2},{-58.42,-92.35}}) do
 angler(bank,a[1],a[1]<-55 and a[2]<-90 and 10.1 or FY,a[2])
end
-- Detach only our own previous revision on reruns. A failed seam check restores it.
Q:SetAttribute("LastRevision","02.1")
Q:SetAttribute("PartCount",n);Q:SetAttribute("CollisionCount",nc)
if old then old.Parent=nil end
Q.Parent=W
local ok,err=pcall(function()
 local test=RaycastParams.new()
 test.FilterType=Enum.RaycastFilterType.Include;test.FilterDescendantsInstances={neck};test.RespectCanCollide=true
 local rays=0
 for _,x in ipairs({42,44,46,48,50}) do
  for _,z in ipairs({-27.91,-28.13,-28.64,-29,-31.87,-32.43,-34.04,-41.8,-47.5,-53.78}) do
   local hit=W:Raycast(V(x,6,z),V(0,-8,0),test)
   local expected=.8+math.clamp((-z-32.4)/21.7,0,1)*2.3
   assert(hit and math.abs(hit.Position.Y-expected)<.082,("Seam dry floor missing at %.2f, %.2f"):format(x,z))
   rays+=1
  end
 end
 Q:SetAttribute("DryApproachRays",rays)
end)
if not ok then Q:Destroy();if old then old.Parent=W end;error(err) end
for _,v in ipairs(gate) do
 v.CanCollide=false;v.CanQuery=false;v.CanTouch=false;v.Transparency=1;v.CastShadow=false
end
if old then old:Destroy() end
return {authored=n,solid=nc,gate=#gate,dry=Q:GetAttribute("DryApproachRays"),edition=Q:GetAttribute("LastRevision")}

