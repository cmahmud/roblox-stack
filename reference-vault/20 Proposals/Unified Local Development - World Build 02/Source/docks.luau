-- Build 02: local Edit-only authoring. New topology is scoped to two explicit guard spans.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning() and game.PlaceId==0 and game.GameId==0,"Local Edit only")
local w=assert(workspace:FindFirstChild("CC Expansion"))
assert(not w:FindFirstChild("TidalLine"),"Install only once in a fresh Build 02 branch")
local host=assert(w:FindFirstChild("Eastern outer edge closed collision plane",true)).Parent
local port=assert(w:FindFirstChild("Crossing perimeter west closed collision plane",true)).Parent
local berth=assert(w:FindFirstChild("RegularBerth"))
local function getSpans(g,prefix)
 local a={}
 for _,p in ipairs(g:GetChildren()) do
  if p:IsA("BasePart") and p.Name:sub(1,#prefix)==prefix then table.insert(a,p) end
 end
 local guards=0
 for _,p in ipairs(a) do if p.Name:find("closed collision plane") then guards+=1 end end
 assert(guards==1,prefix.." geometry changed")
 return a
end
local nearSpan=getSpans(host,"Eastern outer edge")
local farSpan=getSpans(port,"Crossing perimeter west")
local V,C,A,H=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local pi=math.pi
local wood,metal,glass,plain=Enum.Material.Wood,Enum.Material.Metal,Enum.Material.Glass,Enum.Material.SmoothPlastic
local pine,oak,teak,coal,cream,gold,green,red,navy="593627","885032","BB7951","223944","F3E4BB","E9B649","0D635B","B34431","153E55"
local function group(parent,name)
 local g=Instance.new("Model");g.Name=name;g.Parent=parent;return g
end
local run=group(nil,"TidalLine")
local function piece(g,n,cf,size,tint,mat,solid,kind)
 local p=Instance.new(kind or "Part");p.Name=n;p.Anchored=true;p.Material=mat or plain;p.Color=H(tint)
 p.CanCollide=solid==true;p.CanTouch=false;p.CanQuery=solid==true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
 p.Size=size;p.CFrame=cf;p.Parent=g;return p
end
local function invisible(p)p.Transparency=1;p.CastShadow=false;return p end
local function sign(p,label,name)
 for _,face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
  local g=Instance.new("SurfaceGui");g.Face=face;g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
  g.PixelsPerStud=45;g.LightInfluence=.11;g.MaxDistance=70;g.Parent=p
  local t=Instance.new("TextLabel");t.Name=name;t.Size=UDim2.fromScale(.94,.81);t.Position=UDim2.fromScale(.03,.095)
  t.BackgroundTransparency=1;t.TextColor3=H("FFF2CB");t.TextScaled=true;t.Text=label;t.Font=Enum.Font.GothamBold;t.Parent=g
 end
end
local function bar(g,n,a,b,s,y,col,mat,hard)
 return piece(g,n,CFrame.lookAt((a+b)*.5,b),V(s,y,(a-b).Magnitude+.03),col,mat,hard)
end
local function fence(g,x,z,x2,z2,gate)
 local a,b=V(x,0,z),V(x2,0,z2)
 invisible(bar(g,"Dry wharf guard",a+V(0,7.8,0),b+V(0,7.8,0),.23,16,coal,plain,true))
 local count=math.ceil((b-a).Magnitude/5.5)
 for j=0,count do
  local pos=a:Lerp(b,j/count)
  piece(g,"Bollard",C(pos+V(0,1.94,0)),V(.53,2.37,.53),gate and green or pine,wood)
  piece(g,"Weather cap",C(pos+V(0,3.18,0)),V(.65,.13,.65),gate and gold or teak,metal)
 end
 for _,h in ipairs({1.74,2.94}) do bar(g,gate and "Boarding safety rail" or "Guard rail",a+V(0,h,0),b+V(0,h,0),.18,.21,gate and gold or oak,wood) end
end
local function dock(name,x,z,dir,outer,z0,z1,title,home)
 local g=group(run,name)
 local endX=x+dir*outer
 piece(g,"Landing floor",C(x+dir*(outer-.30)*.5,.55,z),V(outer+.30,.50,10.3),oak,wood,true)
 local colors={teak,"A96E48","A26942","BA8056"}
 for i=-4,4 do piece(g,"Deck strip",C(x+dir*(outer+.1)*.5,.807,z+i*1.13),V(outer-.04,.047,1.096),colors[i%4+1],wood) end
 fence(g,x,z0,x,z-5)
 fence(g,x,z+5,x,z1)
 for _,s in ipairs({-1,1}) do
  fence(g,x,z+s*5,endX,z+s*5)
  piece(g,"Tarred pile",C(endX,0,z+4.72*s),V(.72,5.8,.72),pine,wood,true)
  piece(g,"Rub rail",C(x+dir*outer*.5,.02,z+s*4.96),V(outer,.67,.52),coal,wood)
  piece(g,"Signal cap",C(endX,3.47,z+s*4.72),V(.62,.35,.62),cream,metal)
  piece(g,"Brass lens",C(endX,3.85,z+s*4.72),V(.4,.41,.4),gold,Enum.Material.Neon)
 end
 fence(g,endX,z-5,endX,z+5,true)
 -- A low painted gate and retractable brow make the physical boarding location obvious.
 piece(g,"Free gate strip",C(endX-dir*.61,.848,z),V(.52,.033,8.5),gold,metal)
 for _,s in ipairs({-1,1}) do
  piece(g,"Brow roller",C(endX+dir*.18,.39,z+s*1.91),V(.45,.35,.63),coal,metal)
 end
 local brow=piece(g,"Brow",C(endX+dir*.34,.777,z),V(1.05,.16,3.65),oak,wood)
 for _,s in ipairs({-1,1}) do
  piece(g,"Sailing post",C(x+dir*(outer*.47+s*2.3),3.03,z-4.88),V(.22,4.7,.22),coal,metal)
 end
 local tilt=0
 local label=piece(g,"Destination",C(x+dir*outer*.5,5.55,z-4.88),V(5.9,1.02,.21),green,wood)
 sign(label,title,"Legend")
 local phase=piece(g,"Boarding status",C(x+dir*outer*.5,4.44,z-4.88),V(5.9,.98,.22),navy,wood)
 sign(phase,"FREE  /  72 s","Departure")
 piece(g,"Sign cap",C(x+dir*outer*.5,6.15,z-4.88),V(6.18,.17,.59),gold,metal)
 local near=x+dir*2.7
 local function marker(mark,y,offset)
  return invisible(piece(g,mark,CFrame.lookAt(V(near+offset,y,z),V(near+offset-dir*4,y,z)),V(.3,.3,.3),cream,plain))
 end
 if not home then marker("CrossingBerth",2.05,0) end
 marker(home and "PierExit" or "CrossingExit",3.86,0)
end
dock("EastSteps",72,-15,1,5.25,-28.13,24,"CROSSING TIMBERS",true)
dock("TrestleSteps",118,-21,-1,6.83,-56,-12.24,"SIGNAL PIER",false)

-- Original double-ended inshore ferry. Two splayed bows, open aft galleries, split
-- passenger benches and glazed half-width helm leave camera and rides unobstructed.
local ferry=group(run,"Greenfinch")
local cf=C(83.2,0,-15)
local function hull(n,x,y,z,s,col,m,r,k)
 return piece(ferry,n,cf*C(x,y,z)*(r or C()),s,col,m,false,k)
end
local root=invisible(hull("KeelRoot",0,0,0,V(1,1,1),coal))
ferry.PrimaryPart=root
local function spar(n,a,b,width,height,col,material)
 return bar(ferry,n,cf*a,cf*b,width,height,col,material)
end
local function laminate(h,y,w,d,tip,col,m)
 hull("Carvel plating",0,y,0,V(w,h,d),col,m)
 for _,s in ipairs({-1,1}) do
  hull("Stem straight",0,y,s*(d/2+1.35),V(tip,h,2.7),col,m)
  for _,side in ipairs({-1,1}) do
   local right=V(0,s*side,0)
   local up=V(side,0,0)
   local back=V(0,0,-s)
   local pos=V(side*(w+tip)*.25,y,s*(d/2+1.35))
   piece(ferry,"Splayed stem",cf*CFrame.fromMatrix(pos,right,up,back),V(h,(w-tip)/2,2.7),col,m,false,"WedgePart")
  end
 end
end
laminate(.86,-1.87,9.2,13.25,5.4,red,metal)
laminate(1.41,-.79,10.26,13.7,6.0,navy,metal)
laminate(.20,-.03,10.48,13.73,6.35,gold,metal)
laminate(.44,.27,10.50,13.75,6.38,green,metal)
laminate(.23,.56,10.69,13.84,6.45,coal,metal)
laminate(.17,.76,10.46,13.70,6.18,teak,wood)
for i=-5,5 do
 hull("Deck seams",0,.851,i*1.16,V(10.15,.015,.032),oak,wood)
end
for _,side in ipairs({-1,1}) do
 for _,d in ipairs({-1,1}) do
  local p1=V(side*5.05,0,d*2)
  local p2=V(side*5.05,0,d*6.8)
  local p3=V(side*3,0,d*9.26)
  for _,p in ipairs({p1,p2,p3}) do
   hull("Rail stanchion",p.X,1.72,p.Z,V(.13,1.82,.13),cream,metal)
  end
  for _,h in ipairs({1.48,2.57}) do
   local lift=V(0,h,0)
   spar("Rounded sheer",p1+lift,p2+lift,.12,.13,h>2 and gold or cream,metal)
   spar("Rounded sheer",p2+lift,p3+lift,.12,.13,h>2 and gold or cream,metal)
  end
  local rim=hull("Rubber fender",side*5.31,.245,d*5.7,V(.22,1.51,1.51),coal,plain)
  rim.Shape=Enum.PartType.Cylinder
  local inset=hull("Painted fender bush",side*5.44,.245,d*5.7,V(.06,.85,.85),oak,metal)
  inset.Shape=Enum.PartType.Cylinder
  hull("Mooring bit",side*2.3,1.09,d*8.38,V(.36,.48,.45),coal,metal)
  hull("Mooring cleat",side*2.3,1.34,d*8.38,V(.81,.12,.4),coal,metal)
 end
 local flank=hull("Registry",side*5.08,1.75,-4.35,V(4.26,.81,.09),cream,metal,A(0,pi*.5,0))
 flank.Color=H(navy);sign(flank,"GREENFINCH","Nameplate")
 for _,d in ipairs({-1,1}) do
  hull("Brass post",side*4.46,3.07,d*2.27,V(.16,4.53,.16),gold,metal)
 end
end
for _,d in ipairs({-1,1}) do
 hull("Bow safety rail",0,2.57,d*9.26,V(6.1,.15,.15),gold,metal)
 hull("End screen",0,1.60,d*9.18,V(5.94,1.47,.18),green,wood)
 hull("Central white panel",0,1.78,d*9.30,V(2.12,.83,.075),cream,metal)
 hull("Enamel lozenge",0,1.78,d*9.37,V(.52,.52,.076),red,metal,A(0,0,pi/4))
end
-- Ventilated canvas shelter across the central gangway. Each open gallery looks out to sea.
hull("Awning fascia",0,5.38,0,V(9.75,.25,5.1),green,wood)
for i=-3,3 do
 hull("Canvas",i*1.38,5.57,0,V(1.385,.17,5.09),i%2==0 and "EAE0BA" or "307B69",Enum.Material.Fabric)
end
for _,s in ipairs({-1,1}) do
 hull("Scallop",s*4.86,5.18,0,V(.10,.26,5.1),cream,Enum.Material.Fabric)
 hull("Side lamp",s*4.92,5.45,-2.20,V(.25,.27,.31),s<0 and "C93B2D" or "57A990",metal)
end
for i=1,4 do
 local side=i%2==1 and -1 or 1
 local d=i<=2 and -1 or 1
 local x,z=side*2.59,d*4.24
 local spin=A(0,d<0 and 0 or pi,0)
 hull("White seat box",x,1.365,z,V(3.91,1.04,1.55),cream,wood)
 hull("Varnished seat",x,1.959,z,V(4.04,.17,1.8),oak,wood)
 hull("Bench rail",x,2.45,z-d*.84,V(3.92,.69,.17),teak,wood)
 hull("Bench trim",x,2.84,z-d*.84,V(4,.14,.20),green,metal)
 local seat=invisible(hull("Seat"..i,x,2.10,z,V(2.03,.12,1.55),cream,plain,spin,"Seat"))
 seat.Disabled=false
end
-- Compact asymmetric helm and one stepped funnel. No large roof above the passenger heads.
hull("Pilot house",.65,2.07,0,V(2.78,2.43,2.39),green,wood)
for _,s in ipairs({-1,1}) do
 hull("Helm glazing",.65,3.94,s*1.11,V(2.59,1.37,.16),"46899C",glass).Transparency=.22
 hull("Wing glazing",.65+s*1.30,3.94,0,V(.18,1.37,2.18),"478A96",glass).Transparency=.22
 hull("Gilded bar",.65,3.96,s*1.22,V(.1,1.39,.13),cream,wood)
 for _,d in ipairs({-1,1}) do
  hull("Corner mullion",.65+s*1.33,4.06,d*1.14,V(.2,1.76,.19),cream,wood)
 end
end
hull("Cabin cap",.65,4.93,0,V(3.13,.25,2.74),navy,wood)
for _,p in ipairs({{6.47,1.67,1.47,navy},{7.34,.43,1.49,red},{7.65,.25,1.52,cream},{7.88,.25,1.67,coal}}) do
 hull("Stack",-1.54,p[1],.64,V(p[2],p[3],p[3]),p[4],metal,A(0,0,pi/2)).Shape=Enum.PartType.Cylinder
end
hull("Jackstaff",2.7,7.04,-1.10,V(.10,3.09,.10),gold,metal)
hull("Pennant",2.7,8.07,-.17,V(.11,.79,1.85),red,Enum.Material.Fabric)
hull("Mail pennant",2.70,8.07,-.62,V(.13,.79,.37),cream,Enum.Material.Fabric)
for _,s in ipairs({-1,1}) do
 local lamp=hull("Deck lamp",s*3.5,5.08,0,V(.28,.3,.65),cream,Enum.Material.Neon)
 local l=Instance.new("PointLight");l.Brightness=.63;l.Range=8;l.Color=H("FFE6AF");l.Parent=lamp
end
-- All authored geometry stays anchored when the place is saved. Runtime uses a
-- single welded assembly driven by one anchored keel; no stream-bound mesh data.
run.Parent=w
berth.CFrame=C(74.7,2.05,-15)
w.CrossingArrival.CFrame=CFrame.lookAt(w.CrossingArrival.Position,V(142,3.84,-26))
for _,items in ipairs({nearSpan,farSpan}) do for _,p in ipairs(items) do p:Destroy() end end
return {ferry=#ferry:GetChildren(),objects=#run:GetDescendants(),capacity=4,anchor=berth.Name}
