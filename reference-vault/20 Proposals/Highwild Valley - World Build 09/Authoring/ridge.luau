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
 local function footing(o,x,z,h,r,col)
   local y=ground(x,z)
   if h-y>.35 then
    local low=y-5
    part(o,"Rock socket",C(x,(h+low)/2,z),V(r,h-low,r),col,M.Rock,true)
    part(o,"Saddle course",C(x,h-.28,z),V(r+.55,1.12,r+.55),"775A51",M.Cobblestone,true)
   end
 end
 local timber,bronze,cedar,iron="5F4137","C98545","8C5135","414251"
 local function gallery(o,a,b,width,col,hand,begin)
  local cf=CFrame.lookAt((a+b)/2,b)
  local len=(b-a).Magnitude
  local function P(x,y,z) return cf*V(x,y,z) end
  part(o,"Walkable joist deck",cf*C(0,-.66,0),V(width,1.32,len+.45),col,M.WoodPlanks,true)
  local n=math.ceil(len/8.3)
  for _,side in {-1,1} do
   local x=side*(width/2-.23)
   part(o,"Dovetailed girder",cf*C(x,-1.12,0),V(.65,1.44,len+.24),timber,M.Wood,true)
   if hand=="both" or side==hand then
    local z0=len*.5-(begin or 0); local z1=-len*.5
    strut(o,"Larch handrail",P(x,3.2,z0),P(x,3.2,z1),.41,.46,cedar,M.Wood,true)
    for i=0,n do
     local z=z0+(z1-z0)*i/n
     part(o,"Battered post",cf*C(x,1,z),V(.51,4.7,.56),timber,M.Wood,true)
     if i==n or i==0 then part(o,"Ferrule",cf*C(x,3.58,z),V(.65,.24,.67),bronze,M.Metal,false) end
    end
   end
  end
 end
 local east=group("Glassmouth • rim lookout")
 local a,b,c,d=V(288,251.5,-175),V(314,251.8,-175),V(327,252,-175),V(327,252,-193)
 gallery(east,a,b,7.2,"925B40",1,4.4)
 gallery(east,b,c,7.2,"925B40",1)
 gallery(east,c,d,7.2,"925B40",false)
 -- bridge elbow cannot be allowed to cut away the landing corner
 part(east,"Knee platform",C(327,251.35,-175),V(7.4,1.28,7.4),"7F553D",M.WoodPlanks,true)
 for _,x in {299,316,327} do
  footing(east,x,-175,240,5,"646176")
  for _,sg in {-1,1} do
   strut(east,"Gallery brace",V(x,236,-175),V(x+sg*4,250.25,-175),1.28,1.28,timber)
  end
 end
 local west=group("Coalheart • south balcony")
 local j,k,l,m=V(-242,274.5,-151),V(-252,274,-135),V(-286,263,-124),V(-313,249.83,-127.95)
 gallery(west,j,k,6.89,"9C563A",false)
 gallery(west,k,l,8.65,"91533B",-1,1.25)
 gallery(west,l,m,8.65,"91533B",-1,1.25)
 for _,q in {k,V(-269,268.5,-129.5),l} do
  footing(west,q.X,q.Z,q.Y-1.77,4.66,"6A5056")
  for _,sg in {-1,1} do
   strut(west,"Balcony elbow",q+V(0,-12,0),q+V(sg*5,-2.2,0),1.28,1.28,timber)
  end
 end
 -- Suspended pedestrian crossing with separated handrails and a single
 -- traversable slab. Load transfers through two kingposts into the rock toes.
 local g=group("Rillgate • meltwater crossing")
 part(g,"Trestle boards",C(-4,175.23,-510),V(79.5,1.5,10.6),"A8744F",M.WoodPlanks,true)
 for k=0,19 do
  local x=-42+k*4
  part(g,"Cross grain",C(x,175.99,-510),V(.125,.097,10.1),"704738",M.Wood,false)
 end
 for _,x in {-39.5,31.5} do
  for _,s in {-1,1} do
   local z=-510+s*4.92
   footing(g,x,z,174.2,3,"635665")
   part(g,"Pair of kingposts",C(x,180.5,z),V(1.16,15.24,1.21),timber,M.Wood,true)
   part(g,"Copper crown",C(x,188.25,z),V(1.52,.57,1.52),bronze,M.Metal,false)
   local tie=part(g,"Frosted lantern",C(x,181.1,z-s*.04),V(1.28,1.42,1.25),"FFC872",M.Neon,false)
   lamp(tie,"FFB75F",12,.7)
  end
  part(g,"Crosspiece",C(x,186.5,-510),V(1.02,1.13,13.6),cedar,M.Wood,true)
 end
 for _,s in {-1,1} do
  local z=-510+s*4.96
  local function rope(t)
   return V(-39.5+71*t,181.5+5.52*(2*t-1)^2,z)
  end
  part(g,"Sill",C(-4,174.32,z),V(78.4,1.55,1.03),timber,M.Wood,true)
  part(g,"Handrail",C(-4,179.05,z),V(74,.48,.46),cedar,M.Wood,true)
  for i=1,10 do
   local u,v=(i-1)/10,i/10
   local p,q=rope(u),rope(v)
   strut(g,"Braided cable",p,q,.37,.37,iron,M.Metal,false)
   if i<10 then strut(g,"Rope downstay",V(q.X,174,z),q,.26,.28,"81543A",M.Wood,true) end
   local x0,x1=p.X,q.X
   strut(g,"Warren brace",V(x0,174.5-(i%2)*4,z),V(x1,174.5-((i+1)%2)*4,z),.61,.67,cedar)
  end
  part(g,"Underslung chord",C(-4,170.48,z),V(71.72,.7,.7),timber,M.Wood,false)
 end
 local vent=group("Scoria • the ember bowl")
 local rng=Random.new(9042026)
 local function range(a,b) return rng:NextNumber(a,b) end
 -- Crowned by shattered columnar basalt. Each joint is sunk into native rock.
 for i=1,24 do
  local a=i*math.pi/12+.14
  local x,z=-544+math.cos(a)*60,-730+math.sin(a)*51
  if (z< -688 or x< -565 or x> -516) then
   local y=ground(x,z)
   local h=range(8,24)+(z< -750 and 10 or 0)
   local cf=C(x,y+h/2-6,z)*A(range(-.14,.14),a,range(-.13,.13))
   part(vent,"Weathered joint",cf,V(range(5.2,10.5),h+13,range(5.4,10.8)),if i%3==0 then "63515B" else "453D4D",M.Basalt,true)
  end
 end
 local plumes=0
 for _,p in {{-544,-729},{-561,-745},{-533,-712},{-526,-736},{-557,-721}} do
  local x,z=p[1],p[2]
  local y=ground(x,z)
  local ember=part(vent,"Magma window",C(x,y-.37,z)*A(0,range(-1,1),0),V(range(4,9),1.7,range(4,8)),"E76732",M.Neon,false)
  lamp(ember,"FF753B",20,1.27)
  local smoke=Instance.new("ParticleEmitter")
  smoke.Name="Rising ash"
  smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
  smoke.Color=ColorSequence.new(H("DB8C67"),H("534257"))
  smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.28,.56),NumberSequenceKeypoint.new(1,1)})
  smoke.Size=NumberSequence.new(3,24)
  smoke.Lifetime=NumberRange.new(3.6,5.6);smoke.Speed=NumberRange.new(6,11);smoke.Rate=3
  smoke.Acceleration=V(1.5,1.8,-.4);smoke.SpreadAngle=Vector2.new(13,13);smoke.RotSpeed=NumberRange.new(-24,22)
  smoke.Parent=ember;plumes+=1
 end
 local frost=group("Rime • sheared blue ice")
 for i=1,16 do
  local x,z=494+i*3+math.sin(i*.76)*29,-641+i*12
  local y=ground(x,z)
  local h=range(9,34)
  local cf=C(x,y+h*.44-7,z)*A(.18,range(-.36,.46),range(-.24,.24))
  local size=V(range(6,12),h+15,range(10,18))
  part(frost,"Ancient serac",cf,size,if i%3==0 then "85ABB9" else "749AAC",M.Glacier,true)
  part(frost,"Top drift",cf*C(0,size.Y*.5+.28,0),V(size.X+.7,1.51,size.Z+.36),"D8E4E4",M.Snow,true)
 end
 return {parts=count,meltSpan=76,denGalleries=2,vents=plumes}
end

