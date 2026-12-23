-- Ticket Deck U2 · render only. No wallet, defaults, odds or behavior state here.
-- A receipt keeps its paper, action controls and camera slots on instant repeats.
local live
local c=Color3.fromHex
local dark,muted,white,green=c("172E43"),c("445E73"),c("FFFFFF"),c("08643B")
local stock={c("91BAFA"),c("8BE4B3"),c("FFA09F"),c("FFE283"),c("424459"),c("D498FA"),c("FFAB70")}
local light={c("C2DBFF"),c("B7F3CF"),c("FFC3BF"),c("FFF1BA"),c("686177"),c("E8C6FF"),c("FFD3AD")}
local crop={{1.09,.05,-.050},{1.025,-.04,0},{1.065,-.006,.037},{1.25,0,-.04},{1.06,-.03,-.02},{1.035,-.025,.03},{1.15,0,-.02}}
local round=math.round
local function box(o,x,y,w,h)
    o.Position=UDim2.fromOffset(round(x),round(y))
    o.Size=UDim2.fromOffset(math.max(1,round(w)),math.max(1,round(h)))
    return o
end
local function make(parent,class,name)
    local o=Instance.new(class)
    o.Name=name;o.BackgroundTransparency=1;o.BorderSizePixel=0
    if class=="TextButton" then o.Text="";o.AutoButtonColor=false end
    o.Parent=parent
    return o
end
local function text(parent,name,col,px,left)
    local t=make(parent,"TextLabel",name)
    t.Font=Enum.Font.SourceSansBold;t.TextColor3=col;t.TextScaled=true;t.Text=""
    t.TextXAlignment=left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
    local size=Instance.new("UITextSizeConstraint");size.MinTextSize=9;size.MaxTextSize=px;size.Parent=t
    return t
end
local function stroke(parent,col,px)
    local line=Instance.new("UIStroke")
    line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;line.Color=col;line.Thickness=px
    line.LineJoinMode=Enum.LineJoinMode.Miter;line.Parent=parent
    return line
end
local function press(v,p,n,verb,col,px)
    local b=make(p,"TextButton",n)
    local face=make(b,"Frame","Face");face.BackgroundColor3=col;face.BackgroundTransparency=.025
    face.Size=UDim2.new(1,0,1,-9);face.Position=UDim2.fromOffset(0,4)
    local edge=make(face,"Frame","KeyEdge");edge.Size=UDim2.new(1,0,0,2)
    edge.Position=UDim2.new(0,0,1,-2);edge.BackgroundTransparency=.78;edge.BackgroundColor3=dark
    local cap=text(face,"Caption",dark,px);cap.Position=UDim2.fromOffset(2,-1);cap.Size=UDim2.new(1,-4,1,0)
    local function color(on,down)
        if not b.Active then return end
        face.Position=UDim2.fromOffset(0,down and not v.ctx.reduced and 6 or 4)
        face.BackgroundColor3=down and col:Lerp(dark,.10) or on and col:Lerp(white,.22) or col
    end
    b.MouseEnter:Connect(function() color(true,false) end)
    b.MouseLeave:Connect(function() color(false,false) end)
    b.MouseButton1Down:Connect(function() color(false,true) end)
    b.MouseButton1Up:Connect(function() color(false,false) end)
    b.Activated:Connect(function()
        if v~=live or not v.paper.Parent or not b.Active or not b.Visible then return end
        local k=v.ctx
        local modal=verb=="confirm" or verb=="cancel" or verb=="dontAsk"
        if (not not k.confirm)~=modal then return end
        if verb=="next" then
            k.onAction("select",v.nextGroup)
        else
            k.onAction(verb,k.selected or 1)
        end
    end)
    return function(title,enabled,x,y,w,h)
        b.Visible=title~=nil
        if title==nil then return end
        box(b,x,y,w,h or 48)
        b.Interactable=enabled;b.Active=enabled;b.Selectable=enabled
        face.Position=UDim2.fromOffset(0,4)
        face.BackgroundColor3=enabled and col or c("DFE5E9")
        cap.TextColor3=enabled and dark or c("5D6F7B")
        cap.Text=title
    end
