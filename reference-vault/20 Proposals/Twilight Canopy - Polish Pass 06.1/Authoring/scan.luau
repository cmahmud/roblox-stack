local v=Vector3.new
local W=workspace
local floorRay=RaycastParams.new()
floorRay.RespectCanCollide=true
local dryRay=RaycastParams.new()
dryRay.RespectCanCollide=true;dryRay.IgnoreWater=true
local samples={count=0,solids=0,hidden=0,exactCoplanars={},exactDuplicateSolid=0,materials={},grid={},routes={}}
local bins={}
for _,o in ipairs(W:GetDescendants()) do
 if o:IsA("BasePart") and not o:IsA("Terrain") then
  samples.count+=1
  if o.CanCollide then samples.solids+=1;if o.Transparency>=.95 then samples.hidden+=1 end end
  local k=o.Material.Name;samples.materials[k]=(samples.materials[k] or 0)+1
  local atoms={o.CFrame:GetComponents()};table.insert(atoms,o.Size.X);table.insert(atoms,o.Size.Y);table.insert(atoms,o.Size.Z)
  for i,x in ipairs(atoms) do atoms[i]=string.format("%.4f",x) end
  local sig=o.ClassName..":"..(o:IsA("Part") and o.Shape.Name or "-")..":"..table.concat(atoms,",")
  local old=bins[sig]
  if old then
   if old.CanCollide and o.CanCollide then samples.exactDuplicateSolid+=1 end
   if #samples.exactCoplanars<65 then
    table.insert(samples.exactCoplanars,{old=old:GetFullName(),new=o:GetFullName(),x=o.Position.X,y=o.Position.Y,z=o.Position.Z,material=o.Material.Name,oldMat=old.Material.Name,a=o.Transparency,b=old.Transparency})
   end
  else bins[sig]=o end
 end
end
for ix=-5,4 do
 for iz=-4,6 do
  local stat={dry=0,water=0,miss=0,min=math.huge,max=-math.huge}
  for sx=1,8 do for sz=1,8 do
   local x=ix*96+sx*12-6; local z=iz*96+sz*12-6
   local h=W:Raycast(v(x,310,z),v(0,-370,0),floorRay)
   if h then
    if h.Material==Enum.Material.Water then stat.water+=1 else stat.dry+=1 end
    stat.min=math.min(stat.min,h.Position.Y);stat.max=math.max(stat.max,h.Position.Y)
   else stat.miss+=1 end
  end end
  if stat.min==math.huge then stat.min=nil;stat.max=nil end
  samples.grid[ix..","..iz]=stat
 end
end
local routes={
 {"spawn and meadow",{{-30,1,47},{-20,1,44},{-20,1,31},{-20,1,18},{-20,1,5}}},
 {"western shore",{{-62,1,113},{-62,2,143},{-59,3.4,146},{-83,6.3,160},{-102,9,177},{-122,11.6,202},{-155,15.3,239},{-165,16,267},{-160,16,301}}},
 {"canopy seam",{{64,15.75,252.4},{48,15.1,274},{23,15,283},{-8,15,289},{-26,15,304},{-52,15,316},{-53.1,15,325.2}}},
 {"red hart west",{{150,24.6,322},{150,24.6,330},{169.3,24.6,330},{182,24.6,330},{182,24.6,355},{182,24.6,383},{166,24.6,384},{166,24.6,389},{157,24.6,389}}},
 {"Red Hart to rainshadow",{{157,24.6,389},{113,24.6,392},{82,21.4,413},{33,17.6,433},{-15,15,424},{-53,15,411},{-82,15,397},{-111,17,364},{-133,17.3,337},{-160,16,301}}},
 {"Bluecap",{{122,4.58,56},{137,5,57},{150,5.23,55},{168,4.8,52},{176,5.7,52},{187,7.2,52},{198,6.2,52},{206,5.4,55},{218,6.38,58},{228,6.15,57},{236,6.9,55},{244,8.16,53}}},
 {"Northstone out and around",{{43,2,-205.5},{53,2,-205.5},{77,2,-205.5},{83,2,-205.5},{96,-2,-205.5},{133,-2,-205.5},{133,-2,-212},{133,6,-236},{133,6,-242},{77,6,-242},{77,6,-236},{77,2,-212},{77,2,-205.5}}},
 {"Cavern hidden spur",{{105,-2,-205.5},{105,-2,-212},{105,-5,-221},{105,-7.8,-231},{105,-7.8,-240},{105,-7.52,-251.2}}},
 {"Springline",{{-55,17,-49},{-68,17,-49},{-90,18.9,-49},{-109,21,-49},{-125,23,-49},{-125,23,-39}}},
 {"Bellflower",{{-83,2,24},{-106,2,24},{-107,23,-39},{-143.5,23,-39},{-143.5,51,28},{-155,51,28},{-155,51,4},{-167,51,4}}},
 {"Old east lake",{{82,1,63},{111,1,66},{145,2,82},{161,4,113},{168,7,155},{157,12,194},{134,17,232},{109,17,242},{91,17,249},{74,16,251},{47,15,254}}},
 {"Tree bridge",{{-25.105,50,349.724},{-20.836,50,350.791},{-12.502,47.76,352.875},{0,46.5,356},{12.502,47.76,359.125},{20.836,50,361.209},{25.105,50,362.276}}}
}
for _,r in routes do
 local q={samples=0,gap=0,high=0,clearance=0,examples={}};samples.routes[r[1]]=q
 local pts=r[2]
 for i=2,#pts do
  local a,b=v(table.unpack(pts[i-1])),v(table.unpack(pts[i]))
  local d=b-a;local side=v(-d.Z,0,d.X).Unit
  local num=math.ceil(d.Magnitude/1.5)
  for j=0,num do
   for _,o in {-1.4,0,1.4} do
    local p=a:Lerp(b,j/num)+side*o
    local hit=W:Raycast(p+v(0,6,0),v(0,-15,0),dryRay)
    q.samples+=1
    local function issue(k)
     q[k]+=1
     if #q.examples<10 then table.insert(q.examples,{kind=k,x=math.round(p.X*10)/10,y=math.round(p.Y*10)/10,z=math.round(p.Z*10)/10,hit=hit and hit.Instance.Name or "none",hy=hit and hit.Position.Y or nil}) end
    end
    if not hit or hit.Position.Y<p.Y-2.15 then issue("gap")
    elseif hit.Position.Y>p.Y+2.15 then issue("high")
    elseif W:Raycast(hit.Position+v(0,.29,0),v(0,4.35,0),dryRay) then issue("clearance") end
   end
  end
 end
end
return samples
