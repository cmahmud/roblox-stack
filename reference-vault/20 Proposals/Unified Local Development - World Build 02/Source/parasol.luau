-- Build 02 / Parasol Court: visible 2021 motifs re-authored, east garden is a new connection.
local W=workspace
local E=assert(W:FindFirstChild("CC Expansion"))
local base=assert(E:FindFirstChild("03 • Heritage - Parasol Court"))
local old=W:FindFirstChild("CCWorld02Parasol")
assert(not old,"Parasol extension already installed")
local root=Instance.new("Model")
root.Name="CCWorld02Parasol"
local V=Vector3.new
local H=Color3.fromHex
local function model(parent,name)
 local m=Instance.new("Model");m.Name=name;m.Parent=parent;return m
end
local function part(g,n,x,y,z,sx,sy,sz,color,mat,collide,cf,kind)
 local p=Instance.new(kind or "Part")
 p.Name=n;p.CFrame=cf or CFrame.new(x,y,z);p.Size=V(sx,sy,sz)
 p.Color=H(color);p.Material=Enum.Material[mat or "SmoothPlastic"]
 p.Anchored=true;p.CanCollide=collide~=false;p.CanTouch=p:IsA("Seat");p.CanQuery=collide~=false
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=g;return p
end
local function slab(g,n,x1,x2,z1,z2,top,depth,color,mat)
 return part(g,n,(x1+x2)/2,top-depth/2,(z1+z2)/2,x2-x1,depth,z2-z1,color,mat,true)
end
local function disk(g,n,x,y,z,d,depth,color,mat,solid)
 local p=part(g,n,x,y,z,depth,d,d,color,mat,solid,CFrame.new(x,y,z)*CFrame.Angles(0,0,math.pi/2));p.Shape=Enum.PartType.Cylinder;return p
end
local fountain=model(root,"Three-tier circular fountain")
disk(fountain,"Pale sandstone plinth",112,.965,62.4,12,.33,"D6BD91","Sandstone")
disk(fountain,"Carved octagonal step impression",112,1.20,62.4,11.10,.32,"B6A184","Slate")
disk(fountain,"Deep bowl wall",112,1.70,62.4,10.30,.82,"DECAA2","Sandstone")
disk(fountain,"Shallow water disc",112,2.145,62.4,9.33,.09,"3C9A9D","Glass",false).Reflectance=.10
for i=0,27 do
 local a=i*math.pi/14
 part(fountain,"Chiseled basin edge",0,0,0,.58,.25,1.14,i%3==0 and "D9C6A1" or "E5CDA1","Sandstone",false,CFrame.new(112+4.96*math.cos(a),2.28,62.4+4.96*math.sin(a))*CFrame.Angles(0,-a,0))
end
disk(fountain,"Center column",112,2.85,62.4,1.40,2.10,"C6AD8A","Sandstone")
disk(fountain,"Middle catch basin",112,3.65,62.4,5.30,.37,"E2C99E","Sandstone")
disk(fountain,"Middle pool",112,3.86,62.4,4.73,.08,"62BBBA","Glass",false)
disk(fountain,"Upper pedestal",112,4.34,62.4,.84,.95,"C6AD8A","Sandstone")
disk(fountain,"Small upper catch",112,4.82,62.4,2.72,.34,"E2C99E","Sandstone",false)
disk(fountain,"Upper pool",112,5.01,62.4,2.28,.08,"73C6C4","Glass",false)
local jet=disk(fountain,"Water jet",112,5.51,62.4,.22,1.05,"9BD8D5","Glass",false);jet.Transparency=.18
for i=0,7 do
 local a=i*math.pi/4
 local flow=part(fountain,"Fountain spill",112+2.11*math.cos(a),3.22,62.4+2.11*math.sin(a),.13,1.24,.13,"88D2D0","Glass",false);flow.Transparency=.3
end
for _,p in base:GetChildren() do
 if p.Name:find("Conversation bench",1,true) and (p.Name:find("seat",1,true) or p.Name:find("back",1,true)) then p.Color=H("244E68") end
 if p.Name=="Striped canvas panel" or p.Name=="Panel outer hem" then
  if p.Color==H("A04738") then p.Color=H("BA453B") elseif p.Color==H("B58A36") then p.Color=H("CB9D37") else p.Color=H("F0E3BF") end
 end
end
local terrace=model(root,"New east garden • original extension")
slab(terrace,"Terrace bank",135,174,51,85,-.20,2.6,"566568","Slate")
slab(terrace,"Raised foundation",135.6,173,51.7,84.4,.49,1.0,"927A61","Sandstone")
slab(terrace,"New garden dry surface",136.2,172.6,52.2,84.0,.8,.38,"B0A98E","Slate")
slab(terrace,"Upper shade gallery",154.2,171.6,53.2,82.8,2.80,2.0,"968D76","Slate")
for j=1,7 do
 local x=146.5+j*1.12
 slab(terrace,"Seven broad gallery steps",x-1.13,x,60.0,75.9,.8+(2/7)*j,.40,"B4A78B","Sandstone")
