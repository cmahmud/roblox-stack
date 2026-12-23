assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Requires a stopped local development place")
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==3,"Requires CCWorldBuild 3 branch")
assert(W:FindFirstChild("CCWorld02Signal") and W:FindFirstChild("CCWorld02Heritage") and W:FindFirstChild("CCWorld02Parasol"),"Requires existing settlement layers")
local T=W.Terrain
local V=Vector3.new
local M=Enum.Material
-- Coldwater valley / native authoring field, 4-stud columns in Build03.
-- Coordinates are a design, not copied map data. No runtime worker or cloud assets.
local function clamp(a,b,c)
 return math.min(math.max(a,b),c)
end
local function ease(a,b,x)
 local t=clamp((x-a)/(b-a),0,1)
 return t*t*(3-2*t)
end
local function mix(a,b,t)
 return a+t*(b-a)
end
-- Signed distance outside a rounded rectangle, used only at surveyed interfaces.
local function box(x,z,l,r,n,s,d)
 local u=math.max(l-x,x-r)+d
 local v=math.max(n-z,z-s)+d
 local a=math.max(u,0)
 local b=math.max(v,0)
 return math.sqrt(a*a+b*b)+math.min(math.max(u,v),0)-d
end
local function disk(x,z,u,v,a,b)
 local i=(x-u)/a
 local k=(z-v)/b
 return (math.sqrt(i*i+k*k)-1)*math.min(a,b)
end
local function shelf(h,target,sd,outer)
 return mix(target,h,ease(1.5,outer,sd))
end
-- Sloping ridgelines: two different talus grades with an exposed step between.
local function horn(x,z,u,v,a,b,y,tilt)
 local i=(x-u+tilt*(z-v))/a
 local k=(z-v)/b
 local d=math.sqrt(i*i+k*k)
 if d>1.25 then
  return 0
 end
 return y*(math.max(0,1-d*.86)*.75+.25*(1-ease(.29,.54,d)))
