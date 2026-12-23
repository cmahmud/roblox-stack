-- Native camera-fit miniatures. All geometry is local and held only while the surface is open.
local function perspective(host,name)
	local v=Instance.new("ViewportFrame");v.Name=name;v.BackgroundTransparency=1;v.BorderSizePixel=0;v.Active=false
	v.Ambient=C("9CAAB5");v.LightColor=C("FFF4DD");v.LightDirection=Vector3.new(.53,-.86,.74)
	scale(v,0,0,1,1);v.Parent=host
	local cam=Instance.new("Camera");cam.FieldOfView=22;cam.Parent=v;v.CurrentCamera=cam
	local base=Instance.new("Model");base.Name="Local miniature";base.Parent=v
	local hinge=Instance.new("Model");hinge.Name="Lid";hinge.Parent=base
	local gates={Instance.new("Model"),Instance.new("Model")};for _,g in gates do g.Parent=base end
	local cf,rot=CFrame.new,CFrame.Angles
	local function part(col,x,y,z,sx,sy,sz,a,onLid,shape,met,movable)
		local q=Instance.new("Part");q.Name=onLid and "Lid detail" or "Enamel"
		q.Anchored=true;q.CastShadow=false;q.CanCollide=false;q.CanTouch=false;q.CanQuery=false
		q.Size=Vector3.new(sx,sy,sz);q.CFrame=cf(x,y,z)*(a or CFrame.identity)
		q.Color=col;q.Material=met and Enum.Material.Metal or Enum.Material.SmoothPlastic
		if shape then q.Shape=shape end
		q.TopSurface=Enum.SurfaceType.Smooth;q.BottomSurface=Enum.SurfaceType.Smooth
		q.Parent=movable and gates[movable] or onLid and hinge or base
		return q
	end
	local function lens(half,center,left)
		local focal=half/math.tan(math.rad(cam.FieldOfView/2))
		local target=Vector3.new(0,center or 0,0)
		cam.CFrame=CFrame.lookAt(target+Vector3.new(left or .46,.34,1).Unit*focal,target)
	end
	return part,lens,hinge,gates,v
