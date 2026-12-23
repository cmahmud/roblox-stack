-- Signal Pier / Case Clicker. Original client UI, server owns all outcomes and mutations.
local Players=game:GetService("Players")
local Rep=game:GetService("ReplicatedStorage")
local Gui=game:GetService("GuiService")
local UIS=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local H=Color3.fromHex
local player=Players.LocalPlayer
local pg=player:WaitForChild("PlayerGui")
local old=pg:FindFirstChild("SignalPierGame")
if old then old:Destroy() end
local ui=Instance.new("ScreenGui")
ui.Name="SignalPierGame";ui.ResetOnSpawn=false;ui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
ui.ClipToDeviceSafeArea=true;ui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;ui.DisplayOrder=4;ui.Parent=pg
local T={shell=H("262C31"),tile=H("20262B"),wave=H("354C60"),paper=H("F4F0E5"),ink=H("252925"),
 bright=H("F5EDE0"),sub=H("BBC5CC"),quiet=H("535B60"),rule=H("556370"), blue=H("184D85"),
 active=H("DDE8EF"), soft=H("DEE3DF"),cream=H("E9E1CB"),focus=H("8EC3F1"),mint=H("A7E1AA"),
 green=H("145538"),red=H("933C33"),gold=H("D2AA67"),line=H("D1C8B8")}
