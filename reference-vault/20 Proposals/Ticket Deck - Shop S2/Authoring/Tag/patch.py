"""Shop S2 Custom Tag, applied to an unmodified Shop S1 feature block."""
def apply(src):
    def replace(old,new):
        nonlocal src
        if src.count(old) != 1:
            raise ValueError(f'Expected one tag anchor: {old[:90]}')
        src=src.replace(old,new,1)
    replace('    local liveTag, tagHue, timerConn, lastTick = nil, 0, nil, -1',
            '    local liveTag, paintTag, releaseTag, timerConn, lastTick, savedMode = nil, nil, nil, nil, -1, "Solid"')
    replace('            draft=table.clone(session.tag)',
            '            draft=table.clone(session.tag)\n            draft.mode=savedMode')
    replace('        liveTag=nil;boostLabel=nil;timeLabel=nil;timerLabel=nil',
            '        if releaseTag then releaseTag() end\n        releaseTag=nil;paintTag=nil;liveTag=nil;boostLabel=nil;timeLabel=nil;timerLabel=nil')
    replace('''            if liveTag and draft and draft.chroma then
                if ctx.reduced() then
                    liveTag.TextColor3=rgb(draft.color)
                else
                    tagHue=(os.clock()/7)%1
                    liveTag.TextColor3=Color3.fromHSV(tagHue,.47,1)
                end
            end''','''            if paintTag and draft and draft.chroma then paintTag() end''')
    start=src.index('    local function tagPreview(')
    end=src.index('    local function codes(',start)
    assert 'local function applyColor' in src[start:end]
    return src[:start]+EDITOR+src[end:]


