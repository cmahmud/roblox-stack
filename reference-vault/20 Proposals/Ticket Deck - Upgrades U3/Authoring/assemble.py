"""Rebuild U3 from the verified single-receipt baseline + checked U3 source.
Input: immutable local U1, U2 and backups. Output: disposable U3 directory only.
"""
from pathlib import Path
import hashlib,json,zipfile,os
D=Path(__file__).resolve().parent
P=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
sha=lambda b:hashlib.sha256(b).hexdigest()
def verify(name,upcoming,expected):
    folder=P/('Ticket Deck - Upgrades '+name)
    source=folder/('Ticket Deck v4 - Upgrades '+name+'.rbxlx')
    backup=folder/('Backups/Ticket Deck - Before Upgrades '+upcoming+'.rbxlx')
    orig=backup.read_bytes()
    assert not source.samefile(backup) and source.read_bytes()==orig and sha(orig)==expected
    return orig
u2='252da822e1ade3314f5cb3f6969625c9608614952e0434299ed8ca2f3555c0b8'
verify('U2','U3',u2)
orig=verify('U1','U2','9f54b0ae934f9930338178499ffe256ad819c5710dd36c4a4e9df33355f8104b')
i=orig.index(b'<![CDATA[',orig.index(b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'))+9
j=orig.index(b']]>',i)
s=orig[i:j].decode()
assert sha(s.encode())=='41fe51f8f4d5e274e050d5a07878dcf93dc012b3fc3095816358636c8a892f76'
def replace(a,b,n=1):
    global s
    assert s.count(a)==n,(a[:180],s.count(a),n)
    s=s.replace(a,b)
def region(a,b,replacement):
    begin=s.index(a)
    replace(s[begin:s.index(b,begin)],replacement)
model=(D/'UpgradesModel.luau').read_text()
rules=(D/'Stack.luau').read_text()
region('-- U1 local UI fixture.','\nend)()\nlocal UpgradesArt=',model)
replace('upgrade.model=Model.new({\n','upgrade.model=Model.new({\n fmt=compact,\n')
replace('r.now.Text=q.current;r.after.Text=q.next;r.nextMark.Visible=not r.max','''r.now.Text=q.current
            r.after.Text=(item.id=="multi" and q.next==q.current) and "+1 case" or q.next
            r.nextMark.Visible=not r.max''')
replace('local function quote() return pool[itemIndex][3]*quantity end','''local Stack=(function()
'''+rules+'''
end)()
local stackRng=Random.new()
local currentStack
local highestUnit=0
for _,entry in ipairs(pool) do highestUnit=math.max(highestUnit,entry[3]) end
local function stackCount()
    return upgrade.model and upgrade.model:quote("multi").value or 1
end
local function openingQuote()
    local count=stackCount()
    local total,valid=Stack.quote(costs[index],count,balance,highestUnit)
    return total,valid,count
end
local function canOpenStack()
    local _,valid=openingQuote()
    return valid
end
local function quote() return currentStack and currentStack.total or 0 end''')
replace('    local cost=comma(costs[index]).." CASE-BUX"','''    local total,_,count=openingQuote()
    local cost=comma(costs[index]).." CASE-BUX"
    if total and count>1 then
        cost=comma(costs[index]).." × "..compact(count).." = "..compact(total)..(wide and " CASE-BUX" or "")
    end''')
replace('local valid=balance>=costs[index]','''local total,valid,count=openingQuote()
\tsf:SetAttribute("MockNextCost",total)
\tsf:SetAttribute("MockCanAfford",valid)''')
replace('local price=comma(costs[index])','local price=compact(total)')
replace('caption.Text=not valid and ("Need "..comma(costs[index]-balance).." more Case-Bux")','''caption.Text=not total and "Preview amount out of range"
\t\tor not valid and ("Need "..compact(total-balance).." more Case-Bux")''')
replace('or ("Open for "..price.." Case-Bux")','''or ((count>1 and ("Open ×"..compact(count).."  ·  ") or "Open for ")..price.." Case-Bux")''')
replace('amount.Text=amount.Parent==drawer and (compact(balance).." Case-Bux") or ("Mock balance: "..compact(balance))','''if not valid and total and amount.Parent~=drawer then
\t\tamount.Text=compact(total).." cost  ·  "..compact(balance).." available"
\telse
\t\tamount.Text=amount.Parent==drawer and (compact(balance).." Case-Bux") or ("Mock balance: "..compact(balance))
\tend''')
replace('and balance>=costs[index] then start() end','and canOpenStack() then start() end')
replace('local costOK=balance>=costs[index]','local costOK=canOpenStack()')
replace('or balance<costs[index]','or not canOpenStack()',2)
replace('Sample odds only • Scripted draw','Mock odds · One draw per open',2)
region('local function nextSample(chain)','local function instantCue()', '''local function nextSample()
\t-- Capture the selected case, full quote and one immutable stack together.
\t-- Reflow, confirmation, repeat-sale callbacks and the reel never reroll.
\tlocal total,valid,count=openingQuote()
\tif not valid then return false end
\tcurrentStack=Stack.roll(receipt+1,count,pool,odds[index],stackRng)
\treceipt=currentStack.receipt
\titemIndex=currentStack.id
\tquantity=currentStack.count
\tticket[winner]=itemIndex
\tsf:SetAttribute("MockOpeningCost",total)
\tsf:SetAttribute("MockOutcome",pool[itemIndex][1])
\tsf:SetAttribute("MockUnitValue",currentStack.unit)
\tsf:SetAttribute("MockQuantity",quantity)
\tsf:SetAttribute("MockValue",quote())
\tsf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
\tsf:SetAttribute("CaseCompletion",instant and "instant" or "")
\treturn true
end
''')
replace('state="Reward";nextSample(true)','if not nextSample() then return end\n\t\t\t\t\t\tstate="Reward"')
replace('nextSample(true)','if not nextSample() then return end')
replace('nextSample(false)','if not nextSample() then return end',2)
replace('-- One scripted fixture for each tier; no random roll or change to balance.','-- One weighted preview, even at level one. Case quotes never debit the demo wallet.')
replace('local function resetTitle()','''local function rapLine()
\t\tlocal each=compact(currentStack.unit)
\t\tlocal total=compact(currentStack.total)
\t\tif middle<355 then return each.." RAP ea  ·  "..total.." total" end
\t\treturn each.." RAP each  ·  "..total.." RAP total"
\tend
\tlocal function resetTitle()''')
replace("amountLabel.Text=comma(quote())..' mock CASE-BUX'","amountLabel.Text=rapLine()")
replace('kicker.Text="MOCK SALE  ·  BALANCE UNCHANGED"','kicker.Text=rapLine()')
replace('amountLabel.Text="+"..amount.." CASE-BUX"','amountLabel.Text="+"..amount.." CASE-BUX (mock)"')
replace('kicker.Text="MOCK SALE  ·  100% RAP  ·  NO FEE"','kicker.Text=quantity>1 and "MOCK SALE  ·  ENTIRE STACK" or "MOCK SALE  ·  100% RAP  ·  NO FEE"')
replace('action("Quicksell",not sold and saleConfirmEnabled() and "SELL…" or "SELL",','''local saleText=quantity>1 and "SELL ALL" or "SELL"
\t\t\tif not sold and saleConfirmEnabled() then saleText..="…" end
\t\t\taction("Quicksell",saleText,''')
replace('if receipt~=k or stampReceipt==k or itemIndex~=ticket[winner] or quote()~=quoted then return end','''if receipt~=k or stampReceipt==k or itemIndex~=ticket[winner] or quote()~=quoted then return end
\tif not currentStack or currentStack.receipt~=k or currentStack.id~=itemIndex or currentStack.count~=quantity then return end''')
replace('event();showReward(true)','event();showReward(not instant)')
assert ']]>' not in s and 'Scripted draw' not in s
assert s.count('stackRng)')==1
data=s.encode()
out=orig[:i]+data+orig[j:]
assert out[:i]+orig[i:j]+out[i+len(data):]==orig
w=D/'release';w.mkdir(exist_ok=True)
stem='Ticket Deck v4 - Upgrades U3'
place=w/(stem+'.rbxlx')
place.write_bytes(out)
assert place.read_bytes()==out
(w/'CaseClicker.U3.client.luau').write_bytes(data)
archive=w/(stem+'.zip')
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    entry=zipfile.ZipInfo(place.name,(2026,12,16,21,7,32))
    z.writestr(entry,out,compress_type=zipfile.ZIP_DEFLATED,compresslevel=6)
with zipfile.ZipFile(archive) as z:assert z.namelist()==[place.name] and z.read(place.name)==out
r=dict(backup=u2,u1_baseline=sha(orig),place=sha(out),zip=sha(archive.read_bytes()),client=sha(data),changed_xml_sources=1,mock_only=True)
qa=D/'qa';qa.mkdir(exist_ok=True)
for count in (100,):
    anchor=b'    levels.multi = 1 -- initial case; the first Tix upgrade takes this to 2'
    assert data.count(anchor)==1
    injected=('    levels.multi = '+str(count)+' -- detached Studio stress fixture, not for release').encode()
    f=data.replace(anchor,injected)
    assert f.replace(injected,anchor)==data
    path=qa/('U3 QA - x'+str(count)+'.rbxlx')
    path.write_bytes(orig[:i]+f+orig[j:])
    r['qa_x'+str(count)]=sha(path.read_bytes())
(w/'assembly.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps(r,indent=2))

