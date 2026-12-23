local V=Vector3.new
local r=RaycastParams.new()
r.FilterType=Enum.RaycastFilterType.Include
r.FilterDescendantsInstances={workspace.Terrain}
local findings={}
local total,bad=0,0
local function check(label,x0,x1,z0,z1,limit)
 local high=-40
 local examples={}
 local misses=0
 for xx=x0,x1,2 do
  for zz=z0,z1,2 do
   local hit=workspace:Raycast(V(xx,150,zz),V(0,-185,0),r)
   if not hit then misses+=1 end
   local y=hit and hit.Position.Y or -40
   high=math.max(high,y)
   total+=1
   if y>limit-.10 then
    bad+=1
    if #examples<4 then table.insert(examples,{xx,zz,math.floor(y*100)/100}) end
   end
  end
 end
 findings[label]={highest=high,missing=misses,above=examples}
end
check("Pier",-14,38,-32,33,.8)
check("Promenade",39,71,-28,24,.8)
check("LowerRoad",56,65,24,65,.8)
check("Parasol",86,137,42,86,.8)
check("Gallery",137,172,53,84,.8)
check("Crossing",118,164,-56,-12,.8)
check("Landing",164,232,-50,-39,.86)
check("Headland",-88,-29,-95,-58,3.1)
check("Plaza",-7,51,-95,-54,3.1)
check("Orchard",118,166,-151,-121,4)
check("Ridge",205,241,-151,-93,15)
check("Lodge",213,266,35,100,9)
check("Courtyard",149,197,-85,-68,2)
return {total=total,bad=bad,findings=findings}

