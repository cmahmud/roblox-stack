local C=Color3.fromHex
local ink=C("08141E")
local white=C("F6F1E7")
local parts={}
local function perspective(host,name,reuse)
	local function P(col,x,y,z,sx,sy,sz,a,onLid,shape,met,movable)
		local _,sat,luma=col:ToHSV()
		local amount=sat>.28 and luma>.63 and (luma>.93 and sat<.53 and .42 or .82) or 0
		print(string.format("PART %.7f %.7f %.7f %.7f %.7f %.7f %.7f %.7f %.7f %.7f %s %d",col.R,col.G,col.B,amount,x,y,z,sx,sy,sz,shape and shape.Name or "Block",met and 1 or 0), (a or CFrame.identity):GetComponents())
	end
	local function lens(half,center,left) print("LENS",half,center,left) end
	return P,lens,nil,nil,{}
end
local function itemView(host,n,reuse)
	local P,lens,_,_,vp=perspective(host,"SampleAccessory",reuse)
	vp.Ambient=C("CCD4E0");vp.LightColor=C("FFF2DB")
	local R=CFrame.Angles
	local cylinder=Enum.PartType.Cylinder
	local red=C("F55640");local blue=C("347FF0");local mint=C("32CE9E");local yellow=C("F6C133")
	if n==1 then
		P(C("14315A"),0,-.005,0,2.72,2.08,2.72,nil,false,Enum.PartType.Ball)
		P(blue,0,.052,.027,2.63,1.99,2.64,nil,false,Enum.PartType.Ball)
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
	elseif n==5 then
		-- Frostband visor: one wide pane, jagged frost edge and black backing.
		local frost=C("BFF7FD")
		local teal=C("07506B")
		P(ink,0,0,0,2.70,1.14,.51)
		P(C("239DCC"),0,-.01,.31,2.51,.82,.22)
		P(frost,0,.34,.45,2.47,.14,.10)
		P(C("4BDEEC"),0,-.28,.45,2.46,.07,.09)
		for _,side in {-1,1} do
			P(teal,side*1.22,.03,-.6,.24,.81,1.34,R(0,-side*.29,0))
			P(white,side*.88,.10,.48,.26,.09,.07,R(0,0,.39))
			P(teal,side*.55,-.18,.46,.27,.10,.08,R(0,0,.54))
		end
		P(ink,0,.1,-1.25,2.04,.33,.23)
	elseif n==6 then
		-- Brasswing mantle: wings hold the silhouette at thumbnail size; no text or logo.
		local brass=C("D7A33E")
		local deep=C("482315")
		local cream=C("FFF0A8")
		for _,side in {-1,1} do
			P(deep,side*.97,.08,.02,1.35,.48,.27,R(0,0,side*.57))
			P(brass,side*.93,.19,.16,1.26,.33,.13,R(0,0,side*.57))
			for j=1,4 do
				P(j==1 and cream or brass,side*(.63+.29*j),.10+.17*j,.13-j*.085,.23,.95-.10*j,.17,R(0,0,-side*(.67+j*.11)),false,nil,true)
			end
			P(ink,side*.61,-.17,.07,.70,.21,.22,R(0,0,side*.36))
		end
		P(deep,0,-.01,.2,.70,.83,.35,R(0,0,.785))
		P(C("FA5F6E"),0,.02,.43,.43,.54,.19,R(0,0,.785))
		P(cream,-.08,.18,.55,.11,.14,.06,R(0,0,.785))
	elseif n==7 then
		-- Signal lantern: octagonal cage and loop read completely differently from hats.
		local gold=C("EDAB3C")
		local old=C("55310E")
		P(C("FFC95E"),0,0,0,1.28,1.30,1.28, R(0,0,math.pi/2),false,cylinder)
		P(C("FFF0B3"),0,-.05,.36,1.02,.78,.55,nil,false,Enum.PartType.Ball)
		for _,y in {-.78,.74} do
			P(old,0,y,0,.25,1.70,1.70,R(0,0,math.pi/2),false,cylinder)
			P(gold,0,y+.08,0,.12,1.66,1.66,R(0,0,math.pi/2),false,cylinder)
		end
		for j=1,6 do
			local a=math.pi*j/3
			P(old,math.sin(a)*.71,-.05,math.cos(a)*.71,.14,1.43,.14,nil,false,nil,true)
		end
		P(gold,0,.98,0,.47,.31,.44,nil,false,nil,true)
		P(old,-.23,1.22,0,.14,.41,.21,R(0,0,.24))
		P(old,.23,1.22,0,.14,.41,.21,R(0,0,-.24))
		P(gold,0,1.44,0,.48,.13,.18)

	else
		P(yellow,0,-.49,0,.52,2.54,2.54,R(0,0,math.pi/2),false,cylinder)
		P(C("734515"),0,-.66,0,.16,2.63,2.63,R(0,0,math.pi/2),false,cylinder)
		for j=1,8 do
			local a=j*math.pi/4;local x,z=math.cos(a)*1.0,math.sin(a)*1.0
			P(yellow,x,.18,z,.36,1.13,.36,R(0,-a,0))
			P(red,x,.75,z,.27,.32,.27,R(0,-a,.75))
		end
	end
	lens(n==6 and 2.36 or (n>=5 and 1.90 or 2.02),n==7 and .27 or .13,n==3 and .50 or (n>=5 and .30 or .39))
	return vp
end



for n=1,7 do 
	print("SHAPE",n)
	itemView(nil,n,nil)
end
