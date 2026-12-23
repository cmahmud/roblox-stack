-- RarityBackdrop / I2 / Ticket Deck
-- One paper pattern, eight treatments. No assets to upload. A shared clock
-- drives only on-screen stock; no perpetual tweens, per-card events or tasks.
local RarityBackdrop = {}
local Service = game:GetService("RunService")
local Tile = {}
local Clock = {}
Tile.__index = Tile
Clock.__index = Clock
local hex = Color3.fromHex
local white = hex("FFFFFF")
local full = UDim2.fromScale(1,1)
local palette = {
	hex("8EBEF0"), hex("93D6A6"), hex("F2989D"), hex("F4D987"),
	hex("D8BE7D"), hex("C4A2EB"), hex("F4AF78"), hex("17181D")
}
RarityBackdrop.Colors = palette
local ivory, gold, violet, silver = hex("FFFADE"), hex("FFE59B"), hex("ECD6FF"), hex("C9D7FA")
-- Shadow and light are drawn into shared local plates only once, not per item.
-- The main fold intersects the side return at 34% across and 53% down.
local plates = {}
local function plate(dark)
	local id = dark and 2 or 1
	if plates[id]~=nil then return plates[id] end
	local image
	local ok = pcall(function()
		local n = 144
		local dim = Vector2.new(n,n)
		image = assert(game:GetService("AssetService"):CreateEditableImage({Size=dim}))
		local pixels = buffer.create(n*n*4)
		for iy=0,n-1 do
			local y = (iy+.5)/n
			for ix=0,n-1 do
				local x = (ix+.5)/n
				local u,v = x-.34,y-.53
				local under = v>=0
				local spine = u + (under and .45 or .52)*v
				local left = v > .74*u and spine<0
				local right = x+.59*y>1.31
				local shine = math.max(0,1-2.6*(x-.59)^2-2.4*(y-.31)^2)^2
				local depth
				if left or right then
					depth = (dark and -.29 or -.134) + .031*shine
				else
					local flap = spine<0
					if dark then
						depth = (flap and .125 or under and .075 or .01) + .067*shine
					else
						depth = (flap and .078 or under and 0 or .027) + .133*shine
					end
				end
				local rgb = depth<0 and (dark and 0x090505 or 0x23160E) or 0xFFFFFF
				buffer.writeu32(pixels,4*(iy*n+ix),rgb+16777216*math.round(math.abs(depth)*255))
			end
		end
		image:WritePixelsBuffer(Vector2.new(0,0),dim,pixels)
		plates[id] = {image=image,content=Content.fromObject(image)}
	end)
	if not ok then
		if image then image:Destroy() end
		plates[id]=false
	end
	return plates[id]
end
local function piece(parent,name,c,opacity)
	local f=Instance.new("Frame")
	f.Name=name
	f.Size=full
	f.BorderSizePixel=0
	f.BackgroundColor3=c
	f.BackgroundTransparency=1-opacity
	f.Active=false
	f.Parent=parent
	return f
