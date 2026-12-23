local function mountCatalogue(ctx)
    local root=ctx.root
    local panel=ctx.frame(root,"AccessoryCatalogueA1",C("FBFCFF"),.025)
    panel.ZIndex=13;panel.Active=true;panel.Visible=false
    local active, query,filter,page,selected=false,"",0,1,nil
    local cache,searchKey,filterKey
    local w,h=340,310
    local build,refresh
    local left=Enum.TextXAlignment.Left
    local ranges={"All","Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate","Unobtainable"}
    local function words(host,name,copy,x,y,width,height,sz,align)
        local l=ctx.label(host,name,copy,"body",sz,C("26364A"),align)
        l.TextScaled=true
        local cap=Instance.new("UITextSizeConstraint");cap.MinTextSize=9;cap.MaxTextSize=sz;cap.Parent=l
        ctx.box(l,x,y,width,height)
        return l
    end
    local function action(host,name,copy,x,y,width,height,fn,color)
        local b=ctx.button(host,name)
        b.BackgroundColor3=color or C("DBE7FA");b.BackgroundTransparency=.1
        ctx.box(b,x,y,width,height)
        words(b,"Caption",copy,4,0,width-8,height,15)
        b.Activated:Connect(function() if active and b:IsDescendantOf(panel) then fn() end end)
        return b
    end
    local function close() active=false;panel.Visible=false;panel:ClearAllChildren();ctx.closed() end
    local function layout()
        local screen=root.AbsoluteSize
        local land=screen.X>screen.Y and screen.Y<450
        local side=land and math.min(90,math.max(5,(screen.X-300)/2)) or 8
        w=math.floor(math.min(screen.X-2*side,760))
        h=math.floor(math.min(screen.Y-16,476))
        ctx.box(panel,math.floor((screen.X-w)/2),math.floor((screen.Y-h)/2),w,h)
    end
    local rows,indicator
    local function simpleRig(host,a,rig)
        if not ctx.db.isPlayable(a) then return end
        local v=ctx.draw(host,a.art,a.role)
        if not v then return end
        v.Name="CataloguePreview_"..rig
        local camera=v.CurrentCamera
        local note=words(host,"RigNote",rig.." · Local attachment fixture",2,0,math.max(48,w<420 and w-32 or 220),20,12,left)
        note.ZIndex=2
        -- Local R6/R15-shaped anatomy and named Roblox attachment alignment.
        -- The models live only inside the viewport; no player's avatar changes.
        if camera then
            local stock=v:FindFirstChild("Local miniature")
            if stock then
                local world=Instance.new("WorldModel");world.Parent=v
                local dummy=Instance.new("Model");dummy.Name=rig.."CatalogueRig";dummy.Parent=world
                local function part(n,size,pos,tint)
                    local p=Instance.new("Part");p.Name=n;p.Anchored=true;p.CanCollide=false
                    p.Size=size;p.Position=pos;p.Color=tint;p.Parent=dummy;return p
                end
                local body=C("6076A3");local skin=C("E9BF93")
                local head=part("Head",Vector3.new(1.9,1.48,1.45),Vector3.new(0,.93,0),skin)
                local torso=part(rig=="R6" and "Torso" or "UpperTorso",Vector3.new(2,rig=="R6" and 2.03 or 1.31,1),
                    Vector3.new(0,-.57,0),body)
                if rig=="R15" then part("LowerTorso",Vector3.new(1.65,.78,.87),Vector3.new(0,-1.59,0),body) end
                local rightHand=part(rig=="R6" and "Right Arm" or "RightHand",Vector3.new(.58,rig=="R6" and 1.60 or .58,.62),
                    Vector3.new(-1.47,rig=="R6" and -.18 or -.38,.52),skin)
                part(rig=="R6" and "Left Arm" or "LeftUpperArm",Vector3.new(.62,1.48,.65),Vector3.new(1.43,-.55,.03),body)
                local target=head;local key="HatAttachment";local at=Vector3.new(0,.48,0);local extra=Vector3.new(0,.25,0)
                if a.art==2 or (a.art==5 and a.role~="horns") then key="FaceFrontAttachment";at=Vector3.new(0,.05,.76);extra=Vector3.new(0,0,.02)
                elseif a.art==3 then key="HairAttachment";at=Vector3.new(0,.37,0);extra=Vector3.new(0,-.19,0)
                elseif a.art==6 then target=torso;key="BodyBackAttachment";at=Vector3.new(0,.27,-.62);extra=Vector3.new(0,0,-.14)
                elseif a.art==7 then target=rightHand;key="RightGripAttachment";at=Vector3.new(0,-.12,.36);extra=Vector3.new(-.42,.31,.07) end
                local bind=Instance.new("Attachment");bind.Name=key;bind.Position=at;bind.Parent=target
                local handle=Instance.new("Part");handle.Name="PreviewHandle";handle.Transparency=1;handle.Anchored=true;handle.CanCollide=false;handle.Parent=dummy
                local source=Instance.new("Attachment");source.Name=key;source.Position=-extra;source.Parent=handle
                handle.CFrame=bind.WorldCFrame*source.CFrame:Inverse()
                -- Original art is authored about world-origin, so use an
                -- explicit single transform, not the Model's visual centroid.
                for _,o in ipairs(stock:GetDescendants()) do
                    if o:IsA("BasePart") then o.CFrame=handle.CFrame*o.CFrame end
                end
                stock.Parent=world
                ctx.sf:SetAttribute("CatalogueRig",rig)
                ctx.sf:SetAttribute("CatalogueAttachment",key)
                ctx.sf:SetAttribute("CatalogueAttachmentError",(source.WorldPosition-bind.WorldPosition).Magnitude)
                local aim=Vector3.new(-.12,.21,0)
                local from=a.art==6 and Vector3.new(.40,.09,-1) or Vector3.new(.29,.09,1)
                camera.CFrame=CFrame.lookAt(aim+from.Unit*12.7,aim)
            end
        end
    end
    local rig="R6"
    refresh=function()
        if not rows or not rows.Parent then return end
        rows:ClearAllChildren()
        if searchKey~=query or filterKey~=filter then
            cache=ctx.db.query(query,filter);searchKey=query;filterKey=filter
        end
        local filtered=cache
        local pad=9
        local choice=selected and ctx.db.find(selected) or nil
        if choice then
            local side=w>=460 or h<340
            local artH=side and math.max(55,h-154) or math.max(58,h-290)
            local split=side and math.floor(w*.44) or w-20
            local art=ctx.frame(rows,"CatalogueArtwork",choice.rarity==8 and C("25242D") or C("E6ECF8"),.03)
            ctx.box(art,pad,3,split,artH)
            if ctx.db.isPlayable(choice) then simpleRig(art,choice,rig)
            else words(art,"NoMedia","Research record · asset not cleared",6,5,split-12,artH-10,20) end
            local x,y,tw=side and split+18 or pad,side and 3 or artH+4,side and w-split-27 or w-20
            words(rows,"ItemHeading",choice.name,x,y,tw,26,22,left)
            local compactDetail=side and h<282
            if not compactDetail then words(rows,"ItemDetails",choice.category.." · "..(choice.status or "Original"),x,y+26,tw,22,15,left) end
            local lineY=compactDetail and y+23 or y+48
            words(rows,"Permissions",choice.playable and ("Provisional RAP: "..ctx.compact(choice.inGameRap)) or "No media authorization",x,lineY,tw,20,14,left)
            if choice.playable then
                action(rows,"CatalogueRigToggle",rig.." · Switch fit",x,lineY+20,math.min(tw,170),44,function() rig=rig=="R6" and "R15" or "R6";refresh() end)
            end
            indicator.Text="Item details";return
        end
        local visible=math.max(1,math.floor((h-158)/48))
        local pages=math.max(1,math.ceil(#filtered/visible))
        page=math.clamp(page,1,pages)
        indicator.Text=("%d found  •  %d / %d"):format(#filtered,page,pages)
        if #filtered==0 then words(rows,"CatalogueEmpty","No accessories match this search.",pad,8,w-2*pad,48,18);return end
        for j=1,visible do
            local a=filtered[(page-1)*visible+j]
            if a then
                local color=({C("D8E9FB"),C("DFEBCE"),C("F8DDDF"),C("F4E8BD"),C("E6D6A8"),C("E9D9F8"),C("F6DDBF"),C("DCD9E2")})[a.rarity] or C("E7EBF4")
                action(rows,"CatalogueItem_"..j,a.name.."  ·  "..(a.playable and ranges[a.rarity+1] or "Research only"),pad,(j-1)*48,w-2*pad,44,function() selected=a.id;refresh() end,color)
            end
        end
    end
    build=function()
        panel:ClearAllChildren();layout()
        words(panel,"CatalogueTitle","ACCESSORY CATALOGUE",12,0,w-70,45,23,left)
        action(panel,"CloseCatalogue","×",w-53,0,48,44,close)
        local t=Instance.new("TextBox")
        t.Name="CatalogueSearch";t.PlaceholderText="Search names, categories, creators";t.ClearTextOnFocus=false;t.Text=query
        t.Font=Enum.Font.SourceSansSemibold;t.TextSize=16;t.TextColor3=C("25364F");t.BackgroundColor3=C("E8EDF8");t.BorderSizePixel=0
        ctx.box(t,9,48,w-134,44);t.Parent=panel
        action(panel,"CatalogueRarity",ranges[filter+1],w-120,48,111,44,function()
            filter=(filter+1)%#ranges;selected=nil;page=1
            panel:FindFirstChild("CatalogueRarity").Caption.Text=ranges[filter+1];refresh()
        end)
        rows=ctx.frame(panel,"CatalogueRows",C("FFFFFF"),1);ctx.box(rows,0,98,w,h-151)
        rows.ClipsDescendants=true
        indicator=words(panel,"CataloguePage","",61,h-49,w-122,44,15)
        action(panel,"CataloguePrevious","‹",9,h-49,48,44,function() if selected then selected=nil else page-=1 end;refresh() end)
        action(panel,"CatalogueNext","›",w-57,h-49,48,44,function() selected=nil;page+=1;refresh() end)
        t:GetPropertyChangedSignal("Text"):Connect(function() if active and t.Parent then query=t.Text:sub(1,80);page=1;selected=nil;refresh() end end)
        refresh()
    end
    return {
        show=function() active=true;panel.Visible=true;build() end,
        hide=function() active=false;panel.Visible=false;panel:ClearAllChildren() end,
        resize=function() if active then build() end end,
        back=function() if selected then selected=nil;refresh() else close() end end,
        active=function() return active end,
    }
end
