-- Read-only: after crossing.luau on Build 02. Tests walking envelope, not avatar physics.
local W=workspace
local ct=assert(W:FindFirstChild("CCWorld02Heritage"))
local ex=assert(W:FindFirstChild("CC Expansion"))
local V,Y=Vector3.new,Vector3.yAxis
local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={ct,ex};rp.RespectCanCollide=true;rp.IgnoreWater=true
-- The two end caps of Build 01's descending trestle sit at z=-40.8 and extend to
-- z=-41.16. Follow the pale path 0.75 stud north as we pass through the eastern cut.
-- Same 3.56-stud half-clearance to the old landing. "link" checks an additional,
-- narrower return line through Build 01's garden between the bench and oak trunks.
local routes={
 link={V(151,.86,-45.25),V(149,.86,-45.25),V(149,.86,-50.25),V(125,.86,-50.25)},
 main={V(125,.84,-21.1),V(125,.84,-55.76),V(125,4,-78),V(125,4,-121),V(125,4,-134),V(166,4,-134),V(205,15,-134),V(217,15,-134),V(217,15,-93),V(217,.86,-50),V(217,.86,-44.5),V(170,.86,-44.5),V(164,.86,-45.25),V(151,.86,-45.25)},
 lookout={V(217,15,-100.5),V(121,15,-100.5)},
 lower={V(154.5,4,-134),V(154.5,4,-121),V(154.5,2,-78),V(154.5,2,-72.5),V(180,2,-72.5),V(180,2,-67),V(180,.86,-50),V(180,.86,-44.5)},
 cove={V(180,2,-72.5),V(180,2,-79.5),V(191.5,2,-79.5)},
 workshop={V(144,4,-134),V(144,4.16,-142)}
}
local report={routes={},floors=0,blocked=0,missing=0,sideLines=0,failures={},minNormal=1,parts=0,external=0,off=0}
local function problem(which,key,at,what)
 report[which]+=1
 if #report.failures<18 then table.insert(report.failures,key.." / "..which.." @ "..tostring(at).." : "..tostring(what)) end
end
for key,nodes in pairs(routes) do
 local rc={length=0,stations=0}
 for i=2,#nodes do
  local a,b=nodes[i-1],nodes[i]
  local dxz=V(b.X-a.X,0,b.Z-a.Z)
  local n=math.max(1,math.ceil(dxz.Magnitude/1.04))
  local side=dxz.Unit:Cross(Y)
  local lateral=if key=="link" or key=="cove" or key=="workshop" then 1.53 elseif key=="main" and i==2 then 2.6 else 3.56
  rc.length+=(b-a).Magnitude
  for j=0,n do
   rc.stations+=1
   local pos=a:Lerp(b,j/n)
   for _,offset in ipairs({-lateral,0,lateral}) do
    local k=pos+side*offset
    local floor=W:Raycast(k+Y*.80,-Y*1.52,rp)
    if not floor or floor.Normal.Y<.88 or math.abs(floor.Position.Y-k.Y)>.28 then
     problem("missing",key,k,floor and floor.Instance.Name or "no floor")
    else
     report.floors+=1;report.minNormal=math.min(report.minNormal,floor.Normal.Y)
     local clear=W:Raycast(floor.Position+Y*.18,Y*6.00,rp)
     if clear then problem("blocked",key,k,clear.Instance.Name) end
    end
   end
   for _,h in ipairs({1.4,4.7}) do
    local cross=W:Raycast(pos+Y*h-side*lateral,side*lateral*2,rp)
    report.sideLines+=1
    if cross then problem("blocked",key,pos,cross.Instance.Name.." at "..tostring(cross.Position)) end
   end
  end
 end
 report.routes[key]=rc
end
for _,p in ipairs(ct:GetDescendants()) do
 if p:IsA("BasePart") then
  report.parts+=1
  if not p.Anchored then report.off+=1 end
 end
 if p:IsA("MeshPart") or p:IsA("LuaSourceContainer") or p:IsA("Decal") or p:IsA("Sound") then report.external+=1 end
end
report.ok=report.parts==ct:GetAttribute("AuthoredPartCount") and report.off==0 and report.external==0 and report.blocked==0 and report.missing==0
return report

