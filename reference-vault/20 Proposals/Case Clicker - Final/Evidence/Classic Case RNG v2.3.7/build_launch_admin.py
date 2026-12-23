"""Deterministic isolated admin and pass registration for the new launch universe only.
No web access, platform changes or price assumptions. Unmapped or unverified entries cannot be offered.
Use --passes an object with keys skip/vip/radio/tag and actual launch pass IDs, plus
--allow-offer only when authorized; this changes the in-game gate, not platform sale state.
"""
import argparse, difflib, hashlib, json, re, shutil, sys, zlib
from pathlib import Path
P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
D=Path('/private/tmp/cc-launch-admin-v237')
sys.path.insert(0,str(P/'Evidence'))
import build_v22_release_pass as v22
import build_rc5_v21 as rc5
from build_v23 import patch_scripts
SHA='8769fb5e082a29151f0a651e133c81391d4f0081923958185e1058f98e4dba14'
SHA256=lambda b:hashlib.sha256(b).hexdigest()
HUD='StarterPlayer/StarterPlayerScripts/TicketDeckV4'
B='ServerScriptService/Services/Bootstrap'
C='ServerScriptService/Config/PassConfig'
KEYS={'skip':'Skip Animation','vip':'VIP','radio':'Radio','tag':'Custom Tag'}
OLD=[2132254734,2129926683,2130628928,2130766771]
def one(t,a,b):
    assert t.count(a)==1,a
    return t.replace(a,b)
def client(h):
    h=one(h,'local ok, value = pcall(fetch,id)','local ok, value, listed = pcall(fetch,id)')
    h=one(h,'e.value=value; e.pending=false; notify(id)','local oldSale=e.generation==generation and e.sale==true\n                    e.value=value; e.sale=listed==true; e.generation=generation; e.pending=false; notify(id,oldSale~=e.sale)')
    h=one(h,'e.value=nil; notify(id)','local oldSale=e.generation==generation and e.sale==true\n                    e.value=nil; e.sale=false; e.generation=generation; notify(id,oldSale)')
    h=one(h,'get=function(id) local e=id and entries[id]; return e and e.value end,','get=function(id) local e=id and entries[id]; return e and e.value end,\n        listed=function(id) local e=id and entries[id]; return active and e~=nil and e.generation==epoch and e.sale==true end,')
    h=one(h,'local function paintPrices(id)','local saleRedrawPending=false\n    local function paintPrices(id,saleChanged)')
    h=one(h,'    end\n    quotes=buildPassQuotes(function(id)','''        if saleChanged and redraw and not saleRedrawPending and (state=="Browse" or state=="Preview") then
            saleRedrawPending=true
            task.defer(function()
                saleRedrawPending=false
                if surface.active and (state=="Browse" or state=="Preview") then redraw(false,"sale metadata") end
            end)
        end
    end
    quotes=buildPassQuotes(function(id)''')
    h=one(h,'return info and info.PriceInRobux','return info and info.PriceInRobux, info~=nil and info.IsForSale==true')
    h=one(h,'local isOnSale=item.kind=="pass" and clientEntitlements.onSale and clientEntitlements.onSale[item.id]==true','local id=clientEntitlements.passIds and clientEntitlements.passIds[item.id]\n        local isOnSale=item.kind=="pass" and clientEntitlements.onSale and clientEntitlements.onSale[item.id]==true and quotes.listed(id)')
    h=one(h,'local owned,testOnly=passStatus(item)','local owned,testOnly,offer=passStatus(item)')
    h=one(h,'or (w>=625 and "Instantly reveal case rewards · Not available yet" or "Not available yet")','or (offer and "Instantly reveal case rewards" or (w>=625 and "Instantly reveal case rewards · Not available yet" or "Not available yet"))')
    h=one(h,'if okM and MP then pcall(function() MP:PromptGamePassPurchase(lp,passId) end) end','''if okM and MP then
                    local ok,info=pcall(MP.GetProductInfoAsync,MP,passId,Enum.InfoType.GamePass)
                    if not ok or type(info)~="table" or info.IsForSale~=true then return end
                    if not surface.active or state~="Preview" or product~=item then return end
                    local nowOwned,_,stillAllowed=passStatus(item)
                    if stillAllowed and not nowOwned then pcall(function() MP:PromptGamePassPurchase(lp,passId) end) end
                end''')
    h=one(h,'    local function passStatus(item)','    local function purchasePrerequisite(item)\n        local real=clientEntitlements.realPasses\n        return item.id~="tag" or (type(real)=="table" and real.vip==true)\n    end\n    local function passStatus(item)')
    h=one(h,'and quotes.listed(id)','and quotes.listed(id) and purchasePrerequisite(item)')
    h=one(h,'or (isOffSale and "Off sale. Not available for purchase." or "Not available for purchase yet.")','or (not purchasePrerequisite(item) and "Own the VIP gamepass before buying Custom Tag." or isOffSale and "Off sale. Not available for purchase." or "Not available for purchase yet.")')
    return h.replace('Admin test perk','Admin perk').replace('Timed test perks · continues offline','Timed perks · continue offline').replace('Test perk storage isn’t ready','Perk storage isn’t ready')
