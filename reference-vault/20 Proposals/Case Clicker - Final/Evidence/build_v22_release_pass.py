#!/usr/bin/env python3
"""Deterministic, offline v2.1.6 to v2.2 CDATA/property patch. Emits staged artifacts only."""
import argparse, difflib, hashlib, json, re, sys, zlib
from pathlib import Path
import xml.etree.ElementTree as ET
ROOT=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final'
sys.path.insert(0,str(ROOT/'Evidence'))
import build_rc5_v21 as base
EXPECTED='72479c2b7e5fc7a09d6cd984b448b9774eb61f6b40723f31487889dbd8413b59'

def qa_steps():
    #!/usr/bin/env python3
    """Exact, composable v2.1.6 -> v2.2 QA tool removals."""
    
    def one(s, old, new="", label=None):
        n = s.count(old)
        assert n == 1, f"{label or old[:80]}: expected 1 match, got {n}"
        return s.replace(old, new, 1)
    
    
    def cut(s, first, next_):
        assert s.count(first) == 1 and s.count(next_) == 1, (first, next_)
        i = s.index(first)
        j = s.index(next_, i + len(first))
        return s[:i] + s[j:]
    
    
    def patch_bootstrap(s):
        s = one(s, 'local okSS, ServerStorage = pcall(function() return game:GetService("ServerStorage") end)\n')
        s = one(s, '\tserverStorage = (okSS and ServerStorage) or nil,\n\tisStudio = isStudio,\n\tonChange = pushEntitlements,',
                '\tonChange = pushEntitlements,')
        s = cut(s, '-- [QA-HOOK — REMOVE IN RELEASE PASS] Studio-only live override watcher.\n',
                'for _, player in ipairs(Players:GetPlayers()) do\n\ttask.spawn(onPlayerAdded, player)')
        s = one(s, 'router:handle(uid, name, payload, nil, { player = player })',
                   'router:handle(uid, name, payload, { player = player })')
        return s
    
    
    def patch_entitlements(s):
        s = cut(s, '--\n-- [QA-HOOK — REMOVE IN RELEASE PASS]\n', 'local EntitlementService = {}')
        s = one(s, 'EntitlementService.QA_OVERRIDE_ATTR = "CC_QA_PassOverrides"\n')
        s = cut(s, 'local function parseOverrideString(raw)\n', 'function EntitlementService.new(deps)\n')
        s = cut(s, '\tlocal isStudio = false\n', '\treturn setmetatable({\n')
        for exact in ('\t\t_serverStorage = d.serverStorage,\n',
                      '\t\t_isStudio = isStudio,\n',
                      '\t\t_overrides = d.overrides or {},\n',
                      '\t\t_studioOverrides = {},\n'):
            s = one(s, exact)
        s = cut(s, 'function EntitlementService:_getStudioOverrideMap(userId)\n',
                'function EntitlementService:_lookupOne(userId, key, force)\n')
        s = one(s, '\tself._studioOverrides[userId] = nil\n')
        s = cut(s, '\t-- Legacy headless test override table support (only used when explicitly injected).\n',
                '\tlocal cache = self._cache[userId]\n\tif cache and cache[key] ~= nil then')
        return s
    
    
    def patch_economy(s):
        s = one(s, 'openCase(profile, caseId, qty, overrideRng, requestId)',
                   'openCase(profile, caseId, qty, requestId)')
        s = one(s, 'local rng = overrideRng or self._rng', 'local rng = self._rng')
        s = one(s, 'openAgain(profile, overrideRng, requestId)', 'openAgain(profile, requestId)')
        s = one(s, 'self:openCase(profile, profile.lastReceipt.caseId, profile.lastReceipt.qty, overrideRng, requestId)',
                   'self:openCase(profile, profile.lastReceipt.caseId, profile.lastReceipt.qty, requestId)')
        return s
    
    
    def patch_router(s):
        s = one(s, 'handle(userId, endpoint, payload, overrideRng, ctx)', 'handle(userId, endpoint, payload, ctx)')
        s = one(s, 'openCase(profile, payload.caseId, payload.qty, overrideRng, payload.requestId)',
                   'openCase(profile, payload.caseId, payload.qty, payload.requestId)')
        s = one(s, 'openAgain(profile, overrideRng, payload.requestId)', 'openAgain(profile, payload.requestId)')
        return s
    
    
    def patch_ticket_deck(s):
        s = cut(s, 'local function q3UpgradeLogPayload(id, qBefore, qAfter, currency)\n',
                '-- RC2b: hidden odds — rarity weighting/rolling lives exclusively on the server.')
        s = cut(s, 'local function q3NewOpenTracker()\n', 'local q3State = q3NewState()')
        s = cut(s, 'local q3OpenTracker = q3NewOpenTracker()\n', 'local function q3GetClickRank()')
        assert s.count('q3CloseActiveOpen(') == 6
        s = ''.join(line for line in s.splitlines(keepends=True) if 'q3CloseActiveOpen(' not in line)
        for line in [
            '\t\tq3Log("blocked_reopen",{caseIndex=index,quantity=requested,remainingSeconds=math.max(0,q3OpenLockEnd-os.clock()),reason="spin_lock"})\n',
            '\t\tq3Log("blocked_reopen",{caseIndex=index,quantity=count,remainingSeconds=math.max(0,q3OpenLockEnd-os.clock()),reason="spin_lock"})\n',
            '\t\tif q3Check.reason=="shortfall" then\n\t\t\tq3Log("cash_stall",{caseIndex=index,quantity=count,cost=q3Check.cost,balance=balance,shortfall=q3Check.shortfall})\n\t\tend\n',
            '        local qBefore=model:quote(id)\n',
            '            q3Log("upgrade",q3UpgradeLogPayload(id,qBefore,q,r.item.currency))\n',
        ]:
            s = one(s, line)
        s = cut(s, '\tlocal q3OpenQty=quantity\n', '\tquantityDraft=nil;refreshQuantity=nil;oddsOpen=false\n\tif instant then')
        s = one(s, '\tq3OpenLockEnd=os.clock()+q3OpenDur\n',
                   '\tq3OpenLockEnd=os.clock()+OpeningMotion.Duration(index,reduced(),openingDuration)\n')
        check = ' or (RS:IsStudio() and sf:GetAttribute("InventoryBenchFxOff")==true)'
        assert s.count(check) == 2
        s = s.replace(check, '')
        s = cut(s, '\t\tlocal studio=RS:IsStudio()\n\t\tlocal live=studio and sf:GetAttribute("InventoryLiveArt")==true\n',
                '\t\tlocal atlas,texture,attempted,mode\n')
        for old, new in [
            ('if not attempted and not live and not hidden then', 'if not attempted then'),
            ('mode=hidden and "hidden" or live and "live" or texture and "cached" or "fallback"', 'mode=texture and "cached" or "fallback"'),
            ('not t.button and "live" or mode=="hidden" and "hidden" or (t.inspect or a and a.role) and "live" or mode',
             'not t.button and "live" or (t.inspect or a and a.role) and "live" or mode'),
            ('\t\t\t\tt.preview.Visible=kind~="hidden"\n', '\t\t\t\tt.preview.Visible=true\n'),
            ('if kind=="cached" or kind=="hidden" then discardLive(t) end', 'if kind=="cached" then discardLive(t) end'),
            ('\t\t\tif kind=="hidden" then return end\n', ''),
        ]:
            s = one(s, old, new)
        s = cut(s, '\t\tif studio then\n\t\t\tlocal function repaint()\n\t\t\t\tlive=sf:GetAttribute("InventoryLiveArt")==true\n',
                '\t\treturn draw\n\tend)()\n\t-- Cache native label measurements per gallery size.')
        return s
    
    
    
    def patch_catalogue(s):
        for old in [
            'local Replicated=game:GetService("ReplicatedStorage")\n',
            'local assetsAllowed={[10476359]=8,[11884330]=42} -- Match the unchanged C1 local equip contract.\n',
            'local armed=nil\n',
            'local wear=nil\n',
            'local remoteConn=nil\n',
            'local remote=nil\n',
            'player.CharacterAdded:Connect(function()armed=nil;if opened then status="";draw() end end)\n',
        ]:
            s = one(s, old)
        s = cut(s, 'local wearMessages={\n', 'local function change(to)\n')
        assert s.count(';armed=nil') == 3
        s = s.replace(';armed=nil', '')
        s = one(s, ' local access=canWear(r) and "Try on" or "Catalogue only"\n'
                   ' local accessLabel=label(btn,"GameAccess",access,8,h-19,w-16,16,11,canWear(r) and C("86DDB0") or faded)\n',
                   ' local accessLabel=label(btn,"GameAccess","Catalogue only",8,h-19,w-16,16,11,faded)\n')
        s = one(s, 'dimLabel(results,"DetailGameAccess",canWear(r) and "Try on preview · verification required" or "Catalogue only",',
                   'dimLabel(results,"DetailGameAccess","Catalogue only",')
        s = cut(s, '  local playerChar=player.Character\n  local added=playerChar and canWear(r)',
                   '  elseif review==r and rigid[r.nativeType] then\n')
        s = one(s, '  elseif review==r and rigid[r.nativeType] then\n',
                   '  if review==r and rigid[r.nativeType] then\n')
        return s
    
    
    def patch_catalogue_wear(s):
        assert 'remote.Name="CCCatalogueOwnedWearA6"' in s and 'game.PlaceId~=0 then return end' in s
        return '-- Retired Studio-only catalogue try-on tool.\n'
    
    
    PATCHES = {
        "ServerScriptService/Services/Bootstrap": patch_bootstrap,
        "ServerScriptService/Services/EntitlementService": patch_entitlements,
        "ServerScriptService/Services/EconomyService": patch_economy,
        "ServerScriptService/Services/NetRouter": patch_router,
        "StarterPlayer/StarterPlayerScripts/TicketDeckV4": patch_ticket_deck,
        "StarterPlayer/StarterPlayerScripts/CCLiveCatalogueL9": patch_catalogue,
        "ServerScriptService/Catalogue Owned Wear A6": patch_catalogue_wear,
    }
    return PATCHES