EDITOR=r'''    -- A private mock nameplate. All artwork below is native UI; no player,
    -- chat, replicated label, real identity, asset fetch or server is involved.
    local function nameplate(p,x,y,w,h)
        local scene=box(p,"TagSample",x,y,w,h,rgb("FCFDFF"),0,6)
        scene.ClipsDescendants=true
        local sky=Instance.new("UIGradient")
        sky.Rotation=90
        sky.Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,rgb("192C49")),
            ColorSequenceKeypoint.new(.65,rgb("365C80")),
            ColorSequenceKeypoint.new(1,rgb("8CAAAD")),
        })
        sky.Parent=scene
        local s=math.clamp(math.floor((h-42)/8),4,15)
        local water=math.floor(h*.79)
        local lake=box(scene,"Lake",0,water,w,h-water,rgb("377891"),.07,5)
        box(lake,"Waterline",0,0,w,2,rgb("9DDEE2"),.36)
        for i,v in ipairs({{.025,.35,.15},{.68,.52,.25},{.14,.74,.15},{.8,.17,.11}}) do
            box(lake,"Ripple"..i,w*v[1],(h-water)*v[2],w*v[3],2,rgb("BAE7DF"),.44,1)
        end
        -- A tiny layered pine shoreline, drawn only in this preview.
        for i,f in ipairs({.035,.11,.18,.77,.85,.935}) do
            local ph=math.floor((i%3==0 and .26 or i%3==1 and .19 or .35)*h)
            for j=1,3 do
                local fw=math.min(w*.072,ph*(.12+.075*j))
                box(scene,"Fir"..i,w*f-fw/2,water-ph+(j-1)*ph*.29,fw,ph*.43,
                    i%2==0 and rgb("264F63") or rgb("296571"),0,2)
            end
        end
        local center=math.floor(w/2)
        local headSize=math.floor(math.min(w*.31,(h-42)*.61))
        local headY=h-math.floor(headSize*1.45)
        local cx=center-math.floor(headSize/2)
        local function part(parent,n,x0,y0,w0,h0,color,r)
            return box(parent,n,x0,y0,w0,h0,rgb(color),0,r)
        end
        local shoulderH=h-headY-headSize+1
        local torso=part(scene,"Torso",center-headSize,headY+headSize-1,headSize*2,shoulderH,"4C87C3",4)
        part(torso,"Jacket",headSize*.29,0,headSize*1.42,shoulderH,"24518C",3)
        part(torso,"Collar",headSize*.74,0,headSize*.52,shoulderH,"B5E8FA",2)
        local head=part(scene,"Head",cx,headY,headSize,headSize,"FFCF61",math.floor(headSize*.18))
        part(head,"Sunlit",headSize*.1,1,headSize*.8,math.max(1,headSize*.07),"FFE7A0",2)
        for _,f in ipairs({.31,.63}) do
            part(head,"Eye",headSize*f,headSize*.36,math.max(2,headSize*.075),headSize*.14,"132438",s)
        end
        for i=-2,2 do
            part(head,"Smile",headSize*(.46+.078*i),headSize*(.685-.028*i*i),math.ceil(headSize*.097),math.max(2,math.ceil(headSize*.054)),"132438",2)
        end
        local banner=math.max(21,math.min(34,math.floor(headY*.46)))
        local rapH=math.max(16,math.min(24,math.floor(headY*.32)))
        local top=math.max(0,math.floor((headY-banner-rapH)*.52))
        local function outlined(n,value,ty,th,cap,col)
            local t=text(scene,n,value,3,ty,w-6,th,cap,col,bold)
            t.TextStrokeColor3=rgb("0E182B");t.TextStrokeTransparency=.09
            return t
        end
        liveTag=outlined("SampleText","",top,banner,25,white)
        local name=outlined("SampleName","HarborGuide",top,banner,25,white)
        liveTag.TextXAlignment=R;name.TextXAlignment=L
        outlined("SampleRAP","42,860 RAP",top+banner,rapH,19,rgb("FFDA65"))
        local tagLimit=liveTag:FindFirstChild("UITextSizeConstraint")
        local nameLimit=name:FindFirstChild("UITextSizeConstraint")
        tagLimit.MinTextSize=6;nameLimit.MinTextSize=6
        liveTag.ClipsDescendants=true;name.ClipsDescendants=true
        local previous
        local function em(s)
            local total=0
            for i=1,#s do
                local glyph=s:sub(i,i)
                total+=glyph:find("[WMwm]") and 1.06 or glyph:find("[Iil1_%-%[%] ]") and .56 or .77
            end
            return total
        end
        local nameEM=em(name.Text)
        return function(value)
            if previous==value then return end
            previous=value
            local tagText="["..value.."]"
            liveTag.Text=tagText
            local tagEM=em(tagText)
            local side,gap=6,6
            local avail=w-2*side-gap
            local size=math.max(6,math.min(25,banner-4,math.floor((avail-3)/(tagEM+nameEM))))
            tagLimit.MaxTextSize=size;nameLimit.MaxTextSize=size
            local tw=math.min(avail-12,math.ceil(tagEM*size))
            local nw=math.min(avail-tw,math.ceil(nameEM*size))
            local lx=math.floor((w-nw-tw-gap)/2)
            dims(liveTag,lx,top,tw,banner)
            dims(name,lx+tw+gap,top,nw,banner)
        end
    end

    local function tagPreview(p,w,h)
        local tap=view.touch and math.ceil(44/view.s) or 37
        local hit=h<300 and tap or view.hit
        local wide=w>=386
        local width=math.min(708,w-6)
        local left=math.floor((w-width)/2)
        local gap=wide and (width>=530 and 16 or 9) or 0
        local picW=wide and math.clamp(math.floor(width*.42),150,292) or width
        local toolsW=wide and width-gap-picW or width
        local rx=wide and left+picW+gap or left
        local side=wide and toolsW<#Model.colors*tap
        local swW=side and width or toolsW
        local split=swW<#Model.colors*tap
        local swHeight=split and hit*2 or hit
        local labels=h>=304 and wide and 23 or 0
        local statusH=wide and picW<231 and 35 or 26
        local extra=wide and (side and 0 or swHeight) or swHeight+statusH+hit+5
        local fixed=labels+2*hit+extra+10
        local padH=math.clamp(h-fixed-(wide and 4 or 106),72,wide and 181 or 124)
        local areaH=fixed+padH
        local picH=wide and math.max(84,areaH-hit-statusH-6) or math.clamp(h-areaH-4,77,121)
        local top=math.max(2,math.floor((h-areaH-(wide and 0 or picH)-(side and swHeight or 0))/2))
        local placeLabel=nameplate(p,left,top,picW,picH)
        local iy=wide and top+labels or top+picH+4
        local hexW=math.clamp(math.floor(toolsW*.35),91,124)
        local nameW=toolsW-hexW-7
        local hx=rx+toolsW-hexW
        if labels>0 then
            text(p,"TagTitle","Custom Tag",rx,top,nameW,labels,20,ink,bold,L)
            text(p,"TagHexTitle","Hex color",hx,top,hexW,labels,17,muted,body,L)
        end
        local py=iy+hit+4
        local modesY=py+padH+3
        local swY=side and top+areaH or modesY+hit+1
        local fy=wide and top+picH+2 or swY+swHeight+2
        local status=text(p,"TagStatus","",left,fy,picW,statusH,16,muted,body,M,true)
        local stamp=panel
        local function current()
            return surface.active and panel==stamp and state=="Tag" and draft~=nil
        end
        local modes,swatches={},{}
        local editHex,shade,hueRing,svRing,colorWell
        local function adopt(hxColor)
            local base=rgb(hxColor)
            local hue,sat,val=base:ToHSV()
            draft.hue=sat>0 and hue or draft.hue or 0
            draft.sat=sat;draft.val=val
            draft.color=hxColor
        end
        if draft.hue==nil then adopt(draft.color) end
        draft.rawHex=draft.rawHex or "#"..draft.color
        local function validHex()
            return draft.rawHex:match("^#?(%x%x%x%x%x%x)$")
        end
        local prism=Instance.new("UIGradient")
        prism.Enabled=false;prism.Parent=liveTag
        local dark,light=rgb("0C172A"),rgb("F0F7FF")
        local function chromaTone()
            if not current() then return end
            local moving=draft.chroma and not ctx.reduced()
            local wave=moving and draft.mode=="Prism"
            local col=rgb(draft.color)
            if moving then
                col=wave and white or Color3.fromHSV((draft.hue+os.clock()/8)%1,.54,1)
            end
            if liveTag.TextColor3~=col then liveTag.TextColor3=col end
            local outline=(col.R*.21+col.G*.72+col.B*.07)<.34 and light or dark
            if liveTag.TextStrokeColor3~=outline then liveTag.TextStrokeColor3=outline end
            if prism.Enabled~=wave then prism.Enabled=wave end
            if wave then prism.Offset=Vector2.new(math.sin(os.clock()*1.48)*.61,0) end
        end
        paintTag=chromaTone
        local function update()
            if not current() then return end
            local res=session:previewTag(draft.text,draft.color,draft.chroma)
            local ok=validHex()~=nil and res.ok
            placeLabel(res.ok and res.text or "VIP")
            local hue=draft.hue
            prism.Color=ColorSequence.new({
                ColorSequenceKeypoint.new(0,Color3.fromHSV((hue+.88)%1,.55,1)),
                ColorSequenceKeypoint.new(.32,Color3.fromHSV(hue,.62,1)),
                ColorSequenceKeypoint.new(.5,rgb("FFF9DF")),
                ColorSequenceKeypoint.new(.68,Color3.fromHSV((hue+.13)%1,.5,1)),
                ColorSequenceKeypoint.new(1,Color3.fromHSV((hue+.26)%1,.5,1)),
            })
            chromaTone()
            if svRing then
                shade.BackgroundColor3=Color3.fromHSV(hue,1,1)
                svRing.Position=UDim2.new(draft.sat,0,1-draft.val,0)
                hueRing.Position=UDim2.new(.5,0,hue,0)
                colorWell.BackgroundColor3=rgb(draft.color)
            end
            for i,r in ipairs(swatches) do
                local picked=Model.colors[i]==draft.color
                r.Color=picked and ink or rule
                r.Transparency=picked and 0 or .55
                r.Thickness=picked and 2 or 1
            end
            for id,v in pairs(modes) do
                local picked=id==draft.mode
                v.face.BackgroundColor3=picked and rgb("DAC5FF") or rgb("E5ECF5")
                v.line.Visible=picked
            end
            editHex.TextColor3=validHex() and ink or danger
            local note=not session:owns("vip") and "Requires VIP, then Custom Tag."
                or not session:owns("tag") and "VIP ready. Custom Tag required."
                or "Local preview only."
            if draft.chroma and ctx.reduced() then note="Motion off: showing base color." end
            status.Text=not validHex() and "Use six hex digits, e.g. #8FC6FF."
                or not res.ok and res.message or hint or note
            status.TextColor3=(not ok or bad) and danger or hint and sea or muted
            attr("TagValid",ok);attr("Chroma",draft.chroma);attr("TagMode",draft.mode)
            attr("TagHex",draft.color)
        end
        local function apply()
            if not current() then return end
            local valid=session:previewTag(draft.text,draft.color,draft.chroma)
            if not valid.ok or not validHex() then
                ctx.play("error");update();return
            end
            if not session:owns("vip") then pick(Model.byId.vip);return end
            if not session:owns("tag") then pick(Model.byId.tag);return end
            local result=session:applyTag(draft.text,draft.color,draft.chroma)
            if result.ok then savedMode=draft.mode end
            hint=result.ok and "Tag preview saved." or result.message;bad=not result.ok
            ctx.play(result.ok and "success" or "error")
            update();report(result.status)
            pulse(status,left,fy,3)
        end
        local function changed()
            hint=nil;bad=false;update()
        end
        local function syncColor()
            draft.rawHex="#"..draft.color
            if editHex.Text~=draft.rawHex then editHex.Text=draft.rawHex end
            changed()
        end
        local editText=field(p,"TagInput",draft.text,"Your tag",rx,iy,nameW,hit,function(value)
            draft.text=value;changed()
        end)
        editText.TextScaled=true
        local limit=Instance.new("UITextSizeConstraint")
        limit.MinTextSize=11;limit.MaxTextSize=19;limit.Parent=editText
        editHex=field(p,"TagHex",draft.rawHex,"#RRGGBB",hx,iy,hexW,hit,function(value)
            if draft.rawHex==value then return end
            draft.rawHex=value
            local raw=validHex()
            if raw then adopt(raw:upper()) end
            changed()
        end,function()
            if validHex() then syncColor() else ctx.play("error") end
        end)
        editHex.TextSize=17
        editHex.TextScaled=true
        local hexLimit=Instance.new("UITextSizeConstraint")
        hexLimit.MinTextSize=11;hexLimit.MaxTextSize=18;hexLimit.Parent=editHex
        colorWell=box(editHex.Parent,"BaseColor",hexW-16,7,10,hit-18,rgb(draft.color),0,2)
        rim(colorWell,rule,.5)
        dims(editHex,6,0,hexW-25,hit-4)
        -- Two gradients compose a continuous saturation/value square.
        -- Absolute coordinates keep the hit test independent of UI scale.
        local railW=math.max(36,tap)
        local squareW=toolsW-railW-3
        local function capture(n,x0,width0)
            local b=Instance.new("TextButton")
            b.Name=n;b.BackgroundTransparency=1;b.Text="";b.AutoButtonColor=false
            b.Active=true;b.Selectable=true
            dims(b,x0,py,width0,padH);b.Parent=p
            return b
        end
        local sv=capture("TagSV",rx,squareW)
        local hue=capture("TagHue",rx+squareW+3,railW)
        shade=box(sv,"Shade",5,5,squareW-10,padH-10,white,0,4)
        local tint=box(shade,"Tint",0,0,squareW-10,padH-10,white,0,4)
        local value=box(shade,"Value",0,0,squareW-10,padH-10,rgb("000000"),0,4)
        local a=Instance.new("UIGradient")
        a.Transparency=NumberSequence.new(0,1);a.Parent=tint
        local b=Instance.new("UIGradient")
        b.Rotation=90;b.Transparency=NumberSequence.new(1,0);b.Parent=value
        local rail=box(hue,"Spectrum",6,5,railW-12,padH-10,white,0,4)
        local spectrum=Instance.new("UIGradient")
        local hues={}
        for i=0,6 do
            table.insert(hues,ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1)))
        end
        spectrum.Color=ColorSequence.new(hues);spectrum.Rotation=90;spectrum.Parent=rail
        local function marker(parent,ww,hh)
            local ring=box(parent,"Selector",0,0,ww,hh,white,1,hh/2)
            ring.AnchorPoint=Vector2.new(.5,.5)
            local border=rim(ring,dark,.11)
            border.Thickness=3
            local center=box(ring,"Center",0,0,ww,hh,white,1,hh/2)
            local edge=rim(center,white,0);edge.Thickness=1.5
            return ring
        end
        svRing=marker(shade,11,11)
        hueRing=marker(rail,railW-7,6)
        local function writeHSV(hue0,sat,val)
            draft.hue=math.clamp(hue0,0,1)
            draft.sat=math.clamp(sat,0,1)
            draft.val=math.clamp(val,0,1)
            local c=Color3.fromHSV(draft.hue,draft.sat,draft.val)
            draft.color=string.format("%02X%02X%02X",math.round(c.R*255),math.round(c.G*255),math.round(c.B*255))
            syncColor()
        end
        local active,channel
        local frame=scroll
        local listeners={}
        local function wire(signal,fn)
            if signal then table.insert(listeners,signal:Connect(fn)) end
        end
        local function finish()
            if not active then return end
            active=nil;channel=nil
            if frame and frame.Parent then frame.ScrollingEnabled=true end
        end
        releaseTag=function()
            finish()
            for _,connection in ipairs(listeners) do connection:Disconnect() end
        end
        local function move(where)
            if not current() or not channel then return end
            local loc,size=channel.AbsolutePosition,channel.AbsoluteSize
            if size.X<1 or size.Y<1 then return end
            local x0=(where.X-loc.X)/size.X
            local y0=(where.Y-loc.Y)/size.Y
            if channel==rail then writeHSV(y0,draft.sat,draft.val)
            else writeHSV(draft.hue,x0,1-y0) end
        end
        local function bind(control,track)
            control.InputBegan:Connect(function(input)
                if not current() or active then return end
                local device=input.UserInputType
                if device~=Enum.UserInputType.MouseButton1 and device~=Enum.UserInputType.Touch then return end
                active=input;channel=track
                frame.ScrollingEnabled=false
                move(input.Position)
            end)
        end
        bind(sv,shade);bind(hue,rail)
        local uis=ctx.UIS
        wire(uis.InputChanged,function(input)
            if active and (input==active or (active.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseMovement)) then
                move(input.Position)
            end
        end)
        wire(uis.InputEnded,function(input)
            if active and (input==active or (active.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseButton1)) then
                finish()
            end
        end)
        wire(uis.WindowFocusReleased,finish)
        wire(uis.InputBegan,function(input)
            if active or not current() or not ctx.GuiService or uis:GetFocusedTextBox() then return end
            local selected=ctx.GuiService.SelectedObject
            if selected~=sv and selected~=hue then return end
            local key=input.KeyCode
            local dx=key==Enum.KeyCode.Right and 1 or key==Enum.KeyCode.Left and -1 or 0
            local dy=key==Enum.KeyCode.Down and 1 or key==Enum.KeyCode.Up and -1 or 0
            if dx==0 and dy==0 then return end
            if selected==hue then writeHSV(draft.hue+(dx+dy)/360,draft.sat,draft.val)
            else writeHSV(draft.hue,draft.sat+dx*.01,draft.val-dy*.01) end
        end)
        for i,id in ipairs({"Solid","Chroma","Prism"}) do
            local x0,x1=math.floor((i-1)*toolsW/3),math.floor(i*toolsW/3)
            local _,_,face=action(p,"Tag"..id,id,rx+x0,modesY,x1-x0,hit,shell,function()
                draft.mode=id;draft.chroma=id~="Solid"
                ctx.play("tap");changed()
            end)
            local line=box(face,"Selected",math.floor((x1-x0)/2)-11,
                hit-(view.touch and 8 or 4)-5,21,2,rgb("69419D"),0,1)
            modes[id]={face=face,line=line}
        end
        local step=swW/(split and 3 or #Model.colors)
        for i,c in ipairs(Model.colors) do
            local index=split and (i-1)%3 or i-1
            local x0=math.floor(index*step)
            local x1=math.floor((index+1)*step)
            local btn=interactive(p,"TagSwatch"..i,(side and left or rx)+x0,
                swY+(split and i>3 and hit or 0),x1-x0,hit,function()
                adopt(c);ctx.play("tap");syncColor()
            end)
            local size=math.floor(math.min(29,step-10,hit-12))
            local chip=box(btn,"Ink",(x1-x0-size)/2,(hit-size)/2,size,size,rgb(c),0,math.floor(size/2))
            swatches[i]=rim(chip,rule,.55)
        end
        local backW=math.max(tap,math.floor(picW*.27))
        local bottom=fy+statusH
        action(p,"TagBack","Back",left,bottom,backW,hit,shell,back)
        local title=not session:owns("vip") and "Preview VIP" or not session:owns("tag")
            and (picW<235 and "Preview Tag" or "Preview Custom Tag") or "Apply preview"
        action(p,"TagApply",title,left+backW+5,bottom,picW-backW-5,hit,mint,apply)
        update()
        return math.max(bottom+hit,swY+swHeight)+3
    end

'''
