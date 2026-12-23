from pathlib import Path
import hashlib,json,zipfile
D=Path(__file__).resolve().parent
P=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
source=P/'Ticket Deck - Upgrades U3/Ticket Deck v4 - Upgrades U3.rbxlx'
backup=P/'Ticket Deck - Rebirth R1/Backups/Ticket Deck - Before Rebirth R1.rbxlx'
sha=lambda b: hashlib.sha256(b).hexdigest()
orig=backup.read_bytes()
assert not source.samefile(backup) and source.read_bytes()==orig
assert sha(orig)=='e245a8e907613820cd80413ff272f46070b6f56f4af3cc65045611423b2c4220'
i=orig.index(b'<![CDATA[',orig.index(b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'))+9
j=orig.index(b']]>',i)
s=orig[i:j].decode()
assert sha(s.encode())=='2efe5ac153d24f29c64ec468a3f39203b698317f738df90b8a53c243b279915e'
def rep(a,b,n=1):
 global s
 assert s.count(a)==n,(a[:100],s.count(a),n)
 s=s.replace(a,b)
def after(a,b,n=1): rep(a,a+b,n)
io=(D/'RebirthModel.luau').read_text()
after('local upgrade={active=false,narrow=false,walletBottom=0}\n', '''local rebirth={active=false,narrow=false,walletBottom=0,count=0,fraction=0}
rebirth.arith=(function()
'''+io+'''
end)()
''')
after('local comma=compact\n','''local function setWholeTix(value)
    tickets=value
    tval.Text=compact(value)
    sf:SetAttribute("Tix",value)
    sf:SetAttribute("RebirthTixRemainder",rebirth.fraction)
    sf:SetAttribute("RebirthExactTix",rebirth.arith.exactTix(value,rebirth.fraction))
    if rebirth.refreshExact then rebirth.refreshExact() end
end
''')
rep('shopSurface.active or upgrade.active then credit.Visible=false end','shopSurface.active or upgrade.active or rebirth.active then credit.Visible=false end')
for which in ['before','selected']:
 a=f'{which}==5 and shopSurface or {which}==8 and upgrade'
 rep(a,a.replace(f'{which}==8',f'{which}==7 and rebirth or {which}==8'))
rep('shopSurface.active and shopSurface or upgrade.active and upgrade','shopSurface.active and shopSurface or rebirth.active and rebirth or upgrade.active and upgrade',2)
after('box(tval,stubX+inset+1,stubY,tixW-stubSize-2*inset-2,th)\n','''\tif rebirth.tixHit then box(rebirth.tixHit,stubX,stubY,tixW,th) end
''')
after('upgrade.walletBottom=surface.walletBottom\n','\trebirth.walletBottom=surface.walletBottom\n')
after('if shopSurface.reflowLuck then shopSurface.reflowLuck() end\n','\tif rebirth.refreshExact then rebirth.refreshExact() end\n')
rep('tickets=math.floor(t);sf:SetAttribute("Tix",tickets);tval.Text=compact(tickets)','setWholeTix(math.floor(t))')
rep('''   tickets=v
   tval.Text=compact(v)
   sf:SetAttribute("Tix",v)''','''   setWholeTix(v)''')
rep('''return InventoryModel

end)()''','''-- Rebirth uses this same row table, including the player's existing locks
-- and equip previews. Exact math handles the aggregate, even at a carry.
function InventoryModel:rebirthSnapshot()
    local rap,unlockedStacks,lockedStacks,lockedEquipped=0,0,0,0
    local arithmetic=rebirth.arith
    for _,row in pairs(self.rows) do
        if row.locked then
            lockedStacks+=1
            if row.equipped then lockedEquipped+=1 end
        else
            local stack=arithmetic.checkedProduct(row.quantity,row.value)
            rap=stack and arithmetic.checkedSum(rap,stack)
            if rap==nil then return nil end
            unlockedStacks+=1
        end
    end
    return table.freeze({rap=rap,version=self._version,unlockedStacks=unlockedStacks,
        lockedStacks=lockedStacks,lockedEquipped=lockedEquipped})
end

function InventoryModel:rebirthReset(expected)
    -- Verify current inventory against the receipt. Keep each actual locked
    -- row intact: not a regrant, recreation, unequip or different RAP value.
    if not expected or self._version~=expected.version then return false end
    local seen=self:rebirthSnapshot()
    if not seen or seen.rap~=expected.rap or seen.unlockedStacks~=expected.unlockedStacks
        or seen.lockedStacks~=expected.lockedStacks or seen.lockedEquipped~=expected.lockedEquipped then return false end
    for id,row in pairs(self.rows) do
        if not row.locked then self.rows[id]=nil end
    end
    self.selected=nil;table.clear(self.picked);table.clear(self._quotes)
    self._version+=1
    return true
end

return InventoryModel

end)()''')
after('''\tinv.show=function()
''','''\t\t-- Reuse the reborn row table; InventoryStress remains a Studio-only fixture.
''')
after('''\treport("Ready")
end
installInventory()
''','''\n''')
rep('''\treport("Ready")
end
installInventory()''','''\tinv.rebirthData=function() return data end
\tinv.rebirthChanged=function() report("Rebirth") end
\treport("Ready")
end
installInventory()''')
rep('''return table.freeze(Model)

end)()
local UpgradesArt''','''function Model:resetStandard()
    for _,item in ipairs(catalog) do
        if not item.permanent then self.levels[item.id]=0 end
    end
end

return table.freeze(Model)

end)()
local UpgradesArt''')
rep('Future rebirth details will appear here. This preview never resets anything.','Local Rebirth preview.')
view=(D/'RebirthView.luau').read_text()
sound=(D/'RebirthAudio.luau').read_text()
art=(D/'RebirthTixArt.luau').read_text()
wiring=(D/'RebirthWiring.luau').read_text()
wiring=wiring.replace('__REBIRTH_TIX_ART__',art).replace('__REBIRTH_AUDIO__',sound).replace('__REBIRTH_VIEW__',view)
rep('''\nlayout()
sf:SetAttribute("Ready",true)
''','''\n'''+wiring+'''
layout()
sf:SetAttribute("Ready",true)
''')
rep('''setWholeTix(tickets)
sf:SetAttribute("RebirthCount",0)
''','''local refreshQueued=false
for _,attr in ipairs({"Balance","Tix","InventoryRAP"}) do
    sf:GetAttributeChangedSignal(attr):Connect(function()
        if not rebirth.active or refreshQueued then return end
        refreshQueued=true
        task.defer(function()
            refreshQueued=false
            rebirth.refresh()
        end)
    end)
end
setWholeTix(tickets)
sf:SetAttribute("RebirthCount",0)
''')
data=s.replace('__REBIRTH_QA__','').encode()
assert ']]>' not in data.decode() and 'QA_RebirthScenario' not in data.decode()
place=orig[:i]+data+orig[j:]
assert place[:i]+orig[i:j]+place[i+len(data):]==orig
release=D/'release';release.mkdir(exist_ok=True)
stem='Ticket Deck v4 - Rebirth R1'
path=release/(stem+'.rbxlx');path.write_bytes(place)
(release/'CaseClicker.RebirthR1.client.luau').write_bytes(data)
archive=release/(stem+'.zip')
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 entry=zipfile.ZipInfo(path.name,(2026,12,17,14,41,0))
 z.writestr(entry,place,compress_type=zipfile.ZIP_DEFLATED,compresslevel=6)
with zipfile.ZipFile(archive) as z: assert z.namelist()==[path.name] and z.read(path.name)==place
qa=D/'qa';qa.mkdir(exist_ok=True)
fixture=(D/'RebirthQA.luau').read_text()
qa_script=s.replace('__REBIRTH_QA__',fixture).encode()
assert qa_script.count(b'QA_RebirthScenario')==3 and qa_script.replace(fixture.encode(),b'')==data
qa_path=qa/'Rebirth R1 - QA.rbxlx'
qa_place=orig[:i]+qa_script+orig[j:]
qa_path.write_bytes(qa_place)
proof={
 "u3_verified_backup":sha(orig),"released_place":sha(place),"zip":sha(archive.read_bytes()),"script":sha(data),
 "qa_only":sha(qa_place),"unchanged_xml_outside_one_client":sha(orig[:i]+orig[j:]),
 "requires_no_uploads":True,"mock_only":True,"qa_controls_in_release":False,
}
(release/'assembly.json').write_text(json.dumps(proof,indent=2)+'\n')
print(json.dumps(proof,indent=2))