end
local function buildCase(host,n,large,animated)
	local P,lens,lid,gates,vp=perspective(host,"CaseModel")
	local v=Vector3.new
	local R=CFrame.Angles
	local paint=paints[n]
	local rail=n>=5 and C("E8A33C") or n==1 and C("634B30") or C("233648")
	local silver=n>=5 and C("D8B468") or C("B1C0CE")
	local light=paint:Lerp(white,.21)
	local dark=paint:Lerp(ink,.47)
	local w=({3.28,3.75,4.38,3.06,4.26,3.70,4.38})[n]
	local h=({2.08,1.44,1.08,2.72,1.58,2.06,1.66})[n]
	local d=({2.56,2.44,2.32,2.25,2.52,2.75,2.67})[n]
	local t=({.45,.5,.32,.46,.91,.76,.78})[n]
	local z=d/2
	local cylinder=Enum.PartType.Cylinder
	local function face(col,x,y,zz,r,l)
		P(col,x,y,zz,l,r,r,R(0,math.pi/2,0),false,cylinder,true)
	end
	local function panel(c,yy,sx,sy,sz,l)
		if n==2 then
			P(c,0,yy,0,sx*.7,sy,sz,nil,l)
			P(c,0,yy,0,sx,sy,sz*.62,nil,l)
			for _,s in {-1,1} do for _,u in {-1,1} do
				P(c,s*sx*.365,yy,u*sz*.32,sx*.246,sy,sz*.162,R(0,s*u*.75,0),l)
			end end
		else P(c,0,yy,0,sx,sy,sz,nil,l) end
	end
	panel(dark,-h/2,w,h,d)
	panel(rail,-h+.02,w+.09,.16,d+.09)
	panel(ink,0,w+.08,.12,d+.08)
	panel(silver,.10,w+.105,.074,d+.105,true)
	local edge=n==6 and w*.393 or w*.407
	if n==5 then
		for j=-4,4 do
			local a=math.rad(j*16)
			P(paint,0,.12+t*math.cos(a),z*math.sin(a),w,.19,.47,R(a,0,0),true)
			for _,sign in {-1,1} do
				P(rail,sign*edge,.12+(t+.105)*math.cos(a),(z+.10)*math.sin(a),.245,.18,.47,R(a,0,0),true)
			end
		end
		P(paint,0,.35,0,w,.46,d*.935,nil,true)
		P(paint,0,.62,0,w,.38,d*.70,nil,true)
	elseif n==7 or n==6 then
		for j=1,3 do
			panel(j==2 and rail or paint,.13+t*(j-.5)/3,w*(1-.091*(j-1)),t/3+.01,d*(1-.055*(j-1)),true)
		end
		if n==7 then
			for _,s in {-1,1} do P(rail,s*w*.386,.58,0,.53,.85,d+.04,R(0,0,s*.34),true) end
		end
	else
		panel(paint,t/2+.13,w,t,d,true)
		if n==3 then panel(silver,.13+t,w+.04,.12,d+.055,true) end
		if n==2 then
			for _,s in {-1,1} do P(rail,s*w*.435,.46,0,.43,.50,d+.06,R(0,0,s*.21),true) end
		end
	end
	-- Front ribs and side armor
	local ribs=({6,5,9,5,5,6,5})[n]
	local span=n==6 and w*.82 or w-.2
	for j=1,ribs do
		local x=span*((j-.5)/ribs-.5)
		P(j%2==0 and paint or paint:Lerp(ink,.08),x,-h/2,z+.021,span/ribs-.036,h-.23,.115)
	end
	if n==1 then
		for k=1,4 do
			P(paint:Lerp(white,k%2==0 and .12 or .055),0,-k*h/5,z+.065,w-.24,.26,.109)
		end
		P(C("546479"),0,-h*.58,z+.133,w*.79,.22,.14,nil,false,nil,true)
	end
	for _,s in {-1,1} do
		P(rail,s*edge,-h/2,z+.095,n==4 and .34 or .23,h-.025,.19,nil,false,nil,true)
		if n~=5 and n~=6 then
			P(rail,s*edge,.135+t/2,0,.2,t+.04,d+.15,nil,true)
			P(rail,s*edge,.18+t,0,.2,.09,d+.18,nil,true)
		end
		if n~=2 then
			P(paint,s*(w/2+.03),-h/2,0,.09,h-.24,d-.22)
			for _,u in {-1,1} do
				P(rail,s*(w/2+.058),-h/2,u*(z-.12),.16,h,.24)
			end
			P(ink,s*(w/2+.10),-h*.4,0,.10,.36,.88)
			P(silver,s*(w/2+.156),-h*.335,0,.09,.10,.73)
		end
		local x=s*(n==6 and .74 or w*.302)
		local g=s<0 and 1 or 2
		local axle=CFrame.new(x,-.12,z+.185)
		gates[g].WorldPivot=axle
		P(ink,x,-.12,z+.185,.36,.55,.13)
		P(silver,x,-.11,z+.272,.27,.4,.07,nil,false,nil,true,g)
		P(rail,x,-.08,z+.316,.19,.15,.055,nil,false,nil,true,g)
		if large then
			P(white,x,.02,z+.325,.23,.055,.046);face(ink,x,-.22,z+.318,.067,.03)
			for _,y in {-.4,-h+.275} do face(silver,s*edge,y,z+.203,.099,.043) end
		end
	end
	if n==3 then
		face(ink,0,-h*.5,z+.24,1.15,.22);face(silver,0,-h*.5,z+.355,1.02,.1)
		face(rail,0,-h*.5,z+.41,.79,.08);face(dark,0,-h*.5,z+.46,.64,.07)
		for j=0,(n==7 and 2 or 1) do
			P(silver,0,-h*.5,z+.523,.098,.71,.085,R(0,0,j*math.pi/(n==7 and 3 or 2)))
		end
		face(white,0,-h*.5,z+.58,.22,.10)
	elseif n==4 or n==6 then
		local x=n==4 and .64 or 0
		local a=n==6 and .78 or .58
		P(rail,x,-h*.46,z+.2,a,a,.135)
		P(n==6 and C("D8AE6E") or silver,x,-h*.46,z+.30,a*.74,a*.74,.09,R(0,0,math.pi*.25),false,nil,true)
		P(dark,x,-h*.46,z+.365,a*.20,a*.53,.06)
	end
	if n~=5 then
		for _,s in {-1,1} do P(rail,.52*s,t+.31,0,.17,.37,.25,nil,true) end
		P(silver,0,t+.49,0,1.2,.15,.245,nil,true)
		P(ink,0,t+.48,0,.78,.20,.28,nil,true)
	end
	local pivot=CFrame.new(0,.038,-z)
	lid.WorldPivot=pivot
	local half=math.max((w*.58+1.02)*.82,(h+t+.61)*.56+.33)
	local center=(t+.34-h)*.5
	lens(half,center)
	if animated then
		local pivots={gates[1].WorldPivot,gates[2].WorldPivot}
		return function(f)
			local progress=f.lid or 0
			lid:PivotTo(pivot*R(-progress*1.69,0,0))
			lens(half*(1+.25*progress),center+progress*.80,.46-.19*progress)
			for j,g in gates do
				local ds=if j==1 then f.latchA or 0 else f.latchB or 0
				g:PivotTo(pivots[j]*R(-.41*ds,0,0)*CFrame.new(0,.13*ds,.09*ds))
			end
		end,function(pulse,col) vp.LightColor=C("FFF4DD"):Lerp(col,math.clamp(pulse,0,.6)) end
	end
