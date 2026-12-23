-- Build 02.2: fit the twelve-gore market parasol and protect occupied seats.
assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Local Edit only")
local Q=assert(workspace:FindFirstChild("CCWorld02Signal"))
assert(Q:GetAttribute("SignalAuthor")=="LanternSteps02")
if Q:GetAttribute("SewnCanopy")==true then return "already resewn" end
local root=assert(Q:FindFirstChild("Upper parasol gore",true)).Parent
local old={}
for _,v in ipairs(root:GetChildren()) do
 if v.Name=="Upper parasol gore" or v.Name=="Lower parasol gore" then table.insert(old,v) end
end
assert(#old==24,"Unexpected canvas geometry")
local V,H=Vector3.new,Color3.fromHex
local group=Instance.new("Folder");group.Name="Stitched canvas crown"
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

local x,z=5,-87.2
local apex=V(x,11.81,z)
local function edge(q) return V(x+4.49*math.cos(q),10.18,z+4.49*math.sin(q)) end
for i=0,11 do
 local a,b=i*math.pi/6,(i+1)*math.pi/6
 triangle(apex,edge(a),edge(b),i%2==0 and "B6442A" or "FAE2BA")
end
 local pin=Instance.new("Part");pin.Name="Brass canopy cap";pin.Shape=Enum.PartType.Ball;pin.Position=apex+V(0,.08,0);pin.Size=V(.33,.28,.33);pin.Color=H("9F783E");pin.Material=Enum.Material.Metal;pin.Anchored=true;pin.CanCollide=false;pin.CanQuery=false;pin.CanTouch=false;pin.Parent=group
assert(#group:GetChildren()==25)
group.Parent=root
for _,v in ipairs(old) do v:Destroy() end
Q:SetAttribute("PartCount",Q:GetAttribute("PartCount")+1)
Q:SetAttribute("SewnCanopy",true);Q:SetAttribute("LastRevision","02.2")
return {newCanvas=#group:GetChildren(),count=Q:GetAttribute("PartCount")}

