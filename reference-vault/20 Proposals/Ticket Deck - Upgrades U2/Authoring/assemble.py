from pathlib import Path
import hashlib,json,zipfile
D=Path('/tmp/caseclicker-u2')
h=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Upgrades U1'
original=h/'Ticket Deck v4 - Upgrades U1.rbxlx'
backup=h/'Backups/Ticket Deck - Before Upgrades U2.rbxlx'
sha=lambda b:hashlib.sha256(b).hexdigest()
orig=backup.read_bytes()
assert orig==original.read_bytes() and sha(orig)=='9f54b0ae934f9930338178499ffe256ad819c5710dd36c4a4e9df33355f8104b'
i=orig.index(b'<![CDATA[',orig.index(b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'))+9
j=orig.index(b']]>',i)
s=orig[i:j].decode()
assert sha(s.encode())=='41fe51f8f4d5e274e050d5a07878dcf93dc012b3fc3095816358636c8a892f76'
def replace(a,b,n=1):
 global s
 assert s.count(a)==n,(a[:180],s.count(a),n)
 s=s.replace(a,b)
def after(anchor,extra):
 replace(anchor,anchor+extra)
model=Path('/tmp/cc-u2-rules/Batch.luau').read_text()
view=Path('/tmp/cc-u2-view/BatchView.luau').read_text()
ctl=(D/'BatchController.luau').read_text().replace('__VIEW__',view)
after('local quantity=1\n','''local Batch=(function()
'''+model+'''
end)()
local batchRng=Random.new()
local batch,batchOffer,batchFeedback
local batchSelection,batchKept=1,false
local function batchCount()
    return upgrade.model and upgrade.model:quote("multi").value or 1
end
local function canBuyBatch()
    return batchCount()<=math.floor(balance/costs[index])
end
''')
before='''\titemIndex=chain and (itemIndex%#pool+1) or index
\tquantity=upgrade.model and upgrade.model:quote("multi").value or 1
\tticket[winner]=itemIndex'''
replace(before,'''\tquantity=batchCount()
    batch,batchOffer,batchFeedback=nil,nil,nil
    batchSelection,batchKept=1,false
    if quantity>1 then
        batch=Batch.roll(receipt,quantity,pool,odds[index],batchRng)
        itemIndex=batch.groups[1].id
    else
        itemIndex=chain and (itemIndex%#pool+1) or index
    end
    sf:SetAttribute("MockBatchGroups",batch and #batch.groups or 0)
    sf:SetAttribute("MockBatchSold",0)
    sf:SetAttribute("MockBatchSelected",batch and 1 or 0)
\tticket[winner]=itemIndex''')
replace('sf:SetAttribute("MockValue",quote())','sf:SetAttribute("MockValue",batch and batch.total or quote())')
replace('local valid=balance>=costs[index]','local valid=canBuyBatch()')
replace('local price=comma(costs[index])','local price=compact(costs[index]*batchCount())')
replace('comma(costs[index]-balance)','compact(costs[index]*batchCount()-balance)')
replace('("Open for "..price.." Case-Bux")','((batchCount()>1 and ("Open ×"..compact(batchCount()).."  •  ") or "Open for ")..price.." Case-Bux")')
replace('and balance>=costs[index] then start() end','and canBuyBatch() then start() end')
replace('not active("Select") or balance<costs[index]','not active("Select") or not canBuyBatch()')
replace('renderStage=function(w,h)\n',ctl+'\nrenderStage=function(w,h)\n\tif batch and active("Reward") then refreshBatch(w,h);return end\n')
replace('applyFrame=nil;event();showReward()','applyFrame=nil;event();if batch then rebuild() else showReward() end')
replace('if state=="Confirm" then state="Reward";event();showReward()','if batchOffer and batch and state=="Reward" then batchOffer=nil;rebuild()\n\telseif state=="Confirm" then state="Reward";event();showReward()')
replace('halt();state="Closed";oddsOpen=false;showArt=false;surface.active=false;', 'halt();batch=nil;batchOffer=nil;state="Closed";oddsOpen=false;showArt=false;surface.active=false;')
replace('kicker.Text="YOU UNBOXED.."','kicker.Text=batch and ("FIRST REVEAL  •  ×"..compact(quantity)) or "YOU UNBOXED.."')
replace('itemName.Text=entry[1].." (×"..compact(quantity)..")"','itemName.Text=batch and entry[1] or entry[1].." (×"..compact(quantity)..")"')
replace("amountLabel.Text=comma(quote())..' mock CASE-BUX'","amountLabel.Text=comma(batch and entry[3] or quote())..' mock CASE-BUX'")
replace('renderStage=function(w,h)\n\tif batch and active("Reward") then refreshBatch(w,h);return end\n\tpanel.BackgroundColor3=night;panel.BackgroundTransparency=1','renderStage=function(w,h)\n\tpanel.BackgroundColor3=night;panel.BackgroundTransparency=1\n\tif batch and active("Reward") then refreshBatch(w,h);return end')
replace('local title=oddsOpen and (names[index].." odds") or "CASES"','local title=oddsOpen and (names[index].." odds") or "CASES"\n    local oddsCaption=batchCount()>1 and "Sample odds • Per case" or "Sample odds only • Scripted draw"')
replace('readout(panel,"Disclaimer","Sample odds only • Scripted draw",','readout(panel,"Disclaimer",oddsCaption,',2)
replace('-- One scripted fixture for each tier; no random roll or change to balance.','-- One opening presentation; independent batch rolls never change the mock wallet.')
assert ']]>' not in s
data=s.encode()
out=orig[:i]+data+orig[j:]
assert out[:i]+orig[i:j]+out[i+len(data):]==orig
w=D/'verified';w.mkdir(exist_ok=True)
stem='Ticket Deck v4 - Upgrades U2'
place=w/(stem+'.rbxlx');place.write_bytes(out)
(w/'CaseClicker.U2.client.luau').write_bytes(data)
with zipfile.ZipFile(w/(stem+'.zip'),'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:z.write(place,place.name)
with zipfile.ZipFile(w/(stem+'.zip')) as z:assert z.read(place.name)==out
r=dict(backup=sha(orig),place=sha(out),zip=sha((w/(stem+'.zip')).read_bytes()),client=sha(data),changed_xml_sources=1,mock_only=True)
(w/'assembly.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps(r,indent=2))

# Detached Studio stress fixtures; never distributed as the U2 build.
qa=D/'qa';qa.mkdir(exist_ok=True)
for count in (30,120):
 anchor=b'    return setmetatable({io=io, levels=levels}, Model)'
 assert data.count(anchor)==1
 f=data.replace(anchor,('    levels.multi='+str(count-1)+' -- Studio-only test copy\n').encode()+anchor)
 (qa/('U2 QA - x'+str(count)+'.rbxlx')).write_bytes(orig[:i]+f+orig[j:])