end
local function itemView(host,n)
	local P,lens=perspective(host,"SampleAccessory")
	local R=CFrame.Angles
	local cylinder=Enum.PartType.Cylinder
	local red=C("F55640");local blue=C("347FF0");local mint=C("32CE9E");local yellow=C("F6C133")
	if n==1 then
		P(blue,0,0,0,2.65,2.07,2.65,nil,false,Enum.PartType.Ball)
		P(C("184682"),0,-.24,0,.42,2.7,2.7,R(0,0,math.pi/2),false,cylinder)
		P(blue,0,-.38,1.11,.205,2.57,2.22,R(0,0,math.pi/2),false,cylinder)
		P(yellow,0,.99,0,.28,.18,.28)
		P(white,0,.18,1.29,.46,.46,.10,R(0,0,.785))
	elseif n==2 then
		for _,s in {-1,1} do
			P(ink,s*.825,0,0,1.50,1.12,.31,R(0,0,s*.09))
			P(mint,s*.825,.035,.17,1.25,.85,.1,R(0,0,s*.09))
			P(white,s*.825,.24,.24,.75,.1,.085,R(0,0,s*.09))
			P(ink,s*1.46,.34,-.70,.19,.26,1.56)
		end
		P(ink,0,.19,.035,.6,.27,.29)
	elseif n==3 then
		-- Real chord lengths and slopes keep the padded band continuous at reveal scale.
		local function band(material,rx,ry,thick,depth)
			for j=-6,5 do
				local a=j*math.pi/12
				local b=(j+1)*math.pi/12
				local ax,ay=rx*math.sin(a),ry*math.cos(a)
				local bx,by=rx*math.sin(b),ry*math.cos(b)
				local dx,dy=bx-ax,by-ay
				P(material,(ax+bx)*.5,.08+(ay+by)*.5,0,math.sqrt(dx*dx+dy*dy)+.046,thick,depth,R(0,0,math.atan2(dy,dx)))
			end
		end
		band(ink,1.19,1.54,.21,.44)
		band(red,1.31,1.65,.14,.46)
		for _,s in {-1,1} do
			P(ink,s*.95,-.39,0,.47,1.42,1.19,R(0,0,.20*s),false,cylinder)
			P(red,s*1.23,-.38,0,.40,1.43,1.31,R(0,0,.20*s),false,cylinder)
			P(yellow,s*1.47,-.36,0,.09,.81,.8,R(0,0,.20*s),false,cylinder)
		end
	else
		P(yellow,0,-.49,0,.52,2.54,2.54,R(0,0,math.pi/2),false,cylinder)
		P(C("B77314"),0,-.66,0,.16,2.60,2.60,R(0,0,math.pi/2),false,cylinder)
		for j=1,8 do
			local a=j*math.pi/4;local x,z=math.cos(a)*1.0,math.sin(a)*1.0
			P(yellow,x,.18,z,.36,1.13,.36,R(0,-a,0))
			P(red,x,.75,z,.27,.32,.27,R(0,-a,.75))
		end
	end
	lens(2.24,.13,n==3 and .54 or .40)
end

