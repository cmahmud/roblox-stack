"""S2: ShopView-only transform. Fails closed if S1 anchors move."""
def apply(src):
    def once(old,new):
        nonlocal src
        if src.count(old)!=1:
            raise ValueError(("expected one ShopView anchor",old[:100],src.count(old)))
        src=src.replace(old,new,1)
    def section(a,b,new):
        nonlocal src
        if src.count(a)!=1 or src.count(b)!=1:
            raise ValueError((a,b))
        start=src.index(a)
        end=src.index(b,start+len(a))
        src=src[:start]+new+src[end:]
    once("Shop S1. Local presentation only.","Shop S2. Local presentation only.")
    once('skip="B6DEFF", unobtainables="D7C5FD", vip="FFE698"', 'skip="B6DEFF", unobtainables="101320", vip="FFDE82"')
    once('unobtainables="Eligible case drops", vip="Tag, lounge & R15"', 'unobtainables="Chance in cases", vip="Tag, lounge & R15"')
    once('local function interactive(p,n,x,y,w,h,fn)',r'''-- Keep the same hit target through press and hover. Only the art moves.
    local lifts,glints={},{}
    local function illustration(b,key,x,y,d)
        x,y,d=math.round(x),math.round(y),math.floor(d)
        local v=art(b,key,x,y,d)
        lifts[b]={object=v,x=x,y=y}
        return v
    end
    -- A short moving reflection on the paper, never over text or hit targets.
    -- Use the Shop's one connection, stagger the sweeps and idle between them.
    local function foil(host,w,h,id,top)
        local gold=id=="vip"
        local silver=id=="unobtainables"
        local v=box(host,"Foil",0,0,w,h,gold and rgb("FFF8BC") or white,0,5)
        local g=Instance.new("UIGradient")
        local key=NumberSequenceKeypoint.new
        local a=silver and .902 or gold and .64 or .71
        g.Rotation=gold and 26 or 16
        g.Transparency=NumberSequence.new({
            key(0,1),key(.31,1),key(.47,a),key(.51,a+.05),
            key(.54,1),key(.554,a+.08),key(.62,1),key(1,1),
        })
        g.Offset=Vector2.new(-1,0)
        g.Parent=v
        v.Visible=false
        table.insert(glints,{object=v,gradient=g,y=top,bottom=top+h,
            start=os.clock()+(gold and 2.60 or silver and 4.5 or .2),
            duration=gold and 1.76 or silver and 1.58 or 2.29})
    end
    local function updateFoil()
        if #glints==0 or not scroll then return end
        local first=scroll.CanvasPosition.Y
        local last=first+view.bodyH
        local now,still=os.clock(),ctx.reduced()
        for _,f in ipairs(glints) do
            local phase=((now-f.start)%7.2)/f.duration
            local hot=not still and first<f.bottom and last>f.y and phase<1
            if hot~=f.object.Visible then f.object.Visible=hot end
            if hot then f.gradient.Offset=Vector2.new(-.85+phase*1.7,0) end
        end
    end
    local function interactive(p,n,x,y,w,h,fn)''')
    once('''            if b.Parent then ctx.tween(tint,{BackgroundTransparency=down and .85 or hot and .927 or 1},down and .055 or .105) end''',r'''            if not b.Parent then return end
            local duration=ctx.reduced() and 0 or down and .055 or .125
            ctx.tween(tint,{BackgroundTransparency=down and .85 or hot and .934 or 1},duration)
            local lift=lifts[b]
            if lift and duration>0 then
                ctx.tween(lift.object,{Position=rect(lift.x,lift.y+(down and 1 or hot and -2 or 0))},duration)
            end''')
    once('''        local face=box(b,"Face",1,inset,w-2,h-2*inset,color,0,5)
        rim(face,rgb("405774"),.76)
        local cap=text(b,"Caption",label,5,0,w-10,h,18,ink)''',r'''        local face=box(b,"Face",1,inset,w-2,h-2*inset,color,0,4)
        rim(face,rgb("405774"),.75)
        local cap=text(b,"Caption",label,5,0,w-10,h,18,ink)
        lifts[b]={object=cap,x=5,y=0}''')
    once('''        local gap=w<490 and 9 or 13''',r'''        if state=="Preview" then
            w=math.min(w,498)
            h=math.min(h,(touch and math.max(48,math.ceil(48/s)) or 42)*2+159)
        end
        local gap=w<490 and 9 or 13''')
    once('local row=land or h<289 or w>=526','local row=land or h<289 or w>=526 or state=="Preview"')
    once('return {w=w,h=h,x=x,y=y,s=s,gap=gap,touch=touch,hide=hide,hit=hit,row=row,header=header,lane=lane,','return {w=w,h=h,x=x,y=y,s=s,gap=gap,touch=touch,hide=hide,hit=hit,row=row,header=header,lane=lane,land=land,')
    once('''        local reply=session:confirm(receipt,os.clock())
        receipt=nil
        exitPreview()
        hint=reply.message;bad=not reply.ok''',r'''        local at=os.clock()
        local extending=session:remaining(at)>0
        local reply=session:confirm(receipt,at)
        receipt=nil
        exitPreview()
        hint=reply.message;bad=not reply.ok
        if reply.ok and reply.product and reply.product.seconds then
            -- Never park a second frozen countdown next to the live one.
            hint=extending and "Time extended. Luck stays at 2x." or "Timer started. Extra time adds up."
        end''')
    once('''        if not single then
            text(p,"Mode","Preview only  ·  No charge",78,0,w-hit-83,hit,15,muted,body,R)
        end''',r'''        if not single and not (state=="Browse" and (tab==1 or tab==3)) then
            text(p,"Mode","Preview only  ·  No charge",78,0,w-hit-83,hit,15,muted,body,R)
        end''')
    once('''        local shortNames=tabs*view.s<309
        local weights=shortNames and {0,.24,.46,.76,1} or {0,.285,.465,.697,1}''',r'''        local shortNames=tabs*view.s<321
        local weights=shortNames and {0,.24,.47,.76,1} or {0,.285,.465,.697,1}
        if view.touch and .23*tabs<hit then
            local endPad=math.min(hit,math.floor(tabs/4))/tabs
            weights={0,endPad,2*endPad,1-endPad,1}
        end''')
    once('''                rim(f,ink,.84)''',r'''                rim(f,ink,.84)
                box(b,"Current",math.floor((width-16)/2),hit-7,16,3,ink,.07,1)''')
    section('    local function ticket(p,n,x,y,w,h,item)','    local function productHost(p,item,x,y,w,h)',r'''    local function ticket(p,n,x,y,w,h,item)
        local id=item.id
        local gold=id=="vip"
        local dark=id=="unobtainables"
        local feature=id=="skip"
        local t=paper(p,w,h,rgb(tints[id]))
        t.Name=n
        t.Position=rect(x,y)
        t.BackgroundColor3=dark and rgb("0D101A") or white:Lerp(rgb(tints[id]),feature and .86 or gold and .84 or .69)
        t.BackgroundTransparency=dark and 0 or .026
        local shade=t:FindFirstChild("Prism")
        if shade then
            shade.ImageTransparency=dark and .23 or gold and .26 or .39
            if dark then shade.ImageColor3=rgb("C4CBE1")
            elseif gold then shade.ImageColor3=rgb("AC6417")
            elseif feature then shade.ImageColor3=rgb("2A77B3") end
        end
        if feature or gold or dark then
            local wash=Instance.new("UIGradient")
            wash.Rotation=24
            wash.Color=ColorSequence.new(gold and rgb("FFFFFF") or dark and rgb("FFFFFF") or rgb("BAEBFF"),
                gold and rgb("FFCC8B") or dark and rgb("A8BCDA") or rgb("F2FFFF"))
            wash.Parent=t
            foil(t,w,h,id,p.Position.Y.Offset+y)
            if gold then rim(t,rgb("AD7115"),.38) end
        end
        return t
    end
    -- A price is information, not a green purchase button. The ticket itself
    -- opens a clearly named preview. Show the proposed regular in that preview.
    local link=rgb("164A83")
    local function amount(p,item,x,y,w,h,large)
        local owned=session:owns(item.id)
        local hero=item.id=="skip"
        local height=math.min(h,large and 65 or hero and 53 or 47)
        local yy=math.floor(y+(h-height)/2)
        local b=box(p,"PriceTicket",x,yy,w,height)
        local top=math.floor(height*(large and .46 or .49))
        if owned then
            local d=math.min(23,top,math.floor(w*.25))
            local span=math.min(w,d+51+4)
            local ox=math.floor((w-span)/2)
            art(b,"owned",ox,(top-d)/2,d)
            text(b,"Owned","Owned",ox+d+2,0,span-d-2,top,large and 19 or 17,sea)
        else
            text(b,"Price",money(item.price).." Robux",1,0,w-2,top,large and 23 or 18,ink)
        end
        local cta=item.id=="tag" and owned and "Edit tag" or owned and "View pass" or "Preview"
        if hero and not owned then
            local face=box(b,"PreviewFace",1,top+1,w-2,height-top-1,mint,.01,4)
            rim(face,sea,.62)
            text(b,"Action",cta,3,top,w-6,height-top,large and 20 or 17,sea)
        else
            local span=math.min(w,cta=="View pass" and 77 or 67)
            local ox=math.floor((w-span)/2)
            text(b,"Action",cta,ox,top,span-10,height-top,16,link)
            for i,angle in ipairs({45,-45}) do
                local chevron=box(b,"Open",ox+span-7,top+(height-top)/2+(i==1 and -3 or 1),6,2,link,0,1)
                chevron.Rotation=angle
            end
        end
    end
''')
    section('    local function flagship(p,w,h,y)','    local function catalog(p,w,h)',r'''    local function flagship(p,w,h,y)
        local item=Model.passes[1]
        local b=productHost(p,item,0,y,w,h)
        local stock=ticket(b,"Flagship",1,2,w-2,h-5,item)
        local wide=w>=468
        local d=math.min(h-2,math.floor(w*(wide and .232 or .24)))
        local offset=wide and math.floor(w*.035) or 3
        local x=d+offset+(wide and 13 or 3)
        local rw=wide and math.min(141,math.floor(w*.234)) or math.min(95,math.floor(w*.27))
        local right=w-rw-(wide and offset or 8)
        local tw=right-x-(wide and 32 or 12)
        local cut=right-(wide and 15 or 6)
        -- Punched end of a real ticket, dividing the artwork from the stub.
        for j=9,h-13,8 do box(stock,"Perforation",cut,j,1,4,rgb("226397"),.5) end
        local punch=wide and 12 or 9
        for _,py in ipairs({-punch/2,h-5-punch/2}) do
            box(stock,"Notch",cut-punch/2,py,punch,punch,rgb("F5F7FA"),0,punch)
        end
        local mark=illustration(b,item.id,offset,(h-d)/2,d)
        pulse(mark,offset,math.round((h-d)/2),5)
        local title=wide and 36 or 24
        local caption=w>=625 and "Go straight to your reward. No reel, no wait." or "Open straight to the reward."
        local th=wide and 44 or 32
        local bh=wide and 26 or 34
        local yy=math.floor((h-th-bh)/2)
        text(b,"Name",item.name,x,yy,tw,th,title,rgb("102F55"),display,L)
        text(b,"Benefit",caption,x,yy+th,tw,bh,wide and 18 or 15,rgb("24425F"),body,L,not wide)
        amount(b,item,right,0,rw,h,wide)
    end
    local function subtitle(item)
        if item.id=="tag" and session:owns("vip") then return "Text & color" end
        return summaries[item.id]
    end
    local function tile(p,item,x,y,w,h)
        local b=productHost(p,item,x,y,w,h)
        local pass=item.kind=="pass"
        local foot=47
        local pic=math.min(h-foot-46,w-4)
        ticket(b,"Tint",0,2,w,pic,item)
        local d=math.min(w-6,pic+1)
        illustration(b,item.id,(w-d)/2,2,d)
        local ty=pic+4
        local tint=item.id=="vip" and rgb("774309") or pass and ink or sea
        text(b,"Name",pass and item.name or money(item.amount),1,ty,w-2,23,pass and 20 or 22,tint)
        text(b,"Benefit",pass and subtitle(item) or "Case-Bux",1,ty+22,w-2,19,16,
            item.id=="tag" and rgb("8B3652") or muted,body)
        amount(b,item,math.floor(w*.04),ty+42,math.floor(w*.92),foot,false)
    end
    local function strip(p,item,x,y,w,h)
        local b=productHost(p,item,x,y,w,h)
        local pack=item.kind=="pack"
        local d=math.min(h-6,math.floor(w*.218))
        ticket(b,"Tint",2,(h-d)/2,d,d,item)
        illustration(b,item.id,2,(h-d)/2,d)
        local right=math.min(108,math.floor(w*.306))
        local left=d+9
        local tw=w-left-right-9
        local heading=pack and money(item.amount).." Case-Bux" or item.name
        local sub=pack and item.name or subtitle(item)
        text(b,"Name",heading,left,h/2-23,tw,25,20,pack and sea or ink,bold,L)
        text(b,"Benefit",sub,left,h/2+1,tw,20,16,item.id=="tag" and rgb("8B3652") or muted,body,L)
        amount(b,item,w-right-3,0,right,h,false)
        box(b,"Fold",0,h-1,w,1,rule,.61)
    end
''')
    section('        local wide=w>=626','        local first=pass and 2 or 1',r'''        local wide=w>=610 or view.land and w>=445
        local note=pass and "Launch price preview  ·  No charge" or "Sample amounts  ·  No charge"
        if w>=449 and pass then note="Launch price preview  ·  Proposed regular prices in details  ·  No charge" end
        -- Portrait shares the title line rather than stacking a second disclaimer.
        local inline=view.notice==0
        local noteH=inline and view.hit-4 or view.notice-2
        local nx,ny=inline and 75 or view.gap+2,inline and 2 or view.header+3
        local nw=inline and view.w-view.hit-78 or w-4
        if hint then
            local t=text(panel,"Feedback",hint,nx,ny,nw,noteH,17,bad and danger or sea,bold,inline and R or M,true)
            pulse(t,nx,ny,2)
        else
            text(panel,"PriceNote",note,nx,ny,nw,noteH,16,muted,body,inline and R or M,inline)
        end
        local y=0
        if pass then
            local fh=full and math.clamp(math.floor(h*.35),90,117) or (view.land and 76 or 89)
            flagship(p,w,fh,y);y+=fh+5
        end
''')
    once('''        local stripH=math.clamp(math.floor((h-y)/(cols==2 and 3 or 5)),66,92)''',
        '''        local stripH=math.clamp(math.floor((h-y-2)/(cols==2 and 3 or 5)),view.land and 60 or 64,92)''')
    once('''        view.notice=state=="Browse" and (tab==1 or tab==3) and (view.row and 29 or 27) or 0''',
        '''        view.notice=state=="Browse" and (tab==1 or tab==3) and view.row and (view.land and 23 or 27) or 0''')
    section('    local function boosts(p,w,h)','    local function tagPreview(p,w,h)',r'''    local function boosts(p,w,h)
        local wide=w>=366
        local short=h<228
        local headerH=short and 44 or 57
        local noteH=short and 19 or 25
        local cw=wide and math.min(276,math.floor((w-12)/2)) or math.min(370,w-2)
        local room=h-headerH-noteH-4
        local ph=wide and math.clamp(room,99,216) or math.clamp(math.floor((room-6)/2),94,133)
        local total=headerH+(wide and ph or 2*ph+6)+noteH
        local yy=math.max(2,math.floor((h-total)/2))
        local first=math.floor((w-(wide and 2*cw+12 or cw))/2)
        timeLabel=text(p,"LuckCountdown","",0,yy,w,short and 22 or 30,23,ink,bold)
        local info=text(p,"ExtensionRule",hint or "Extra time adds up. Luck stays at 2x.",
            0,yy+(short and 22 or 29),w,short and 20 or 23,17,hint and sea or muted,body)
        if hint then pulse(info,0,info.Position.Y.Offset,2) end
        yy+=headerH
        for i,item in ipairs(Model.boosts) do
            local x=first+(wide and (i-1)*(cw+12) or 0)
            local y=yy+(wide and 0 or (i-1)*(ph+6))
            local b=productHost(p,item,x,y,cw,ph)
            ticket(b,"Boost",1,2,cw-2,ph-4,item)
            local minutes=math.floor(item.seconds/60)
            if wide and ph>=158 then
                local d=ph-82
                illustration(b,item.id,(cw-d)/2,4,d)
                text(b,"Minutes",minutes.." minutes",3,d+3,cw-6,27,23,ink)
                amount(b,item,(cw-126)/2,d+30,126,47,false)
            else
                local d=math.min(cw*.38,ph-10)
                illustration(b,item.id,4,(ph-d)/2,d)
                local right=cw-d-14
                text(b,"Minutes",minutes.." minutes",d+6,ph/2-38,right,27,22,ink)
                amount(b,item,d+6+(right-math.min(right,114))/2,ph/2-11,math.min(right,114),47,false)
            end
        end
        local endY=yy+(wide and ph or 2*ph+6)
        text(p,"PreviewNote","Timer preview only  ·  No change to odds",0,endY,w,noteH,15,muted,body)
        return endY+noteH
    end

    local function preview(p,w,h)
        local item=product
        local hit=view.hit
        local full=w>=360
        local stageW=math.min(464,w-2)
        local x=math.floor((w-stageW)/2)
        local areaH=math.clamp(h-hit-34,94,122)
        local y=math.max(1,math.floor((h-areaH-hit-30)/2))
        local d=math.floor(math.min(areaH-6,stageW*(full and .324 or .26)))
        local py=y+math.floor((areaH-d)/2)
        local pic=box(p,"PreviewArt",x,py,d,d)
        ticket(pic,"Tint",0,0,d,d,item)
        local picture=art(pic,item.id,0,0,d)
        pulse(picture,0,0,4)
        local left=x+d+10
        local tw=stageW-d-11
        local title=item.kind=="boost" and ("2x Luck · "..(item.seconds/60).." min")
            or item.kind=="pack" and (money(item.amount).." Case-Bux") or item.name
        local titleH=full and 31 or 26
        local descH=math.max(40,math.min(55,areaH-titleH-24))
        local base=y+math.max(0,math.floor((areaH-titleH-descH-24)/2))
        text(p,"PreviewTitle",title,left,base,tw,titleH,full and 27 or 23,ink,display,L)
        local line=receipt.status=="owned" and "Owned in this preview" or money(item.price).." Robux"
        text(p,"PreviewPrice",line,left,base+titleH,tw,23,20,sea,bold,L)
        text(p,"PreviewBenefit",item.description,left,base+titleH+24,tw,descH,17,muted,body,L,true)
        local yy=y+areaH
        local aside="Preview only. No Robux charged."
        if item.regular and receipt.ok then aside="Proposed regular: "..money(item.regular).." Robux. No charge." end
        local note=text(p,"PreviewNote",aside,x,yy,stageW,26,16,muted,body)
        if item.seconds then timerLabel=note end
        yy+=27
        local half=math.floor((stageW-8)*.43)
        local primary=item.kind=="boost" and "Preview timer" or item.kind=="pack" and "Preview pack" or "Preview ownership"
        action(p,"PreviewCancel",receipt.ok and "Cancel" or "Back",x,yy,receipt.ok and half or stageW,hit,shell,back)
        if receipt.ok then
            action(p,"PreviewConfirm",primary,x+half+8,yy,stageW-half-8,hit,mint,confirm)
        end
        return yy+hit+2
    end

''')
    section('    local function codes(p,w,h)','    local function tickClock(force)',r'''    local function codes(p,w,h)
        local hit=view.hit
        local short=h<248
        local wide=w>=(short and 361 or 454)
        local width=math.min(598,w-3)
        local titleH=short and 27 or 36
        local msgH=short and 30 or 38
        local noteH=short and 19 or 23
        local minH=titleH+2*hit+msgH+noteH
        local compact=not wide and h<minH+67
        local d=wide and math.min(math.floor(width*.34),math.max(62,width-242),math.max(74,h-14))
            or compact and titleH or math.clamp(h-minH-12,51,132)
        local left0=math.floor((w-width)/2)
        local left=left0+(wide and d+10 or 0)
        local colWidth=width-(left-left0)
        local before=not wide and not compact and d+5 or 0
        local top=math.max(1,math.floor((h-minH-before)/2))
        local y=top+before
        local ax=(wide or compact) and left0 or math.floor((w-d)/2)
        local ay=wide and math.max(1,math.floor((h-d)/2)) or top
        local codeArt=art(p,"redeem",ax,ay,d)
        local giftArt=art(p,"gift",ax,ay,d)
        local entry,caption,feedback,wash,face
        local function sync(result,editing)
            codeResult=result
            local win=result.status=="redeemed"
            local used=result.status=="used"
            local ready=result.status=="valid"
            local partial=editing and result.status=="invalid"
            local neutral=result.status=="empty" or partial
            local good=win or ready
            local desc=neutral and "Try a sample code below." or result.message
            if partial then
                local token=string.upper(codeText:match("^%s*(.-)%s*$") or "")
                if ("PIER"):sub(1,#token)~=token and ("BLOOM"):sub(1,#token)~=token then
                    neutral=false;desc=result.message
                end
            elseif used then
                desc=(result.reward or "Reward").." already previewed."
            end
            codeArt.Visible=not (good or used)
            giftArt.Visible=not codeArt.Visible
            feedback.Text=desc
            feedback.TextColor3=(neutral or used) and muted or good and sea or danger
            wash.BackgroundColor3=used and shell or good and mint or rgb("FFBFC4")
            wash.BackgroundTransparency=neutral and 1 or win and .29 or .59
            face.BackgroundColor3=used and shell or win and shell or mint
            caption.Text=(win or used) and "Previewed" or "Preview"
            attr("CodeState",result.status)
            attr("S1CodeStatus",result.status)
            if win then
                pulse(giftArt,ax,ay,compact and 3 or 7)
                pulse(wash,left,wash.Position.Y.Offset,3)
            end
        end
        local function redeem()
            local result=session:redeem(codeText)
            ctx.play(result.ok and "success" or "error")
            sync(result,false);report(result.status)
        end
        local cw=math.min(111,math.floor(colWidth*.33))
        local indent=compact and d+6 or 0
        text(p,"CodeTitle","Redeem Codes",left+indent,y,colWidth-indent,titleH,short and 23 or 27,ink,display,L)
        y+=titleH
        entry=field(p,"CodeInput",codeText,"Enter code",left,y,colWidth-cw-7,hit,function(v)
            codeText=v;sync(session:checkCode(v),true)
        end,redeem)
        local submit,cap,buttonFace=action(p,"CodeRedeem","Preview",left+colWidth-cw,y,cw,hit,mint,redeem)
        caption=cap;face=buttonFace
        y+=hit
        wash=box(p,"CodeFeedback",left,y+2,colWidth,msgH-4,shell,1,4)
        feedback=text(wash,"CodeMessage","",7,0,colWidth-14,msgH-4,short and 16 or 18,muted,bold,L,true)
        y+=msgH
        local half=math.floor((colWidth-7)/2)
        local function fill(s)
            ctx.play("tap")
            entry.Text=s
            codeText=s
            sync(session:checkCode(s),true)
        end
        action(p,"CodeExample","Try PIER",left,y,half,hit,shell,function() fill("PIER") end)
        action(p,"CodeExampleBloom","Try BLOOM",left+half+7,y,colWidth-half-7,hit,rgb("E8D9FF"),function() fill("BLOOM") end)
        y+=hit
        text(p,"CodeNote","Cosmetic previews only. Nothing is added.",left,y,colWidth,noteH,15,muted,body,L)
        sync(codeResult or session:checkCode(codeText))
        return math.max(ay+d,y+noteH)
    end

''')
    once('''            item.clock.Visible=remaining>0
            item.clock.Text=clock
            dims(item.caption,3,remaining>0 and 1 or 0,item.w,remaining>0 and item.h/2 or item.h)''',r'''            local showClock=remaining>0 and not timeLabel
            item.clock.Visible=showClock
            item.clock.Text=clock
            dims(item.caption,3,showClock and 1 or 0,item.w,showClock and item.h/2 or item.h)''')
    once('''        if timeLabel then
            timeLabel.Text=remaining>0 and ("2x Luck  ·  "..clock.." left") or "2x Luck"
        end''',r'''        if timeLabel then
            timeLabel.Text=remaining>0 and ("2x Luck  ·  "..clock.." left") or "2x Luck"
            if remaining==0 and hint and panel then
                local info=panel:FindFirstChild("ExtensionRule",true)
                if info then
                    info.Text="Preview ended. Extra time adds up."
                    info.TextColor3=muted
                end
            end
        end''')
    once('''        local before=panel''','''        table.clear(glints);table.clear(lifts)
        local before=panel''')
    once('''            elapsed+=dt''','''            updateFoil()
            elapsed+=dt''')
    return src