end
local function tile(v,i)
    local b=make(v.paper,"TextButton","Group"..i)
    local t={b=b}
    t.line=stroke(b,dark,2)
    local field=make(b,"Frame","Rarity");t.field=field;field.BackgroundTransparency=0;field.ClipsDescendants=true
    local die=Instance.new("UIGradient");die.Rotation=64;die.Parent=field;t.die=die;field.BackgroundColor3=white
    t.art=make(field,"Frame","Art")
    local name=text(b,"ItemName",dark,18);t.name=name
    t.value=text(b,"GroupValue",green,16)
    t.count=text(field,"Count",dark,17);t.count.ZIndex=3
    t.count.BackgroundTransparency=.11;t.count.BackgroundColor3=white
    t.stamp=text(field,"Sold",white,20);t.stamp.ZIndex=4;t.stamp.Text="SOLD"
    t.stamp.BackgroundTransparency=.04;t.stamp.BackgroundColor3=c("BE3543");t.stamp.Rotation=-13
    t.mark=text(field,"Equipped",white,15);t.mark.ZIndex=3;t.mark.Text="ON"
    t.mark.BackgroundTransparency=.05;t.mark.BackgroundColor3=c("116441")
    b.Activated:Connect(function()
        if v==live and v.paper.Parent and not v.ctx.confirm and b.Visible and t.index then
            v.ctx.onAction("select",t.index)
        end
    end)
    return t
end
local function mount(k,width,height)
    local paper=box(make(k.panel,"Frame","BatchReceipt"),0,0,width,height)
    paper.BackgroundTransparency=.045;paper.BackgroundColor3=white;paper.Active=true
    local v={paper=paper,ctx=k,width=width,height=height,slots={}}
    k.facetPaper(paper,width,height,c("788AB2"))
    local rim=stroke(paper,dark,2);rim.Transparency=.1
    v.head=text(paper,"BatchHeading",dark,24,true)
    v.amount=text(paper,"BatchValue",green,19,true)
    v.detail=text(paper,"SelectedAccessory",dark,19,true)
    v.unit=text(paper,"SelectedUnit",green,16,true)
    v.close=press(v,paper,"CloseCases","close",c("E6EDF2"),25)
    v.sell=press(v,paper,"SellOne","sell",c("FF9A91"),20)
    v.equip=press(v,paper,"Equip","equip",c("94DDAE"),20)
    v.again=press(v,paper,"OpenAgain","again",c("81BEFF"),21)
    v.sellAll=press(v,paper,"SellAll","sellAll",c("FF8D86"),20)
    v.keep=press(v,paper,"Keep","keep",c("CFBEF6"),20)
    v.next=press(v,paper,"NextGroups","next",c("D2E7FA"),19)
    v.modal=make(paper,"Frame","SaleConfirmation");v.modal.Active=true
    v.modal.ZIndex=8;v.modal.BackgroundTransparency=.025;v.modal.BackgroundColor3=white
    v.question=text(v.modal,"Quote",dark,22)
    v.money=text(v.modal,"SaleTotal",green,22)
    v.ask=press(v,v.modal,"DontAskAgain","dontAsk",c("E3EDF6"),17)
    v.cancel=press(v,v.modal,"CancelSale","cancel",c("C8E3FB"),19)
    v.yes=press(v,v.modal,"ConfirmSale","confirm",c("FF9188"),19)
    return v
