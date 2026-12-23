return function(parent,groundAt)
 local V,C,M,H=Vector3.new,CFrame.new,Enum.Material,Color3.fromHex
 local CS=game:GetService("CollectionService")
 local function p(n,x,y,z,a,b,c,co,m,solid,rot)
  local q=Instance.new("Part");q.Name=n;q.Size=V(a,b,c);q.CFrame=C(x,y,z)*(rot or C());q.Color=H(co);q.Material=M[m]
  q.Anchored=true;q.CanCollide=solid==true;q.CanQuery=q.CanCollide;q.CanTouch=false;q.TopSurface=Enum.SurfaceType.Smooth;q.BottomSurface=Enum.SurfaceType.Smooth;q.Parent=parent;return q
 end
 local function lodge(n,x,y,z,r)
  local c="B1875A";local wall="DAAC67";local beam="643D2B"
  p(n.." foundation",x,y-1.8,z,20,3.8,15,"795D4A","Slate",true)
  p(n.." sandstone front ground",x,y+.16,z,20,.35,15,"A88D69","Cobblestone",true)
  p(n.." cottage",x,y+4.22,z,15,8.1,11,wall,"WoodPlanks",true)
  p(n.." cornice",x,y+3.7,z,15.3,.31,11.3,c,"Wood",false)
  for _,sx in {-7.35,7.35} do for _,sz in {-5.43,5.43} do
   p("Exposed timber corner",x+sx,y+4.25,z+sz,.53,8.3,.53,beam,"Wood",false)
  end end
  for _,side in {-1,1} do
   p("Heavy cottage gable",x,y+9.35,z+3.26*side,16,.40,7.53,r,"WoodPlanks",false,CFrame.Angles(side*math.rad(27),0,0))
   p("Gable ridge cap",x,y+11,z,16.4,.31,.42,beam,"Wood",false)
   p("Timber at roofline",x,y+7.89,z+6.23*side,16.1,.43,.40,beam,"Wood",false)
  end
  for _,wx in {-4.4,4.2} do
   p("Lovely old window jamb",x+wx,y+4.5,z-5.57,2.8,2.96,.24,beam,"Wood",false)
   p("Gold lit panes",x+wx,y+4.53,z-5.72,2.38,2.55,.074,"E9BF62","SmoothPlastic",false)
   p("Window muntin",x+wx,y+4.54,z-5.81,.16,2.53,.09,beam,"Wood",false)
   p("Window crosspiece",x+wx,y+4.53,z-5.81,2.38,.17,.09,beam,"Wood",false)
  end
  p("Painted oak door lintel",x,y+2.62,z-5.64,3.6,5.0,.33,beam,"Wood",false)
  p("Painted oak entry",x,y+2.58,z-5.83,3.08,4.68,.11,"8A573D","WoodPlanks",false)
  p("Door latch",x+.95,y+2.34,z-5.94,.21,.24,.19,"BC8740","Metal",false)
  p("Sheeted stone flue",x+4.85,y+9.30,z+1.5,1.8,6.2,1.75,"906955","Slate",false)
  p("Flue cap",x+4.85,y+12.4,z+1.5,2.2,.5,2.1,"584740","Slate",false)
  local stem=p("Swing hook",x-1.95,y+5.1,z-6.38,.12,1.0,.12,"6B482E","Metal",false)
  local a=p("Hanging amber lantern",x-1.95,y+4.38,z-6.38,.38,.83,.41,"E5A951","SmoothPlastic",false)
  local b=p("Lidded lantern",x-1.95,y+4.93,z-6.38,.56,.24,.55,"745039","Metal",false)
  for _,q in {a,b,stem} do q:SetAttribute("Center",V(x-1.95,y+5.53,z-6.38));q:SetAttribute("Phase",.65);q:SetAttribute("Amplitude",.065);CS:AddTag(q,"CC05Sway") end
 end
 -- Ridge homes are landmarks, not through-route obstacles.
 lodge("Mossbank Keeper",105,17.35,266,"426C58")
 lodge("Survey cabin",72,16.45,265,"854938")
 -- Tall cap clusters break up distance silhouettes while preserving the far-bank path.
 local function cluster(x,y,z,s,col)
  p("Giant cream mushroom stalk",x,y+2.45*s,z,1.9*s,4.9*s,1.85*s,"D6AB78","SmoothPlastic",false,CFrame.Angles(0,0,-.08))
  for j=1,3 do
   local d=6.1-.9*(j-1)
   local q=p("Spotted mushroom cap",x,y+(4.65+.62*(j-1))*s,z,(.67-.11*j)*s,d*s,d*s,col,"SmoothPlastic",false,CFrame.Angles(0,0,math.pi/2))
   q.Shape=Enum.PartType.Cylinder
  end
  for j=1,3 do
   local q=p("Cream scale on cap",x+math.cos(j*2)*1.7*s,y+6.0*s,z+math.sin(j*2)*1.7*s,.1*s,.62*s,.62*s,"EBD19D","SmoothPlastic",false,CFrame.Angles(0,0,math.pi/2));q.Shape=Enum.PartType.Cylinder
  end
 end
 for _,x in {{51,256,1.3},{85,259,.82},{99,257,1.56},{123,244,1.1},{118,253,.60}} do
  local y=groundAt(x[1],x[2]);if y then cluster(x[1],y,x[2],x[3],x[3]>1.2 and "A84835" or "CB8147") end
 end
 return {homes=2,parts=#parent:GetChildren()}
end