def state_steps():
    """Composable by-source v2.2 backlog transforms. No I/O when imported."""
    
    def one(source, old, new):
        assert source.count(old) == 1, (source.count(old), old)
        return source.replace(old, new, 1)
    
    
    def patch_bootstrap(source):
        return one(
            source,
            '\tadapter = storeAdapter,\n\tuseDataStore = useDataStore,',
            '\tadapter = storeAdapter,\n'
            '\t-- Synthetic Studio users get a separate server-session store even when APIs are enabled.\n'
            '\tstudioNegativeAdapter = isStudio and DataStoreAdapter.newMemory({\n'
            '\t\tstoreName = "CC_Studio_Negative_Users",\n'
            '\t\tbudget = math.huge,\n'
            '\t}) or nil,\n'
            '\tuseDataStore = useDataStore,',
        )
    
    
    def patch_economy(source):
        source = one(
            source,
            '\tprofile.wallet.balance = newBalance\n\tprofile.quoteVersion += 1',
            '\tprofile.wallet.balance = newBalance\n'
            '\tprofile.stats.totalClicks = math.min(self._QtyQuote.MAX_SAFE, profile.stats.totalClicks + 1)\n'
            '\tprofile.quoteVersion += 1',
        )
        return one(
            source,
            '\tprofile.lastOpenAt = self._clock()\n\treturn true, nil, {',
            '\tprofile.lastOpenAt = self._clock()\n'
            '\t-- Count accepted opening actions, not copies awarded by Multi-Open.\n'
            '\tprofile.stats.totalOpens = math.min(self._QtyQuote.MAX_SAFE, profile.stats.totalOpens + 1)\n'
            '\treturn true, nil, {',
        )
    
    
    def patch_player_data(source):
        source = one(
            source,
            '\tlocal isStudio = d.isStudio == true\n',
            '\tlocal isStudio = d.isStudio == true\n'
            '\tlocal studioNegativeAdapter = isStudio and d.studioNegativeAdapter or nil\n'
            '\tassert(not studioNegativeAdapter or studioNegativeAdapter.isMemory == true, "Studio negative users require an in-memory adapter")\n',
        )
        source = one(
            source,
            '\t\t_adapter = d.adapter,\n',
            '\t\t_adapter = d.adapter,\n\t\t_studioNegativeAdapter = studioNegativeAdapter,\n',
        )
        source = one(
            source,
            'function PlayerDataService:keyForUser(userId)\n',
            'local function isNegativeUser(userId)\n'
            '\treturn type(userId) == "number" and userId < 0\n'
            'end\n\n'
            'function PlayerDataService:_adapterForUser(userId)\n'
            '\tif isNegativeUser(userId) then\n'
            '\t\t-- Never let a negative user ID reach the shared DataStore adapter.\n'
            '\t\treturn self._studioNegativeAdapter\n'
            '\tend\n'
            '\treturn self._adapter\n'
            'end\n\n'
            'function PlayerDataService:keyForUser(userId)\n',
        )
        source = one(
            source,
            'function PlayerDataService:_writeBackupIfAbsent(userId, ver, rawRecord)\n'
            '\tlocal backupKey = self:backupKeyForUser(userId, ver)\n',
            'function PlayerDataService:_writeBackupIfAbsent(userId, ver, rawRecord)\n'
            '\tlocal adapter = self:_adapterForUser(userId)\n'
            '\tif not adapter then return false, "MIGRATION_BACKUP_FAILED" end\n'
            '\tlocal backupKey = self:backupKeyForUser(userId, ver)\n',
        )
        source = one(
            source,
            'function PlayerDataService:_quarantineCorruptRecord(userId, rawRecord)\n'
            '\tif rawRecord == nil or not self._adapter then',
            'function PlayerDataService:_quarantineCorruptRecord(userId, rawRecord)\n'
            '\tlocal adapter = self:_adapterForUser(userId)\n'
            '\tif rawRecord == nil or not adapter then',
        )
        source = one(
            source,
            'function PlayerDataService:_releaseOrphanLockAsync(userId, key, lockToken, lockGen)\n'
            '\tif not self._adapter or not lockToken or not isPosInt(lockGen) then',
            'function PlayerDataService:_releaseOrphanLockAsync(userId, key, lockToken, lockGen)\n'
            '\tlocal adapter = self:_adapterForUser(userId)\n'
            '\tif not adapter or not lockToken or not isPosInt(lockGen) then',
        )
        source = one(
            source,
            'function PlayerDataService:loadAsync(userId, opts)\n'
            '\tlocal o = opts or {}\n\n'
            '\t-- Hosted servers MUST fail closed if persistence is unavailable.\n'
            '\tif self._persistenceUnavailable or (not self._adapter and not self._isStudio) then',
            'function PlayerDataService:loadAsync(userId, opts)\n'
            '\tlocal o = opts or {}\n'
            '\tlocal adapter = self:_adapterForUser(userId)\n\n'
            '\t-- Hosted servers MUST fail closed if persistence is unavailable.\n'
            '\tif self._persistenceUnavailable or (not adapter and not self._isStudio) then',
        )
        source = one(
            source,
            '\tif not self._adapter then\n'
            '\t\t-- Studio-only in-memory fallback when no adapter was supplied.',
            '\tif not adapter then\n'
            '\t\t-- Studio-only in-memory fallback when no adapter was supplied.',
        )
        source = one(
            source,
            '\tif not self._adapter then\n\t\tif not self._isStudio then',
            '\tlocal adapter = self:_adapterForUser(userId)\n'
            '\tif not adapter then\n\t\tif not self._isStudio then',
        )
        assert source.count('self._adapter:updateAsync(') == 5
        source = source.replace('self._adapter:updateAsync(', 'adapter:updateAsync(')
        source = one(source, 'self._adapter:getUpdateBudget()', 'adapter:getUpdateBudget()')
        source = one(
            source,
            '\t\t\tself:log("info", "save_ok", {\n'
            '\t\t\t\tsaveSeq = nextSeq,\n'
            '\t\t\t\tbytes = byteLen,\n'
            '\t\t\t\treleaseLock = releaseLock,\n'
            '\t\t\t})',
            '\t\t\tlocal saveFields = {\n'
            '\t\t\t\tsaveSeq = nextSeq,\n'
            '\t\t\t\tbytes = byteLen,\n'
            '\t\t\t\treleaseLock = releaseLock,\n'
            '\t\t\t}\n'
            '\t\t\tif self._isStudio and isNegativeUser(userId) then\n'
            '\t\t\t\tsaveFields.studioTestUser = userId\n'
            '\t\t\t\tsaveFields.storage = "memory"\n'
            '\t\t\tend\n'
            '\t\t\tself:log("info", "save_ok", saveFields)',
        )
        source = one(
            source,
            '\tif self._isStudio and self._savingOffNotice then\n\t\tsnap.notice = self._savingOffNotice\n\tend',
            '\tif self._isStudio then\n'
            '\t\tsnap.notice = isNegativeUser(profile.userId) and PlayerDataService.STUDIO_SAVING_OFF_NOTICE\n'
            '\t\t\tor self._savingOffNotice\n'
            '\tend',
        )
        return source
    
    
    PATCHES = {
        "ServerScriptService/Services/Bootstrap": patch_bootstrap,
        "ServerScriptService/Services/EconomyService": patch_economy,
        "ServerScriptService/Services/PlayerDataService": patch_player_data,
    }
    return PATCHES