end
local function geography(x,z)
 local u=x+6.2*math.sin(.047*z+.017*x)+2.9*math.sin(.089*x-.053*z)+1.05*math.cos(.16*z+.13*x)
 local v=z+7.0*math.sin(.041*x-.014*z)+3.6*math.cos(.068*z+.037*x)+1.0*math.cos(.16*x-.19*z)
 local crag=math.sin(.109*u+.044*v)+.62*math.sin(.134*v-.043*x)+.39*math.cos(.163*x+.078*z)
 local band=3.8*math.sin(.033*u-.04*v)+2.4*math.cos(.069*v+.015*x)+1.2*math.cos(.059*u-.07*v)
 local radius=math.sqrt(((u-69)/241)^2+((v+31)/185)^2)
 local outer=math.min(x+308,476-x,z+340,300-z)
 -- Main divide. Stagger buttresses so a player walking around the lake sees
 -- distinct shoulders, not a ring of identical radial peaks or a flat ocean rim.
 local ridge=29*ease(.8,1.29,radius)+11*ease(1.08,1.32,radius)
 local west=math.max(horn(u,v,-159,-182,77,121,112,.38),horn(u,v,-200,-61,109,122,94,-.42),horn(u,v,-157,61,108,86,78,-.23),horn(u,v,-230,72,94,100,108,.52))
 local north=math.max(horn(u,v,-42,-192,96,91,97,-.56),horn(u,v,40,-233,108,114,75,.34),horn(u,v,117,-246,95,76,121,.35),horn(u,v,197,-229,93,110,92,-.4))
 local east=math.max(horn(u,v,298,-192,101,103,112,.44),horn(u,v,338,-91,112,147,93,-.38),horn(u,v,373,52,95,133,119,.26),horn(u,v,334,139,119,101,74,-.2))
 local south=math.max(horn(u,v,-77,165,105,121,106,.2),horn(u,v,28,151,90,93,79,.18),horn(u,v,127,204,113,108,105,-.33),horn(u,v,220,176,89,110,91,-.28),horn(u,v,285,205,75,93,108,.58))
 local ridgeH=math.max(west,north,east,south,ridge)
 local h=7+math.max(0,ridgeH+band*.86+crag*1.65)+3*math.sin(u*.027)*math.sin(v*.029)
 -- Inner cliff toes: broken benches leave terrain for a shore path on both sides.
 h=math.max(h,7+22*ease(105,134,-v)+16*ease(138,154,-v)+band+crag*1.9-35*ease(16,68,u))
 h=math.max(h,9+23*ease(87,117,v)+14*ease(121,144,v)+band+crag*1.12-14*ease(72,162,u))
 h=math.max(h,8+22*ease(256,295,u)+20*ease(301,310,u)+band*.68+crag*1.9)
 h=math.max(h,6+17*ease(71,116,-u)+24*ease(131,164,-u)+band+crag*.91)
 -- Cascade shelf rises behind the falls; a throat cuts into its base below.
 local headwall=math.max(0,1-((x+127)/56)^2-((z+147)/51)^2)
 local westwall=math.max(0,1-((x+157)/49)^2-((z+107)/58)^2)
 h=math.max(h,88*headwall+5+band*.53,62*westwall+4+band*.71)
 h=clamp(h+math.min(2.5,math.max(0,h-17)*.04)*math.sin(.33*h+u*.03),2.5,127.2)
 -- Original circulation water, slanted southern sound, upper tarn, two tributaries.
 local shore=math.min(disk(u,v,94,-69,38,116),disk(u,v,68,-156,68,57),disk(u,v,141,12,105,26))
 shore=math.min(shore,disk(u,v,137,-101,64,19),disk(u,v,-70,-22,59,27),disk(u,v,-110,-61,20,42))
 shore=math.min(shore,disk(u,v,-23,-38,57,12),disk(u,v,-30,10,21,58),disk(u,v,1,54,41,14))
 shore=math.min(shore,disk(u,v,77,49,10,31),disk(u,v,193,-54,26,51),disk(u,v,242,-5,64,34))
 -- Flood plains under old masonry; preserve undercroft water at the two crossings.
 h=mix(-10,mix(math.min(h,5+math.max(0,shore)*.59),h,ease(8,30,shore)),ease(-10,11,shore))
 -- Warm broken escarpments with rounded grass benches below the cold divide.
 local bandstep=(h-3)%13
 local bench=h-bandstep+13*ease(3.9,10.6,bandstep)
 h=mix(h,bench,.73*ease(9,25,h)*(1-ease(56,76,h)))
 -- Frame the low waterfall mouth with two rocky banks. Maintain walk clearance.
 h=shelf(h,1.55+crag*.37,box(x,z,-144,-86,-128,-84,0),8.1)
 h=shelf(h,4.7+crag*.52,box(x,z,-143,-124,-85,-63,0),12)
 h=shelf(h,3.15+crag*.55,box(x,z,-99,-89,-84,-62,0),14)
 -- Lower masonry and upper banks blend to terrain, not exposed over ocean.
 h=shelf(h,2.05+.12*crag,box(x,z,-89,-29,-96,-57,0),17.5)
 h=shelf(h,2.05+.12*crag,box(x,z,-7,51,-96,-54,0),17.5)
 h=shelf(h,3.05+.12*crag,box(x,z,118,166,-152,-121,0),14)
 h=shelf(h,13.73+.15*crag,box(x,z,205,241,-152,-93,0),22)
 h=shelf(h,2.55+clamp((x-166)*.28,0,10.9),box(x,z,165,207,-141,-126,0),10)
 h=shelf(h,clamp((-z-51)*.305,.025,12.7),box(x,z,211,224,-93,-49,1),8)
 h=shelf(h,.94+.08*crag,box(x,z,149,198,-86,-67,2),10)
 h=shelf(h,.08,box(x,z,117,165,-58,-11,0),14)
 h=shelf(h,.06,box(x,z,163,234,-51,-38,0),11)
 -- East lodge grade tied to gallery threshold at x=172; leave 1+ stud footing.
 h=shelf(h,clamp(1.8+(x-177)*.18,1.8,7.95),box(x,z,173,273,33,102,0),18.5)
 h=shelf(h,.08,box(x,z,84,139,40,89,0),16)
 h=shelf(h,.08,box(x,z,134,173,51,85,0),7)
 h=shelf(h,.08,box(x,z,-16,40,-34,35,0),16)
 h=shelf(h,.08,box(x,z,37,72,-29,25,0),12)
 h=shelf(h,.09,box(x,z,51,66,23,70,0),12)
 -- All the following are water clearances; they only lower the profile.
 h=math.min(h,-9+math.max(0,box(x,z,69,118,-58,-3,0))*1.7)
 h=math.min(h,-9+math.max(0,box(x,z,60,113,-117,-55,0))*1.7)
 h=math.min(h,-8+math.max(0,box(x,z,75,178,-5,29,0))*1.7)
 h=math.min(h,-8+math.max(0,box(x,z,91,171,-114,-90,1))*1.7)
 h=math.min(h,-8+math.max(0,box(x,z,116,137,-117,-58,2))*1.7)
 h=math.min(h,-8+math.max(0,box(x,z,-136,-100,-94,-62,1))*2.0)
 h=math.min(h,-8+math.max(0,box(x,z,-29,-7,-91,-56,0))*1.65)
 h=math.min(h,-8+math.max(0,box(x,z,37,54,-51,-34,1))*1.72)
 h=math.min(h,-8+math.max(0,box(x,z,-36,-16,-13,26,1))*1.72)
 h=math.min(h,-7+math.max(0,box(x,z,67,84,53,69,1))*1.87)
 -- The shelf behind the falls is steep intact rock, never a sea-level slab.
 h=shelf(h,math.min(2.12,h),box(x,z,-144,-87,-127,-84,0),6)
 local crest=math.max(headwall*95+5+band*.56,westwall*66+6+band*.58)
 h=math.max(h,math.max(0,crest)*math.max(ease(128,133.7,-z),ease(145,150,-x))*1.15-16)
 h=mix(-15,h,ease(-1,40,outer))
 return h