end
return function(k,w,h)
    local f=math.clamp((k.pref or 100)/100,.75,1.35)
    local W=math.min(math.floor(w),round(554*f))
    local H=math.min(math.floor(h),math.max(242,round(308*f)))
    local v=live
    if not v or v.paper.Parent~=k.panel or W~=v.width or H~=v.height then
        if v and v.paper.Parent then v.paper:Destroy() end
        v=mount(k,W,H);live=v
    end
    v.ctx=k
    local b=k.batch;local groups=b.groups;local n=#groups
    local sel=math.clamp(k.selected or 1,1,n)
    local chosen=groups[sel];local entry=k.pool[chosen.id]
    local fnum=k.format or tostring
    local left=b.count-b.sold
    local rest=chosen.count-chosen.sold
    local total=b.total-b.payout
    local short=H<240
    local pad=short and W<300 and 2 or W<345 and 6 or 9
    local gap=short and W<300 and 2 or W<345 and 4 or 6
    local inner=W-2*pad
    local py=math.max(0,round((h-H)*.35))
    box(v.paper,(w-W)/2,py,W,H)
    v.paper:SetAttribute("Receipt",b.receipt)
    v.paper:SetAttribute("Selected",sel)
    v.paper:SetAttribute("Unique",n)
    v.paper:SetAttribute("Payout",b.payout)
    v.paper:SetAttribute("SoldCount",b.sold)
    v.paper:SetAttribute("Count",b.count)
    local headW=W-pad-56
    box(v.head,pad,0,headW,25)
    box(v.amount,pad,23,headW,22)
    v.head.Text="YOU UNBOXED ×"..fnum(b.count)
    v.amount.Text=b.sold>0 and ("SOLD "..fnum(b.sold).."/"..fnum(b.count).."    +"..fnum(b.payout).." CASE-BUX")
        or (k.feedback and k.feedback~="" and k.feedback) or (fnum(b.total).." CASE-BUX   ·   "..n..(n==1 and " type" or " types"))
    v.close("×",not k.confirm,W-51,0,48)
    local footerY=H-50
    local rowY=footerY-48
    local slotH=(short and footerY or rowY)-48-4
    local limit=math.max(2,math.min(4,math.floor((inner+gap)/((W<345 and 86 or 112)+gap))))
    local paging=n>limit
    local capacity=paging and math.max(2,math.min(limit,math.floor((inner-48)/((W<345 and 84 or 105)+gap)))) or limit
    local page=math.floor((sel-1)/capacity);local pages=math.ceil(n/capacity)
    local first=page*capacity+1
    v.nextGroup=(page+1)%pages*capacity+1
    local width=inner-(paging and 48+gap or 0)
    local visible=math.min(capacity,n-first+1)
    local tw=math.min(math.max(166,slotH+30),math.floor((width-(math.min(n,capacity)-1)*gap)/math.min(n,capacity)))
    local x=pad+math.floor((width-(tw+gap)*visible+gap)/2)
    if paging then
        v.next((page+1).."/"..pages.."\n›",true,W-pad-48,48,48,slotH)
    else v.next(nil) end
    v.paper:SetAttribute("Page",page+1);v.paper:SetAttribute("Pages",pages)
    for i=1,visible do
        local t=v.slots[i]
        if not t then t=tile(v,i);v.slots[i]=t end
        local j=first+i-1
        local g=groups[j];local item=k.pool[g.id];local free=g.count-g.sold
        t.index=j;t.b.Visible=true;t.b.Interactable=not k.confirm
        t.b:SetAttribute("Item",g.id);t.b:SetAttribute("Count",g.count);t.b:SetAttribute("Sold",g.sold)
        local selNow=j==sel
        t.line.Transparency=selNow and 0 or .72;t.line.Thickness=selNow and 2 or 1
        t.line.Color=selNow and c("173B62") or c("537084")
        t.b.BackgroundColor3=selNow and c("F6FBFF") or white;t.b.BackgroundTransparency=.025
        box(t.b,x+(i-1)*(tw+gap),48,tw,slotH)
        local nameH=slotH<100 and 16 or 21
        local valH=slotH<92 and 0 or slotH<122 and 15 or 19
        local fieldH=slotH-nameH-valH
        box(t.field,0,0,tw,fieldH)
        local tone=item[2];local base=stock[tone];local high=light[tone]
        t.die.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,base),ColorSequenceKeypoint.new(.53,high),ColorSequenceKeypoint.new(1,base)})
        local size=math.min(tw,fieldH)
        if t.id~=g.id then
            t.vp=k.itemView(t.art,g.id,t.vp)
            t.id=g.id
        end
        local cfg=crop[g.id] or {1,0,0}
        local z=round(size*cfg[1])
        box(t.art,(tw-z)/2+size*cfg[2],(fieldH-z)/2+size*cfg[3],z,z)
        t.vp.ImageTransparency=free==0 and .30 or 0
        box(t.name,2,fieldH,tw-4,nameH);t.name.Text=item[1]
        box(t.value,2,fieldH+nameH-1,tw-4,valH);t.value.Visible=valH>0
        t.value.Text=free==0 and ("+"..fnum(g.paid)) or (fnum(g.unit*free).." RAP")
        local tag=free==0 and "×"..fnum(g.count) or g.sold>0 and fnum(free).." left" or "×"..fnum(g.count)
        local tagW=math.min(tw-4,math.max(25,9+#tag*7))
        box(t.count,2,2,tagW,math.min(20,math.floor(fieldH*.38)));t.count.Text=tag
        t.mark.Visible=g.equipped and free>0
        box(t.mark,tw-30,fieldH-18,28,16)
        t.stamp.Visible=free==0
        local stampW=math.min(114,tw-10)
        box(t.stamp,(tw-stampW)/2,(fieldH-23)/2,stampW,23)
    end
    for i=visible+1,#v.slots do v.slots[i].b.Visible=false;v.slots[i].index=nil end
    v.detail.Visible=not short;v.unit.Visible=not short
    local permit=not k.confirm and not b.kept
    local again=not k.confirm and k.canOpen~=false
    local equipLabel=chosen.equipped and "EQUIPPED" or "EQUIP"
    local sold=rest==0
    if short then
        local remaining=inner-4*gap
        local side=math.max(48,math.floor(remaining*.177))
        local sellAllW=math.min(math.max(48,math.floor(remaining*.207)),remaining-3*side-48)
        local againW=remaining-3*side-sellAllW
        v.sell(sold and "SOLD" or "SELL 1\n+"..fnum(chosen.unit),permit and not sold,pad,footerY,side)
        v.equip(equipLabel,permit and not sold,pad+side+gap,footerY,side)
        v.keep(b.kept and "KEPT" or "KEEP",permit and left>0,pad+2*(side+gap),footerY,side)
        v.sellAll("SELL ALL",permit and left>0,pad+3*(side+gap),footerY,sellAllW)
        v.again(againW<72 and "OPEN\nAGAIN" or "OPEN AGAIN",again,W-pad-againW,footerY,againW)
    else
        local small=math.clamp(math.floor(inner*.226),58,112)
        local span=inner-2*(small+gap)
        box(v.detail,pad,rowY+2,span,22);v.detail.Text=entry[1]
        box(v.unit,pad,rowY+23,span,21)
        v.unit.Text=sold and ("SOLD   +"..fnum(chosen.paid)) or (fnum(chosen.unit).." each  ·  "..fnum(rest).." left")
        v.sell(sold and "SOLD" or "SELL 1",permit and not sold,W-pad-2*small-gap,rowY,small)
        v.equip(equipLabel,permit and not sold,W-pad-small,rowY,small)
        local remain=inner-gap*2
        local bw=math.floor(remain*.28);local sw=math.floor(remain*.335)
        v.keep(b.kept and "KEPT" or "KEEP",permit and left>0,pad,footerY,bw)
        v.sellAll("SELL ALL",permit and left>0,pad+bw+gap,footerY,sw)
        local aw=remain-bw-sw
        v.again("OPEN AGAIN",again,W-pad-aw,footerY,aw)
    end
    v.modal.Visible=not not k.confirm
    if k.confirm then
        local all=k.confirm=="sellAll"
        local count=all and left or 1
        local value=all and total or chosen.unit
        box(v.modal,0,0,W,H)
        local mw=math.min(inner,382);local mx=math.floor((W-mw)/2)
        local y=math.floor((H-156)/2)
        box(v.question,mx,y,mw,28)
        v.question.Text=all and "Sell all "..fnum(count).." remaining?" or "Sell 1 × "..entry[1].."?"
        box(v.money,mx,y+28,mw,27);v.money.Text="+"..fnum(value).." CASE-BUX   ·   MOCK"
        v.ask((k.noAsk and "✓  " or "□  ").."Don't ask again",true,mx,y+56,mw)
        local half=math.floor((mw-gap)/2)
        v.cancel("CANCEL",true,mx,y+105,half)
        v.yes("CONFIRM SALE",k.armed~=false,mx+half+gap,y+105,half)
    end
end