def build(source):
    xml=source
    original=manifest(xml)
    changed=[]
    for patches in (qa_steps(),state_steps()):
        for path,fn in patches.items():
            leaf=path.rsplit("/",1)[-1]
            assert leaf in original[path][2] or original[path][2]==leaf
            xml, old, new=base.replace_script_cdata(xml,leaf,fn,path)
            if old!=new and path not in changed:changed.append(path)
    prop_ref=original["ServerScriptService/Catalogue Owned Wear A6"][1]
    pat=re.compile(r'(<Item class="Script" referent="'+re.escape(prop_ref)+r'">\s*<Properties>\s*)(.*?)(</Properties>)',re.S)
    assert len(list(pat.finditer(xml)))==1
    def disable(m):
        old='<bool name="Disabled">false</bool>'
        assert m[2].count(old)==1
        return m[1]+m[2].replace(old,'<bool name="Disabled">true</bool>',1)+m[3]
    xml=pat.sub(disable,xml)
    actual=manifest(xml)
    assert actual.keys()==original.keys() and len(actual)==90
    assert [p for p in original if original[p][0]!=actual[p][0]] == [p for p in original if p in changed]
    assert all(original[p]==actual[p] for p in original if p not in changed)
    # Reverse each code patch and the one script property. The whole file must round-trip exactly.
    reverse=pat.sub(lambda m:m[1]+m[2].replace('<bool name="Disabled">true</bool>','<bool name="Disabled">false</bool>',1)+m[3],xml)
    for path in changed:
        reverse,_,_=base.replace_script_cdata(reverse,path.rsplit('/',1)[-1],lambda _s: original[path][0],path)
    assert reverse==source
    lint(xml,actual,original)
    diffs=[]
    for path in sorted(changed):
        diffs+=difflib.unified_diff(original[path][0].splitlines(True),actual[path][0].splitlines(True),"a/"+path,"b/"+path)
    diffs+=["--- a/ServerScriptService/Catalogue Owned Wear A6.Disabled\n","+++ b/ServerScriptService/Catalogue Owned Wear A6.Disabled\n","@@ -1 +1 @@\n","-false\n","+true\n"]
    return xml,''.join(diffs),actual,changed

