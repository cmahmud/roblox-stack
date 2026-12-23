-- Verify step-free floor coverage before opening two gates in the integrated copy only.
local W=workspace
assert(game.PlaceId==0 and game.GameId==0, "Local integrated Studio copy only")
local pier=W:FindFirstChild("Signal Pier | Separate Environment Art Test")
local world=W:FindFirstChild("CC Expansion")
assert(pier and pier:GetAttribute("PerimeterReviewV1") and world and world:GetAttribute("NativeOriginalWorld"), "Wrong perimeter or expansion")
assert(not world:FindFirstChild("04 • Verified connector seam"), "Gate surgery already applied")
local holder=pier:FindFirstChild("09 | Accessible waterfront clearance")
local barriers=holder and holder:FindFirstChild("Continuous no-water collision")
local fr=holder and holder:FindFirstChild("Visible missing rail spans")
local orig=barriers and barriers:FindFirstChild("02 | East deck")
assert(orig and orig:IsA("Part") and fr and orig.CanCollide and math.abs(orig.Position.X-38.65)<.015 and math.abs(orig.Size.Z-66.58)<.04,"Unexpected existing east edge")
local east=world:FindFirstChild("01 • East promenade and chart room")
assert(east and world:FindFirstChild("EastPortalSouth") and world:FindFirstChild("EastPortalNorth"),"Missing integrated connectors")
local vp=RaycastParams.new()
vp.FilterType=Enum.RaycastFilterType.Include
vp.FilterDescendantsInstances={east}
vp.RespectCanCollide=true
local floors=0
for _,ctr in ipairs({-14.5,12.5}) do
 for _,z in ipairs({ctr-4.7,ctr-2,ctr,ctr+2,ctr+4.7}) do
  for _,x in ipairs({38.4,38.65,38.9,39.35,41.6,44.35}) do
   local hit=W:Raycast(Vector3.new(x,6,z),Vector3.new(0,-7.5,0),vp)
   assert(hit and math.abs(hit.Position.Y-.8)<.06,("Missing flat dry seam: %.2f %.2f"):format(x,z))
   floors+=1
  end
 end
end
local railParts={}
local posts={}
local function inside(z)
 return (z>-19.5 and z< -9.5) or (z>7.5 and z<17.5)
end
for _,p in ipairs(fr:GetChildren()) do
 if p:IsA("BasePart") and math.abs(p.Position.X-38.65)<.02 then
  if p.Name=="East deck visible rail" then
   assert(math.abs(p.Size.Z-66.25)<.04,"Unexpected original rail")
   table.insert(railParts,p)
  elseif (p.Name=="East deck support" or p.Name=="East deck cap") and inside(p.Position.Z) then
   table.insert(posts,p)
  end
 end
end
assert(#railParts==2 and #posts==6,"East edge fingerprints no longer match; no mutation")
local replacement=Instance.new("Model")
replacement.Name="04 • Verified connector seam"
local function segment(p,startZ,endZ,name)
 local clone=p:Clone()
 clone.Name=name
 clone.Size=Vector3.new(p.Size.X,p.Size.Y,endZ-startZ+.045)
 clone.CFrame=CFrame.new(p.Position.X,p.Position.Y,(startZ+endZ)/2)*p.CFrame.Rotation
 clone.Parent=replacement
end
for _,interval in ipairs({{-32.53,-19.5},{-9.5,7.5},{17.5,33.59}}) do
 segment(orig,interval[1],interval[2],"Inherited fixed perimeter outside the openings")
 for _,p in ipairs(railParts) do segment(p,interval[1],interval[2],"Inherited timber rail outside the openings") end
end
replacement:SetAttribute("VerifiedDrySeamRays",floors)
replacement.Parent=world
local function park(p)
 p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Transparency=1;p.CastShadow=false
end
park(orig)
for _,l in ipairs({railParts,posts}) do for _,p in ipairs(l) do park(p) end end
world:SetAttribute("EastPortalsOpen",true)
return string.format("Opened two controlled east connector windows; %d dry 0.8-stud floor rays verified; 9 old repair helpers remain in original hierarchy, 9 narrow replacement parts protect all remaining spans",floors)