local tierNames={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local hue={Common=H("285BA9"),Uncommon=H("338151"),Rare=H("AF3936"),Epic=H("C2982F"),Legendary=H("564C43"),Mythical=H("763991"),Ultimate=H("D07635")}
local paperInk={Common=H("184D85"),Uncommon=H("185E32"),Rare=H("932429"),Epic=H("695006"),Legendary=H("2E3544"),Mythical=H("7526A3"),Ultimate=H("883817")}
local accents={H("A5E5AD"),H("F8E19A"),H("FFAAA3"),H("C5E4F7"),H("DAECA9"),H("F3CAEE"),H("DFD4FF"),H("BBF7E9")}
local dockTabs={{"Click","Click for Case-Bux"},{"Inventory","Inventory"},{"Cases","Cases"},{"Trade","Trade"},{"Shop","Shop"},
 {"Upgrades","Upgrades"},{"Market","Marketplace"},{"Rebirth","Rebirth"}}
local serif,sans,bold=Enum.Font.Antique,Enum.Font.SourceSans,Enum.Font.SourceSansBold
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local X=Enum.TextXAlignment
local Y=Enum.TextYAlignment
local function create(kind,par,props)
 local o=Instance.new(kind)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=par
 return o
end
local root=create("Frame",ui,{Name="ConceptA",Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local worldHUD=create("Frame",root,{Name="HUD",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=1})
local dock=create("Frame",worldHUD,{Name="Dock",BackgroundTransparency=1})
local layer=create("Frame",root,{Name="Interface",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=4})
local modalLayer=create("Frame",root,{Name="Confirmation",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=12})
local function box(p,n,x,y,w,h,c)
 return create("Frame",p,{Name=n,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(math.max(0,w),math.max(0,h)),
 BorderSizePixel=0,BackgroundTransparency=c and 0 or 1,BackgroundColor3=c or T.shell})
end
local function move(p,x,y,w,h)
 p.Position=UDim2.fromOffset(x,y);p.Size=UDim2.fromOffset(math.max(0,w),math.max(0,h))
end
local function label(p,n,s,x,y,w,h,sz,c,font,align,wrap)
 return create("TextLabel",p,{Name=n,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Text=tostring(s or ""),BackgroundTransparency=1,
 TextSize=sz or 16,Font=font or sans,TextColor3=c or T.ink,TextXAlignment=align or X.Left,TextYAlignment=Y.Center,
 TextWrapped=wrap==true,TextTruncate=wrap and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd})
end
local function rule(p,x,y,w,h,c)
 return box(p,"Rule",x,y,w,h,c or T.line)
end
local function outline(p,c,t)
 return create("UIStroke",p,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=c or T.rule,Thickness=t or 1})
end
local activeFocus={}
local dialog=nil
local function button(p,key,s,x,y,w,h,bg,fg,fn)
 local b=create("TextButton",p,{Name=key,Text=tostring(s),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
 BackgroundColor3=bg or T.blue,BorderSizePixel=0,AutoButtonColor=fn~=nil,TextColor3=fg or T.bright,
 TextSize=17,Font=bold,TextWrapped=true,Selectable=fn~=nil,Active=fn~=nil})
 b:SetAttribute("FocusKey",key)
 local focusRing=outline(b,T.focus,2);focusRing.Enabled=false
 b.SelectionGained:Connect(function() focusRing.Enabled=true end)
 b.SelectionLost:Connect(function() focusRing.Enabled=false end)
 if fn then b.Activated:Connect(function()
  if dialog and not b:IsDescendantOf(modalLayer) then return end
  fn()
 end) end
 activeFocus[key]=b
 return b
end
local function scroll(p,n,x,y,w,h,canvas,c)
 return create("ScrollingFrame",p,{Name=n,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),CanvasSize=UDim2.fromOffset(0,math.max(0,canvas)),
 BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,ScrollBarImageColor3=c or T.rule,ScrollingDirection=Enum.ScrollingDirection.Y,
 ClipsDescendants=true,ElasticBehavior=Enum.ElasticBehavior.WhenScrollable})
end
local function clear(p)
 for _,o in ipairs(p:GetChildren()) do o:Destroy() end
end
local function arr(o) if type(o)=="table" then return o end return {} end
local function fmt(n)
 if type(n)~="number" then return "—" end
 return tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
end
local function reduce()
 local ok,v=pcall(function() return Gui.ReducedMotionEnabled end)
 return ok and v
end
local function nonce() return Http:GenerateGUID(false) end
local function kn(raw) return tostring(raw or "") end
local function serialOf(d) return kn((d or {}).serial) end
local viewState={}

local stateReady=false
local pendingCall=nil
local pendingNote=""
local travelBusy=false
local travelState={}
local currentPage="HUD"
local notice=""
local noticeError=false
local pickedTier="Common"
local openedTier=false
local oddsOpen=false
local quantity=1
local selectedSerial=nil
local selectedOffer=nil
local targetUserId=nil
local chooseKind=nil
local receipt=nil
local animationStart=nil
local animationP=true
local awardIndex=1
local shortWidth=0
local paneSignature=nil
local previousScroll={}
local activeScroll=nil
local activeLayer=nil
local activeFunds=nil
local liveRail=nil
local drawConnection=nil
local L
local rebuild,paintHUD,show,setDialog,renderDialog,refreshTravel,travel,sellQuote
local soundless=reduce() or false
local req=nil
local up=nil
local function findCopy(id)
 for _,o in ipairs(arr(viewState.inventory)) do if serialOf(o)==kn(id) then return o end end
end
local function useState(s)
 if type(s)~="table" then return false end
 if type(s.revision)=="number" and type(viewState.revision)=="number" and s.revision<viewState.revision then return false end
 viewState=s;stateReady=true
 return true
end
local function alert(msg,isErr)
 notice=kn(msg);noticeError=isErr==true
end
local function request(action,body,done,quiet,failed)
 if not req then
  alert("The local rules server is not ready.",true)
  if rebuild then rebuild(false) end
  return false
 end
 if pendingCall then return false end
 local token={action=action};pendingCall=token
 if not quiet then pendingNote="Contacting the pier…" end
 task.delay(5,function()
  if pendingCall==token and not quiet then pendingNote="Still waiting for the server. No retry was sent.";paintHUD() end
 end)
 task.spawn(function()
  local ok,r=pcall(function() return req:InvokeServer(action,body or {}) end)
  if pendingCall~=token then return end
  pendingCall=nil;pendingNote=""
  if ok and type(r)=="table" then
   useState(r.state)
   if r.ok==true then
    if done then done(r.result or {},r) end
   else
    alert(r.error or "That action is unavailable.",true)
    if failed then failed(r) end
   end
  else
   alert("No response from the rules server. Check current state before retrying.",true)
   if failed then failed(nil) end
  end
  if rebuild then rebuild(false) end
 end)
 return true
end

-- Local viewport models use only primitive geometry or original case meshes authored with this project.
local models={}
local function part(m,c,s,cf,mat,kind)
 local p=Instance.new("Part");p.Color=c;p.Size=s;p.CFrame=cf;p.Material=mat or Enum.Material.SmoothPlastic
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 if kind then p.Shape=kind end
 p.Parent=m
 return p
end
local MET=Enum.Material.Metal
local AU,IRON,INK,IVORY=H("D2A151"),H("9DAFAE"),H("172F43"),H("E7D4AD")
local function built(kind,tier)
 local key=kind..":"..(tier or "")
 if models[key] then return models[key] end
 local m=Instance.new("Model");m.Name=key
 local c=hue[tier] or hue.Common
 local function q(col,x,y,z,w,h,d,mt,angle,shape)
  return part(m,col,V(w,h,d),C(x,y,z)*(angle or CFrame.identity),mt,shape)
 end
 local function cyl(col,x,y,z,length,r,rot,mt)
  return q(col,x,y,z,length,r*2,r*2,mt,rot or A(0,0,math.pi/2),Enum.PartType.Cylinder)
 end
 if kind=="case" then
  local sizes={Common={2.1,.80,1.19},Uncommon={1.96,.94,1.15},Rare={2.24,.63,1.29},Epic={1.80,1.15,1.25},
   Legendary={1.74,1.24,1.45},Mythical={1.81,1.00,1.64},Ultimate={2.12,1.13,1.52}}
  local dims=sizes[tier] or sizes.Common
  local w,h,d=dims[1],dims[2],dims[3]
  local steel=(tier=="Legendary" or tier=="Ultimate") and AU or IRON
  q(c,0,-.04,0,w,h-.13,d)
  q(INK,0,h*.30,0,w+.05,.052,d+.04)
  q(c:Lerp(IVORY,.12),0,h*.43,0,w+.10,.22,d+.08)
  q(c:Lerp(INK,.23),0,-h*.51,0,w+.06,.10,d+.07)
  for _,s in ipairs({-1,1}) do
   q(c:Lerp(INK,.24),s*(w*.5-.10),0,0,.20,h+.10,d+.07)
   q(steel,s*w*.27,h*.26,-d*.5-.018,.16,.32,.080,MET)
   q(INK,s*w*.27,h*.276,-d*.5-.068,.072,.083,.026)
  end
  q(INK,0,h*.51,0,.77,.075,.37)
  q(steel,0,h*.565,0,.48,.064,.12,MET)
 elseif kind=="optics" then
  local tint=c:Lerp(INK,.44)
  for _,x in ipairs({-.62,.62}) do
   q(tint,x,0,0,1.04,.66,.79)
   q(IRON,x,0,-.43,.99,.63,.09,MET)
   q(INK,x,0,-.49,.79,.44,.09)
   q(c:Lerp(H("B8E8F8"),.20),x-.10,.09,-.545,.44,.072,.025,nil,A(0,0,.18))
   q(c:Lerp(INK,.32),x*1.88,.055,.20,.12,.12,1.16)
  end
  q(INK,0,.17,-.17,.27,.15,.29)
 elseif kind=="wing" then
  q(c,0,0,.04,.36,.91,.31)
  for _,s in ipairs({-1,1}) do
   for i=1,4 do
    local rot=A(0,.34*s,-.41*s+.072*i*s)
    q(c:Lerp(i%2==0 and AU or INK,.24),s*(.43+i*.095),-.32+i*.18,0,.92-i*.095,.18,.27,MET,rot)
   end
  end
 elseif kind=="ring" then
  local metal=(tier=="Legendary" or tier=="Ultimate") and AU or c:Lerp(AU,.2)
  for i=0,9 do
   local a=i*math.pi/5
   q(metal,.71*math.sin(a),-.01,-.71*math.cos(a),.47,.24,.22,MET,A(0,-a,0))
  end
  q(INK,0,.12,-.58,.58,.23,.46)
  q(c:Lerp(IVORY,.3),0,.27,-.60,.53,.41,.40,nil,A(0,.72,0))
 elseif kind=="beanie" then
  cyl(c:Lerp(INK,.14),0,-.02,0,.73,.76,nil)
  cyl(c,0,.31,0,.37,.61,nil)
  cyl(IVORY,0,-.36,0,.282,.82,nil)
  q(c,0,.62,0,.37,.26,.37,nil,A(0,.39,0),Enum.PartType.Ball)
 elseif kind=="pendant" then
  local r=.50
  for j=0,7 do
   local a=j*math.pi/4
   q(AU,r*math.sin(a),r*math.cos(a),0,.273,.205,.16,MET,A(0,0,-a))
  end
  cyl(c,0,0,-.06,.24,.38,A(0,math.pi/2,0))
  q(AU,0,.67,0,.145,.35,.16,MET)
 elseif kind=="horn" then
  q(INK,0,0,0,1.07,.62,.84)
  q(c,0,.26,.025,1.11,.41,.81,nil,A(0,.07,0))
  for _,s in ipairs({-1,1}) do
   q(AU,s*.70,.23,.02,.56,.30,.31,MET,A(0,0,s*.46))
   q(AU,s*.92,.49,.01,.42,.23,.27,MET,A(0,0,s*1.10))
   q(IVORY,s*.98,.71,.04,.29,.15,.21,nil,A(0,0,s*1.79))
  end
  q(IRON,0,-.03,-.423,.23,.23,.12,MET)
 else
  cyl(c:Lerp(INK,.31),0,-.10,0,.44,.74,nil)
  cyl(c,0,.18,.02,.38,.88,A(-.10,0,math.pi/2))
  cyl(c:Lerp(INK,.55),0,-.31,-.49,.14,.68,A(-.15,0,math.pi/2))
  for i=-3,3 do
   q(AU,i*.15,-.04,-.745+(.015*i*i),.165,.09,.096,MET,A(0,-i*.16,0))
  end
 end
 models[key]=m
 return m
end
local function visual(parent,kind,tier,itemName)
 local src=nil
 if kind=="case" then
  local f=Rep:FindFirstChild("CCCaseModels")
  local m=f and f:FindFirstChild(tier)
  if m and m:IsA("Model") and m:FindFirstChildWhichIsA("BasePart",true) then src=m end
 elseif kind=="item" then
  local nm=string.lower(kn(itemName))
  if string.find(nm,"shade",1,true) or string.find(nm,"glass",1,true) or string.find(nm,"visor",1,true) or string.find(nm,"optics",1,true) then kind="optics"
  elseif string.find(nm,"bean",1,true) or string.find(nm,"hood",1,true) or string.find(nm,"scarf",1,true) then kind="beanie"
  elseif string.find(nm,"wing",1,true) or string.find(nm,"kite",1,true) then kind="wing"
  elseif string.find(nm,"horn",1,true) or string.find(nm,"helm",1,true) then kind="horn"
  elseif string.find(nm,"halo",1,true) or string.find(nm,"ring",1,true) or string.find(nm,"crown",1,true) then kind="ring"
  elseif string.find(nm,"pendant",1,true) or string.find(nm,"compass",1,true) or string.find(nm,"dial",1,true) or string.find(nm,"medal",1,true) then kind="pendant"
  else kind="cap" end
 end
 local v=create("ViewportFrame",parent,{Name="OriginalAssetPreview",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
 Ambient=H("A6B1C4"),LightColor=H("FFF1D3"),LightDirection=V(-.6,-1,-.48)})
 local wm=create("WorldModel",v,{})
 local m=(src or built(kind,tier)):Clone()
 m.Parent=wm
 local bb,s=m:GetBoundingBox()
 m:PivotTo(C(-bb.Position)*m:GetPivot())
 local half=math.max(s.X,s.Y,s.Z,.3)
 local cam=create("Camera",v,{FieldOfView=29,CFrame=CFrame.lookAt(V(.77,.47,src and 1.15 or -1.15).Unit*(half*(src and (({Common=2.05,Uncommon=2.50,Rare=1.90,Epic=2.10,Legendary=2.50,Mythical=2.70,Ultimate=1.90})[tier] or 2.50) or 2.08)),V(0,0,0))})
 v.CurrentCamera=cam
 return v
end


local wallet, cashText, tixText, powerText, noteText, harborButton, returnButton
local dockButtons={}
local paneNotice
local syntheticW,syntheticH=0,0
local savedFocus=nil
local function findCase(tier)
 local cases=arr(viewState.cases)
 local o=cases[tier]
 if type(o)=="table" then return o end
 for _,d in ipairs(cases) do if d.id==tier or d.name==tier or d.tier==tier then return d end end
end
local function casePrice(tier)
 local o=findCase(tier)
 return o and tonumber(o.price or o.cost)
end
local function lRect()
 local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y
 if w<150 or h<150 then return nil end
 local touch=UIS.TouchEnabled or w<635
 local landscape=touch and w>h and h<445
 local margins=touch and (landscape and math.clamp(math.floor(w*.156),90,116) or 10) or math.clamp(math.round(w*.041),24,68)
 local dockH=touch and 54 or 46
 local dockY=h-(touch and (landscape and 6 or 98) or 12)-dockH
 local laneTop=touch and (landscape and 12 or 66) or 14
 local contentH=math.max(100,dockY-laneTop-8)
 return {w=w,h=h,touch=touch,short=landscape,margin=margins,dx=margins,dy=dockY,dw=w-margins*2,dh=dockH,
  left=margins,top=laneTop,width=w-margins*2,height=contentH,hit=touch and 48 or 32,
  bandY=laneTop+math.floor(contentH*.46),cx=math.floor(w/2)}
end
local function remember()
 if activeScroll and activeScroll.Parent then previousScroll[currentPage]=activeScroll.CanvasPosition end
 local f=Gui.SelectedObject
 if f and f:IsDescendantOf(ui) then return f:GetAttribute("FocusKey") end
 return nil
end
local function exists(k)
 local b=k and activeFocus[k]
 return b and b.Parent and b:IsDescendantOf(ui) and b.Selectable and b
end
local function focus(k)
 local b=exists(k)
 if b then task.defer(function() if b.Parent then Gui.SelectedObject=b end end) end
end
local function retainScroll(sc)
 activeScroll=sc
 local at=previousScroll[currentPage]
 if at and at.Y>0 then task.defer(function()
  if sc.Parent then sc.CanvasPosition=Vector2.new(0,math.clamp(at.Y,0,math.max(0,sc.AbsoluteCanvasSize.Y-sc.AbsoluteWindowSize.Y))) end
 end) end
end
local function atShip()
 local where=player:GetAttribute("CCTravelLocation") or player:GetAttribute("CCLocation") or travelState.location
 return player:GetAttribute("CCFerryRide")~=nil or player:GetAttribute("CCFerryRecovery")==true or where~=nil and where~="pier"
end
local function putHudButtons()
 local dockFocus=remember()
 clear(worldHUD);dock=create("Frame",worldHUD,{Name="Dock",BackgroundTransparency=1})
 move(dock,L.dx,L.dy,L.dw,L.dh)
 dockButtons={}
 local tabs=L.touch and {dockTabs[1],dockTabs[2],dockTabs[3],{"More","More"}} or dockTabs
 for i,d in ipairs(tabs) do
  local x=math.floor((i-1)*L.dw/#tabs)
  local w=math.floor(i*L.dw/#tabs)-x
  local b=button(dock,"Dock"..d[1],d[2],x,0,w-1,L.dh,T.shell,accents[i],function()
   if d[1]=="Click" then
    if currentPage~="Opening" then request("click",{},nil,true) end
   elseif currentPage~="Opening" and currentPage~="Reward" then
    show(currentPage==d[1] and "HUD" or d[1])
   end
  end)
  b.TextSize=L.touch and 15 or (i==1 and 15 or 17)
  rule(b,math.floor(w*.23),1,math.floor(w*.54),2,accents[i])
  dockButtons[d[1]]=b
 end
 local walletW=L.touch and 150 or 180
 local walletX=L.short and 7 or L.dx
 if L.short then walletW=math.max(78,L.dx-15) end
 local walletY=L.touch and 8 or L.dy-57
 wallet=box(worldHUD,"Wallet",walletX,walletY,walletW,49,T.shell)
 cashText=label(wallet,"Cash","",8,23,walletW-14,24,L.short and 14 or 17,T.mint,bold)
 tixText=label(wallet,"Tix","",8,1,walletW-14,21,15,H("B5D8EE"),bold)
 rule(wallet,8,23,walletW-16,1,T.rule)
 powerText=nil
 noteText=label(worldHUD,"Status","",L.short and L.left+5 or L.dx,L.touch and (L.short and 2 or L.dy-24) or L.dy-22,
  L.short and L.width-10 or L.dw,22,14,T.bright,bold,X.Center)
 noteText.BackgroundTransparency=1
 local bwidth=L.touch and (L.short and math.max(78,L.dx-15) or 110) or 126
 harborButton=button(worldHUD,"Journal","Harbor / Journal",L.w-(L.short and 7 or L.margin)-bwidth,8,bwidth,L.touch and 48 or 33,T.shell,H("C9E9E7"),function()
  if currentPage~="Opening" and currentPage~="Reward" then show(currentPage=="Harbor" and "HUD" or "Harbor") end
 end)
 harborButton.TextSize=L.short and 14 or 16
 returnButton=button(worldHUD,"ReturnPier","Return to Pier",L.w-(L.short and 7 or L.margin)-bwidth,L.touch and 60 or 48,bwidth,L.touch and 48 or 33,T.blue,T.bright,function()
  if currentPage~="Opening" and currentPage~="Reward" then travel("return",{}) end
 end)
 returnButton.TextSize=L.short and 14 or 16
 if dockFocus and string.sub(dockFocus,1,4)=="Dock" then focus(dockFocus) end
end
paintHUD=function()
 if not L or not cashText then return end
 cashText.Text=fmt(viewState.bux)..(L.short and " Bux" or " Case-Bux")
 tixText.Text=fmt(viewState.tix).." Tix"..(not L.short and ("  ·  +"..fmt(viewState.power).." / click") or "")
 if not L.touch then wallet.Position=UDim2.fromOffset(L.dx,currentPage=="HUD" and L.dy-57 or 8) end
 local fullMoney=fmt(viewState.bux).." Case-Bux"
 if #fullMoney>19 and not L.short then
  local extra=math.min(L.width-16,L.touch and 182 or 233)
  wallet.Size=UDim2.fromOffset(extra,49);cashText.Size=UDim2.fromOffset(extra-14,24)
 end
 if powerText then powerText.Text=fmt(viewState.power).." per click" end
 if not L.touch and dockButtons.Click then dockButtons.Click.Text="Click for\nCase-Bux" end
 for n,b in pairs(dockButtons) do
  b.BackgroundColor3=(n==currentPage or n=="Cases" and (currentPage=="Opening" or currentPage=="Reward")) and T.wave or T.shell
 end
 local distant=atShip() or player:GetAttribute("CCLocation")~=nil and player:GetAttribute("CCLocation")~="pier"
 returnButton.Visible=distant and true or false
 local ride=player:GetAttribute("CCFerryRide")
 returnButton.Text=ride and "Exit to Pier" or "Free rescue"
 local voyage=player:GetAttribute("CCFerryNotice")
 if ride then
  local heading=ride=="pier" and "Signal Pier" or "Crossing Timbers"
  voyage=(player:GetAttribute("CCFerryUnderway") and "Sailing to " or "Aboard for ")..heading
 end
 if not L.touch then
  if currentPage=="HUD" then
   local left=L.dx+wallet.Size.X.Offset+12
   local width=math.max(24,math.min(385,L.dx+L.dw-left))
   move(noteText,left,L.dy-47,width,27)
  else
   move(noteText,L.dx,L.dy-22,L.dw,22)
  end
 end
 noteText.Text=pendingNote~="" and pendingNote or (currentPage=="HUD" and (voyage or notice) or "")
 noteText.BackgroundTransparency=noteText.Text~="" and .14 or 1;noteText.BackgroundColor3=noticeError and T.red or T.shell
 if paneNotice and paneNotice.Parent then
  paneNotice.Text=notice
  paneNotice.TextColor3=noticeError and (paneNotice:GetAttribute("Light") and H("FFBEA6") or T.red) or (paneNotice:GetAttribute("Light") and T.sub or T.green)
 end
 if activeFunds then activeFunds() end
end
local function surface(title,width,height,light)
 local bg=light and T.paper or T.shell
 local w=math.min(width,L.width)
 local h=math.min(height,L.height)
 local x=L.cx-math.floor(w/2)
 local y=L.top+math.floor((L.height-h)/2)
 local p=box(layer,title,x,y,w,h,bg)
 activeLayer=p
 label(p,"Title",title,12,0,w-74,L.hit,26,light and T.ink or T.bright,serif)
 button(p,"Close"..currentPage,"Close",w-62,0,62,L.hit,light and T.cream or T.tile,light and T.ink or T.bright,function() show("HUD") end)
 rule(p,12,L.hit-1,w-24,1,light and T.line or T.rule)
 paneNotice=label(p,"InlineStatus",notice,12,h-27,w-24,25,15,light and T.green or T.sub,bold)
 paneNotice:SetAttribute("Light",not light)
 local sc=scroll(p,"Body",10,L.hit+6,w-20,h-L.hit-37,0,light and T.quiet or T.rule)
 retainScroll(sc)
 return p,sc,w-25,h-L.hit-37
end
local function statusText(c)
 if not c then return "No copy selected" end
 local locked=c.locked and "Locked" or "Unlocked"
 local worn=c.equipped and "Worn" or "Unequipped"
 return locked.." · "..worn
end
local footerButtons={}
local function makeCases()
 local sw=math.min(L.width,L.touch and 370 or 324)
 local rowH=L.touch and 48 or 34
 local btnH=L.hit
 local poolH=0
 local here=findCase(pickedTier)
 local out=arr(here and here.outcomes)
 if oddsOpen then poolH=24+math.max(1,#out)*21 end
 local capNow=tonumber(viewState.multi) or 1
 local expand=openedTier and (capNow>1 and 52+2*btnH or 45+btnH)+poolH+8 or 0
 local tw=sw-8
 local header=L.touch and 48 or 34
 local hh=math.min(L.height,header+rowH*7+expand+8)
 local cx=L.dx+L.dw*(L.touch and 2.5/4 or 2.5/8)
 local x=math.clamp(math.floor(cx-sw/2),L.left,L.w-L.left-sw)
 local y=L.dy-8-hh
 local p=box(layer,"Cases",x,y,sw,hh,T.paper);activeLayer=p;outline(p,T.line)
 label(p,"CaseHeading","Cases",11,0,159,header-1,24,T.ink,serif)
 label(p,"Fixture","Local preview",sw-161,0,96,header-2,14,T.quiet,bold,X.Right)
 button(p,"CloseCases","Close",sw-60,0,60,header,T.cream,T.ink,function() show("HUD") end)
 rule(p,5,header-1,sw-10,1,T.line)
 local sc=scroll(p,"CaseRows",4,header,sw-8,hh-header,rowH*7+expand,T.quiet)
 retainScroll(sc)
 local curY=0
 local topWanted=nil
 for _,tier in ipairs(tierNames) do
  local caseDef=findCase(tier)
  local bg=openedTier and tier==pickedTier and T.active or T.paper
  local card=box(sc,tier,0,curY,tw-5,rowH,bg)
  local art=box(card,"CaseArt",5,math.floor((rowH-32)/2),40,32,nil)
  visual(art,"case",tier)
  label(card,"Name",tier.." Case",52,0,tw-142,rowH,18,paperInk[tier],serif)
  label(card,"Price",fmt(caseDef and (caseDef.price or caseDef.cost)),tw-95,0,76,rowH,15,T.ink,bold,X.Right)
  if tier==pickedTier and openedTier then
   rule(card,0,0,3,rowH,hue[tier])
   topWanted=curY
  end
  local trigger=button(card,"Case"..tier,"",0,0,tw-5,rowH,bg,T.ink,function()
   local was=openedTier and pickedTier==tier
   pickedTier=tier;openedTier=not was;oddsOpen=false;alert("")
   savedFocus="Case"..tier
   rebuild(true)
  end)
  trigger.BackgroundTransparency=1
  curY+=rowH
  if openedTier and tier==pickedTier then
   local area=box(sc,"ChosenCase",0,curY,tw-5,expand,T.paper)
   local cap=tonumber(viewState.multi) or 1
   quantity=math.clamp(quantity,1,math.max(1,math.floor(cap)))
   local amount=casePrice(tier)
   local allowed=amount and type(viewState.bux)=="number" and viewState.bux>=quantity*amount
   local labelCost=label(area,"Total","",11,0,tw-27,28,16,T.ink,bold)
   local note=label(area,"OddsSource","Scripted preview · same eligible pool",11,27,tw-22,19,14,T.quiet)
   if cap>1 then
    button(area,"Fewer","−",11,48,L.hit,L.hit,T.soft,T.ink,function() quantity=math.max(1,quantity-1);rebuild(true) end)
    label(area,"Qty","×"..quantity,18+L.hit,48,67,L.hit,17,T.ink,bold,X.Center)
    button(area,"MoreQty","+",87+L.hit,48,L.hit,L.hit,T.soft,T.ink,function() quantity=math.min(cap,quantity+1);rebuild(true) end)
   end
   local y2=cap>1 and 52+L.hit or 45
   if oddsOpen then
    local openingRowY=y2
    local total=(here and tonumber(here.totalWeight)) or 0
    if total<=0 then for _,it in ipairs(out) do total += tonumber(it.weight) or 0 end end
    label(area,"OddsLabel","Eligible drops  ·  mock weighting",11,y2+btnH+3,tw-22,21,15,T.ink,bold)
    for i,item in ipairs(out) do
     label(area,"Odds"..i,item.name or item.defId,11,y2+btnH+24+(i-1)*21,tw-99,21,14,T.ink,sans)
     local weight=tonumber(item.weight)
     label(area,"OddsPct"..i,weight and total>0 and string.format("%.1f%%",100*weight/total) or "—",
      tw-83,y2+btnH+24+(i-1)*21,68,21,14,T.ink,bold,X.Right)
    end
    if #out==0 then label(area,"MissingPool","No pool supplied by this server.",11,openingRowY+btnH+24,tw-24,21,14,T.red,bold) end
   end
   button(area,"Odds",oddsOpen and "Hide odds" or "Odds",11,y2,76,btnH,T.soft,T.ink,function() oddsOpen=not oddsOpen;rebuild(true) end)
   local openBtn
   openBtn=button(area,"OpenCase","Open",95,y2,tw-108,btnH,allowed and T.blue or T.quiet,T.bright,function()
    local now=casePrice(tier)
    if not now or (tonumber(viewState.bux) or 0)<quantity*now then return end
    local requestIntent=nonce()
    request("open",{case=tier,id=requestIntent,quantity=quantity},function(res)
     if #arr(res.winners)==0 then alert("The server did not return a reveal receipt.",true);return end
     receipt={id=res.receiptId or requestIntent,tier=res.case or tier,total=res.cost,wins=res.winners,outcomes=out}
     awardIndex=1; animationStart=os.clock();animationP=true
     show("Opening")
    end)
   end)
   activeFunds=function()
    local cost=casePrice(tier)
    local bal=tonumber(viewState.bux)
    local can=cost and bal and bal>=quantity*cost
    local need=cost and bal and math.max(0,quantity*cost-bal) or nil
    labelCost.Text=(not cost and "Awaiting prices") or (can and (fmt(quantity*cost).." Case-Bux  ·  "..quantity.." case"..(quantity==1 and "" or "s"))) or
     (need and "Need "..fmt(need).." more Case-Bux" or "Awaiting wallet")
    labelCost.TextColor3=can and T.green or T.red
    openBtn.Text=cost and "Open for "..fmt(quantity*cost).." Case-Bux" or "Not ready"
    openBtn.BackgroundColor3=can and T.blue or T.quiet;openBtn.AutoButtonColor=can==true;openBtn.Selectable=can==true
    note.Text=notice~="" and notice or "Scripted preview · same eligible pool"
    note.TextColor3=noticeError and T.red or T.quiet
   end
   activeFunds()
   curY+=expand
  end
 end
 sc.CanvasSize=UDim2.fromOffset(0,curY)
 if topWanted and (L.short or topWanted>L.height*.5) and not oddsOpen then
  task.defer(function() if sc.Parent then sc.CanvasPosition=Vector2.new(0,math.clamp(topWanted,0,math.max(0,curY-(hh-header)))) end end)
 end
end


local reelKey=nil
local reelTiles=nil
local revealStart=nil
local function clearRail()
 if drawConnection then drawConnection:Disconnect();drawConnection=nil end
 if liveRail then liveRail:Destroy();liveRail=nil end
 reelTiles=nil;reelKey=nil
end
local function settleAward(animate)
 if currentPage~="Opening" then return end
 animationStart=nil;animationP=false
 revealStart=animate and not soundless and os.clock() or nil
 show("Reward")
end
local function onward(kept,skipState)
 local p=receipt and receipt.wins[awardIndex]
 if kept and p then selectedSerial=serialOf(p) end
 if receipt and awardIndex<#receipt.wins then
  awardIndex+=1;revealStart=nil
  rebuild(true)
 else
  if skipState then alert(skipState) end
  receipt=nil;animationStart=nil;revealStart=nil
  show("Inventory",true)
 end
end
local function makeReel(isReward)
 local win=receipt and receipt.wins[awardIndex]
 if not win then show("Cases");return end
 local pitch= L.touch and math.clamp(math.floor(L.width/5),56,90) or 93
 local warnHeight=L.touch and 55 or 51
 pitch=math.min(pitch,math.max(49,L.height-warnHeight-L.hit-22))
 local fullW=math.min(L.width,1112)
 local maskW=math.min(fullW,math.floor(pitch*4.25+.5))
 local bandY=math.clamp(L.bandY-math.floor(pitch/2),L.top+warnHeight,math.max(L.top+warnHeight,L.top+L.height-pitch-L.hit-17))
 local useName=win.name or win.serial or "Reward"
 local since=os.clock()
 local k=kn(receipt.id).."/"..awardIndex
 if reelKey~=k or not liveRail then
  clearRail()
  reelKey=k
  liveRail=box(nil,"ContiguousReel",0,0,fullW,pitch,T.paper)
  liveRail.ClipsDescendants=true
  reelTiles={}
  local eligible=arr(receipt.outcomes)
  local wobble=0
  for i in string.gmatch(k,"%w") do wobble=(wobble+i:byte())%97 end
  for slot=-29,9 do
   local n=math.max(1,#eligible)
   local g=math.floor((slot+29)/n)
   local f=slot==0 and win or eligible[1+((slot+29+wobble+g*g+g)%n)]
   if not f then f=win end
   local c=hue[f.tier] or hue[receipt.tier] or T.blue
   local p=box(liveRail,"Slot"..slot,0,0,pitch,pitch,c:Lerp(T.bright,slot%2==0 and .18 or .23))
   local art=box(p,"Thumbnail",0,0,pitch,pitch,nil)
   reelTiles[slot]={tile=p,art=art,name=f.name or f.serial,tier=f.tier or receipt.tier,visual=nil}
  end
 end
 liveRail.Parent=layer
 local headW=maskW
 local textTop=bandY-warnHeight
 local base=box(layer,"RevealHeading",L.cx-math.floor(headW/2),textTop,headW,warnHeight,T.paper)
 label(base,"Name",isReward and useName or ("Opening "..receipt.tier.." · preview"),8,0,headW-16,isReward and warnHeight-22 or warnHeight,
  isReward and 26 or 20,T.ink,serif,X.Center,true)
 if isReward then
  label(base,"Value",kn(win.tier).."  ·  "..fmt(win.rap).." mock RAP",8,warnHeight-27,headW-16,15,16,T.green,bold,X.Center)
 end
 -- Split pointer outside the art, does not confound bright and dark backgrounds.
 for s=-1,1,2 do
  local y=s<0 and bandY-10 or bandY+pitch
  local bg=box(layer,"IndexPaper",L.cx-12,y,24,10,T.paper)
  for i=0,4 do
   local w=17-i*3
   box(bg,"Marker",math.floor((24-w)/2),s<0 and i*2 or 8-i*2,w,2,T.ink)
  end
 end
 local footerY=bandY+pitch+15
 if isReward then
  local f=box(layer,"RewardActions",L.cx-math.floor(maskW/2),footerY,maskW,L.hit+3,T.paper)
  local bw=math.floor((maskW-21)/2)
  local more=#receipt.wins>1 and awardIndex<#receipt.wins
  button(f,"Keep",more and "Keep · next" or "Keep",7,1,bw,L.hit,T.blue,T.bright,function() onward(true) end)
  button(f,"RewardSale","Quicksell…",bw+14,1,bw,L.hit,T.cream,T.ink,function() sellQuote(serialOf(win),true) end)
 else
  button(layer,"Skip","Skip",L.cx+math.floor(maskW/2)-78,footerY,78,L.hit,T.paper,T.ink,function() settleAward(false) end)
 end
 if drawConnection then drawConnection:Disconnect();drawConnection=nil end
 local function renderFrame()
  if not liveRail or not liveRail.Parent or not receipt then return end
  local now=os.clock()
  local p= (isReward or soundless) and 1 or math.clamp((now-(animationStart or since))/3.70,0,1)
  local easing=(1-p)^3*21
  local grow=isReward and revealStart and math.clamp(1-(now-revealStart)/.24,0,1)^2 or 0
  local w=isReward and math.floor(maskW+(fullW-maskW)*grow+.5) or fullW
  move(liveRail,L.cx-math.floor(w/2),bandY,w,pitch)
  for i,o in pairs(reelTiles) do
   local x=math.floor(w/2+(i+easing-.5)*pitch+.5)
   local visible=(x+pitch>0 and x<w)
   o.tile.Visible=visible
   if visible then
    move(o.tile,x,0,pitch,pitch)
    if not o.visual then o.visual=visual(o.art,"item",o.tier,o.name) end
    o.art.Size=UDim2.fromScale(1,1)
   elseif o.visual then
    o.visual:Destroy();o.visual=nil
   end
  end
  if not isReward and (soundless or p>=1 and now-(animationStart or since)>=3.95) and animationP then
   animationP=false
   task.defer(function() settleAward(not soundless) end)
  elseif isReward and grow<=0 and drawConnection then
   drawConnection:Disconnect();drawConnection=nil
  end
 end
 drawConnection=Run.RenderStepped:Connect(renderFrame)
 renderFrame()
end
local me=player.UserId
local function replaceOrKeep(list,serial)
 if findCopy(serial) then return serial end
 for _,c in ipairs(list) do if string.match(serialOf(c),"^[^#]+")==string.match(kn(serial),"^[^#]+") then return serialOf(c) end end
 return list[1] and serialOf(list[1]) or nil
end
local function makeInventory()
 local w=math.min(L.width,722)
 local h=math.min(L.height,L.short and 248 or 348)
 local x=L.cx-math.floor(w/2);local y=L.top+math.floor((L.height-h)/2)
 local pad=10
 local p=box(layer,"Inventory",x,y,w,h,T.shell);activeLayer=p
 local header=L.touch and 48 or 40
 label(p,"Name",chooseKind and "Choose a copy" or "Inventory",pad,0,w-101,header,26,T.bright,serif)
 button(p,"CloseInventory",chooseKind and "Back" or "Close",w-64,0,64,header,T.tile,T.bright,function()
  local exec=chooseKind
  chooseKind=nil;show(exec and exec.page or "HUD")
 end)
 rule(p,pad,header-1,w-20,1,T.rule)
 local raw=arr(viewState.inventory)
 local groups,sorted={},{}
 selectedSerial=replaceOrKeep(raw,selectedSerial)
 local copy=findCopy(selectedSerial)
 for _,o in ipairs(raw) do
  local def=o.defId or string.match(serialOf(o),"^[^#]+") or o.name or serialOf(o)
  if not groups[def] then groups[def]={copies={},data=o};table.insert(sorted,groups[def]) end
  table.insert(groups[def].copies,o)
 end
 table.sort(sorted,function(a,b) return kn(a.data.name)<kn(b.data.name) end)
 local gear=L.hit
 local statusH=L.short and 31 or 46
 local footer=gear+statusH+(L.short and 6 or 9)
 local gridH=math.max(48,h-header-footer)
 local slotH=L.short and 50 or 74
 local w0=w-24
 local cols= L.short and math.max(3,math.min(5,math.floor(w0/85))) or (w0<400 and math.max(2,math.floor(w0/108)) or math.min(6,math.floor(w0/105)))
 local gap=5
 local cellW=math.floor((w0-(cols-1)*gap)/cols)
 local cH=math.ceil(#sorted/cols)*(slotH+gap)
 local g=scroll(p,"Gallery",pad,header,w-19,gridH,cH,T.rule)
 retainScroll(g)
 local currentGroup=nil
 local thumbs={}
 for i,n in ipairs(sorted) do
  local ax=(i-1)%cols*(cellW+gap)
  local ay=math.floor((i-1)/cols)*(slotH+gap)
  local selected=false
  local locked=0
  for _,a in ipairs(n.copies) do
   if serialOf(a)==selectedSerial then selected=true;currentGroup=n end
   if a.locked then locked+=1 end
  end
  local item=n.data
  local f=box(g,"Stack"..i,ax,ay,cellW,slotH,selected and T.wave or T.tile)
  rule(f,0,0,cellW,2,hue[item.tier] or T.gold)
  if selected then outline(f,T.focus,1) end
  local artH=L.short and 25 or 40
  local art=box(f,"Art",0,1,cellW,artH,nil)
  thumbs[i]={host=art,y=ay,tier=item.tier,name=item.name}
  label(f,"Name",item.name or "Accessory",3,artH-1,cellW-6,L.short and 15 or 19,L.short and 13 or 15,T.bright,bold,X.Center)
  label(f,"RarityValue",kn(item.tier).." · "..fmt(item.rap),3,artH+(L.short and 12 or 17),cellW-6,L.short and 13 or 16,
   L.short and 12 or 13,T.mint,sans,X.Center)
  if #n.copies>1 then label(f,"Quantity","×"..#n.copies,3,0,33,14,13,T.bright,bold) end
  if locked>0 then label(f,"Locked",#n.copies==1 and "Locked" or (locked.." locked"),math.max(18,cellW-60),0,57,14,11,T.bright,bold,X.Right) end
  local hit=button(f,"Stack"..serialOf(item),"",0,0,cellW,slotH,T.tile,T.bright,function()
   selectedSerial=serialOf(item);alert("");rebuild(true)
  end);hit.BackgroundTransparency=1
 end
 local function thumbRange()
  for _,v in ipairs(thumbs) do
   local visible=v.y+slotH>=g.CanvasPosition.Y-4 and v.y<g.CanvasPosition.Y+gridH+3
   if visible and not v.child then v.child=visual(v.host,"item",v.tier,v.name)
   elseif not visible and v.child then v.child:Destroy();v.child=nil end
  end
 end
 thumbRange();g:GetPropertyChangedSignal("CanvasPosition"):Connect(thumbRange)
 if #raw==0 then
  label(g,"Empty","Your collection is empty. Open a case to get started.",8,8,w-32,42,17,T.sub,serif,X.Left,true)
 end
 local fy=h-footer
 rule(p,pad,fy,w-20,1,T.rule)
 local head=copy and ((copy.name or "Accessory").."   ·   "..serialOf(copy)) or "Select an accessory"
 label(p,"CurrentCopy",head,pad,fy+2,w-20,L.short and 16 or 21,16,T.bright,bold)
 local note=copy and (kn(copy.tier).."  ·  "..fmt(copy.rap).." mock RAP  ·  "..statusText(copy)) or "Choose one from the gallery."
 paneNotice=label(p,"CopyState",notice~="" and notice or note,pad,fy+(L.short and 17 or 21),w-20,L.short and 16 or 19,14,T.sub,sans)
 paneNotice:SetAttribute("Light",true)
 activeFunds=function()
  if paneNotice and paneNotice.Parent and notice=="" then paneNotice.Text=note end
 end
 local bY=h-gear-4
 local function chooser(c,third)
  if not c then return end
  local allow=not c.locked and not c.equipped and not c.reserved and not c.listed
  if chooseKind and not third then
   if allow then
    local dest=chooseKind;chooseKind=nil;dest.apply(c)
   else alert("This copy is locked, worn, reserved or listed.",true);paintHUD() end
  elseif currentGroup and #currentGroup.copies>1 then
   local siblings=currentGroup.copies
   setDialog({title="Choose a serial",lines={"Only the selected serial is affected."},choices=siblings,chosen=function(row)
    selectedSerial=serialOf(row);alert("");rebuild(true)
   end})
  end
 end
 local cw=math.floor((w-20-15)/4)
 if chooseKind then
  local half=math.floor((w-26)/2)
  button(p,"PickCopy","Pick serial",pad,bY,half,gear,T.tile,T.bright,function() chooser(copy,true) end)
  button(p,"UseCopy","Use this copy",pad+half+6,bY,half,gear,T.blue,T.bright,function() chooser(copy,false) end)
 else
  button(p,"PickCopy","Pick serial",pad,bY,cw,gear,T.tile,T.bright,function() chooser(copy,true) end)
  button(p,"Equip",copy and copy.equipped and "Unequip" or "Equip",pad+cw+5,bY,cw,gear,T.tile,T.bright,function()
   if copy then request("equip",{serial=serialOf(copy)},function() alert(copy.equipped and "Unequipped." or "Equipped.") end) end
  end)
  button(p,"Lock",copy and copy.locked and "Unlock" or "Lock",pad+2*(cw+5),bY,cw,gear,T.tile,T.bright,function()
   if copy then request("lock",{serial=serialOf(copy)},function() alert(copy.locked and "Unlocked." or "Locked.") end) end
  end)
  button(p,"InventorySale","Quicksell…",pad+3*(cw+5),bY,cw,gear,copy and (copy.locked or copy.equipped) and T.quiet or T.wave,T.bright,function()
   if copy then sellQuote(serialOf(copy),false) end
  end)
 end
end


local function nextChoice(page,fn)
 chooseKind={page=page,apply=fn}
 show("Inventory",true)
end
local function ink(dark) return dark and T.bright or T.ink end
local function foot(s,c)
 if paneNotice and paneNotice.Parent then paneNotice.Text=s;paneNotice.TextColor3=c or T.sub end
end
local function freshStatus(message)
 alert(message or "")
 rebuild(false)
end
local function lineItem(sc,y,w,headline,details,lineC,dark)
 local h=L.touch and 56 or 49
 local row=box(sc,"Line",0,y,w,h,dark and T.tile or T.paper)
 rule(row,0,h-1,w,1,lineC or (dark and T.rule or T.line))
 label(row,"Heading",headline,8,1,w-16,24,18,ink(dark),bold)
 label(row,"Detail",details,8,23,w-16,h-25,14,dark and T.sub or T.quiet,sans)
 return row,h
end
local tradeGive=nil
local counterGive=nil
local listingGive=nil
local draftPrice=""
local function makeTrade()
 local _,sc,w=surface("Trading",650,425,false)
 local h=L.hit
 local y=0
 label(sc,"Intro","Send an offer to another player in this server.",6,y,w-12,27,17,T.sub)
 y+=32
 local people=arr(viewState.players)
 local candidates={}
 local name=nil
 for _,p in ipairs(people) do
  if tonumber(p.userId)~=me then
   table.insert(candidates,p)
   if p.userId==targetUserId then name=p.name or p.displayName end
  end
 end
 local columns=L.short and 3 or 2
 local itemW=math.floor((w-5*(columns-1))/columns)
 label(sc,"Whom","Trade with",6,y,w-12,21,16,T.bright,bold);y+=25
 if #candidates==0 then
  label(sc,"None","No other players in this server.",6,y,w-12,29,16,T.sub);y+=34
 else
  for i,p in ipairs(candidates) do
   local bx=(i-1)%columns*(itemW+5)
   local by=y+math.floor((i-1)/columns)*(h+4)
   button(sc,"TradePlayer"..kn(p.userId),kn(p.name or p.displayName or p.userId),bx,by,itemW,h,
    p.userId==targetUserId and T.blue or T.tile,T.bright,function() targetUserId=p.userId;rebuild(true) end)
  end
  y+=math.ceil(#candidates/columns)*(h+4)+9
 end
 local item=findCopy(tradeGive)
 local ww=math.floor((w-14)/2)
 button(sc,"ChooseOfferCopy",item and (item.name.." · "..serialOf(item)) or "Choose offer copy",0,y,ww,h,T.tile,T.bright,function()
  nextChoice("Trade",function(c) tradeGive=serialOf(c);show("Trade",true) end)
 end)
 button(sc,"SendTradeOffer","Send offer",ww+7,y,w-ww-7,h,name and item and T.blue or T.quiet,T.bright,function()
  if not name or not item then alert("Choose a player and an available serial first.",true);paintHUD();return end
  local to=targetUserId
  setDialog({title="Offer this copy?",lines={item.name.." · "..serialOf(item),"To "..name,"Reserved until the trade closes."},action="Send offer",primary=T.blue,confirm=function()
   request("trade_offer",{targetUserId=to,serial=serialOf(item)},function() tradeGive=nil;freshStatus("Trade offer sent.") end)
  end})
 end)
 y+=h+13
 label(sc,"OpenOffers","Open offers",6,y,w-12,26,22,T.bright,serif);y+=30
 local offers=arr(viewState.offers)
 if #offers==0 then label(sc,"NoOffers","No offers yet.",6,y,w-12,28,16,T.sub);y+=32 end
 for _,o in ipairs(offers) do
  local own=tonumber(o.fromUserId)==me
  local target=kn(own and o.toName or o.fromName)
  local counter=o.counterName and ("  ·  Counter: "..o.counterName.." "..kn(o.counterSerial)) or ""
  local row,rh=lineItem(sc,y,w,(own and "To " or "From ")..target,
   kn(o.name).." · "..kn(o.serial)..counter,T.rule,true)
  y+=rh+4
  if o.requiresSerial and (o.canAccept~=false) then
   button(sc,"Counter"..kn(o.offerId),"Choose my counter-copy",4,y,math.floor(w*.63),h,T.blue,T.bright,function()
    nextChoice("Trade",function(c)
     local serial=serialOf(c)
     show("Trade",true)
     setDialog({title="Propose a swap?",lines={kn(o.name).." · "..kn(o.serial).." in exchange for",c.name.." · "..serial,"No ownership moves until the other player confirms."},
      action="Propose swap",primary=T.blue,confirm=function()
       request("trade_accept",{offerId=o.offerId,serial=serial},function() freshStatus("Counteroffer sent.") end)
      end})
    end)
   end)
  elseif (o.canAccept==true or (own and o.counterSerial and o.status=="countered")) then
   button(sc,"Accept"..kn(o.offerId),"Review final swap",4,y,math.floor(w*.63),h,T.blue,T.bright,function()
    setDialog({title="Confirm this swap?",lines={"Your copy: "..kn(o.name).." · "..kn(o.serial),
     "Their copy: "..kn(o.counterName).." · "..kn(o.counterSerial),"Each serial transfers once, atomically."},
     action="Swap exact copies",primary=T.blue,confirm=function()
      request("trade_accept",{offerId=o.offerId},function() freshStatus("Trade completed.") end)
     end})
   end)
  else
   label(sc,"Waiting","Awaiting "..target,6,y,math.floor(w*.62),h,16,T.sub,bold,X.Left,true)
  end
  button(sc,"CancelOffer"..kn(o.offerId),own and "Cancel offer" or "Decline",math.floor(w*.66),y,w-math.floor(w*.66)-3,h,T.tile,T.bright,function()
   request("trade_cancel",{offerId=o.offerId},function() freshStatus("Offer closed.") end)
  end)
  y+=h+11
 end
 sc.CanvasSize=UDim2.fromOffset(0,y)
end
local function makeMarket()
 local _,sc,w=surface("Marketplace",677,439,true)
 local h=L.hit
 local y=0
 label(sc,"Sub","This server · mock listings only",6,y,w-12,23,17,T.quiet,bold);y+=28
 local copy=findCopy(listingGive)
 local cols=math.floor((w-16)/3)
 button(sc,"ListChoose",copy and copy.name or "Choose a copy",0,y,cols,h,T.cream,T.ink,function()
  nextChoice("Market",function(c) listingGive=serialOf(c);show("Market",true) end)
 end)
 local priceBox=create("TextBox",sc,{Name="ListingPrice",Position=UDim2.fromOffset(cols+6,y),Size=UDim2.fromOffset(cols,h),BackgroundColor3=T.soft,
  BorderSizePixel=0,Text=draftPrice,PlaceholderText="Case-Bux price",TextColor3=T.ink,PlaceholderColor3=T.quiet,TextSize=16,Font=bold,ClearTextOnFocus=false})
 priceBox:GetPropertyChangedSignal("Text"):Connect(function() draftPrice=priceBox.Text end)
 button(sc,"List","Review listing",2*cols+12,y,w-2*cols-12,h,T.blue,T.bright,function()
  local amt=tonumber(draftPrice)
  if not copy or not amt or amt<1 or amt%1~=0 or amt==math.huge then alert("Select a copy and enter a whole Case-Bux price.",true);paintHUD();return end
  setDialog({title="List this copy?",lines={copy.name.." · "..serialOf(copy),fmt(amt).." Case-Bux","Sales through the marketplace have a 1% fee. Quicksell does not."},
   action="List this copy",primary=T.blue,confirm=function()
    request("list",{serial=serialOf(copy),price=amt},function()
     listingGive=nil;draftPrice="";freshStatus("Listing published in this local server only.")
    end)
   end})
 end)
 y+=h+12
 label(sc,"MarketTitle","Listing board",6,y,w-12,24,22,T.ink,serif);y+=29
 if #arr(viewState.listings)==0 then label(sc,"Empty","No listings yet. Ask another player or list one of your own copies.",6,y,w-12,42,16,T.quiet,sans,X.Left,true);y+=46 end
 for _,o in ipairs(arr(viewState.listings)) do
  local own=tonumber(o.sellerUserId)==me
  local row,rh=lineItem(sc,y,w,kn(o.name),kn(o.sellerName).."    ·    "..kn(o.serial),T.line,false)
  y+=rh
  local priceText=fmt(o.price).." Case-Bux"
  label(sc,"Cost"..kn(o.listingId),priceText,7,y,w-111,h,16,T.green,bold)
  button(sc,(own and "Unlist" or "Buy")..kn(o.listingId),own and "Unlist" or "Review buy",w-110,y,107,h,own and T.cream or T.blue,
   own and T.ink or T.bright,function()
    if own then
     request("unlist",{listingId=o.listingId,id=nonce()},function() freshStatus("Listing withdrawn.") end)
    else
     local noticeFee=type(o.fee)=="number" and "Marketplace fee to seller: "..fmt(o.fee).." Case-Bux." or "Marketplace applies a 1% fee to sales."
     setDialog({title="Buy this listing?",lines={kn(o.name).." · "..kn(o.serial),priceText,noticeFee},
      action="Buy this copy",primary=T.blue,confirm=function()
       request("buy",{listingId=o.listingId,id=nonce()},function() freshStatus("Purchase settled in this local server.") end)
      end})
    end
   end)
  y+=h+10
 end
 sc.CanvasSize=UDim2.fromOffset(0,y)
end
local function makeUpgrades(shop)
 local _,sc,w=surface(shop and "Shop" or "Upgrades",560,385,true)
 local y=6
 local h=L.hit
 label(sc,"Mode",shop and "Tix counter · no real purchases" or "Improve your collecting tools",6,y,w-12,28,17,T.quiet,bold);y+=31
 local costs=arr(viewState.upgradeCosts)
 for _,kind in ipairs(shop and {"multi"} or {"click","multi"}) do
  local v=kind=="click" and viewState.power or viewState.multi
  local currency=kind=="click" and "Case-Bux" or "Tix"
  local typeName=kind=="click" and "Click power" or "Cases per opening"
  local balance=kind=="click" and viewState.bux or viewState.tix
  local amt=tonumber(costs[kind])
  local affordable=amt and (tonumber(balance) or 0)>=amt
  label(sc,"UpgradeName"..kind,typeName,6,y,w-12,30,23,T.ink,serif)
  label(sc,"UpgradeValue"..kind,"Current  "..fmt(v),6,y+31,w-12,24,16,T.quiet,bold)
  label(sc,"UpgradePay"..kind,amt and ("Next upgrade  ·  "..fmt(amt).." "..currency) or "Awaiting server price",6,y+55,w-12,25,16,T.green,bold)
  button(sc,"Upgrade"..kind,amt and ("Upgrade for "..fmt(amt).." "..currency) or "Price unavailable",6,y+84,w-12,h,affordable and T.blue or T.quiet,T.bright,function()
   if not affordable then alert(amt and ("Need more "..currency..".") or "No upgrade price yet.",true);paintHUD();return end
   local cost=costs[kind]
   setDialog({title="Confirm from your wallet",lines={typeName,fmt(cost).." "..currency,"No Robux or real purchase."},action="Confirm upgrade",primary=T.blue,confirm=function()
    if arr(viewState.upgradeCosts)[kind]~=cost then freshStatus("The upgrade price changed. Review it again.");return end
    request("upgrade",{kind=kind},function() freshStatus("Upgrade applied.") end)
   end})
  end)
  y+=h+92
  rule(sc,6,y,w-12,1,T.line);y+=8
 end
 sc.CanvasSize=UDim2.fromOffset(0,y)
end
local function makeRebirth()
 local _,sc,w=surface("Rebirth",542,355,true)
 local q=arr(viewState.rebirth)
 label(sc,"Intro","Start over with Tix",6,1,w-12,34,28,T.ink,serif)
 label(sc,"Condition","Needed: "..fmt(q.threshold).." total unlocked value",6,42,w-12,24,16,T.quiet,bold)
 label(sc,"Sacrifice","Give up  "..fmt(q.sacrifice).." Case-Bux + unlocked RAP",6,72,w-12,31,18,T.ink,bold)
 label(sc,"Award","Receive  "..fmt(q.award).." Tix",6,105,w-12,30,19,T.green,bold)
 label(sc,"Details","Locked copies and unspent Tix stay. Unlocked copies leave; base click power resets in this local demo.",6,140,w-12,42,16,T.quiet,sans,X.Left,true)
 local detail=kn(q.blockReason or (q.eligible and "Ready to review" or "Not eligible yet"))
 label(sc,"Why",detail,6,184,w-12,29,15,q.eligible and T.green or T.red,bold,X.Left,true)
 button(sc,"RebirthConfirm","Review rebirth",6,218,w-12,L.hit,q.eligible and T.red or T.quiet,T.bright,function()
  if not q.eligible then alert(detail,true);paintHUD();return end
  local previewRevision=viewState.revision
  setDialog({title="Rebirth this local profile?",lines={"Sacrifice: "..fmt(q.sacrifice).." combined value", "Unlocked copies lost: "..fmt(q.itemsLost),
   "Receive "..fmt(q.award).." Tix. This cannot be undone."},action="Confirm rebirth",confirm=function()
   request("rebirth",{confirm=true,id=nonce(),sacrifice=q.sacrifice,previewRevision=previewRevision},function()
    selectedSerial=nil;freshStatus("Rebirth complete.")
   end)
  end})
 end)
 sc.CanvasSize=UDim2.fromOffset(0,222+L.hit)
end


local function makeMore()
 local _,sc,w=surface("Signal Pier",432,397,false)
 local y=3
 label(sc,"Intro","More at the Exchange",6,0,w-12,22,15,T.sub,bold);y=28
 local opts={{"Trade","Trading"},{"Shop","Tix shop"},{"Upgrades","Upgrades"},{"Market","Marketplace"},{"Rebirth","Rebirth"},{"Harbor","Harbor / Journal"}}
 for _,op in ipairs(opts) do
  button(sc,"More"..op[1],op[2],2,y,w-4,L.hit,T.tile,T.bright,function() show(op[1]) end)
  y+=L.hit+5
 end
 sc.CanvasSize=UDim2.fromOffset(0,y)
end
local travelRemote=nil
local remotePanel="travel"
local followTravelTick=nil
local function travelReply(r)
 if type(r)=="table" and type(r.state)=="table" and r.location==nil then
  for k,v in pairs(r.state) do if r[k]==nil then r[k]=v end end
 end
 if type(r)=="table" and r.location then travelState=r end
end
travel=function(op,body)
 if travelBusy then return false end
 travelRemote=travelRemote or Rep:FindFirstChild("CCTravel")
 if not travelRemote or not travelRemote:IsA("RemoteFunction") then
  if op~="state" then alert("The harbor is not connected.",true);paintHUD() end
  return false
 end
 travelBusy=true
 task.spawn(function()
  local ok,r=pcall(function() return travelRemote:InvokeServer(op,body or {}) end)
  travelBusy=false
  if ok and type(r)=="table" then
   travelReply(r)
   if r.ok==true and op~="state" then
    if op=="board" and r.riding then
     if currentPage=="Harbor" then show("HUD") end
     alert("")
    elseif op=="claim" then alert("Discovery recorded in your journal.")
    else alert("Arrived at "..kn(r.locationName or r.location or "the pier")..".") end
   elseif r.ok~=true and op~="state" then
    alert(r.error or "That harbor action is unavailable.",true)
   end
  elseif op~="state" then
   alert("The harbor did not answer. No retry was sent.",true)
  end
  rebuild(false)
 end)
 return true
end
refreshTravel=function() return travel("state",{}) end
local function makeHarbor()
 local _,sc,w=surface("Harbor & Journal",656,425,true)
 local h=L.hit
 local y=4
 label(sc,"PortCaption","Travel is free · no essential gameplay leaves Signal Pier",6,y,w-12,31,16,T.quiet,bold,X.Left,true);y+=35
 local t=travelState
 local here=kn(t.locationName or t.location or player:GetAttribute("CCLocation") or "Signal Pier")
 label(sc,"Location",t.riding and ("Greenfinch to "..kn(t.riding.destination)) or ("You are at: "..here),6,y,w-12,26,19,T.ink,serif);y+=30
 local function service(raw,key)
  if type(raw)~="table" then
   if key=="regular" then label(sc,"NoFerry","Waiting for harbor information.",6,y,w-12,25,16,T.quiet);y+=30 end
   return
  end
  local name=raw.name or (key=="regular" and "Regular ferry" or "Special vessel")
  local body=(raw.destination or raw.dest or "Destination undisclosed").." · "..kn(raw.phase or "away")
  if key=="regular" then
   name="Greenfinch  /  "..kn(raw.berthName)
   if raw.phase=="boarding" and raw.atBerth==false then body=kn(raw.destination).." · approach berth" end
  elseif raw.phase=="boarding" and raw.atBerth==false then body ..= " · approach berth"
  end
  local row,rh=lineItem(sc,y,w,kn(name),body,T.line,false);y+=rh+3
  local endTime=raw.closeAt or raw.nextAt
  if type(endTime)=="number" and type(t.serverNow)=="number" and endTime>t.serverNow then
   local base=os.clock()
   local detail=row:FindFirstChild("Detail")
   task.spawn(function()
    while detail and detail.Parent and row:IsDescendantOf(ui) do
     local left=math.max(0,math.ceil(endTime-t.serverNow-(os.clock()-base)))
     detail.Text=body.." · "..string.format("%d:%02d",math.floor(left/60),left%60)
     if left==0 then break end
     task.wait(.45)
    end
   end)
  end
  local ticket=raw.ticket
  local can=raw.available and type(ticket)=="string" and #ticket>0 and raw.dest
  if can then
   button(sc,"Board"..key,"Board for "..kn(raw.destination or raw.dest),6,y,w-12,h,T.blue,T.bright,function()
    local chosen={service=key,ticket=ticket,dest=raw.dest}
    setDialog({title="Board this ferry?",lines={kn(name),kn(raw.destination or raw.dest),key=="regular" and "Stay seated for the 14-second crossing. No fare." or "Free transfer. You can return to Signal Pier anytime."},
     action="Board ferry",primary=T.blue,confirm=function() travel("board",chosen) end})
   end)
   y+=h+5
  end
 end
 if remotePanel~="journal" then
  if not t.riding then
   if t.location=="pier" or t.location=="crossing" then service(t.regular,"regular") end
   if t.location=="pier" then service(t.special,"special") end
  end
  for _,dest in ipairs(arr(t.destinations)) do
   if not t.riding and dest.open and dest.goNow~=false and dest.id~=t.location then
    local action=dest.id=="pier" and "Free rescue to Signal Pier" or ("Go now · "..kn(dest.name or dest.id))
    button(sc,"Goto"..kn(dest.id),action,6,y,w-12,h,T.cream,T.ink,function()
     if dest.id=="pier" then travel("return",{}) else travel("go",{dest=dest.id}) end
    end)
    y+=h+5
   end
  end
  if atShip() and #arr(t.destinations)==0 then
   button(sc,"ReturnInner","Return to Signal Pier",6,y,w-12,h,T.cream,T.ink,function() travel("return",{}) end);y+=h+5
  end
  y+=6
 else
  button(sc,"SeeFerries","Show ferries and routes",6,y,w-12,h,T.cream,T.ink,function() remotePanel="travel";rebuild(true) end);y+=h+9
 end
 label(sc,"JournalHeading","Heritage Journal",6,y,w-12,32,25,T.ink,serif);y+=32
 local journal=arr(t.journal or viewState.journal)
 local found={}
 for _,entry in ipairs(journal) do if entry.id then found[entry.id]=true end end
 label(sc,"Progress",fmt(#journal).." discoveries   ·   "..kn(t.title or "Inspect an exhibit or the permanent archive"),
 6,y,w-12,25,16,T.green,bold);y+=27
 local opts=arr(t.journalOptions)
 if #opts==0 then opts=journal end
 if #opts==0 then
  label(sc,"EmptyJournal","Explore the pier. Use a landmark prompt to record your first discovery.",6,y,w-12,45,16,T.quiet,sans,X.Left,true)
  y+=50
 end
 for _,j in ipairs(opts) do
  local discovered=j.discovered or found[j.id]
  local title=kn(j.name or j.id)
  local row,rh=lineItem(sc,y,w,title,discovered and "Recorded" or (j.via=="site" and "At the exhibit" or j.via=="archive" and "At the permanent archive" or "Visit the site or archive."),T.line,false)
  y+=rh+3
  if not discovered and j.claimable then
   button(sc,"Claim"..kn(j.id),"Record discovery",6,y,w-12,h,T.blue,T.bright,function()
    travel("claim",{id=j.id})
   end);y+=h+5
  end
 end
 sc.CanvasSize=UDim2.fromOffset(0,y)
end

renderDialog=function()
 clear(modalLayer)
 if not dialog or not L then return end
 local d=dialog
 local dim=box(modalLayer,"Shade",0,0,L.w,L.h,T.shell);dim.BackgroundTransparency=.54;dim.Active=false
 local w=math.min(L.width,438)
 local pad=12
 local hbtn=L.hit
 local txtH=d.choices and (#d.choices*(hbtn+4)+31) or (#arr(d.lines)*37+4)
 local h=math.min(L.height,43+txtH+hbtn+14)
 h=math.max(108,h)
 local x=L.cx-math.floor(w/2);local y=L.top+math.floor((L.height-h)/2)
 local p=box(modalLayer,"Confirm",x,y,w,h,T.paper)
 outline(p,T.rule,1)
 label(p,"Prompt",d.title,pad,4,w-24,35,23,T.ink,serif,X.Left,true)
 rule(p,pad,42,w-24,1,T.line)
 local viewportH=math.max(18,h-43-hbtn-13)
 local sc=scroll(p,"ConfirmationBody",pad,44,w-2*pad,viewportH,txtH,T.rule)
 if d.choices then
  label(sc,"Helper","Choose one exact copy.",4,1,w-35,25,16,T.quiet,sans)
  for i,c in ipairs(d.choices) do
   button(sc,"CopyChoice"..serialOf(c),serialOf(c).." · "..statusText(c),3,27+(i-1)*(hbtn+4),w-34,hbtn,T.cream,T.ink,function()
    if dialog~=d then return end
    dialog=nil;clear(modalLayer)
    if d.chosen then d.chosen(c) end
    if d.returnFocus then focus(d.returnFocus) end
   end)
  end
 else
  for i,s in ipairs(arr(d.lines)) do
   label(sc,"Fact"..i,s,4,(i-1)*37,w-36,36,17,i==2 and T.green or T.ink,i==2 and bold or sans,X.Left,true)
  end
 end
 local btnY=h-hbtn-7
 local cw=math.floor((w-32)/2)
 button(p,"CancelDialog","Cancel",pad,btnY,d.choices and (w-24) or cw,hbtn,T.cream,T.ink,function()
  if dialog~=d then return end
  dialog=nil;clear(modalLayer)
  if d.cancel then d.cancel() end
  if d.returnFocus then focus(d.returnFocus) end
 end)
 if not d.choices then
  button(p,"ConfirmDialog",d.action or "Confirm",w-pad-cw,btnY,cw,hbtn,d.primary or T.red,T.bright,function()
   if dialog~=d or pendingCall then return end
   dialog=nil;clear(modalLayer)
   if d.confirm then d.confirm() end
   if d.returnFocus then focus(d.returnFocus) end
  end)
 end
 focus("CancelDialog")
end
setDialog=function(d)
 if dialog then return end
 local selected=Gui.SelectedObject
 if UIS:GetFocusedTextBox() then UIS:GetFocusedTextBox():ReleaseFocus() end
 d.returnFocus=(selected and selected:GetAttribute("FocusKey")) or (currentPage=="Reward" and "RewardSale") or (currentPage=="Inventory" and "InventorySale")
 dialog=d
 renderDialog()
end
sellQuote=function(serial,fromReward)
 local c=findCopy(serial)
 if not c then alert("This copy is no longer in your collection.",true);paintHUD();return end
 if c.locked then alert("Locked. Unlock this copy before selling.",true);paintHUD();return end
 if c.equipped then alert("Unequip this copy before selling.",true);paintHUD();return end
 local initiatedPage=currentPage
 request("quote",{serial=serial},function(q)
  if currentPage~=initiatedPage or q.serial~=serial or type(q.amount)~="number" or type(q.token)~="string" then
   alert("The sale context changed. No sale occurred.",true)
   return
  end
  local token=q.token
  local name=c.name or "Accessory"
  setDialog({title="Quicksell this copy?",lines={name.." · "..serial,fmt(q.amount).." Case-Bux · 100% mock RAP", "No fee. This exact copy leaves your collection."},
   action="Quicksell",cancel=function()
    request("cancel_quote",{token=token},function() alert("Sale canceled.") end,true)
   end,confirm=function()
    request("sell",{serial=serial,id=nonce(),token=token},function(res)
     local saleText="Sold "..name.." "..serial.." for "..fmt(res.amount or q.amount).." Case-Bux."
     if fromReward then onward(false,saleText)
     else selectedSerial=replaceOrKeep(arr(viewState.inventory),serial);freshStatus(saleText) end
    end)
   end})
 end)
end
local function hashFields(rows,keys)
 local work={}
 for i,o in ipairs(arr(rows)) do
  for _,key in ipairs(keys) do table.insert(work,kn(o[key])) end
 end
 return table.concat(work,"/")
end
local function signature()
 local page=currentPage
 if page=="Inventory" then
  return page..kn(selectedSerial)..hashFields(viewState.inventory,{"serial","name","tier","rap","locked","equipped","reserved","listed"})
 elseif page=="Trade" then
  return page..kn(targetUserId)..kn(tradeGive)..hashFields(viewState.offers,{"offerId","status","counterSerial","canAccept","requiresSerial"})..
   hashFields(viewState.players,{"userId","name"})
 elseif page=="Market" then
  return page..kn(listingGive)..hashFields(viewState.listings,{"listingId","serial","price","sellerUserId","fee"})
 elseif page=="Upgrades" or page=="Shop" then
  local c=arr(viewState.upgradeCosts)
  return page..kn(viewState.bux)..kn(viewState.tix)..kn(viewState.power)..kn(viewState.multi)..kn(c.click)..kn(c.multi)
 elseif page=="Rebirth" then
  local c=arr(viewState.rebirth)
  return page..kn(c.sacrifice)..kn(c.itemsLost)..kn(c.eligible)..kn(c.award)..kn(c.blockReason)
 elseif page=="Cases" then
  return page..kn(pickedTier)..kn(openedTier)..kn(oddsOpen)..kn(quantity)..kn(viewState.multi)..hashFields(viewState.cases,{"id","cost","price","totalWeight"})
 elseif page=="Opening" or page=="Reward" then
  return page..(receipt and kn(receipt.id) or "-")..kn(awardIndex)
 elseif page=="Harbor" then
  local t=travelState
  return page..kn(t.location)..kn(t.title)..kn(t.riding and t.riding.dest)..remotePanel..
   hashFields({t.regular or {},t.special or {}},{"id","phase","available","nextAt","departureAt","dest","ticket","atBerth"})..
   hashFields(t.destinations,{"id","name","open"})..hashFields(t.journalOptions,{"id","claimable","discovered"})..
   hashFields(t.journal,{"id"})
 end
 return page
end
rebuild=function(force)
 local newL=lRect()
 if not newL then return end
 local geometry=not L or newL.w~=L.w or newL.h~=L.h or newL.touch~=L.touch or newL.short~=L.short
 L=newL
 if geometry then putHudButtons() end
 local sig=signature()
 if not geometry and not force and paneSignature==sig then paintHUD();return end
 local oldFocus=remember() or savedFocus
 savedFocus=nil
 paneSignature=sig
 activeFunds=nil;paneNotice=nil;activeScroll=nil
 if currentPage=="Opening" or currentPage=="Reward" then
  if liveRail then liveRail.Parent=nil end
 else clearRail()
 end
 clear(layer)
 if currentPage=="Cases" then makeCases()
 elseif currentPage=="Inventory" then makeInventory()
 elseif currentPage=="Opening" then makeReel(false)
 elseif currentPage=="Reward" then makeReel(true)
 elseif currentPage=="Trade" then makeTrade()
 elseif currentPage=="Market" then makeMarket()
 elseif currentPage=="Shop" then makeUpgrades(true)
 elseif currentPage=="Upgrades" then makeUpgrades(false)
 elseif currentPage=="Rebirth" then makeRebirth()
 elseif currentPage=="Harbor" then makeHarbor()
 elseif currentPage=="More" then makeMore()
 end
 paintHUD()
 if dialog and geometry then renderDialog() end
 if not dialog then
  if oldFocus and exists(oldFocus) then focus(oldFocus)
  elseif oldFocus then focus(currentPage=="Opening" and "Skip" or currentPage=="Reward" and "Keep" or "Close"..currentPage) end
 end
end
show=function(page,carry)
 if dialog then return end
 remember()
 if page~=currentPage then previousScroll[page]=nil end
 currentPage=page
 activeScroll=nil
 if not carry then alert("") end
 if page=="Harbor" then refreshTravel()
 elseif page=="Cases" then openedTier=false;oddsOpen=false end
 if page~="Inventory" and chooseKind then chooseKind=nil end
 rebuild(true)
end

root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() rebuild(false) end)
pcall(function()
 Gui:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
  soundless=reduce()
  if currentPage=="Opening" and soundless then settleAward(false) end
 end)
end)
UIS.InputBegan:Connect(function(key,processed)
 if processed or Gui.MenuIsOpen then return end
 if key.KeyCode==Enum.KeyCode.Escape or key.KeyCode==Enum.KeyCode.ButtonB then
  if dialog then
   local d=dialog;dialog=nil;clear(modalLayer)
   if d.cancel then d.cancel() end
   if d.returnFocus then focus(d.returnFocus) end
  elseif currentPage~="HUD" and currentPage~="Opening" and currentPage~="Reward" then show("HUD")
  end
 end
end)
player:GetAttributeChangedSignal("CCTravelPanelRevision"):Connect(function()
 if currentPage=="Opening" or currentPage=="Reward" or dialog then return end
 remotePanel=player:GetAttribute("CCTravelPanel")=="journal" and "journal" or "travel"
 show("Harbor")
end)
player:GetAttributeChangedSignal("CCLocation"):Connect(function() paintHUD() end)
player:GetAttributeChangedSignal("CCTravelLocation"):Connect(function() paintHUD() end)
for _,key in ipairs({"CCFerryRide","CCFerryUnderway","CCFerryNotice","CCFerryRecovery"}) do
 player:GetAttributeChangedSignal(key):Connect(function() paintHUD() end)
end
task.spawn(function()
 local net=Rep:WaitForChild("CCNet",12)
 req=net and net:WaitForChild("Request",10)
 up=net and net:WaitForChild("Update",4)
 if req and req:IsA("RemoteFunction") then
  if up and up:IsA("RemoteEvent") then up.OnClientEvent:Connect(function(s) if type(s)=="table" and useState(s.state or s) then rebuild(false) end end) end
  request("state",{},nil,true)
 else
  req=nil;alert("The pier is offline in this place.",true);rebuild(false)
 end
end)
task.spawn(function()
 refreshTravel()
 while ui.Parent do
  task.wait(2)
  if currentPage=="Harbor" and not dialog then refreshTravel() end
 end
end)
task.defer(function() rebuild(true) end)

