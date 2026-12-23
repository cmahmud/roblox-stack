"""Shared Settings, dock order, and exclusive routing for Cases/Inventory."""
def apply(source):
    def put(old,new):
        nonlocal source
        assert source.count(old)==1,(old[:110],source.count(old))
        source=source.replace(old,new)
    put('local names={"Click for Case-Bux","Cases","Inventory","Trade","Shop","Upgrades","Marketplace","Rebirth"}','local names={"Click for Case-Bux","Cases","Inventory","Trade","Shop","Market","Rebirth","Upgrades"}')
    put('local keys={"Click","Cases","Inventory","Trade","Shop","Upgrades","Marketplace","Rebirth"}','local keys={"Click","Cases","Inventory","Trade","Shop","Marketplace","Rebirth","Upgrades"}\nlocal glyphs={1,3,2,4,5,7,8,6}')
    put('local shorter={"CLICK","CASES","INVENTORY","TRADE","SHOP","UPGRADES","MARKET","REBIRTH"}\n','')
    put('local tiny={"CLICK","CASES","INV.","TRADE","SHOP","UPGR.","MARKET","REBIRTH"}','local tiny={"CLICK","CASES","INV.","TRADE","SHOP","MARKET","REBIRTH","UPGR."}')
    put('local full={"CLICK","CASES","INVENTORY","TRADE","SHOP","UPGRADES","MARKETPLACE","REBIRTH"}','local full={"CLICK","CASES","INVENTORY","TRADE","SHOP","MARKET","REBIRTH","UPGRADES"}')
    put('C("FF9488"),C("DEC6A5"),C("FFAC6C"),C("CAA0FF")','C("FF9488"),C("FFAC6C"),C("CAA0FF"),C("DEC6A5")')
    put('''	"The collection is a separate design review. No inventory data is stored.",
	"Compare offers without leaving the world. No trades can be sent or accepted here.",
	"Browse a future storefront. No Robux prompts, purchases or real items.",
	"See where progression will live. This preview does not change click power.",
	"A place for player listings. No buying, selling or balances are connected.",
	"Future rebirth details will appear here. This preview never resets anything."''','''	"Preview your mock collection. No inventory data is stored.",
	"Compare offers without leaving the world. No trades can be sent or accepted here.",
	"Browse a future storefront. No Robux prompts, purchases or real items.",
	"A place for player listings. No buying, selling or balances are connected.",
	"Future rebirth details will appear here. This preview never resets anything.",
	"See where progression will live. This preview does not change click power."''')
    put('id = id==2 and 3 or id==3 and 2 or id','id=glyphs[id] or id')
    put('local glyph=i==2 and 3 or i==3 and 2 or i','local glyph=glyphs[i]')
    put('local desc=i==7 and (b<105 and "MARKET" or "MARKETPLACE") or (b<67 and tiny[i] or full[i])','local desc=b<67 and tiny[i] or full[i]')
    put('''local optTitle=label(opts,"Kicker","HUD SCALE","bold",12,green,Enum.TextXAlignment.Left)''','''local optScroll=Instance.new("ScrollingFrame");optScroll.Name="Controls";optScroll.Active=true
optScroll.BackgroundTransparency=1;optScroll.BorderSizePixel=0;optScroll.ScrollBarThickness=3
optScroll.ScrollBarImageColor3=C("93B2C8");optScroll.ScrollingDirection=Enum.ScrollingDirection.Y;optScroll.Parent=opts
local optTitle=label(optScroll,"Kicker","SETTINGS  /  HUD SCALE","bold",12,green,Enum.TextXAlignment.Left)''')
    put('drawOptButton(opts,tostring(n).."%")','drawOptButton(optScroll,tostring(n).."%")')
    put('''local relocate,_,relText=drawOptButton(opts,"Move wallet")
local done=drawOptButton(opts,"Done")
local soundOpt,_,soundText=drawOptButton(opts,"Sound")
local motionOpt,_,motionText=drawOptButton(opts,"Motion")
local surface={active=false,narrow=false,walletBottom=0}''','''local relocate,_,relText=drawOptButton(optScroll,"Move wallet")
local done=drawOptButton(optScroll,"Done")
local soundOpt,_,soundText=drawOptButton(optScroll,"Sound")
local motionOpt,_,motionText=drawOptButton(optScroll,"Motion")
local confirmOpt,confirmFill,confirmText=drawOptButton(optScroll,"SaleConfirmation")
local confirmSales=true
local function saleConfirmEnabled() return confirmSales end
local function setSaleConfirmEnabled(enabled)
	confirmSales=enabled==true
	sf:SetAttribute("ConfirmSales",confirmSales)
end
setSaleConfirmEnabled(true)
local surface={active=false,narrow=false,walletBottom=0}
local inventorySurface={active=false,narrow=false,walletBottom=0}''')
    put('if surface.active then credit.Visible=false end','if surface.active or inventorySurface.active then credit.Visible=false end')
    put('''	if before==2 and surface.hide then surface.hide() end
	if selected==2 and surface.show then
		tray.Visible=false;surface.show();layout();play(s2);return
	end''','''	local beforeSurface=before==2 and surface or before==3 and inventorySurface
	local nextSurface=selected==2 and surface or selected==3 and inventorySurface
	if beforeSurface and beforeSurface.hide then beforeSurface.hide() end
	if nextSurface and nextSurface.show then
		tray.Visible=false;nextSurface.show();layout();play(s2);return
	end''')
    put('''	surface.walletBottom=effectiveTop and math.max(1,wy+wh+5) or 0
	if surface.active then credit.Visible=false else surface.panelY=nil end
	wal.Visible=not surface.active and not shortSettings and not (low and tray.Visible)
	deck.Visible=not shortSettings and not (surface.active and surface.narrow)
	grip.Visible=not surface.active and not shortSettings and not tray.Visible''','''	surface.walletBottom=effectiveTop and math.max(1,wy+wh+5) or 0
	inventorySurface.walletBottom=surface.walletBottom
	local modal=surface.active and surface or inventorySurface.active and inventorySurface
	if modal then credit.Visible=false end
	if not surface.active then surface.panelY=nil end
	if not inventorySurface.active then inventorySurface.panelY=nil end
	wal.Visible=not modal and not shortSettings and not (low and tray.Visible)
	deck.Visible=not shortSettings and not (modal and modal.narrow)
	grip.Visible=not modal and not shortSettings and not tray.Visible''')
    put('local ow,oh=math.min(316,w-16),184','local ow,oh=math.min(330,w-16),math.min(236,h-16)')
    put('''	box(opts,ox,math.max(5,oy),ow,oh)
	box(optTitle,11,3,ow-20,17)
	local cw=math.floor((ow-24)/3)
	for j,k in ipairs(szButtons) do box(k[1],10+(j-1)*(cw+2),22,cw,48);k[2].BackgroundColor3=pref==k[4] and C("235E53") or C("173441") end
	local half=math.floor((ow-22)/2)
	box(relocate,10,74,half,48);box(soundOpt,12+half,74,half,48)
	box(motionOpt,10,126,half,48);box(done,12+half,126,half,48)''','''	box(opts,ox,math.max(5,oy),ow,oh)
	box(optScroll,0,0,ow,oh)
	optScroll.CanvasSize=UDim2.fromOffset(0,236)
	optScroll.ScrollingEnabled=oh<236
	box(optTitle,11,3,ow-20,17)
	local cw=math.floor((ow-26)/3)
	for j,k in ipairs(szButtons) do box(k[1],10+(j-1)*(cw+2),22,cw,48);k[2].BackgroundColor3=pref==k[4] and C("235E53") or C("173441") end
	local half=math.floor((ow-26)/2)
	box(relocate,10,74,half,48);box(soundOpt,12+half,74,half,48)
	box(motionOpt,10,126,half,48);box(confirmOpt,12+half,126,half,48)
	box(done,10,178,ow-24,48)
	confirmText.Text=confirmSales and "Confirm sales: on" or "Confirm sales: off"
	confirmText.TextSize=ow<300 and 11 or 13
	confirmFill.BackgroundColor3=confirmSales and C("235E53") or C("173441")''')
    put('''	if surface.active and surface.reflow then
        surface.reflow()
        -- The panel may already exist and not be rebuilt at the same breakpoint.
        if surface.panelY then surface.walletFits(surface.panelY) end
    end''','''	if modal and modal.reflow then
		modal.reflow()
		if modal.panelY and modal.walletFits then modal.walletFits(modal.panelY) end
	end''')
    put('done.Activated:Connect(function() opts.Visible=false;layout();play(s2) end)','''confirmOpt.Activated:Connect(function()
	setSaleConfirmEnabled(not saleConfirmEnabled());layout();play(s2)
end)
done.Activated:Connect(function() opts.Visible=false;layout();play(s2) end)''')
    put('''	if surface.active and (k.KeyCode==Enum.KeyCode.Escape or k.KeyCode==Enum.KeyCode.ButtonB) then surface.back()''','''	local modal=surface.active and surface or inventorySurface.active and inventorySurface
	if modal and modal.back and (k.KeyCode==Enum.KeyCode.Escape or k.KeyCode==Enum.KeyCode.ButtonB) then modal.back()''')
    return source