def manifest(xml):
    out={}
    def walk(node,parts):
        name=node.findtext("./Properties/string[@name='Name']")
        path=parts+([name] if name and node.get('class')!='DataModel' else [])
        src=node.find("./Properties/ProtectedString[@name='Source']")
        if src is not None and node.get('class') in ('Script','LocalScript','ModuleScript'):
            key='/'.join(path); assert key not in out
            out[key]=(src.text or '',node.get('referent'),name)
        for item in node.findall("Item"):walk(item,path)
    walk(ET.fromstring(xml),[])
    return out

def lint(xml, scripts, previous):
    assert not base.lint_no_runservice_child_lookup(xml)
    assert not base.lint_label_font_keys(xml)
    def s(n): return base.get_script_source(xml,n)
    td=s('TicketDeckV4')
    for t in ["CCLocalEarnedSwordpack","sign.TextScaled=true;sign.TextWrapped=false","Private sample","Save sample","Private sample only.","Sample saved for this Shop visit.",'char:WaitForChild("Head",12)']:
        assert t not in td,t
    assert td.count("sign.TextWrapped=true;sign.TextScaled=true")==1
    assert all(t in td for t in ["local charWatchers={}","detachChar","mountIfReady","char.ChildAdded:Connect","char.ChildRemoved:Connect"])
    assert "_appliedIds" not in s("EquipService")
    assert "if isPresent and player ~= nil and not isPresent(player) then" in s("InventoryService")
    assert "passPerks:refilterSavedTag(profile, uid)\n\t\tif not isActive() or not playerData:isJoinActive(uid, joinGen) or player.Parent ~= Players then" in s("Bootstrap")
    p=s('PassConfig')
    assert s('PassConfig')==previous['ServerScriptService/Config/PassConfig'][0]
    assert p.count('onSale = false')==4 and 'onSale = true' not in p
    assert all(t in p for t in ['10791243107','2132254734','2129926683','2130628928','2130766771'])
    assert all(t in s('PassPerksService') for t in ['FilterStringAsync','GetNonChatStringForBroadcastAsync','AudioPlayer','AudioEmitter','Wire'])
    assert 'UserOwnsGamePassAsync' in s('EntitlementService')
    assert 'STUDIO_SAVING_OFF_NOTICE' in s('PlayerDataService') and 'CC_Studio_Memory_v1' in s('Bootstrap')
    for path,(src,_,_) in scripts.items():
        for token in ('CC_QA_PassOverrides','__CC_V20_QA','__CC_V203_QA','Q3QA','QA: JUMP','CCCatalogueOwnedWearA6'):
            assert token not in src, (path,token)
    print('PASS existing lints + retired QA checks + exact PassConfig',flush=True)

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--source',type=Path,default=ROOT/'Backups'/'Final v2.1.6 - verified before release pass.rbxlx')
    ap.add_argument('--out',type=Path,required=True,help="Staging directory only; never write the canonical package in this builder")
    args=ap.parse_args()
    assert args.out.resolve().is_relative_to(Path('/private/tmp'))
    raw=args.source.read_bytes()
    assert hashlib.sha256(raw).hexdigest()==EXPECTED
    xml,diff,scripts,changed=build(raw.decode('utf-8'))
    args.out.mkdir(parents=True,exist_ok=True)
    place=args.out/'Case Clicker - Final v2.2.rbxlx';place.write_bytes(xml.encode())
    (args.out/'v2.1.6-to-v2.2-release pass.diff').write_text(diff)
    assert base.extract_sources(place,args.out/'place_sources.luau')==90
    sigs={}
    for path,(src,ref,name) in sorted(scripts.items()):
        b=src.encode()
        sigs[path]={'length':len(b),'crc32':f'{zlib.crc32(b):08x}'}
    (args.out/'source_crc32.json').write_text(json.dumps(sigs,indent=2)+'\n')
    srcdir=args.out/'lsp';srcdir.mkdir(exist_ok=True)
    for path in changed:
        (srcdir/(path.rsplit('/',1)[-1]+'.luau')).write_text(scripts[path][0])
    print(json.dumps({'sha':hashlib.sha256(place.read_bytes()).hexdigest(),'changed':sorted(changed),'scripts':len(scripts),'reverseExact':True}))
if __name__=='__main__': main()

