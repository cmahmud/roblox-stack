-- Highwild • ridge galleries and the Rillgate timber span. Reentrant author pass.
return function(parent)
 local W, M, V, C, A, H = workspace, Enum.Material, Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
 assert(game.PlaceId==0 and game.GameId==0 and W:GetAttribute("CCWorldHighwild")==9 and not game:GetService("RunService"):IsRunning())
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Include
 params.FilterDescendantsInstances={W.Terrain}
 params.IgnoreWater=true
 local function ground(x,z)
  local hit=W:Raycast(V(x,495,z),V(0,-560,0),params)
  assert(hit,"missing Highwild terrain at "..x..","..z)
  return hit.Position.Y
 end
 local function group(name)
  local p=Instance.new("Model")
  p.Name=name;p.Parent=parent;return p
 end
 local count=0
 local function part(o,n,cf,size,color,mat,solid,shape)
  local p=Instance.new(shape or "Part")
  p.Name=n;p.Anchored=true;p.Size=size;p.CFrame=cf
  p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
  p.Color=H(color);p.Material=mat;p.CanCollide=(solid==true);p.CanTouch=false;p.CanQuery=(solid==true)
  p.CastShadow=size.Magnitude>2.1 and mat~=M.Neon
  p.Parent=o;count+=1;return p
 end
 local function strut(o,n,a,b,w,t,c,mat,solid)
  local d=b-a; local up=if math.abs(d.Unit.Y)>.98 then V(0,0,1) else V(0,1,0)
  local f=CFrame.lookAt((a+b)*.5,b,up)
  return part(o,n,f,V(w,t,d.Magnitude+.07),c,mat or M.Wood,solid)
 end
 local function lamp(p,c,r,bright)
  local s=Instance.new("PointLight");s.Color=H(c);s.Range=r;s.Brightness=bright;s.Shadows=false;s.Parent=p;return s
 end
 local tim,oak,iron,bronze="533C36","8F573A","473E42","AE7542"
 local o=group("Sootwatch • ore gallery")
 local function pier(x,y,z)
  local surface=ground(x,z)
  local foot=surface-2.9
  if y-foot<1 then return end
  part(o,"Sunk pier",C(x,(y+foot)*.5,z),V(2.42,y-foot,2.42),"5F4E56",M.Basalt,true)
  part(o,"Hewn bearing",C(x,y-.72,z),V(2.92,1.16,2.92),tim,M.Wood,true)
 end
 local function guard(a,b)
  strut(o,"Round-over rail",a+V(0,2.92,0),b+V(0,2.92,0),.38,.42,oak,M.Wood,true)
  local n=math.ceil((b-a).Magnitude/10)
  for i=0,n do
   local q=a:Lerp(b,i/n)
   part(o,"Forged post",C(q+V(0,1,0)),V(.4,4.04,.41),iron,M.Metal,true)
  end
 end
 local function walk(a,b)
  local d=b-a
  local level=CFrame.lookAt(a,V(b.X,a.Y,b.Z))
  local f=CFrame.lookAt((a+b)*.5,b)
  local right=level.RightVector
  part(o,"Pitch plank incline",f*C(0,-.55,0),V(7.6,1.1,d.Magnitude+.47),tim,M.WoodPlanks,true)
  for _,s in {-1,1} do
    guard(a+right*(3.64*s),b+right*(3.64*s))
    part(o,"Flitch",f*C(s*3.48,-.78,0),V(.68,1.25,d.Magnitude+.64),oak,M.Wood,true)
  end
  local j=math.ceil(d.Magnitude/4.7)
  for i=1,j-1 do
   part(o,"Sawn cleat",f*C(0,.02,d.Magnitude*(.5-i/j)),V(6.8,.095,.23),bronze,M.Wood,false)
  end
 end
 local function landing(x,y,z,w,d)
  part(o,"Switchback floor",C(x,y-.76,z),V(w,1.54,d),oak,M.WoodPlanks,true)
 end
 local p1,p2=V(-564,222.05,-658),V(-527,247,-658)
 local p3,p4=V(-527,247,-672),V(-550,264.25,-672)
 local p5,p6=V(-555,264.25,-677),V(-555,274,-694)
 walk(p1,p2)
 landing(-522,247,-665,10.2,24.2)
 guard(V(-517.15,247,-653),V(-517.15,247,-677))
 guard(V(-527,247,-653),V(-517.15,247,-653))
 guard(V(-527,247,-677),V(-517.15,247,-677))
 walk(p3,p4)
 landing(-555,264.25,-672,10.22,10.22)
 guard(V(-559.85,264.25,-677),V(-559.85,264.25,-667))
 guard(V(-559.85,264.25,-667),V(-550,264.25,-667))
 walk(p5,p6)
 landing(-555,274,-700.5,19.4,13.3)
 guard(V(-564.5,274,-694),V(-564.5,274,-707))
 guard(V(-545.5,274,-694),V(-545.5,274,-707))
 guard(V(-564.5,274,-707),V(-545.5,274,-707))
 for _,v in {V(-541,236,-658),V(-522,245.6,-658),V(-522,245.6,-672),V(-555,262.7,-672),V(-555,268,-686)} do
  pier(v.X,v.Y,v.Z)
 end
 for _,x in {-561,-549} do
  pier(x,272.7,-695)
  strut(o,"Overlook knee",V(x,246,-695),V(x,272.6,-706),1.41,1.4,tim)
  local cap=part(o,"Covered beacon",C(x,277.7,-707),V(.85,1.18,.85),"FFC375",M.Neon,false)
  part(o,"Beacon hood",C(x,278.44,-707),V(1.25,.29,1.25),iron,M.Metal,false)
  lamp(cap,"FFA562",12,.7)
 end
 -- A runoff fracture on the exposed southeast cliff, oriented along the
 -- sampled downhill tangent. The bright vein sits inside a cool iron crust.
 local lava=group("Split lip • incandescent seam")
 local samples={
  {-501,-694},{-497,-688},{-491,-682},{-490,-675},{-485,-671},{-484,-665},{-479,-662},
  {-479,-655},{-474,-653},{-469,-647},{-467,-639},{-471,-635},{-470,-631},{-462,-626},{-457,-618}
 }
 local last=nil
 local function burning(p)
  local fire=Instance.new("ParticleEmitter")
  fire.Name="Buoyant flakes";fire.Texture="rbxasset://textures/particles/sparkles_main.dds"
  fire.Rate=2.2;fire.Lifetime=NumberRange.new(.83,2.34);fire.Speed=NumberRange.new(2,6)
  fire.SpreadAngle=Vector2.new(14,14);fire.Acceleration=V(-1.7,4,0)
  fire.Color=ColorSequence.new(H("FFC577"),H("CF502D"));fire.Size=NumberSequence.new(.66,.09)
  fire.Transparency=NumberSequence.new(.1,1);fire.LightEmission=.57;fire.Parent=p
  lamp(p,"FF692D",17,1.17)
 end
 for i,at in samples do
  local x,z=at[1],at[2]
  local current=V(x,ground(x,z)+.57,z)
  if last then
   local d=current-last
   local f=CFrame.lookAt((current+last)/2,current)
   local w=5.5+1.6*math.sin(i*.81)
   part(lava,"Iron crust",f*C(0,-1.36,0),V(w+2.1,2.3,d.Magnitude+1.05),"572E32",M.Basalt,false)
   part(lava,"Vermilion ribbon",f*C(0,-.46,0),V(w,1.28,d.Magnitude+1.18),"C64A25",M.Neon,false)
   local p=part(lava,"Folding core",f*C(0,.09,0),V(w*.41,.52,d.Magnitude+.8),"FF9A44",M.Neon,false)
   if i%3==0 then burning(p) end
  end
  last=current
 end
 for i=1,9 do
  local a=math.pi*i*.66
  local radius=if i<6 then 13 else 25
  local x,z=-544+radius*math.cos(a),-730+radius*.78*math.sin(a)
  local y=ground(x,z)
  local p=part(lava,"Convection cell",C(x,y-.44,z)*A(.018*math.sin(i),a,.02),V(10.43,1.95,14.36),"CB4D23",M.Neon,false)
  if i%3==0 then burning(p) end
 end
 return {parts=count,segments=#samples-1,deck="−555,274,−700.5"}
end
