assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Requires a stopped local development place")
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==3,"Requires CCWorldBuild 3 branch")
assert(W:FindFirstChild("CCWorld02Signal") and W:FindFirstChild("CCWorld02Heritage") and W:FindFirstChild("CCWorld02Parasol"),"Requires existing settlement layers")
local T=W.Terrain
local V=Vector3.new
local M=Enum.Material
assert(W:GetAttribute("CC03ValleyField")=="Coldwater 03.1" and W:GetAttribute("CC03PierUndercut"),"Requires final terrain benches")
assert(not W:FindFirstChild("CCWorld03Treeline"),"Treeline already authored")
local C= CFrame.new
local R= CFrame.Angles
local ground=RaycastParams.new()
ground.FilterType=Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances={T}
-- Calibrate the high corner on this Studio version. Probe leaves no instance.
local function highCorner()
 local c=Instance.new("CornerWedgePart")
 c.Name="Transient treetop orientation gauge";c.Anchored=true;c.Transparency=1;c.Size=V(12,12,12);c.CFrame=C(0,300,0);c.Parent=W
 local rp=RaycastParams.new()
 rp.FilterType=Enum.RaycastFilterType.Include
 rp.FilterDescendantsInstances={c}
 local hx,hz,highest=0,0,297
 for _,x in ipairs({-1,1}) do
  for _,z in ipairs({-1,1}) do
   local hit=W:Raycast(V(x*5.1,311,z*5.1),V(0,-25,0),rp)
   if hit and hit.Position.Y>highest then
    hx,hz,highest=x,z,hit.Position.Y
   end
  end
 end
 c:Destroy()
 assert(highest>303 and hx*hz~=0,"No reliable corner wedge orientation")
 return hx,hz
end
local hx,hz=highCorner()
local firs={
 {-146,-34,18},{-146,-22,15},{-178,-26,24},{-170,-10,19},
 {-62,-134,19},{-74,-114,24,3},{-78,-134,15},
 {-50,-126,21},{-30,-114,19},{-54,-114,15},
 {-6,-114,23,3},{-22,-130,17},{22,-106,13},{10,-110,18},
 {-94,26,24,3},{-70,26,20},{-106,22,18},{-130,22,17},
 {-70,50,16},{-86,46,22},{-58,58,11,1},{-70,62,12,1},
 {34,106,19},{6,98,17},{10,118,23,3},
 {74,106,14,1},{78,118,17},{46,102,15},
 {150,114,20},{138,122,14},{150,126,26,3},{174,126,17},
 {298,118,21},{258,126,18},{298,66,23},{314,70,16},{298,78,19},
 {290,-46,13,1},{270,-58,25,3},{302,-38,14,1},
 {282,-78,16},{270,-98,18},{234,-174,22},{170,-178,18},
 {190,-166,15},{158,-174,25,3},{134,-158,15},{146,-166,12,1},
 {66,-242,20},{86,-222,15}
}
local shades={
 {"174D42","23694A","367E4B"},{"225846","357445","4A8A45"},
 {"214F37","30673C","549244"},{"154A43","1F6152","287B5B"}}
local root=Instance.new("Model")
root.Name="CCWorld03Treeline"
local made,grounded,skip,understory=0,0,0,0
local function shape(g,kind,name,cf,size,color,material)
 local p=Instance.new(kind)
 p.Name=name;p.Size=size;p.CFrame=cf
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 p.Material=material or M.SmoothPlastic;p.Color=Color3.fromHex(color)
 p.TopSurface=Enum.SurfaceType.Smooth
 p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=g;made+=1
 return p
end
local function whorl(g,base,at,r,h,angle,color)
 local start=base*C(0,at+h*.5,0)*R(0,angle,0)
 for j=0,3 do
  local cf=start*R(0,j*math.pi*.5,0)*C(-hx*r*.5,0,-hz*r*.5)
  shape(g,"CornerWedgePart","Folded fir skirt",cf,V(r,h,r),color)
 end
end
for i,s in ipairs(firs) do
 local x,z,h=s[1],s[2],s[3]
 local p=W:Raycast(V(x,160,z),V(0,-175,0),ground)
 if p and p.Instance==T and p.Material~=M.Water and p.Position.Y>1 and p.Normal.Y>.52 then
  local g=Instance.new("Model")
  local alder=s[4]==1
  g.Name=(alder and "Lake alder " or "Valley fir ")..i
  local base=C(p.Position)*R(0,i*2.399963,0)
  local trunk=h*.62
  local bw=h*(alder and .086 or .062)
  shape(g,"Part","Rooted heartwood",base*C(0,(trunk-3)*.5,0),V(bw,trunk+3,bw),i%2==0 and "6A4228" or "53341F",M.Wood)
  if alder then
   understory+=1
   for k,leaf in ipairs({{0,.735,.03,.51,.56,"65943B"},{.18,.59,-.08,.40,.41,"4B853A"},{-.16,.615,.09,.39,.46,"568742"}}) do
    local crown=shape(g,"Part","Alder crown",base*C(leaf[1]*h,leaf[2]*h,leaf[3]*h),V(leaf[4]*h,leaf[5]*h,leaf[4]*h),leaf[6])
    crown.Shape=Enum.PartType.Ball
   end
  else
   local q=shades[1+(i*7)%#shades]
   local a=.03*math.sin(i)
   local w=(.234+.027*math.sin(4.47*i))*h
   if s[4]==3 then
    whorl(g,base,.20*h,w,.46*h,0,q[1])
    whorl(g,base,.39*h,w*.81,.435*h,.29+a,q[2])
    whorl(g,base,.578*h,w*.64,.422*h,.55,q[3])
   else
    whorl(g,base,.237*h,w,.485*h,0,q[1])
    whorl(g,base,.506*h,w*.76,.494*h,.34+a,q[2])
   end
  end
  g.Parent=root
  grounded+=1
 else
  skip+=1
 end
end
assert(made<=450 and grounded>=30,"Unexpected treeline budget or terrain unavailable")
root:SetAttribute("CrownRevision","Folded cedar / fir 03")
root.Parent=W
return {parts=made,trees=grounded,alder=understory,skipped=skip,fold={hx,hz}}

