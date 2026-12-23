assert(workspace:GetAttribute("CCWorldBuild")==3 and game.PlaceId==0 and not game:GetService("RunService"):IsRunning())
local g=assert(workspace.CCWorld03OldCreek)
assert(not g:FindFirstChild("2017 creek masonry apron"))
local a=Instance.new("Folder");a.Name="2017 creek masonry apron";a.Parent=g
local V,C,H=Vector3.new,CFrame.new,Color3.fromHex
local function p(name,cf,s,c,m)
 local o=Instance.new("Part");o.Name=name;o.CFrame=cf;o.Size=s;o.Color=H(c);o.Material=Enum.Material[m];o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false;o.TopSurface=Enum.SurfaceType.Smooth;o.BottomSurface=Enum.SurfaceType.Smooth;o.Parent=a;return o
end
-- Falsework is decorative only; the water remains open below a narrow stone bay.
for _,z in ipairs({55.91,65.10}) do
 for _,x in ipairs({70.08,83.15}) do
  p("Warm masonry abutment",C(x,-.73,z),V(4.12,2.35,.76),"937354","Sandstone")
  p("Light runoff coping",C(x,.35,z),V(4.32,.25,.93),"C3A179","Limestone")
 end
 for i=0,11 do
  local function point(k)
   local t=math.pi*k/12
   return V(76.5+4.37*math.cos(t),-1.42+1.72*math.sin(t),z)
  end
  local u,v=point(i),point(i+1)
  p("Shallow creek arch cutstone",CFrame.lookAt((u+v)*.5,v),V(.81,.46,(v-u).Magnitude+.018),i%2==0 and "BE9D72" or "C6A57C","Limestone")
 end
end
local n=0
for _,v in ipairs(g:GetChildren()) do
 if v:IsA("BasePart") and v.Name=="Rust fieldstone tower ring" then
  assert(math.abs(v.Size.Y-5.70)<0.02)
  v.Position+=Vector3.new(0,.44,0)
  v.Size+=Vector3.new(0,.88,0)
  n+=1
 end
end
assert(n==16)
return {newStonePieces=#a:GetChildren(),sealedTowerWallSegments=n,landingsUnchanged=true}