end
for i=0,7 do
 local x=137.7+i*2.15
 for j=0,6 do
  local z=62.6+j*1.64
  if x<146.3 then part(terrace,"East walk checker",x,.827,z,2.11,.052,1.60,(i+j)%2==0 and "BEBBA5" or "888F85","Slate",false) end
 end
end
local function curb(g,n,ax,az,bx,bz,y)
 local a,b=V(ax,y,az),V(bx,y,bz)
 local p=part(g,n,0,0,0,.65,.50,(b-a).Magnitude+.08,"D0BC95","Sandstone",true,CFrame.lookAt((a+b)*.5,b))
 local guard=part(g,"Invisible cliff safety plane",0,0,0,.22,11.8,(b-a).Magnitude+.13,"FFFFFF","SmoothPlastic",true,CFrame.lookAt((a+b)*.5+V(0,5.65,0),b+V(0,5.65,0)));guard.Transparency=1;guard.CastShadow=false
end
curb(terrace,"South retaining curb",136.3,83.75,172.2,83.75,1.02)
curb(terrace,"North retaining curb",136.35,52.55,172.2,52.55,1.02)
curb(terrace,"East retaining curb",172.2,52.55,172.2,83.75,2.90)
local function clipped(g,x,z,y,w,l)
 local bed=part(g,"Recessed sandstone planter",x,y+.22,z,w+.38,.44,l+.36,"CBB495","Sandstone")
 part(g,"Deep clipped hedge",x,y+.98,z,w,1.24,l,"396447","Grass")
 part(g,"Sunlit top of clipped hedge",x,y+1.59,z,w-.16,.22,l-.12,"55774C","Grass",false)
 return bed
end
clipped(terrace,145,55.4,.8,14.6,2.85);clipped(terrace,145,81.05,.8,14.6,2.75)
clipped(terrace,168.9,55.35,2.8,3.2,3.2);clipped(terrace,168.9,80,2.8,3.2,3.2)
local pavilion=model(terrace,"Sandstone garden colonnade")
for _,x in ipairs({157.25,165.8}) do
 for _,z in ipairs({60.0,67.8,75.65}) do
  part(pavilion,"Square stone footing",x,2.99,z,1.54,.35,1.54,"CCB893","Sandstone")
  part(pavilion,"Masonry column",x,5.14,z,.90,4.12,.93,"E0CCA5","Sandstone")
  part(pavilion,"Carved capital",x,7.22,z,1.42,.32,1.42,"AF9C7F","Sandstone")
 end
end
part(pavilion,"Deep slate cornice",161.5,7.61,67.8,10.85,.48,17.95,"39565A","Slate")
for i=0,8 do part(pavilion,"Visible cedar shade joist",161.5,7.99,59.9+i*1.98,11.25,.27,.31,"73503D","Wood") end
for _,z in ipairs({62.5,73.1}) do
 for j=-1,1 do
  local seat=part(pavilion,"Blue conversation seat",161.4+j*1.35,3.88,z,1.29,.32,1.39,"2C5671","Wood",true,nil,"Seat")
  seat:SetAttribute("CCWorld02PublicSeat",true)
 end
 part(pavilion,"Blue bench back",161.4,4.28,z-.69,4.25,1.09,.18,"254661","Wood")
 part(pavilion,"Under-seat sandstone footing",161.4,3.15,z,4.10,.67,.70,"A2997F","Sandstone")
end
local board=part(pavilion,"Gallery interpretive board",165.12,4.84,67.8,.27,3.1,5.0,"284B50","Wood",false)
local gui=Instance.new("SurfaceGui",board);gui.Face=Enum.NormalId.Left;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=38;gui.LightInfluence=.25
local function ink(y,h,msg,face,color)
 local label=Instance.new("TextLabel",gui);label.Position=UDim2.fromScale(.07,y);label.Size=UDim2.fromScale(.86,h);label.Text=msg;label.TextColor3=H(color);label.Font=face;label.TextScaled=true;label.TextWrapped=true;label.BackgroundTransparency=1
end
ink(.07,.28,"PARASOL COURT",Enum.Font.Garamond,"F1DCAD")
ink(.37,.48,"2021 court study\nEast garden • a new extension",Enum.Font.Gotham,"E5DFCC")
-- A bounded portal through the pre-existing east collision plane. Keep the earlier pieces as hidden reference.
local originals={}
for _,p in base:GetChildren() do if p:IsA("BasePart") and p.Name:find("Parasol perimeter east",1,true) then table.insert(originals,p) end end
assert(#originals>=9,"Expected existing native rail")
root.Parent=W
curb(terrace,"Old east barrier northern segment",137.15,41.85,137.15,60.25,1.02)
curb(terrace,"Old east barrier southern segment",137.15,75.75,137.15,86.45,1.02)
for _,p in originals do p.Transparency=1;p.CanCollide=false;p.CanQuery=false;p.CastShadow=false end
-- Close only the outside shoulders between original court and the new terrace, without crossing the portal.
curb(terrace,"Gallery north shoulder return",137.15,52.56,137.15,60.20,1.02)
curb(terrace,"Gallery south shoulder return",137.15,75.80,137.15,83.73,1.02)
return {fountain=3,publicSeats=6,portal={137.15,60.25,75.75},source="SxQtZ3X2V_I 1:10, exact place linked; east garden is original"}
