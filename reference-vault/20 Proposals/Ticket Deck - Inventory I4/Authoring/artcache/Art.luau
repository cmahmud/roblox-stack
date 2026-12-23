	-- I4 | Seven camera-matched local Part poses, never an uploaded asset.
	-- One reusable texture for the complete mock catalogue, not one per SKU.
	-- A single native decompression + pixel write, lazily on first browse.
	local drawArt=(function()
		local cell=144
		local size=Vector2.new(7*cell,3*cell)
		local plates={} -- [model] => base, undercoat, pigment rects
		for n=1,7 do
			local x=(n-1)*cell
			plates[n]={Vector2.new(x,0),Vector2.new(x,cell),Vector2.new(x,2*cell)}
		end
		local studio=RS:IsStudio()
		local live=studio and sf:GetAttribute("InventoryLiveArt")==true
		local hidden=studio and sf:GetAttribute("InventoryHideArt")==true
		local atlas,texture,attempted,mode
		local function release()
			texture=nil
			if atlas then atlas:Destroy();atlas=nil end
		end
		local function build()
			local encoded=buffer.fromstring([[@ATLAS@]])
			local enc=game:GetService("EncodingService")
			local pixels=enc:DecompressBuffer(enc:Base64Decode(encoded),Enum.CompressionAlgorithm.Zstd)
			assert(buffer.len(pixels)==size.X*size.Y*4,"plate byte length")
			atlas=game:GetService("AssetService"):CreateEditableImage({Size=size})
			assert(atlas,"local editable image budget")
			atlas:WritePixelsBuffer(Vector2.new(0,0),size,pixels)
			texture=Content.fromObject(atlas)
			-- A dead client or a reset GUI must never retain the allocation.
			sf.Destroying:Connect(release)
		end
		local function resolveMode()
			if not attempted and not live and not hidden then
				attempted=true
				local ok,err=pcall(build)
				if not ok then
					release()
					tag("AtlasError",string.sub(tostring(err),1,160))
				end
			end
			mode=hidden and "hidden" or live and "live" or texture and "cached" or "fallback"
			tag("AtlasBuilds",texture and 1 or 0)
			tag("AtlasBytes",texture and size.X*size.Y*4 or 0)
			tag("ArtMode",mode)
		end
		local function layer(holder,name,z)
			local pic=Instance.new("ImageLabel")
			pic.Name=name;pic.BackgroundTransparency=1;pic.BorderSizePixel=0;pic.Active=false
			pic.ImageContent=texture;pic.ImageRectSize=Vector2.new(cell,cell);pic.ZIndex=z
			pic.Parent=holder
			return pic
		end
		local function pigment(row)
			if row.hue then return Color3.fromHSV(row.hue,row.sat,row.bright) end
			if row.id>7 then return (row.id>14 and variant2 or variant1)[row.art] end
			return nil
		end
		local function liveArt(t,row,col)
			-- Re-use only the local viewport's original, untinted paint.
			if not t.vp or t.liveShape~=row.art then
				t.liveShape=row.art
				t.vp=itemView(t.preview,row.art,t.vp)
				t.paint={}
				for _,part in ipairs(t.vp:GetDescendants()) do
					if part:IsA("BasePart") then
						local _,sat,luma=part.Color:ToHSV()
						if sat>.28 and luma>.63 then
							table.insert(t.paint,{part,part.Color,luma>.93 and sat<.53 and .42 or .82})
						end
					end
				end
			end
			for _,v in ipairs(t.paint) do v[1].Color=col and v[2]:Lerp(col,v[3]) or v[2] end
			return t.vp
		end
		local function discardLive(t)
			if t.vp then
				t.vp:Destroy();t.vp=nil;t.paint=nil;t.liveShape=nil
			end
		end
		local function draw(t,row,w,h,inspect)
			if t.button and not mode then resolveMode() end
			t.art=row.art
			t.inspect=inspect==true
			local kind=not t.button and "live" or mode=="hidden" and "hidden" or t.inspect and "live" or mode
			if kind~=t.artMode then
				t.artMode=kind
				t.preview.Visible=kind~="hidden"
				t.preview:SetAttribute("Artwork",kind)
				if kind=="cached" or kind=="hidden" then discardLive(t) end
				if kind~="cached" and t.plate then
					t.plate:Destroy();t.plate=nil
					t.pigment:Destroy();t.pigment=nil
				end
			end
			if kind=="hidden" then return end
			local col=pigment(row)
			local art
			if kind=="cached" then
				if not t.plate then
					t.plate=layer(t.preview,"Plate",1)
					t.pigment=layer(t.preview,"Pigment",2)
				end
				local rect=plates[row.art]
				t.plate.ImageRectOffset=rect[col and 2 or 1]
				t.pigment.ImageRectOffset=rect[3]
				t.pigment.Visible=col~=nil
				if col then t.pigment.ImageColor3=col end
				art=t.plate
			else
				art=liveArt(t,row,col)
			end
			-- For each pose fit the measured opaque silhouette, not the square
			-- texture. Two pixels of breathing room survive small displays.
			local b=prizeBounds[row.art]
			local inset=math.max(2,math.round(math.min(w,h)*.027))
			local side=math.max(1,math.floor(math.min((w-2*inset)/b[3],(h-2*inset)/b[4])))
			box(art,math.round(w*.5-b[1]*side),math.round(h*.5-b[2]*side),side,side)
			if kind=="cached" then
				t.pigment.Size=art.Size;t.pigment.Position=art.Position
			end
		end
		if studio then
			local function repaint()
				live=sf:GetAttribute("InventoryLiveArt")==true
				hidden=sf:GetAttribute("InventoryHideArt")==true
				if not inv.active then mode=nil;return end
				resolveMode()
				for _,t in pairs(tiles) do
					local s=t.preview.Size
					draw(t,t.row,s.X.Offset,s.Y.Offset,t.inspect)
				end
				-- No dormant viewport allocations when leaving the benchmark.
				if not live then
					for _,t in ipairs(ui.spare or {}) do discardLive(t) end
				end
			end
			sf:GetAttributeChangedSignal("InventoryLiveArt"):Connect(repaint)
			sf:GetAttributeChangedSignal("InventoryHideArt"):Connect(repaint)
		end
		return draw
	end)()