end
local function stops(points)
	local keys=table.create(#points)
	for k,p in ipairs(points) do
		keys[k]=NumberSequenceKeypoint.new(p[1],p[2])
	end
	return NumberSequence.new(keys)
end
-- No image memory/permission? Preserve the angled cuts rather than reverting
-- to flat swatches. These gradients remain stationary, including at low motion.
local cutEdges = stops({{0,0},{.252,0},{.259,1},{.779,1},{.786,0},{1,0}})
local cutTop = stops({{0,.10},{.362,.12},{.37,.72},{.64,.84},{1,1}})
local cutLight = stops({{0,1},{.64,1},{.65,.46},{1,.02}})
local function fold(p,n,tint,opacity,angle,mask)
	local layer=piece(p,n,tint,opacity)
	local cut=Instance.new("UIGradient")
	cut.Rotation=angle
	cut.Transparency=mask
	cut.Parent=layer
	return layer
end
local function printStock(t,dark)
	local image=plate(dark)
	if image then
		if not t.imprint then
			local label=Instance.new("ImageLabel")
			label.Name="PaperCut"
			label.Size=full
			label.BackgroundTransparency=1
			label.BorderSizePixel=0
			label.Active=false
			label.Parent=t.root
			t.imprint=label
		end
		t.imprint.ImageContent=image.content
		t.imprint.Visible=true
		if t.folds then t.folds.group.Visible=false end
		return t.imprint
	end
	if not t.folds then
		local group=piece(t.root,"PaperCut",white,0)
		t.folds={
			group=group,
			side=fold(group,"Return",hex("0E1623"),.15,31,cutEdges),
			top=fold(group,"Fold",white,.12,28,cutTop),
			plane=fold(group,"Face",white,.11,-56,cutLight)
		}
	end
	t.folds.side.BackgroundTransparency=dark and .62 or .85
	t.folds.top.BackgroundTransparency=dark and .87 or .88
	t.folds.plane.BackgroundTransparency=dark and .895 or .89
	t.folds.group.Visible=true
	if t.imprint then t.imprint.Visible=false end
	return t.folds.group
end
-- Per-tier material recipe: seconds per pass, opacity, tint, angle, profile,
-- particle tint. The two-strand foil belongs only to the highest gold stock.
local satin = stops({{0,1},{.19,1},{.50,0},{.81,1},{1,1}})
local edge = stops({{0,1},{.29,1},{.46,.65},{.515,0},{.62,.87},{1,1}})
local ribbon = stops({{0,1},{.28,.99},{.397,.21},{.468,.77},{.568,0},{.76,.98},{1,1}})
local silverLine = stops({{0,1},{.32,1},{.47,.80},{.528,0},{.62,.86},{.76,1},{1,1}})
local materials = {
	{9.35,.080,hex("E1F1FF"),25,satin},
	{8.75,.102,hex("E8FFF2"),29,satin},
	{8.05,.117,hex("FFF2E7"),22,satin},
	{7.50,.144,hex("FFFEE3"),24,edge},
	{7.05,.231,ivory,28,edge,ivory},
	{7.25,.211,violet,-31,satin,hex("FFF1FF")},
	{6.20,.287,hex("FFF1A1"),24,ribbon,ivory},
	{9.90,.164,silver,21,silverLine,hex("ECF6FF")}
}
local function motes(p)
	local dots={}
	for i=1,2 do
		local d=piece(p,"Mote"..i,white,0)
		d.Visible=false
		d.Size=UDim2.fromOffset(i==1 and 3 or 2,i==1 and 3 or 2)
		d.AnchorPoint=Vector2.new(.5,.5)
		local round=Instance.new("UICorner")
		round.CornerRadius=UDim.new(.5,0)
		round.Parent=d
		dots[i]=d
	end
	return dots
end
local function sample(t,elapsed)
	local tier,m=t.tier,t.material
	t.phase=(t.phase+elapsed/m[1])%1
	local q=t.phase
	local shift=q*2.28-1.14
	t.gradient.Offset=Vector2.new(shift,0)
	if m[6] then
		local pulse=.5+.5*math.sin(6.283185*(q*2+t.seed))
		t.foil.BackgroundTransparency=1-m[2]*(.71+.29*pulse)
		if tier==6 or tier==7 then
			t.aura.BackgroundTransparency=1-(tier==6 and .108 or .071)*pulse
		end
		for i,d in ipairs(t.dots) do
			local p=(q*2 + i*.417 + t.seed)%1
			local span=tier==8 and .32 or .48
			if p<span then
				local v=p/span
				local x=(i==1 and .131 or .800)+.071*t.seed
				local y=(i==1 and .70 or .47)-.164*v+.031*t.seed
				d.Position=UDim2.fromScale(x,y)
				d.BackgroundTransparency=1-(i==1 and .72 or .58)*math.sin(v*math.pi)^2
				if not d.Visible then d.Visible=true end
			elseif d.Visible then d.Visible=false end
		end
	end
end
local function pose(t,still)
	t.foil.Visible=not still
	if t.aura then t.aura.Visible=not still and (t.tier==6 or t.tier==7) end
	if t.dots then for _,d in ipairs(t.dots) do d.Visible=false end end
	if not still then sample(t,0) end
end
function Tile:hover(on)
	if self.dead then return end
	self.face.BackgroundColor3=on and palette[self.tier]:Lerp(white,self.tier==8 and .04 or .09) or palette[self.tier]
end
function Tile:bind(tier,id)
	if self.dead or (self.tier==tier and self.id==id) then return end
	local m=assert(materials[tier],"Unknown rarity stock")
	if not self.paper or (self.tier==8)~=(tier==8) then
		self.paper=printStock(self,tier==8)
	end
	self.tier,self.id,self.material=tier,id,m
	-- A deterministic phase per stack avoids a synchronized grid-wide flash.
	local seed=tonumber(id)
	if not seed then
		seed=0
		for i=1,#id do seed=(seed*31+string.byte(id,i))%10007 end
	end
	self.seed=(seed*.61803398875)%1
	self.phase=(self.seed+.071*tier)%1
	self:hover(false)
	self.foil.BackgroundColor3=m[3]
	self.foil.BackgroundTransparency=1-m[2]
	self.gradient.Rotation=m[4]
	self.gradient.Transparency=m[5]
	if tier==6 or tier==7 then
		if not self.aura then
			self.aura=piece(self.root,"Iridescence",white,0)
			self.aura.ZIndex=2
		end
		self.aura.BackgroundColor3=tier==6 and hex("A54DFE") or gold
	end
	if m[6] then
		self.dots=self.dots or motes(self.root)
		for _,d in ipairs(self.dots) do d.BackgroundColor3=m[6];d.ZIndex=3 end
	end
	pose(self,not self.visible or self.owner.isReduced())
end
local tickInterval=1/24
local function step(c,dt)
	c.elapsed+=dt
	if c.elapsed<tickInterval then return end
	local delta=c.elapsed
	c.elapsed=0
	local still=c.isReduced()
	if still~=c.still then
		c.still=still
		for t in pairs(c.active) do pose(t,still) end
	end
	if still then return end
	for t in pairs(c.active) do sample(t,delta) end
end
function Tile:setVisible(visible)
	if self.dead or self.visible==visible then return end
	self.visible=visible
	local c=self.owner
	if visible then
		c.active[self]=true
		local still=c.isReduced()
		if still~=c.still then
			c.still=still
			for other in pairs(c.active) do pose(other,still) end
		else
			pose(self,still)
		end
		if not c.connection then
			c.elapsed=0
			c.connection=Service.RenderStepped:Connect(function(dt) step(c,dt) end)
		end
	else
		c.active[self]=nil
		pose(self,true)
		self:hover(false)
		if not next(c.active) and c.connection then
			c.connection:Disconnect()
			c.connection=nil
		end
	end
end
function Tile:destroy()
	if self.dead then return end
	self:setVisible(false)
	self.dead=true
	self.owner.tiles[self]=nil
	self.root:Destroy()
end
function Clock:mount(face,tier,id)
	local t=setmetatable({owner=self,face=face,visible=false},Tile)
	t.root=piece(face,"RarityStock",white,0)
	t.root.ZIndex=1
	t.foil=piece(t.root,"Foil",white,0)
	t.foil.ZIndex=2
	t.gradient=Instance.new("UIGradient")
	t.gradient.Name="Catchlight"
	t.gradient.Parent=t.foil
	self.tiles[t]=true
	t:bind(tier,id)
	return t
end
function Clock:clear()
	for t in pairs(self.tiles) do t:destroy() end
end
function RarityBackdrop.new(isReduced)
	return setmetatable({active={},tiles={},elapsed=0,isReduced=isReduced,still=isReduced()},Clock)
end
return RarityBackdrop