def config(c,ids,offers):
    lines=['\t-- Classic Case RNG: dedicated native passes. Availability also requires Roblox IsForSale.','\t[10791834547] = table.freeze({']
    for k,name in KEYS.items():
        if k in ids:
            lines.append('\t\t'+k+' = table.freeze({ id = '+str(ids[k])+', onSale = '+('true' if offers else 'false')+', name = "'+name+'"'+(', requires = "vip"' if k=='tag' else '')+' }),')
    lines.append('\t}),')
    # Keep prior universe mapping and getter exactly; only on the verified launch all four IDs
    # can also be sent for price display when off sale. Ownership always uses getPassId().
    return one(one(c,'\n})\n\nfunction PassConfig.getUniverse','\n'+'\n'.join(lines)+'\n})\n\nfunction PassConfig.getUniverse'),
               'if p and p.onSale == true and p.id then','if p and (gameId == 10791834547 or p.onSale == true) and p.id then')
def main():
    a=argparse.ArgumentParser();a.add_argument('--passes',type=Path);a.add_argument('--allow-offer',action='store_true');a.add_argument('--out',type=Path,default=D/'Stage');args=a.parse_args()
    ids=json.loads(args.passes.read_text()) if args.passes else {}
    assert type(ids)==dict and set(ids)<=KEYS.keys()
    assert all(type(v)==int and 0<v<2**53 and v not in OLD for v in ids.values()) and len(set(ids.values()))==len(ids)
    if args.allow_offer: assert set(ids)==KEYS.keys(), 'All four confirmed IDs required'
    out=args.out.resolve();assert out.is_relative_to(D) and out!=D
    out.mkdir(parents=True,exist_ok=True)
    raw=(D/'Backups/Final v2.3.6 - verified before launch admin.rbxlx').read_bytes()
    assert SHA256(raw)==SHA
    xml=raw.decode();before=v22.manifest(xml);old={k:v[0] for k,v in before.items()};s=old.copy()
    s[B]=one(one(one(s[B],'game.GameId == 10791243107 and game.PlaceId == 133744165255328','game.GameId == 10791834547 and game.PlaceId == 119592737653995'),'CCPrivateTestAdminGrantsV1','CCLaunchAdminGrantsV1'),'Private Test owner administration. No Studio, reserved server, or release-universe path.','Classic Case RNG owner administration. Exact launch universe/root; no Studio or reserved server.')
    s[C]=config(s[C],ids,args.allow_offer);s[HUD]=client(s[HUD])
    changed=sorted(k for k in old if s[k]!=old[k]);assert set(changed)=={B,C,HUD}
    text=patch_scripts(xml,before,s);after=v22.manifest(text)
    assert len(after)==92 and {k:v[0] for k,v in after.items()}==s and patch_scripts(text,after,old)==xml
    place=out/'Classic Case RNG - final owner admin.rbxlx';place.write_bytes(text.encode());sha=SHA256(place.read_bytes())
    assert rc5.extract_sources(place,out/'place_sources.luau')==92
    # The inherited v2.2 strict four-off-sale-entries lint predates a separate launch universe.
    # Run its exact unmodified pass checks on the old map and all other inherited lints on the final scripts.
    lint_scripts=s.copy();lint_scripts[C]=old[C];for_lint=patch_scripts(text,after,lint_scripts);v22.lint(for_lint,v22.manifest(for_lint),before)
    assert s[C]==config(old[C],ids,args.allow_offer) and s[C].count('onSale = true')==(len(ids) if args.allow_offer else 0)
    assert s[C].count('onSale = false')==4+(0 if args.allow_offer else len(ids))
    (out/'changes.diff').write_text(''.join(x for k in changed for x in difflib.unified_diff(old[k].splitlines(True),s[k].splitlines(True),'a/'+k,'b/'+k)))
    (out/'manifest.json').write_text(json.dumps({'base':SHA,'sha256':sha,'universe':10791834547,'place':119592737653995,'owner':876031042,'launchPassIds':ids,'offerGate':args.allow_offer,'changedScripts':changed,'sources':{k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(s.items())}},indent=2)+'\n')
    for side,source in [('base',old),('new',s)]:
        d=out/('lsp-'+side);d.mkdir(exist_ok=True)
        for k in changed:(d/(k.split('/')[-1]+'.luau')).write_text(source[k])
    print(place,sha,changed,ids,args.allow_offer,flush=True)
if __name__=='__main__':main()
