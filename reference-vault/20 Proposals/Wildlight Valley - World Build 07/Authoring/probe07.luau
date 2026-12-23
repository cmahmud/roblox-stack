local mode=MODE
local W=workspace
local root=W["CC07 Wildlight"]
local CS=game:GetService("CollectionService")
local function vector(v) return {x=v.X,y=v.Y,z=v.Z} end
local function state()
 local out={}
 local part
 if mode=="wild" then
  local s=assert(root:FindFirstChild("WildwoodFauna07",true))
  local ID={{"Bramble",{"Head","Nose"}},{"Sorrel",{"Head","Nose"}},{"Lantern",{"Head","Mask"}},{"Painted wing 5",{"Left","Forewing"}},{"Blueback 1",{"Blue back"}}}
  for _,q in ID do
   local o=s:FindFirstChild(q[1],true)
   if o then for _,sub in q[2] do o=o and o:FindFirstChild(sub,true) end end
   if o and o:IsA("BasePart") then out[q[1]]={p=vector(o.Position),cf=tostring(o.CFrame)} end
  end
 elseif mode=="aquatic" then
  local a=assert(root:FindFirstChild("CC07Reedglass",true))
  out.active=a:GetAttribute("AquaticReady");out.event=a:GetAttribute("SurfaceEvent")
  for _,n in {"Saffron 1","Fernback"} do
   local m=a:FindFirstChild(n,true)
   if m and m:IsA("Model") then out[n]=vector(m:GetPivot().Position) end
  end
 elseif mode=="dragon" then
  local s=assert(root:FindFirstChild("CC07Dragons",true))
  for _,n in {"Ember","Rime","Tempest"} do
   local o=s:FindFirstChild(n);local p=o and o:FindFirstChild("Keeled chest",true)
   if p then out[n]={p=vector(p.Position),state=o:GetAttribute("State"),sighs=o:GetAttribute("Sighs"),landings=o:GetAttribute("Landings"),exhaling=o:GetAttribute("Exhaling")} end
  end
 elseif mode=="weather" then
  local d=W:FindFirstChild("CC07 local light drizzle");local L=game:GetService("Lighting")
  local c=W.Terrain:FindFirstChildOfClass("Clouds")
  out={hour=L.ClockTime,exposure=L.ExposureCompensation,ambient=tostring(L.Ambient),diffuse=L.EnvironmentDiffuseScale,water=W.Terrain.WaterReflectance,cover=c and c.Cover,shelter=d and d:GetAttribute("Sheltered"),rain=d and d:GetAttribute("RainStrength"),stripes=d and d:GetAttribute("VisibleStreaks")}
 elseif mode=="audio" then
  for _,group in {"CC07 Soundscape","CC07 Verified shop ambience"} do
   local f=W:FindFirstChild(group);local g={};out[group]=g
   if f then
    for _,p in f:GetDescendants() do
     if p:IsA("Sound") and (p.Playing or p.IsLoaded) then
      g[p.Parent.Name]={loaded=p.IsLoaded,playing=p.Playing,position=p.TimePosition,gain=p.Volume}
     end
    end
   end
  end
 end
 return out
end
local first=state();local elapsed=SPAN
for i=1,SAMPLES-1 do
end
task.wait(elapsed)
return {first=first,last=state(),clock=W:GetServerTimeNow()- (W:GetAttribute("CC07WorldEpoch") or W:GetServerTimeNow())}
