from pathlib import Path
import hashlib,json,re,difflib
OUT=Path(__file__).resolve().parent
MAIN_SHA='c83dd0b80328f57a98adbb7d3a4120862093c24acef304a84a49755f4d0ae1c7'
BASE=OUT/'Main L9 Integration - verified backup.rbxlx'
def sha(b):return hashlib.sha256(b).hexdigest()
raw=BASE.read_bytes();assert sha(raw)==MAIN_SHA
marker=raw.index(b'<string name="Name">TicketDeckV4</string>')
start=raw.index(b'<![CDATA[',marker)+9
stop=raw.index(b']]>',start)
old=raw[start:stop].decode()
assert raw.count(old.encode())==1
s=old
def swap(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:130])
    s=s.replace(a,b)
def splice(a,b,text):
    global s
    i=s.index(a); j=s.index(b,i)
    s=s[:i]+text+s[j:]
swap('-- Ticket Deck v4: local prototype only. No economy, persistence, remotes, purchases, or new assets.',
'''-- Case Clicker: local-only session progression and an independent Roblox reference catalogue.
-- No real currency, durable progression, purchases, or Roblox catalogue item rewards.''')
swap('local RS=game:GetService("RunService")','local RS=game:GetService("RunService")\nif not RS:IsStudio() or game.PlaceId~=0 then return end')
swap('sf:SetAttribute("Balance",10000)','sf:SetAttribute("Balance",0)')
swap('sf:SetAttribute("Tix",36)','sf:SetAttribute("Tix",0)')
swap('local balance,tickets=10000,36','local balance,tickets=0,0')
swap('updateBalance(10000)','updateBalance(balance)')
swap('label(wal,"Balance","10,000"','label(wal,"Balance","0"')
swap('label(wal,"Tickets","36"','label(wal,"Tickets","0"')
splice('if RS:IsStudio() then\n\t-- Diagnostics are available only in local Studio.', 'close.Activated:Connect(function() if selected>0',
       '-- QA currency/scale overrides are intentionally excluded from this play build.\n')
swap('"Preview your mock collection. No inventory data is stored."','"Items earned in this play session. Inventory resets when you leave."')
swap('-- Local mock inventory is already the source of InventoryRAP; no network writes.',
     '-- Display the derived value of this player\'s session inventory. No Roblox RAP or other-player estimate.')
swap('    local isPrivateTest=RS:IsStudio() and game.PlaceId==0\n','')
splice('        if mine and isPrivateTest then\n            local sample=sf:GetAttribute("QA_ClassicRAP")','        local value=ClassicStyle.value(amount)\n','')
swap('        if isPrivateTest then connect(sf:GetAttributeChangedSignal("QA_ClassicRAP"),refreshLook) end\n','')
swap('            rapLabel.Text=compact(value).." RAP"','            rapLabel.Text=compact(value).." VALUE"')
swap('local rap=label(q,"RAP",compact(24680).." RAP","number",14,gold)\n\trap.Visible=settings.model:get("overheadRap")',
     '''local rap=label(q,"RAP",who==lp and (compact(sf:GetAttribute("InventoryRAP") or 0).." VALUE") or "","number",14,gold)
 rap:SetAttribute("LocalInventoryValue",who==lp)
 rap.Visible=who==lp and settings.model:get("overheadRap")''')
