from pathlib import Path
import json,hashlib,zipfile
D=Path(__file__).resolve().parent
P=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
src=P/'Ticket Deck - Rebirth R1/Ticket Deck v4 - Rebirth R1.rbxlx'
bak=P/'Ticket Deck - Cases Quantity/Backups/Ticket Deck - Before Cases Quantity.rbxlx'
sha=lambda blob:hashlib.sha256(blob).hexdigest()
base=bak.read_bytes()
assert not src.samefile(bak) and base==src.read_bytes()
assert sha(base)=='266623ac91a6898dcca15e6a2dceaefb444bf79ec6620a04548b0e3c89f9cb5c'
i=base.index(b'<![CDATA[',base.index(b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'))+9
j=base.index(b']]>',i)
s=base[i:j].decode()
assert sha(s.encode())=='d1635c751de44e93aed06e422c7c5a8e5968083258ed36ad6996fc3c99013e31'
def rep(a,b,n=1):
 global s
 assert s.count(a)==n,(a[:90],s.count(a),n)
 s=s.replace(a,b)
def after(a,b):rep(a,a+b)
def region(a,b,value):
 at=s.index(a);rep(s[at:s.index(b,at)],value)
rep('-- Industrial Register: local review only. No server calls, purchases, balance mutations, or saved items.',
    '-- Industrial Register: local mock wallet only. No server calls, purchases or saved items.')
region('-- Safety boundary for exact Luau integers', 'function Stack.roll', '')
region('local function openingQuote()', 'local function quote()',
'''local Qty=(function()
'''+(D/'QuantityModel.luau').read_text()+'''
end)()
local quantityDraft,refreshQuantity
local function openingQuote(count)
    return Qty.quote(costs[index],stackCount(),balance,highestUnit,count)
end
local function setCaseBux(value)
    balance=value
    sf:SetAttribute("Balance",value)
    tween(vv,{Value=value},(instant or value>=1e12) and 0 or .16)
end
''')
rep('local start,renderStage,close,award,showReward','local start,renderStage,close,award,showReward,openQuantity')
rep('local renderSelection\n','local renderSelection,renderQuantity\n')
after('\tlocal opening=state~="Select"\n','''\tif state=="Quantity" then
\t\tlocal top=math.max(6,surface.walletBottom or 0)
\t\tlocal bottom=safeEnd
\t\tif bottom-top<204 and phone then bottom=h-5;top=5 end
\t\tif bottom-top<204 then top=5 end
\t\tlocal pw=math.floor(math.min(w-2*mx,376*f))
\t\tlocal ph=math.floor(math.min(bottom-top,math.max(204,206*f)))
\t\tlocal y=math.floor(math.clamp(h*.44-ph*.5,top,bottom-ph))
\t\treturn math.floor((w-pw)*.5),y,pw,ph,phone
\tend
''')
rep('panel:ClearAllChildren();applyFrame=nil','panel:ClearAllChildren();applyFrame=nil;refreshQuantity=nil')
rep('if state=="Select" then renderSelection(w,h) else renderStage(w,h) end',
'''if state=="Select" then renderSelection(w,h)
	elseif state=="Quantity" then renderQuantity(w,h)
	else renderStage(w,h) end''')
rep('''    local total,_,count=openingQuote()
    local cost=comma(costs[index]).." CASE-BUX"
    if total and count>1 then
        cost=comma(costs[index]).." × "..compact(count).." = "..compact(total)..(wide and " CASE-BUX" or "")
    end''','''    local cost=comma(costs[index]).." CASE-BUX EACH"''')
rep('''		if active("Select") and index==i then
			local authored=caseGeometry''','''		if (active("Select") or active("Quantity")) and index==i then
			local authored=caseGeometry''')
region('local function syncDecision()', 'sf:GetAttributeChangedSignal("Balance"):Connect(syncDecision)', '''local function syncDecision()
	if active("Quantity") then if refreshQuantity then refreshQuantity() end;return end
	if not active("Select") then return end
	local drawer=panel:FindFirstChild("SelectedCase")
	if not drawer then return end
	local open=drawer:FindFirstChild("PreviewOpen")
	local amount=drawer:FindFirstChild("MockBalance",true)
	if not open or not amount then return end
	local q=openingQuote(1)
	sf:SetAttribute("MockNextCost",q.cost)
	sf:SetAttribute("MockCanAfford",q.accepted)
	local caption=open:FindFirstChild("Caption")
	caption.Text="Choose quantity  ·  "..compact(costs[index]).." each"
	amount.Text=amount.Parent==drawer and (compact(balance).." Case-Bux") or ("Mock balance: "..compact(balance))
end
''')
rep('edge(open,"Light",sheet,0,0,aw,2,.43)','open.BackgroundColor3=green\n    edge(open,"Light",sheet,0,0,aw,2,.43)')
rep('if active("Select") and open.Active and (instant or not awaitingModel(index)) and canOpenStack() then start() end',
'if active("Select") and open:IsDescendantOf(panel) then openQuantity("Select",1,0) end')
rep('Mock · no charge','Mock wallet')
rep('phaseLabel.Text="Preview only  ·  No charge"','phaseLabel.Text="Local preview  ·  Mock wallet"')
p="""local function positionQuantity()
    local d=quantityDraft
    if not active("Quantity") or not d or not d.homeY then return end
    local x=math.max(0,math.floor((root.AbsoluteSize.X-panel.Size.X.Offset)*.5))
    local y=d.homeY
    if d.focused and UIS.OnScreenKeyboardVisible then
        local kb=UIS.OnScreenKeyboardPosition.Y-root.AbsolutePosition.Y
        if kb>0 then y=math.max(4,math.min(y,kb-panel.Size.Y.Offset-5)) end
    end
    panel.Position=UDim2.fromOffset(x,y)
end
for _,property in ipairs({"OnScreenKeyboardPosition","OnScreenKeyboardVisible"}) do
    UIS:GetPropertyChangedSignal(property):Connect(positionQuantity)
end
"""+(D/'QuantityPicker.luau').read_text()
rep('-- One unbroken path: actuate actual hardware, open lid, feed the ribbon, settle the winner.',p+'\n-- One unbroken path: actuate actual hardware, open lid, feed the ribbon, settle the winner.')
region('local function nextSample()', 'local function instantCue()', '''local function nextSample(requested,from)
	-- Re-quote at the action, never trust stale TextBox or prior-wallet state.
	local q=openingQuote(requested)
	local remaining=Qty.debit(q)
	if remaining==nil or receipt>=MAX then return false end
	local sample=Stack.roll(receipt+1,q.count,pool,odds[index],stackRng)
	currentStack=sample;receipt=sample.receipt;itemIndex=sample.id;quantity=sample.count
	ticket[winner]=itemIndex
	setCaseBux(remaining)
	sf:SetAttribute("MockReopenFrom",from or 0)
	sf:SetAttribute("MockOpeningCost",q.cost)
	sf:SetAttribute("MockOutcome",pool[itemIndex][1])
	sf:SetAttribute("MockUnitValue",currentStack.unit)
	sf:SetAttribute("MockQuantity",quantity)
	sf:SetAttribute("MockValue",quote())
	sf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
	sf:SetAttribute("CaseCompletion",instant and "instant" or "")
	return true
end
''')
region('\tlocal function rapLine()', '\tlocal function resetTitle()', '''\tlocal function rapLine()
		return compact(currentStack.total).." RAP"
	end
''')
after('local winner=19\n','local saleErrorReceipt\n')
rep('kicker.Text="YOU UNBOXED.."','kicker.Text=saleErrorReceipt==receipt and "Sale exceeds wallet limit" or "YOU UNBOXED.."')
rep('''			local costOK=canOpenStack()
''','')
region('\t\t\tlocal repeatLabel=if not costOK','\t\t\taction("Quicksell",saleText', '''			local repeatLabel=againW<81 and "OPEN\\nAGAIN" or "OPEN AGAIN"
			action("OpenAgain",repeatLabel,inset,againW,C("7EBEFF"),onColor,function()
				local back=sold and "Sold" or "Reward"
				if not valid(back) or (not instant and awaitingModel(index)) then return end
				local count=currentStack.count
				if not openingQuote(count).accepted then openQuantity(back,count,k);return end
				if not instant then start(count,k);return end
				if not nextSample(count,k) then openQuantity(back,count,k);return end
				if sold then
					-- Same housing; only the old stamp and spent controls retire.
					audio:Stop()
					local stamp=panel:FindFirstChild("SoldStamp")
					if stamp then stamp:Destroy() end
					state="Reward";showReward(false);event();instantCue()
					return
				end
				-- Keep the viewport, title, input focus and all four buttons mounted.
				resultVersion+=1
				k,token=receipt,resultVersion
				entry=pool[itemIndex];value=quote();amount=comma(value)
				swapPrize();resetTitle();event();instantCue()
			end,keySize)
			local saleText="SELL"
''')
rep('''	-- One local acknowledgment per presentation. There is no wallet, inventory,
	-- server or purchase operation. Never use animation completion as a second grant.''',
'''	-- One local acknowledgment per presentation. Local wallet preview only;
	-- no grants, inventory transfer, purchases or server operation.''')
after('''	if not currentStack or currentStack.receipt~=k or currentStack.id~=itemIndex or currentStack.count~=quantity then return end
''','''	if sale then
		local credit=Qty.credit(balance,quoted)
		if not credit then
			saleErrorReceipt=k;state="Reward";event();showReward()
			return
		end
		saleErrorReceipt=nil
		stampReceipt=k
		setCaseBux(credit)
	end
''')
region('start=function()', '\tlocal id=receipt\n', '''start=function(count,from)
	local picked=active("Quantity") and quantityDraft
	local repeating=(active("Sold") or active("Reward")) and from==receipt
	if not picked and not repeating then return end
	if picked and (picked.tier~=index or picked.from~=(from or 0)) then return end
	if not instant and awaitingModel(index) then prepareWithoutView(index);return end
	if not openingQuote(count).accepted then
		if picked and refreshQuantity then refreshQuantity()
		elseif repeating then openQuantity(state,count,from) end
		return
	end
	halt()
	if not nextSample(count,from) then return end
	quantityDraft=nil;refreshQuantity=nil;oddsOpen=false
	if instant then
		state="Reward";rebuild();instantCue()
		return
	end
	state="Opening";rebuild()
''')
rep('''surface.back=function()
	if state=="Confirm"''','''surface.back=function()
	if state=="Quantity" then closeQuantity(quantityDraft)
	elseif state=="Confirm"''')
rep('''surface.hide=function()
	halt();state="Closed";''','''surface.hide=function()
	quantityDraft=nil;refreshQuantity=nil
	halt();state="Closed";''')
rep('description="One roll. One copy per level."','description="Higher level raises your opening limit."')
after('local function mountRebirth(cx)\n','    local function newTix(q) return cx.exactValue(q.projectedWhole,q.projectedFraction) end\n')
rep('"+"..cx.short(reward.earnedWhole).." Tix"','"+"..newTix(reward).." Tix earned"')
rep('"Rebirth complete  ·  Locked items kept"','"+"..cx.short(reward.earnedWhole).." whole Tix available now"')
rep('"Rebirth for +"..cx.short(q.earnedWhole).." Tix?"','"Rebirth for +"..newTix(q).." Tix?"')
rep('"PROJECTED TIX"','"NEW WHOLE TIX"')
after('    wholeTix=function() return tickets end,count=function() return rebirth.count end,\n','    exactValue=rebirth.arith.exactTix,\n')
rep("surface.reflow=function()\n\tlocal k=tostring(root.AbsoluteSize)", "surface.reflow=function(force)\n\tlocal k=tostring(root.AbsoluteSize)")
rep("if k~=lastArea then lastArea=k;rebuild() end", """if force or k~=lastArea then
		lastArea=k
		if active("Quantity") and quantityDraft and quantityDraft.focused then
			quantityDraft.reflowLater=true
			positionQuantity()
			if refreshQuantity then refreshQuantity() end
		else rebuild() end
	end""")
after('sf:GetAttributeChangedSignal("CaseModelSource"):Connect(syncDecision)\n','sf:GetAttributeChangedSignal("CaseMeshStage"):Connect(syncDecision)\n')
assert 'canOpenStack()' not in s and ']]>' not in s and 'QA_CaseQuantityLevel' not in s
asset=s.encode()
place=base[:i]+asset+base[j:]
assert place[:i]+base[i:j]+place[i+len(asset):]==base
out=D/'release';out.mkdir(exist_ok=True)
name='Ticket Deck v4 - Cases Quantity'
rbxl=out/(name+'.rbxlx');rbxl.write_bytes(place)
(out/'CaseClicker.CasesQuantity.client.luau').write_bytes(asset)
archive=out/(name+'.zip')
with zipfile.ZipFile(archive,'w') as z:
 info=zipfile.ZipInfo(rbxl.name,(2026,12,17,15,18,0))
 z.writestr(info,place,compress_type=zipfile.ZIP_DEFLATED,compresslevel=6)
with zipfile.ZipFile(archive) as z:assert z.namelist()==[rbxl.name] and z.read(rbxl.name)==place
setting='sf:SetAttribute("RebirthMockOnly",true)\n'
assert s.count(setting)==1
extra=(D/'CasesQuantityQA.luau').read_text()
q=s.replace(setting,setting+extra)
assert q.replace(extra,'')==s
qa=D/'qa';qa.mkdir(exist_ok=True)
qaBlob=base[:i]+q.encode()+base[j:]
(qa/'Cases Quantity - QA.rbxlx').write_bytes(qaBlob)
proof=dict(backup=sha(base),place=sha(place),zip=sha(archive.read_bytes()),client=sha(asset),qa=sha(qaBlob),unchanged_xml_outside_client=sha(base[:i]+base[j:]),mock_only=True)
(out/'assembly.json').write_text(json.dumps(proof,indent=2)+'\n')
print(json.dumps(proof,indent=2))
