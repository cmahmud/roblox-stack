"""I1 Cases-only changes. Run after HUD patch; source R8 remains immutable."""
def apply(source):
    def put(old,new):
        nonlocal source
        if source.count(old)!=1:
            raise ValueError((old[:100],source.count(old)))
        source=source.replace(old,new)
    def cut(a,b,new):
        i=source.index(a)
        j=source.index(b,i)
        put(source[i:j],new)
    put('controller with :Skip(), :Reduce()', 'controller with :Reduce()')
    put('\tfunction controller:Skip() finish("skip",false) end\n','')
    put('-- Local mock preference only. Distinct from one-shot Skip and Reduced Motion.',
        '-- Session-only Skip Animation bypasses the whole opening. Reduced Motion is separate.')
    put('sw<110 and "Skip" or "Skip animation"','sw<110 and "Instant" or "Skip animation"')
    put('local resultVersion,stampReceipt,blockedSkip,repeatGuard=0,0,0,0',
        'local resultVersion,stampReceipt,noAskReceipt=0,0,nil')
    put('''		-- Skip is fixed until the handoff; a press that straddles the opening
		-- and its reel cannot miss a moving control or commit a second action.
''','')
    put('local function ready() return valid("Reward") and blockedSkip~=k end','local function ready() return valid("Reward") end')
    cut('''		local k=receipt
		local skipW=''','''		applyFrame=apply
''','''		-- The single register switch bypasses the whole sequence. No in-flight skip.
		local band=edge(footer,"OpeningKey",night,0,2,middle-52,48,.18)
		phaseLabel=readout(band,"Phase",locks[index],6,0,middle-64,48,brief and 16 or 19,white,Enum.Font.SourceSansSemibold)
''')
    cut('''	if again then
		local guard=receipt;repeatGuard=guard''','''	oddsOpen=false;state="Opening"
''','''	if not again then sf:SetAttribute("MockReopenFrom",0) end
''')

    # Keep thumbnails on the reel unchanged. Once the ticket settles its one
    # square, vertically constrained ViewportFrame may extend past the square
    # Art anchor, but visible geometry must fit inside the rectangular prize.
    put('-- Only rebuild artist-authored, locally embedded geometry.', '''-- Measured, normalized opaque silhouette of each local fixture at its
-- itemView pose and 22° lens: cx, cy, width, height. Includes the visor arms,
-- wing tips, loop and brim. Re-measure these if the geometry or camera changes.
local prizeBounds={
	{.4447,.5671,.7867,.6148},{.5477,.5093,.8283,.4047},
	{.5037,.4634,.7750,.7728},{.5000,.5419,.6423,.5874},
	{.5448,.5279,.8086,.4161},{.5303,.4706,.8612,.3859},
	{.5000,.5255,.4576,.7102},
}
local function fitPrize(vp,i,width,height,cx,cy,slipSize,t)
	local b=prizeBounds[i]
	if not b then return end
	local side=math.min(width*.90/b[3],height*.90/b[4])
	-- Interpolate the actual pixel span, not a zoom factor on an expanding
	-- frame. This keeps both axes inside the mask all the way through settle.
	if slipSize then side=slipSize+(side-slipSize)*t end
	side=math.round(side)
	box(vp,math.round((cx or width*.5)-b[1]*side),math.round((cy or height*.5)-b[2]*side),side,side)
end

-- Only rebuild artist-authored, locally embedded geometry.''')
    put('''	-- Tighten the camera crop to each accessory's actual opaque silhouette,
	-- preserving its aspect ratio. The atlas and the live hero use the same
	-- crop, so the winning item's size never jumps at handoff.''','''	-- Live hero and atlas share their reel crop. Only the centered winner
	-- grows to fill the wider area revealed when the ticket unfolds.''')
    put('''			if lens then
				lens.LightDirection''','''			if lens then
				fitPrize(lens,itemIndex,middle,room,art*.5,art*.5,chip*framing[itemIndex][1],t)
				lens.LightDirection''')
    put('''			local cfg=framing[itemIndex];local zoom=cfg[1]
			scale(vp,.5-(.5-cfg[2])*zoom,.5-(.5-cfg[3])*zoom,zoom,zoom)''','''			fitPrize(vp,itemIndex,middle,room,size*.5,size*.5)''')
    put('''	-- The white reward sheet keeps the artwork under the same pointer, even
	-- on confirmation. The four keys are actions, not four nested panels.''','''	-- Reuse the artwork through confirmation. Narrow it only as needed to
	-- expose a separate, full-height checkbox target beside the accessory.''')
    put('''		local confirm=state=="Confirm"
''','''		local confirm=state=="Confirm"
		local checkW=math.clamp(math.floor(middle*.49),124,186)
		local b=prizeBounds[itemIndex]
		local area=math.min(math.ceil(room*b[3]/b[4]),middle-checkW-2*math.ceil(middle*.05)-8)
		local checkX=math.floor((middle+area+8-checkW)*.5)
		local hero=panel:FindFirstChild("Preview"..winner,true)
		local model=hero and hero:FindFirstChild("SampleAccessory",true)
		if model then
			local s=math.min(room,middle)
			if confirm then
				-- Leave a gutter on either side of the centered confirmation pair.
				fitPrize(model,itemIndex,area,room,s*.5+checkX-8-area*.5-middle*.5,s*.5)
			elseif instant then
				-- The instant viewport is retained when cancelling a sale.
				fitPrize(model,itemIndex,middle,room,s*.5,s*.5)
			end
		end
''')
    put('''			local armed=false
			-- The entire SELL''','''			-- A request to stop asking is local to this quote. Do not change
			-- Settings until an armed, current sale is actually accepted.
			local noAsk,armed=noAskReceipt==k,false
			local check=button(footer,"DontAskAgain")
			box(check,checkX,-math.floor(room/2)-24,checkW,48)
			local tile=edge(check,"CheckBox",C("314B5F"),0,14,20,20)
			local clear=edge(tile,"Unchecked",sheet,2,2,16,16)
			local tickA=edge(tile,"Tick",white,3,10,8,3);tickA.Rotation=44
			local tickB=edge(tile,"Tick",white,7,8,12,3);tickB.Rotation=-48
			local label=readout(check,"Caption","Don't ask again",26,4,checkW-26,24,brief and 16 or 19,text,Enum.Font.SourceSansBold,left)
			readout(check,"Hint","Change in Settings",26,25,checkW-26,17,brief and 13 or 15,mid,Enum.Font.SourceSansSemibold,left)
			local function paintCheck()
				check:SetAttribute("Checked",noAsk)
				clear.Visible=not noAsk;tickA.Visible=noAsk;tickB.Visible=noAsk
				tile.BackgroundColor3=noAsk and C("126748") or C("314B5F")
				label.TextColor3=noAsk and C("105C41") or text
			end
			paintCheck()
			check.Activated:Connect(function()
				if not valid("Confirm") or check.Parent~=footer then return end
				noAsk=not noAsk;noAskReceipt=noAsk and k or nil;paintCheck()
				soundMotion("catchA",noAsk and 1.16 or .91,.11)
			end)
			-- The entire SELL''')
    put('if valid("Confirm") and armed then award("Quicksold",k,token,value) end',
        'if valid("Confirm") and armed then award("Quicksold",k,token,value,noAsk) end')
    put('action("Quicksell","SELL…",','action("Quicksell",saleConfirmEnabled() and "SELL…" or "SELL",')
    put('''				state="Confirm";event();showReward()''','''				if saleConfirmEnabled() then
					noAskReceipt=nil
					state="Confirm";event();showReward()
				else
					award("Quicksold",k,token,value)
				end''')
    put('award=function(disposition,k,source,quoted)','award=function(disposition,k,source,quoted,noAsk)')
    put('''	if not active(sale and "Confirm" or "Reward") or source~=resultVersion then return end
	if receipt~=k or stampReceipt==k or itemIndex~=ticket[winner] or quote()~=quoted then return end
	stampReceipt=k''','''	local confirmed=sale and state=="Confirm"
	if sale and not confirmed and saleConfirmEnabled() then return end
	if not active(confirmed and "Confirm" or "Reward") or source~=resultVersion then return end
	if receipt~=k or stampReceipt==k or itemIndex~=ticket[winner] or quote()~=quoted then return end
	stampReceipt=k
	if confirmed and noAsk then setSaleConfirmEnabled(false) end''')
    return source