swap('if rap and rap:IsA("TextLabel") then rap.Visible=q.overheadRap end','if rap and rap:IsA("TextLabel") then rap.Visible=q.overheadRap and rap:GetAttribute("LocalInventoryValue")==true end')
splice('-- Name, local art silhouette, rarity, quantity, value each, locked, equipped.','function InventoryModel:get(id)',
'''-- A new local play session has no stock. Art/catalogue definitions are not ownership.
function InventoryModel.new()
    return setmetatable({
        rows={}, selected=nil, picked={}, _recent=0,
        _version=0, _quotes=setmetatable({}, {__mode="k"}),
    },InventoryModel)
end

function InventoryModel:capacityFor(unit)
    local total=self:totals()
    if type(unit)~="number" or unit<1 or unit>MAX or unit%1~=0 or total<0 or total>MAX then return 0 end
    return math.floor((MAX-total)/unit)
end

function InventoryModel:grantOriginal(poolIndex,entry,count)
    local a=type(poolIndex)=="number" and Catalogue.originals[poolIndex]
    if not a or a.rarity~=poolIndex or a.art~=poolIndex or not Catalogue.isPlayable(a) or type(entry)~="table"
        or entry.id~=a.id or entry[3]~=a.inGameRap or entry[2]~=a.rarity
        or type(count)~="number" or not (count>=1 and count%1==0 and count<=self:capacityFor(a.inGameRap)) then return false end
    local row=self.rows[poolIndex]
    if row and (row.catalogueId~=a.id or row.value~=a.inGameRap or row.quantity>MAX-count) then return false end
    self._recent+=1
    if row then
        row.quantity+=count
        row.recent=self._recent
    else
        self.rows[poolIndex]={id=poolIndex, catalogueId=a.id, name=a.name, art=a.art, role=a.role, rarity=a.rarity,
            value=a.inGameRap, quantity=count, locked=false, equipped=false, recent=self._recent, search=a.name:lower()}
    end
    self._version+=1
    return true
end

''')
swap('local function mountMockCases()\n-- Industrial Register: local mock wallet only. No server calls, purchases or saved items.','local function mountSessionCases()\n-- Industrial Register: one local session inventory and wallet. No persistence or real purchases.')
swap('mountMockCases()\n','mountSessionCases()\n')
swap('local reducedEnd = .20','''local openingSeconds = 8
for _,p in pairs(profiles) do
 local ratio=openingSeconds/p.finish
 for _,phase in ipairs({"a","b","lid","reel","lock"}) do p[phase]*=ratio end
 p.finish=openingSeconds
end
local reducedEnd = .20''')
swap('base=28, gain=-1, limit=3','base=80, gain=-1, limit=3')
swap('speed=upgrade.model and 2.8/upgrade.model:quote("speed").value or 1','speed=upgrade.model and OpeningMotion.Duration(index,false)/upgrade.model:quote("speed").value or 1')
swap('''local function openingQuote(count)
    return Qty.quote(costs[index],stackCount(),balance,highestUnit,count)
end''','''local function openingQuote(count)
    local q=Qty.quote(costs[index],stackCount(),balance,highestUnit,count)
    local inventory=inventorySurface.rebirthData and inventorySurface.rebirthData()
    local capacity=inventory and inventory:capacityFor(highestUnit) or 0
    q.cap=math.min(q.cap,capacity)
    if q.accepted and q.count>capacity then q.accepted=false;q.reason="inventory";q.remaining=nil end
    return q,inventory
end''')
swap('''	local q=openingQuote(requested)
	local remaining=Qty.debit(q)
	if remaining==nil or receipt>=MAX then return false end
	local sample=Stack.roll(receipt+1,q.count,pool,odds[index],stackRng)
	currentStack=sample;''','''	if from and from~=0 and from~=receipt then return false end
	local q,inventory=openingQuote(requested)
	local remaining=Qty.debit(q)
	if remaining==nil or receipt>=MAX or not inventory then return false end
	local sample=Stack.roll(receipt+1,q.count,pool,odds[index],stackRng)
	-- Commit the stock before showing any reveal frame. Closing cannot take back a paid reward.
	if not inventory:grantOriginal(sample.id,pool[sample.id],sample.count) then return false end
	currentStack=sample;''')
swap('	setCaseBux(remaining)\n	sf:SetAttribute("MockReopenFrom"', '	setCaseBux(remaining)\n	if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end\n	sf:SetAttribute("MockReopenFrom"')
swap('''	if sale then
		local credit=Qty.credit(balance,quoted)
		if not credit then
			saleErrorReceipt=k;state="Reward";event();showReward()
			return
		end
		saleErrorReceipt=nil
		stampReceipt=k
		setCaseBux(credit)
	end
	stampReceipt=k''',
'''	if sale then
		local credit=Qty.credit(balance,quoted)
		local inventory=inventorySurface.rebirthData()
		local saleQuote=inventory:quote({itemIndex},quantity)
		-- Only the confirmed, unprotected stock from this receipt can be cashed out.
		if not credit or saleQuote.quantity~=quantity or saleQuote.total~=quoted or not inventory:sell(saleQuote) then
			saleErrorReceipt=k;state="Reward";event();showReward()
			return
		end
		saleErrorReceipt=nil
		stampReceipt=k
		setCaseBux(credit)
		inventorySurface.rebirthChanged()
	elseif disposition=="Equipped" then
		-- Original local items keep the existing inventory-only equipment marker.
		local row=inventorySurface.rebirthData():get(itemIndex)
		if row and not row.equipped then inventorySurface.rebirthData():equip(itemIndex) end
	end
	stampReceipt=k''')
swap('saleErrorReceipt==receipt and "Sale exceeds wallet limit"','saleErrorReceipt==receipt and "Sale unavailable. Item retained."')
swap('''		local ok,amount=data:sell(q)
		if wasConfirmed then dropPopup() end''',
'''		local credit=Qty.credit(balance,q.total)
		local ok,amount=false,nil
		if credit then
			ok,amount=data:sell(q)
			if ok then setCaseBux(credit) end
		end
		if wasConfirmed then dropPopup() end''')
