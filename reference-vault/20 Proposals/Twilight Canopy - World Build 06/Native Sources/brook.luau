return function(parent)
 local v,c,m,p=Vector3.new,CFrame.new,Enum.Material,Color3.fromRGB
 local tags=game:GetService("CollectionService")
 local t=workspace.Terrain
 local function box(name,sz,cf,col,material,solid)
  local x=Instance.new("Part");x.Name=name;x.Size=sz;x.CFrame=cf;x.Color=col;x.Material=material;x.Anchored=true;x.CanCollide=solid;x.CanQuery=solid;x.CanTouch=false;x.TopSurface=Enum.SurfaceType.Smooth;x.BottomSurface=Enum.SurfaceType.Smooth;x.Parent=parent;return x
 end
 t:FillBlock(c(218,-4.6,54),v(12,3.4,39),m.Water)
 local pts={v(204.3,5.5,54.5),v(208,5.9,56),v(218,6.38,58),v(228,6.15,57),v(236,6.9,55),v(244,8.16,53)}
 for j=2,#pts do
  local a,b=pts[j-1],pts[j]; local dir=(b-a).Unit
  local cf=CFrame.lookAt((a+b)/2,b)
  box("Bluecap burn plank span",v(6.4,.58,(a-b).Magnitude+.34),cf*c(0,-.29,0),p(127,94,67),m.WoodPlanks,true)
  for s=-1,1,2 do
   local beam=box("Swung braided rope",v(.115,.115,(a-b).Magnitude+.19),cf*c(s*3.04,2.15,0),p(110,79,52),m.Wood,false)
   beam:SetAttribute("Amplitude",.027);tags:AddTag(beam,"CC05Sway")
   local q=box("Larch span post",v(.26,3,.30),cf*c(s*3.02,1.1,(a-b).Magnitude*.44),p(117,88,62),m.Wood,true)
  end
 end
 for _,q in {{208,56,5.6},{218,58,6.1},{230,56,6.1},{239,54,7.2}} do
  for _,s in {-1,1} do
   local h=q[3]+11.5
   box("Bridge pier foot in the bed",v(.9,h,.92),c(q[1],q[3]-h/2,q[2]+s*2.5),p(118,95,76),m.Wood,true)
  end
 end
 local rnd=Random.new(3349)
 for i=1,25 do
  local x=rnd:NextNumber(213.2,222.8)
  local z=rnd:NextNumber(36,71)
  local q=box("Bluecap moving current",v(rnd:NextNumber(.18,.38),.045,rnd:NextNumber(1.5,4.4)),c(x,-2.95,z),p(107,165,161),m.Glass,false)
  q.Transparency=.56;q.CastShadow=false;q:SetAttribute("Phase",i*.382);tags:AddTag(q,"CC06Brook")
 end
 return {parts=#parent:GetChildren(),crest="east woodland bridge"}
end
