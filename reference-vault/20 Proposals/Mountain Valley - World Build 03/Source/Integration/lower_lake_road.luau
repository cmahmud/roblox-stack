-- Actual dry route around the south shore. Two narrow gateways and one timber crossing.
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==3 and game.PlaceId==0 and not game:GetService("RunService"):IsRunning(),"Build 03 local Edit only")
local e=assert(W:FindFirstChild("CC Expansion"))
local east=assert(e:FindFirstChild("01 • East promenade and chart room"))
local court=assert(e:FindFirstChild("03 • Heritage - Parasol Court"))
assert(not W:FindFirstChild("CCWorld03LowerShore"))
local g=Instance.new("Model");g.Name="CCWorld03LowerShore"
local V,C,H=Vector3.new,CFrame.new,Color3.fromHex
local function mk(n,cf,s,hex,mat,solid,typ)
 local p=Instance.new(typ or "Part");p.Name=n;p.CFrame=cf;p.Size=s;p.Color=H(hex);p.Material=Enum.Material[mat];p.Anchored=true;p.CanCollide=solid~=false;p.CanQuery=solid~=false;p.CanTouch=false;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=g;return p
end
local function slab(n,x0,x1,z0,z1,y,th,hex,mat)
 return mk(n,C((x0+x1)*.5,y-th/2,(z0+z1)*.5),V(x1-x0,th,z1-z0),hex,mat,true)
end
local function ray(n,x0,z0,x1,z1,y,w,h,hex,mat,collide)
 local a,b=V(x0,y,z0),V(x1,y,z1);return mk(n,CFrame.lookAt((a+b)*.5,b),V(w,h,(b-a).Magnitude+.05),hex,mat,collide)
end
local function rail(n,x0,z0,x1,z1)
 local p=ray(n.." protection",x0,z0,x1,z1,6.9,.20,13.7,"542C24","Wood",true);p.Transparency=1;p.CastShadow=false
 for _,h in ipairs({1.76,3.02}) do ray(n.." handrail",x0,z0,x1,z1,h,.24,.25,"836040","Wood",false) end
 local a,b=V(x0,0,z0),V(x1,0,z1);local count=math.ceil((b-a).Magnitude/5.6)
 for i=0,count do
  local v=a:Lerp(b,i/count)
  mk(n.." square post",C(v+V(0,1.97,0)),V(.50,2.43,.48),"674632","Wood",false)
  mk(n.." dark cap",C(v+V(0,3.19,0)),V(.61,.13,.60),"A1774A","Wood",false)
 end
end
local function sign(x,z,angle,words)
 local ground=mk("Direction marker stone footing",C(x,1.01,z),V(.80,.44,.80),"9F8E6F","Slate",false)
 mk("Iron lake-road post",C(x,2.25,z),V(.21,2.9,.21),"32464D","Metal",false)
 local p=mk("Enamel footpath sign",C(x,3.55,z)*CFrame.Angles(0,angle,0),V(5.45,.85,.19),"254B45","Wood",false)
 for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
  local f=Instance.new("SurfaceGui");f.Name="Route";f.Face=face;f.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;f.PixelsPerStud=44;f.LightInfluence=.15;f.Parent=p
  local l=Instance.new("TextLabel",f);l.BackgroundTransparency=1;l.Size=UDim2.fromScale(1,.91);l.Position=UDim2.fromScale(0,.03);l.Text=words;l.TextScaled=true;l.Font=Enum.Font.GothamBold;l.TextColor3=H("F3E7BA")
 end
end
local function spans(target,start)
 local old={};local solid=0
 for _,p in ipairs(target:GetChildren()) do
  if p:IsA("BasePart") and p.Name:sub(1,#start)==start then
   table.insert(old,p);if p.Name:find("closed collision plane",1,true) then solid+=1 end
  end
 end
 assert(#old>=9 and solid==1,start)
 return old
end
local near=spans(east,"South head")
local far=spans(court,"Parasol perimeter west")
slab("Dry landing stone",55.2,65.6,23.85,37.05,.8,.57,"B4AB8C","Slate")
slab("Lake road contiguous floor",55.5,65.7,36.84,65.0,.8,.38,"AA9C7E","Slate")
slab("Under-road cut stone",54.9,66.2,23.98,65.3,.20,2.05,"7D705B","Rock")
slab("East turn terrace",61.6,68.05,55.5,65.1,.8,.60,"BBA98A","Slate")
slab("Timber deck continuous",67.7,86.18,56.0,65.0,.8,.49,"764F37","Wood")
local palette={"A3714A","965F42","8A5838","A76D43"}
for i=0,16 do
 local xx=68.25+i*1.04;mk("Individually framed timber planks",C(xx,.814,60.5),V(1.015,.046,8.84),palette[i%4+1],"Wood",false)
end
for _,z in ipairs({56.8,64.25}) do
 for _,x in ipairs({68.5,76.6,84.8}) do
  mk("Cut-water pile",C(x,-2.0,z),V(.64,5.1,.64),"584337","Wood",false)
  mk("Iron piling strap",C(x,-.23,z),V(.68,.39,.68),"314448","Metal",false)
 end
 ray("Exposed cedar stringer",67.7,z,86.1,z,.26,.52,.44,"714B37","Wood",false)
end
for i=0,28 do
 local z=26.4+i*1.24
 if z<59 then
  local x=58.0+(i%3)*.50
  mk("Dressed stone route course",C(x,.82,z)*CFrame.Angles(0,((i%3)-1)*.06,0),V(4.77,.04,1.18),i%3==0 and "C1B699" or "B5AA8F","Slate",false)
 end
end
rail("Preserved harbor south east wing",72,24,65.35,24)
rail("Preserved harbor south west wing",55.4,24,38.65,24)
rail("Railline west of stone road",55.6,24,55.6,64.8)
rail("Shore road near lake",65.35,24,65.35,56.28)
rail("Hedgerow outer corner",55.6,64.76,86.12,64.76)
rail("Crossing north edge",65.35,56.27,86.12,56.27)
rail("Preserved paved court north wing",85.85,41.85,85.85,56.0)
rail("Preserved paved court south wing",85.85,65.08,85.85,86.45)
sign(64.23,28.6,0,"PARASOL COURT")
sign(86.90,64.17,math.pi/2,"SIGNAL PIER")
local p=mk("Public route bench ledge",C(61.2,1.24,64.2),V(4.2,.82,.80),"8F5A35","Wood",false)
p.CastShadow=true
for i=1,18 do
 local z=25+i*2.04
 local size=(i%3)*.24+.60
 local o=mk("Natural granite at bank edge",C(54.63+((i%4)*.08),.40,z)*CFrame.Angles(.1,i*1.4,.18),V(size*2,1.1,size*1.45),i%2==0 and "6D695B" or "827966","Slate",false,"WedgePart")
end
g.Parent=W
for _,set in ipairs({near,far}) do
 for _,p in ipairs(set) do p.Transparency=1;p.CastShadow=false;p.CanQuery=false;p.CanCollide=false end
end
return {route="Signal Pier south shoulder to Parasol Court",Native=#g:GetChildren(),oldGuardParked=#near+#far}