swap('''	local function stressOn() return RS:IsStudio() and sf:GetAttribute("InventoryStress")==true end
	local stress=stressOn()
	local data=InventoryModel.new(stress)''',
'''	local data=InventoryModel.new()''')
swap('''		-- Reuse the reborn row table; InventoryStress remains a Studio-only fixture.
		if stress~=stressOn() then stress=stressOn(); data=InventoryModel.new(stress) end
''','')
swap('''    if not product then
        return reply(false,"unknown","Choose a product to preview.")
    elseif product.requires''',
'''    if not product then
        return reply(false,"unknown","Choose a product to preview.")
    elseif product.id=="skip" then
        return reply(false,"license_not_configured","Skip Animation has no verified gamepass in this local build.",{product=product})
    elseif product.requires''')
swap('''        local hasSkip=session:owns("skip")
        sf:SetAttribute("ShopS1SkipOwned",hasSkip)
        if settings.setSkipOwned then settings.setSkipOwned(hasSkip) end''',
'''        -- The cosmetic Shop preview cannot authorize an opening skip.
        sf:SetAttribute("ShopS1SkipOwned",false)''')
swap('settings.setSkipOwned(sf:GetAttribute("ShopS1SkipOwned")==true)','settings.setSkipOwned(false)')
for a,b,c in [
 ('"Mock balance: "','"(Session) "',1),('"Mock wallet"','"Session wallet"',1),
 ('.." Case-Bux available  ·  Mock wallet"','.." Case-Bux available"',1),
 ('"Local preview  ·  Mock wallet"','"Case opening…" ',1),('"Mock odds · One draw per open"','"One draw per opening" ',2),
 ('"Quantity outside the exact preview range."','"Quantity exceeds the session limit." ',1),
 ('"100% RAP','"100% VALUE',0), 
 ('"MOCK SALE  ·  ENTIRE STACK"','"SELL ENTIRE REWARD STACK"',1),
 ('"MOCK SALE  ·  100% RAP  ·  NO FEE"','"SELL AT INVENTORY VALUE  ·  NO FEE"',1),
 ('.." CASE-BUX (mock)"','.." CASE-BUX"',1),
 ('.." RAP"','.." VALUE"',3),
 ('RAP="Stack RAP"','RAP="Stack value"',1),('"RAP each"','"Value each"',1),('"Stack RAP"','"Stack value"',1),
 ('"RAP\\n" or "RAP  "','"VALUE\\n" or "VALUE  "',1),
 ('"42,860 RAP"','"TAG PREVIEW"',1),
 ('"Case-Bux + unlocked RAP"','"Case-Bux + unlocked item value"',1),
 ('"Show overhead RAP","See RAP under player names, not in the wallet."','"Show overhead value","See your session item value next to your name."',1),
 ('"Maximum RAP","Per copy','"Maximum item value","Per copy',1),
 ('" RAP matches both filters','" value matches both filters',1),
 ('"RAP cap updated."','"Value cap updated."',1),
 ('"per-copy RAP cap.','"per-copy item-value cap.',0),
 ('per-copy RAP cap','per-copy item-value cap',2),
 ('per-copy RAP.','per-copy item value.',1),
 ('positive RAP cap','positive value cap',2),('whole RAP cap','whole value cap',2),
]:
    if c: swap(a,b,c)
swap('elseif q.reason=="shortfall" then status.Text="Need "..compact(q.shortfall).." more Case-Bux."',
'''elseif q.reason=="shortfall" then status.Text="Need "..compact(q.shortfall).." more Case-Bux."
		elseif q.reason=="inventory" then status.Text="This stack would exceed your inventory value limit."''')
swap('sf:SetAttribute("MockOnly",true)','sf:SetAttribute("LocalSessionProgression",true)')
swap('	-- One local acknowledgment per presentation. Local wallet preview only;\n	-- no grants, inventory transfer, purchases or server operation.',
'''	-- One resolved action per displayed receipt. Stock was granted at opening, not here.
	-- This is local Case-Bux only; no Roblox ownership, transfer or server operation.''')
# No original avatar geometry mutation is implemented; do not offer a cosmetic flag as equipping.
s=s.replace('local equipW=math.clamp(math.round(side*.535),48,math.max(48,side-48))\n','')
swap('''			action("Equip","EQUIP",rightStart,equipW,C("92D29D"),onColor,function()
				if ready() then award("Equipped",k,token,value) end
			end,keySize)
			action("Keep","KEEP",rightStart+equipW+gap,side-equipW,C("CFBBF6"),onColor,function()''',
'''			action("Keep","KEEP",rightStart,half,C("CFBBF6"),onColor,function()''')
splice('	elseif disposition=="Equipped" then\n','	end\n	stampReceipt=k',
'')
swap('local nextState=sale and "Sold" or disposition=="Equipped" and "Equipped" or "Kept"','local nextState=sale and "Sold" or "Kept"')
swap('''		local wear=key("Equip",1,0,row.equipped and "Unequip" or "Equip",mint,row.equipped,function() equip(id) end)''',
'''		local wear=key("WearUnavailable",1,0,"Wear unavailable",C("CDD5DF"),false,function() end)
		wear.Active=false;wear.Selectable=false''')