end
assert(not W:GetAttribute("CC03ValleyField"),"Valley already present")
local oldRegion=Region3.new(V(88,-12,-32),V(92,4,-28))
local base,depth=T:ReadVoxels(oldRegion,4)
assert(base[1][3][1]==M.Water and depth[1][3][1]>.56 and base[1][4][1]==M.Air,"Unexpected Build02 lake baseline")
local columns,wet,rock,snow,high=0,0,0,0,0
local X,Z=-308,-340
local nx,nz=196,160
local map={}
for i=0,nx+1 do
 local row={}
 for k=0,nz+1 do
  local x,z=X+i*4-2,Z+k*4-2
  local h=geography(x,z)
  if x>=72 and x<=116 and z>=-57 and z<=-4 then assert(h<=-9,"Check navigation corridor") end
  if x>=52 and x<=66 and z>=24 and z<=69 then assert(h<.20,"Check southern road") end
  if x>=213 and x<=267 and z>=35 and z<=100 then assert(h<8.35 and h>7.4,"Check lodge grade") end
  high=math.max(high,h)
  row[k]=h
 end
 map[i]=row
end
local function beds(y,s)
 if y>63+s then return M.Rock end
 if y>43+s then return M.Slate end
 if y>23+s then return M.Sandstone end
 return M.Limestone
end
local function finish(x,z,h,grade,band)
 local ice=82+5*math.sin(.052*x+.022*z)+3*math.sin(.109*z+.031*x)
 if h>ice and (grade<1.56 or h>ice+10) then return M.Snow end
 if h>62+band then return grade<.72 and M.Rock or M.Slate end
 if h>1.04 and grade<.88 then
  if h>50 and grade>.42 then return M.Rock end
  if math.sin(.041*x+.039*z)+math.sin(.071*z-.03*x)>.67 then return M.LeafyGrass end
  return M.Grass
 end
 if h<1.70 and grade<.48 then return M.Ground end
 return beds(h,band)
end
-- 28 x 40 columns at a time. Preserve any inherited non-water voxel. Channel
-- depth samples copy the old water recipe, including its top occupancy.
local kept=0
local cells=0
local t0=os.clock()
for i0=1,nx,28 do
 for k0=1,nz,40 do
  local startX,startZ=X+(i0-1)*4,Z+(k0-1)*4
  local w,d=math.min(28,nx+1-i0),math.min(40,nz+1-k0)
  local reg=Region3.new(V(startX,-16,startZ),V(startX+w*4,132,startZ+d*4))
  local mats,occ=T:ReadVoxels(reg,4)
  for i=1,w do
   local ix=i+i0-1
   local x=startX+i*4-2
   local mm,oo=mats[i],occ[i]
   for k=1,d do
    local iz=k+k0-1
    local z=startZ+k*4-2
    local h=map[ix][iz]
    local gx=map[ix+1][iz]-map[ix-1][iz]
    local gz=map[ix][iz+1]-map[ix][iz-1]
    local grade=math.sqrt(gx*gx+gz*gz)/8
    local band=3.1*math.sin(.032*x+.018*z)+1.2*math.cos(.075*z-.05*x)
    local skin=finish(x,z,h,grade,band)
    local outside=math.min(x+308,476-x,z+340,300-z)<18
    local water=h<-.72 and not outside
    columns+=1
    if water then wet+=1 end
    if skin==M.Snow then snow+=1 end
    if h>=55 then rock+=1 end
    for j=1,math.max(4,math.ceil((h+16)/4)) do
     local y=-16+(j-1)*4
     if mm[j][k]~=M.Air and mm[j][k]~=M.Water and oo[j][k]>.001 then
      kept+=1
     elseif water and j>1 and (j==4 or y+2>h) then
      mm[j][k]=base[1][j-1][1]
      oo[j][k]=depth[1][j-1][1]
     elseif h>y then
      local fill=clamp((h-y)*.25,0,1)
      local nearSurface=h-y<=4.6
      mm[j][k]=nearSurface and skin or beds(y+2,band)
      oo[j][k]=water and 1 or fill
      cells+=1
     else
      mm[j][k]=M.Air
      oo[j][k]=0
     end
    end
   end
  end
  T:WriteVoxels(reg,4,mats,occ)
 end
end
-- Terrain tints only. Leave all part palettes and weather settings intact.
for name,tint in pairs({
 Grass="599442",LeafyGrass="417F42",Ground="A58B65",Limestone="98735E",Sandstone="A4705D",
 Rock="74869A",Slate="5A697E",Snow="DEEAF2"
}) do T:SetMaterialColor(M[name],Color3.fromHex(tint)) end
W:SetAttribute("CC03ValleyField","Coldwater 03.1")
W:SetAttribute("CC03PeakGrade",high)
W:SetAttribute("CC03ValleyColumns",columns)
return {columns=columns,wetColumns=wet,peak=high,above55=rock,snow=snow,newSolidCells=cells,oldSolidRetained=kept,seconds=os.clock()-t0,waterAtTop=depth[1][3][1]}

