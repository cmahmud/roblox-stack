local W=workspace
local V=Vector3.new
local r=RaycastParams.new()
r.FilterType=Enum.RaycastFilterType.Include
r.FilterDescendantsInstances={W.Terrain}
local function ray(x,z)
 return W:Raycast(V(x,160,z),V(0,-192,0),r)
end
local errors,samples,minGap=0,0,100
local samplesByRoute={}
local examples={}
local function test(label,ax,az,ay,bx,bz,by,half)
 local A,B=V(ax,ay,az),V(bx,by,bz)
 local lat=(B-A).Unit:Cross(V(0,1,0)).Unit
 local n=math.ceil((B-A).Magnitude)
 local gap=100
 for i=0,n do
  for j=-2,2 do
   local p=A:Lerp(B,i/n)+lat*(half*j/2)
   local f=ray(p.X,p.Z)
   samples+=1
   local d=f and p.Y-f.Position.Y or -100
   gap=math.min(gap,d)
   if d<.135 then
    errors+=1
    if #examples<6 then table.insert(examples,{label,p.X,p.Z,p.Y,f and f.Position.Y or -9}) end
   end
  end
 end
 minGap=math.min(gap,minGap)
 samplesByRoute[label]=math.floor(gap*100)/100
end
test("Bell bridge",46,-28,.8,46,-54,3.1,4.7)
test("Loft bridge",1,-73,3.1,-42,-73,3.1,3.8)
test("Lower Road",60,22,.8,60,64,.8,4.51)
test("Road bridge",65,60.5,.8,87,60.5,.8,4)
test("Walnut approach",125,-56,.84,125,-78,4,4.8)
test("Walnut span",125,-78,4,125,-121,4,4.8)
test("East rise",165.87,-134,4,205.09,-134,15,4.9)
test("West lookout",117,-100.5,15,205,-100.5,15,5)
test("Chestnut",217,-93.05,15,217,-49.94,.86,5)
test("Apron",154.5,-121,4,154.5,-78,2,5)
test("Foam walk",160,-72.5,2,174.5,-72.5,2,4.8)
test("Herring",180,-67.03,2,180,-49.97,.86,4.8)
test("Threshold",170,70.5,2.8,177,70.5,2.8,5.8)
test("Larch incline",177,70.5,2.8,212,70.5,9,5.8)
test("Gorge span",-88,-91,10.1,-140,-91,10.1,3.9)
test("Gorge west",-136.5,-91,10.1,-136.5,-117,10.1,3.76)
test("Gorge underpass",-136.5,-117,10.1,-99,-117,10.1,3.8)
test("Gorge east",-99,-117,10.1,-99,-92,10.1,3.8)
test("Gorge rise",-136.5,-87,10.1,-136.5,-73.2,15.5,3.7)
test("Gorge turn",-136.5,-69,15.5,-128,-69,15.5,3.7)
test("Gorge high",-128,-73.2,15.5,-128,-98.4,24.95,3.7)
local trees,parts,air,roots=0,0,0,{}
local group=W:FindFirstChild("CCWorld03Treeline")
if group then
 for _,g in ipairs(group:GetChildren()) do
  local p=g:FindFirstChild("Rooted heartwood")
  if p then
   trees+=1
   parts+=#g:GetChildren()
   local h=ray(p.Position.X,p.Position.Z)
   if not h or h.Material==Enum.Material.Water or h.Position.Y < p.Position.Y-p.Size.Y/2-.05 then
    air+=1
    if #roots<4 then table.insert(roots,g.Name) end
   end
  end
 end
end
return {routeSamples=samples,clearanceFailures=errors,example=examples,minimumGap=minGap,minimumByRoute=samplesByRoute,trees=trees,parts=parts,floatingTrees=air,treeExamples=roots}