swap('''		dismiss.NextSelectionRight=wear;dismiss.NextSelectionDown=sale
		wear.NextSelectionLeft=dismiss;wear.NextSelectionDown=latch
		sale.NextSelectionUp=dismiss;sale.NextSelectionRight=latch
		latch.NextSelectionUp=wear;latch.NextSelectionLeft=sale
		if focusName or GuiService.SelectedObject==t.button then GuiService.SelectedObject=keys[focusName] or wear end''',
'''		dismiss.NextSelectionRight=latch;dismiss.NextSelectionDown=sale
		sale.NextSelectionUp=dismiss;sale.NextSelectionRight=latch
		latch.NextSelectionUp=dismiss;latch.NextSelectionLeft=sale
		if focusName or GuiService.SelectedObject==t.button then
            local focus=keys[focusName]
            GuiService.SelectedObject=focus and focus.Selectable and focus or dismiss
        end''')
swap('''			hit(p,"UnequipAll","Unequip all",a,0,b,h,mono,unequipAll,17,snow)''','''            line(p,"WearStatus","Wear unavailable",a,0,b,h,13,mono)''')
swap('''		hit(p,"UnequipAll","Unequip all",split,0,midW,h,mono,unequipAll,17,snow)''','''        line(p,"WearStatus","Wear unavailable",split,0,midW,h,13,mono)''')
swap('''        reason=capped and "max" or (shortfall > 0 and "insufficient" or nil),''','''        reason=(id=="luck" or id=="slots") and "unavailable" or capped and "max" or (shortfall > 0 and "insufficient" or nil),''')
# Retain card navigation but block unwired upgrades in quote/commit and in display copy.
swap('r.max=q.reason=="max";r.warn=q.reason=="insufficient"',
     'r.unavailable=q.reason=="unavailable";r.max=q.reason=="max" or r.unavailable;r.warn=q.reason=="insufficient"')
swap('r.caption.Text=r.max and "MAXED" or "Upgrade"',
     'r.caption.Text=r.unavailable and "Unavailable" or r.max and "MAXED" or "Upgrade"')
swap('r.now.Text=q.current','r.now.Text=r.unavailable and "Not connected" or q.current')
swap('r.after.Text=(item.id=="multi" and q.next==q.current) and "+1 case" or q.next',
     'r.after.Text=r.unavailable and "" or ((item.id=="multi" and q.next==q.current) and "+1 case" or q.next)')
splice('\t-- Safety-only Auto-Sell decision for this revealed mock item.', '\tsf:SetAttribute("MockValue",quote())', '\tautoPreviewText=nil\n')
swap('info=narrow and "Preview only" or "Preview only  ·  Mock prices"',
     'info=narrow and "This session" or "Uses this session’s Case-Bux and Tix"')
swap('status.Text:sub(1,7)=="Preview"', 'status.Text:sub(1,4)=="This" or status.Text:sub(1,4)=="Uses"')
assert not re.search(r'QA_(Bux|Tix|ClassicRAP)|InventoryStress|compact\(24680\)|"[^"\n]*(?:mock wallet|mock odds)',s,re.I)
assert s.count('grantOriginal(sample.id,pool[sample.id],sample.count)')==1
assert ']]>' not in s
candidate=raw[:start]+s.encode()+raw[stop:]
assert candidate.count(s.encode())==1 and candidate.replace(s.encode(),old.encode(),1)==raw
place=OUT/'Case Clicker - Main Local Session Progression Review.rbxlx'
place.write_bytes(candidate)
(OUT/'TicketDeckMainSession.client.luau').write_text(s)
diff=''.join(difflib.unified_diff(old.splitlines(keepends=True),s.splitlines(keepends=True),fromfile='TicketDeckV4 baseline',tofile='TicketDeckV4 session'))
(OUT/'main-session.diff').write_text(diff)
report=dict(place=place.name,sha256=sha(candidate),baseline_sha256=MAIN_SHA,expected_scripts=56,source_bytes=len(s.encode()),
    bit_exact_rollback=True,changed_component='TicketDeckV4 LocalScript only',
    zero_Case_Bux=True,zero_Tix=True,local_inventory_bootstrap_rows=0,default_opening_seconds_all_7=8,
    existing_accessibility_reduced_motion_seconds=0.20,real_Skip_entitlement='not configured; disabled',
    official_catalogue_reward_ids=0,unchanged_wear_server_and_catalogue=True,persistence=False)
(OUT/'main-session-report.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
