-- Only rebuild artist-authored, locally embedded geometry. No asset reads, external IDs, or uploads.
local caseGeometry,currentWanted,worker=nil,nil,false
local mounts={}
local v3=Vector3.new
local cf=CFrame.new
local function asV(q)
	return q and v3(q[1],q[2],q[3]) or v3(0,0,0)
end
local function meshLoader(module)
	local AS=game:GetService("AssetService")
	local t=require(module)
	local model=Instance.new("Model");model.Name="Industrial authored shell"
	model.WorldPivot=CFrame.identity
	local groupBy={}
	for _,name in {"base","lid","latch1","latch2"} do
		local m=Instance.new("Model");m.Name=name;m.Parent=model
		local p=name=="lid" and asV(t.lidPivot) or asV(t.latchPivots[name])
		m.WorldPivot=cf(p)
		groupBy[name]=m
	end
	local live={}
	local function solid(i,g)
		local em=AS:CreateEditableMesh()
		assert(em,"EditableMesh budget unavailable")
		table.insert(live,em)
		local low=v3(g.v[1],g.v[2],g.v[3])
		local high=low
		for j=1,#g.v,3 do
			low=low:Min(v3(g.v[j],g.v[j+1],g.v[j+2]))
			high=high:Max(v3(g.v[j],g.v[j+1],g.v[j+2]))
		end
		local m=(low+high)*.5
		local positions,verts={},{}
		for j=1,#g.v,3 do
			local v=v3(g.v[j],g.v[j+1],g.v[j+2])-m
			local n=(j+2)/3
			positions[n]=v;verts[n]=em:AddVertex(v)
		end
		local ni,c=1,0
		local sample=g.c[1]
		local id=em:AddColor(rgb(sample[1],sample[2],sample[3]),1)
		for j=1,#g.f,3 do
			if c==sample[4] then
				ni+=1;c=0;sample=g.c[ni];assert(sample,"missing palette range")
				id=em:AddColor(rgb(sample[1],sample[2],sample[3]),1)
			end
			local a,b,d=g.f[j],g.f[j+1],g.f[j+2]
			local dir=(positions[b]-positions[a]):Cross(positions[d]-positions[a])
			if dir.Magnitude>.000001 then
				local n=em:AddNormal(dir.Unit)
				local f=em:AddTriangle(verts[a],verts[b],verts[d])
				em:SetFaceNormals(f,{n,n,n})
				em:SetFaceColors(f,{id,id,id})
			end
			c+=1
		end
		local result,content
		local ok=pcall(function() result,content=AS:CreateDataModelContentAsync(Content.fromObject(em)) end)
		local opaque=ok and result==Enum.CreateContentResult.Success
		local mp=AS:CreateMeshPartAsync(opaque and content or Content.fromObject(em),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
		assert(mp,"MeshPart creation unavailable")
		if opaque then
			em:Destroy();table.remove(live,#live)
		end
		mp.Name=g.k..(g.metal and " alloy" or " enamel")
		mp.Color=Color3.new(1,1,1)
		mp.Material=g.metal and Enum.Material.Metal or Enum.Material.SmoothPlastic
		mp.Anchored=true;mp.CastShadow=false;mp.CanCollide=false;mp.CanTouch=false;mp.CanQuery=false
		mp.Size=mp.MeshSize
		mp.CFrame=cf(m)
		mp.Parent=groupBy[g.k]
	end
	local ok,err=pcall(function() for i,g in ipairs(t.groups) do solid(i,g) end end)
	if not ok then
		model:Destroy();for _,mesh in live do mesh:Destroy() end
		error(err,0)
	end
	return model,t,live
end
local function release(g)
	if not g then return end
	g.model:Destroy()
	for _,mesh in g.live do mesh:Destroy() end
end
local rejects={}
local function forgetMesh()
	currentWanted=nil;table.clear(mounts)
end
local function scheduleMesh(i)
	if not RS:IsStudio() or not script then return end
	currentWanted=i
	if not (caseGeometry and caseGeometry.index==i) then
		for k in mounts do if k~=i then mounts[k]=nil end end
	end
	if worker or rejects[i] or (caseGeometry and caseGeometry.index==i) then return end
	local module=script:FindFirstChild("IndustrialMesh"..i)
	if not module then return end
	worker=true
	sf:SetAttribute("CaseMeshStage","Building local geometry")
	task.spawn(function()
		local ok,model,data,live=pcall(meshLoader,module)
		if ok then
			local entry={index=i,model=model,data=data,live=live}
			if currentWanted==i then
				local old=caseGeometry
				caseGeometry=entry
				local fn=mounts[i];mounts[i]=nil
				if fn then fn(true) end
				release(old)
				sf:SetAttribute("CaseMeshStage","Embedded local geometry")
			else release(entry) end
		else
			rejects[i]=true
			if currentWanted==i then
				sf:SetAttribute("CaseMeshStage","Native fallback")
				sf:SetAttribute("CaseMeshError",tostring(model):sub(1,210))
				local fn=mounts[i];mounts[i]=nil
				if fn then fn(false) end
			end
		end
		worker=false
		if currentWanted and i~=currentWanted then scheduleMesh(currentWanted) end
	end)
end
local function mountAuthored(host,c,i,animated)
	local vp=Instance.new("ViewportFrame");vp.Name="AuthoredCase"
	vp.BackgroundTransparency=1;vp.BorderSizePixel=0;vp.Active=false
	vp.Ambient=C("A2ADBB");vp.LightColor=C("FFF4DD");vp.LightDirection=Vector3.new(.56,-.84,.8)
	scale(vp,0,0,1,1);vp.Parent=host
	local camera=Instance.new("Camera");camera.FieldOfView=25;camera.Parent=vp;vp.CurrentCamera=camera
	local m=c.model:Clone();m.Parent=vp
	local t=c.data
	local lid=m:FindFirstChild("lid");local a=m:FindFirstChild("latch1");local b=m:FindFirstChild("latch2")
	local low,high=asV(t.min),asV(t.max)
	local center=(low+high)*.5
	local dir=v3(.53,.4,-1).Unit
	local fitBasis=CFrame.lookAt(dir,Vector3.zero)
	local tangent=math.tan(math.rad(camera.FieldOfView*.5))
	local corners={}
	for _,x in {low.X,high.X} do for _,y in {low.Y,high.Y} do for _,z in {low.Z,high.Z} do
		table.insert(corners,fitBasis:VectorToObjectSpace(v3(x,y,z)-center))
	end end end
	local localCorners={}
	if animated then
		for name,pair in pairs(t.groupBounds) do
			local aa,bb=asV(pair[1]),asV(pair[2]);local pts={}
			for _,x in {aa.X,bb.X} do for _,y in {aa.Y,bb.Y} do for _,z in {aa.Z,bb.Z} do
				table.insert(pts,v3(x,y,z))
			end end end
			localCorners[name]=pts
		end
	end
	local function cameraFit(transforms)
		local im=host.AbsoluteSize
		local px,py=im.X,im.Y
		if px<2 or py<2 then px,py=host.Size.X.Offset,host.Size.Y.Offset end
		local ax=px>=2 and py>=2 and px/py or 1
		local points,target=corners,center
		if transforms then
			local poses={}
			local lo,hi
			for name,p in pairs(localCorners) do
				local xf=transforms[name] or CFrame.identity
				for _,v in ipairs(p) do
					local q=xf:PointToWorldSpace(v)
					lo=lo and lo:Min(q) or q;hi=hi and hi:Max(q) or q
					table.insert(poses,q)
				end
			end
			target=(lo+hi)*.5
			points=poses
		end
		local d=0
		local wx=transforms and .84 or .875
		local wy=transforms and .80 or .84
		for _,p in ipairs(points) do
			local q=transforms and fitBasis:VectorToObjectSpace(p-target) or p
			d=math.max(d,q.Z+math.abs(q.X)/(tangent*ax*wx),q.Z+math.abs(q.Y)/(tangent*wy))
		end
		camera.CFrame=CFrame.lookAt(target+dir*(d+.035),target)
	end
	local function inspectPose(f)
		local tLid=f.lid or 0
 		local hp=cf(asV(t.lidPivot))
		local hinge=CFrame.Angles(tLid*1.65,0,0)
		local lidDelta=hp*hinge*hp:Inverse()
		lid:PivotTo(hp*hinge)
		local xf={lid=lidDelta}
		for j,model in {a,b} do
			local n=model.Name
			local p=t.latchPivots[n]
			if p then
				local q=if b and t.latchPivots.latch2 then (j==1 and f.latchA or f.latchB) or 0 else math.max((f.latchA or 0)*.37,(f.latchB or 0))
				local angle=math.rad(t.latchDegrees and t.latchDegrees[n] or 55)
				local axis=t.latchAxes and t.latchAxes[n] or "X"
				local motion
				if axis=="Z" then motion=CFrame.Angles(0,0,q*angle)*cf(0,0,-.057*q)
				elseif axis=="Y" then motion=CFrame.Angles(0,q*angle,0)*cf(0,0,-.052*q)
				elseif i==2 then motion=cf(.21*q,-.02*q,-.042*q)*CFrame.Angles(q*.15,0,0)
				elseif i==5 then motion=cf(0,.22*q,-.15*q)*CFrame.Angles(q*.43,0,0)
				elseif i==7 then motion=cf((j==1 and -.15 or .15)*q,.05*q,-.07*q)*CFrame.Angles(q*angle,0,0)
				else motion=cf(0,.045*q,-.055*q)*CFrame.Angles(q*angle,0,0) end
				local pivot=cf(asV(p))*motion
				local world=i==6 and pivot or lidDelta*pivot
				model:PivotTo(world)
				xf[n]=world*cf(asV(p)):Inverse()
			end
		end
		cameraFit(animated and xf or nil)
	end
	inspectPose({})
	if not animated then host:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if vp.Parent then cameraFit() end end) end
	return inspectPose,function(tint,col) vp.LightColor=C("FFF4DD"):Lerp(col,math.clamp(tint,0,.62)) end
end
local catalogIcon
local function mountCase(host,i,animated,prefer,stillRelevant,locked)
	local currentPose={}
	local move,light=function() end,function() end
	local function authored()
		host:ClearAllChildren()
		move,light=mountAuthored(host,caseGeometry,i,animated)
		move(currentPose)
		sf:SetAttribute("CaseModelSource","Authoring mesh")
		sf:SetAttribute("CaseMeshError","")
	end
	local function fallback()
		host:ClearAllChildren()
		local m,l=buildCase(host,i,true,animated)
		if m then move=m end;if l then light=l end
		sf:SetAttribute("CaseModelSource","Native geometry fallback")
		sf:SetAttribute("CaseMeshStage","Native fallback")
	end
	if prefer and caseGeometry and caseGeometry.index==i then
		currentWanted=i
		for k in mounts do if k~=i then mounts[k]=nil end end
		authored()
	elseif not locked and prefer and RS:IsStudio() and script and script:FindFirstChild("IndustrialMesh"..i) and not rejects[i] then
		-- A still of the exact selected case replaces the unrelated primitive proxy during cold load.
		local poster=frame(host,"PreviewPoster",ink,1)
		scale(poster,.19,.17,.62,.58)
		catalogIcon(poster,i)
		local note=label(host,"PreviewStatus","Preparing 3D preview…","body",13,C("CEE0EC"),Enum.TextXAlignment.Center)
		scale(note,.05,.76,.90,.16)
		sf:SetAttribute("CaseModelSource","Authored preview loading")
		mounts[i]=function(available)
			if host.Parent and stillRelevant() then
				if available and caseGeometry and caseGeometry.index==i then authored() else fallback() end
			end
		end
		scheduleMesh(i)
	else
		fallback()
	end
	return function(f) currentPose=f;move(f) end,function(t,c) light(t,c) end
end

local paintedIcons={}
catalogIcon=function(host,i)
	local ei=paintedIcons[i]
	if ei==nil and RS:IsStudio() and script then
		local source=script:FindFirstChild("IndustrialIcon"..i)
		local ok,result=pcall(function()
			assert(source,"No attached art")
			local img=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(64,52)})
			assert(img,"EditableImage budget unavailable")
			local contents=require(source)
			local written,why=pcall(function()
				img:WritePixelsBuffer(Vector2.new(),Vector2.new(64,52),buffer.fromstring(contents))
			end)
			if not written then img:Destroy();error(why,0) end
			return img
		end)
		ei=ok and result or false
		paintedIcons[i]=ei
	end
	if ei then
		local icon=Instance.new("ImageLabel");icon.Name="AuthoringCaseIcon"
		icon.BackgroundTransparency=1;icon.ImageContent=Content.fromObject(ei)
		icon.ScaleType=Enum.ScaleType.Fit;scale(icon,0,0,1,1);icon.Parent=host
		sf:SetAttribute("CaseIconSource","Authored at 64×52")
	else
		buildCase(host,i,false)
		sf:SetAttribute("CaseIconSource","Simplified native fallback")
	end
end

