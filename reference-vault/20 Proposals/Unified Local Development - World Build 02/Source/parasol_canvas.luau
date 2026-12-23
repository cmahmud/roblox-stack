local W=workspace
local e=assert(W["CC Expansion"]["03 • Heritage - Parasol Court"])
local root=assert(W.CCWorld02Parasol)
assert(not root:FindFirstChild("Stitched canvas crowns"),"Canvas already replaced")
local group=Instance.new("Folder");group.Name="Stitched canvas crowns"
local V=Vector3.new;local H=Color3.fromHex
local function wedge(name,cf,s,col)
 local p=Instance.new("WedgePart");p.Name=name;p.CFrame=cf;p.Size=s
 p.Material=Enum.Material.Fabric;p.Color=H(col);p.Anchored=true
 p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=group
end
local function triangle(a,b,c,col)
 local ab,ac,bc=b-a,c-a,c-b
 if ab.Magnitude>ac.Magnitude and ab.Magnitude>bc.Magnitude then c,a=a,c elseif ac.Magnitude>bc.Magnitude then a,b=b,a end
 ab,ac,bc=b-a,c-a,c-b
 local right=ac:Cross(ab).Unit
 local up=bc:Cross(right).Unit
 local back=bc.Unit
 local height=math.abs(ab:Dot(up))
 wedge("Taut sewn panel",CFrame.fromMatrix((a+b)*.5,right,up,back),V(.07,height,math.abs(ab:Dot(back))),col)
 wedge("Taut sewn panel",CFrame.fromMatrix((a+c)*.5,-right,up,-back),V(.07,height,math.abs(ac:Dot(back))),col)
end
for _,r in ipairs({{99,62,"B33830"},{122.8,68.6,"C59A30"}}) do
 local x,z,c=r[1],r[2],r[3]
 local apex=V(x,5.70,z)
 for i=0,11 do
  local a,b=i*math.pi/6,(i+1)*math.pi/6
  local function edge(q) return V(x+3.40*math.cos(q),4.70,z+3.40*math.sin(q)) end
  triangle(apex,edge(a),edge(b),i%2==0 and c or "E9DABC")
 end
 local pin=Instance.new("Part");pin.Name="Brass canopy cap";pin.Shape=Enum.PartType.Ball;pin.Position=apex+V(0,.08,0);pin.Size=V(.33,.28,.33);pin.Color=H("9F783E");pin.Material=Enum.Material.Metal;pin.Anchored=true;pin.CanCollide=false;pin.CanQuery=false;pin.CanTouch=false;pin.Parent=group
end
group.Parent=root
for _,p in e:GetChildren() do if p.Name=="Striped canvas panel" or p.Name=="Panel outer hem" then p.Transparency=1;p.CastShadow=false end end
local fountain=assert(root:FindFirstChild("Three-tier circular fountain"))
for _,pair in ipairs({{"Shallow water disc","387F88"},{"Middle pool","458C92"},{"Upper pool","53999A"}}) do
 local p=fountain:FindFirstChild(pair[1]);p.Material=Enum.Material.SmoothPlastic;p.Color=H(pair[2]);p.Reflectance=.06
end
return {canvas=48,style="paired red and warm amber original low-poly sewn panels"}
