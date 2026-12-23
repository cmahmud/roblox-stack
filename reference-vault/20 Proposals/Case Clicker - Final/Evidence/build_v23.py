#!/usr/bin/env python3
"""Case Clicker v2.3 orchestrator. Builds from the verified v2.2.1 rollback only."""
import argparse, difflib, hashlib, importlib.util, json, re, sys, zlib
from pathlib import Path

BASE = "de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd"
PRICES = {2132254734: 399, 2129926683: 399, 2130628928: 149, 2130766771: 99}
PROTOCOL = "ReplicatedStorage/Shared/Protocol"
ROUTER = "ServerScriptService/Services/NetRouter"
PASSES = "ServerScriptService/Config/PassConfig"

def sha(raw):
    return hashlib.sha256(raw).hexdigest()

def only(src, old, new):
    assert src.count(old) == 1, old[:100]
    return src.replace(old, new, 1)

def prices(src):
    old = {2132254734: 650, 2129926683: 499, 2130628928: 249, 2130766771: 249}
    for pid, value in PRICES.items():
        head = f"id = {pid},\n\t\t\tonSale = false,\n\t\t\tprice = "
        src = only(src, f"{head}{old[pid]},", f"{head}{value},")
    assert re.findall(r"\[(\d+)\]\s*=\s*table.freeze", src) == ["10791243107"]
    assert re.findall(r"\bid\s*=\s*(\d+)", src) == [str(pid) for pid in PRICES]
    assert src.count("onSale = false") == 4 and "onSale = true" not in src
    return src


def shop_prices(sources):
    k = next(k for k in sources if k.endswith("/TicketDeckV4"))
    t=sources[k]
    a,b=t.index("Model.passes = {"),t.index("Model.boosts = {")
    q=t[a:b]
    for key,pid in zip(("skip","vip","radio","tag"),PRICES):
        q,n=re.subn(r'(\{id="'+key+r'", name="[^"\n]+", price=)0,',lambda m: m[1]+str(PRICES[pid])+",",q)
        assert n==1,key
    t=t[:a]+q+t[b:]
    before='''        text(b,"Price",labelText,1,0,w-2,top,large and 16 or 13,isOwned and sea or muted)'''
    after='''        if item.kind=="pass" and item.price>0 then
            labelText=tostring(item.price).." R$ · "..(isOwned and "Owned" or isOnSale and "Available" or "Off sale")
        end
'''+before
    t=only(t,before,after)
    t=only(t,'text(b,"Price",labelText,1,0,w-2,top,large and 16 or 13,isOwned and sea or muted)','local priceLabel=text(b,"Price",labelText,1,0,w-2,top,large and 16 or 13,isOwned and sea or muted)\n        if item.kind=="pass" and item.price>0 then priceLabel.TextScaled=true end')
    before='''        text(p,"PreviewPrice",line,left,base+titleH,tw,23,20,isOwned and sea or muted,bold,L)'''
    after='''        if item.kind=="pass" and item.price>0 then
            line=tostring(item.price).." Robux · "..(isOwned and "Owned" or isOnSale and "Available" or "Off sale")
        end
'''+before
    t=only(t,before,after)
    sources[k]=t
    return sources


def pacing(sources):
    r = sources[ROUTER]
    for endpoint in ["OpenCase", "OpenAgain"]:
        r = only(r, f'\t\tif not checkMinInterval(profile, "Open", P.RateLimits.{endpoint}.minInterval, now) then\n\t\t\treturn P.err(C.RATE_LIMITED)\n\t\tend\n', "") if f'P.RateLimits.{endpoint}.minInterval' in r else r
    if "checkMinInterval(profile," in r and r.count("checkMinInterval(") == 1:
        r, n = re.subn(r"local function checkMinInterval\(profile, name, minInterval, now\)\n.*?\nend\n\n", "", r, flags=re.S)
        assert n == 1
    for endpoint in ["Sell", "Equip", "Unequip", "BuyUpgrade", "BuyMultiOpen", "RebirthQuote", "RebirthCommit"]:
        if endpoint in ("Equip", "Unequip"):
            rl = "P.RateLimits.Equip or P.RateLimits.Default"
        else:
            rl = "P.RateLimits.Default"
        r = only(r, f'\t\tlocal rl = {rl}\n\t\tif not checkTokenBucket(profile, "{endpoint}", rl.burst, rl.refillPerSec, now) then\n\t\t\treturn P.err(C.RATE_LIMITED)\n\t\tend\n', "")
    sources[ROUTER] = r
    p = sources[PROTOCOL]
    for e, config in [("OpenCase","minInterval = 0.25"),("OpenAgain","minInterval = 0.25"),("Equip","burst = 4, refillPerSec = 2")]:
        p = only(p, f"\t{e} = table.freeze({{ {config} }}),\n", "")
    sources[PROTOCOL] = p
    tkey = next(k for k in sources if k.endswith("/TicketDeckV4"))
    t = sources[tkey]
    q = """        local origin,dragged,launch,scrollY
        b.InputBegan:Connect(function(input)
            if not pointer(input) or r.max then return end
            origin=input.Position;dragged=false;scrollY=scroll.CanvasPosition.Y;launch=version
            r.down=true;illuminate(r)
        end)
        b.InputEnded:Connect(function(input)
            if not pointer(input) then return end
            if origin and ((origin-input.Position).Magnitude>13 or math.abs(scroll.CanvasPosition.Y-scrollY)>5) then dragged=true end
            r.down=false;illuminate(r)
        end)
        b.Activated:Connect(function(input)
            if not panel.Visible or r.max then return end
            if pointer(input) and origin and (launch~=version or dragged or math.abs(scroll.CanvasPosition.Y-scrollY)>5) then return end
            try(r)
        end)"""
    n = """        local origin,dragged,launch,scrollY
        local holdSerial, repeated = 0, false
        local heldInput
        b.InputBegan:Connect(function(input)
            if not pointer(input) or r.max then return end
            origin=input.Position;dragged=false;scrollY=scroll.CanvasPosition.Y;launch=version
            r.down=true;illuminate(r)
            heldInput=input;repeated=false;holdSerial+=1
            local serial=holdSerial
            task.delay(.38,function()
                while heldInput==input and holdSerial==serial and r.down and panel.Visible and panel.Parent and not r.max
                    and not dragged and launch==version and math.abs(scroll.CanvasPosition.Y-scrollY)<=5
                    and (origin-input.Position).Magnitude<=13 and input.UserInputState~=Enum.UserInputState.End
                    and input.UserInputState~=Enum.UserInputState.Cancel do
                    repeated=true
                    if r.warn or resyncLocked then break end
                    try(r)
                    task.wait(.07)
                end
            end)
        end)
        b.InputEnded:Connect(function(input)
            if not pointer(input) then return end
            if origin and ((origin-input.Position).Magnitude>13 or math.abs(scroll.CanvasPosition.Y-scrollY)>5) then dragged=true end
            if heldInput==input then heldInput=nil;holdSerial+=1 end
            r.down=false;illuminate(r)
        end)
        b.Activated:Connect(function(input)
            if not panel.Visible or r.max then return end
            if pointer(input) and origin and (repeated or launch~=version or dragged or math.abs(scroll.CanvasPosition.Y-scrollY)>5) then return end
            try(r)
        end)"""
    sources[tkey] = only(t,q,n)
    return sources

def module(path):
    spec=importlib.util.spec_from_file_location(path.stem,path)
    lib=importlib.util.module_from_spec(spec);sys.modules[path.stem]=lib;spec.loader.exec_module(lib)
    return lib

def patch_scripts(xml, before, after):
    edits=[]
    for key,src in after.items():
        old,ref,_ = before[key]
        if old==src:continue
        assert ']]>' not in src,key
        off=xml.index(f'referent="{ref}"')
        a=xml.index('<ProtectedString name="Source"><![CDATA[',off)+len('<ProtectedString name="Source"><![CDATA[')
        b=xml.index("]]></ProtectedString>",a)
        assert xml[a:b]==old,key
        edits.append((a,b,src))
    for a,b,src in sorted(edits,reverse=True):
        xml=xml[:a]+src+xml[b:]
    return xml

def build(backup, out, evidence, deps, before_image, removals):
    sys.path.insert(0,str(evidence))
    import build_v22_release_pass as v22
    import build_rc5_v21 as common
    raw=backup.read_bytes()
    assert sha(raw)==BASE and out.resolve().is_relative_to(Path("/private/tmp"))
    xml=raw.decode("utf-8")
    before=v22.manifest(xml); s={k:v[0] for k,v in before.items()}
    s[PASSES]=prices(s[PASSES])
    daily=module(deps/"daily_patch.py")
    for k in daily.DAILY_PATHS:
        s[k]=daily.apply_daily(k,s[k])
    ui="StarterPlayer/StarterPlayerScripts/TicketDeckV4"
    s[ui]=only(s[ui], 'settings.dailyLayout(w,h,modal~=nil or inventorySurface.catalogueActive==true)', 'settings.dailyLayout(w,h,not not modal or inventorySurface.catalogueActive==true)')
    s=module(deps/"apply_multi.py").apply(s)
    s=module(deps/"review_r1.py").apply(s)
    s=module(deps/"v23_sell.py").apply(s)
    s=shop_prices(pacing(s))
    xml=patch_scripts(xml,before,s)
    xml=module(deps/"v23_world.py").apply(xml,before_screenshot=before_image,before_manifest_path=removals)
    after=v22.manifest(xml)
    v22.lint(xml,after,{**before,PASSES: after[PASSES]})
    assert set(before)<=set(after)
    changes=[k for k in sorted(after) if k not in before or after[k][0]!=before[k][0]]
    out.mkdir(parents=True,exist_ok=True)
    place=out/"Case Clicker - Final v2.3.rbxlx";place.write_bytes(xml.encode())
    diff="".join(line for k in changes for line in difflib.unified_diff(
        before[k][0].splitlines(True) if k in before else [],after[k][0].splitlines(True),
        fromfile=("a/"+k) if k in before else "/dev/null",tofile="b/"+k))
    (out/"v2.2.1-to-v2.3-release features.diff").write_text(diff)
    assert common.extract_sources(place,out/"place_sources.luau")==len(after)
    (out/"v2.3-offline-source-crc32.json").write_text(json.dumps({
        k:{"length":len(s.encode()),"crc32":f"{zlib.crc32(s.encode()):08x}"}
        for k,(s,*_) in sorted(after.items())
    },indent=2)+"\n")
    for side, allsrc in (("lsp-base",before),("lsp-new",after)):
        folder=out/side;folder.mkdir(exist_ok=True)
        for k in changes:
            if k in allsrc:(folder/(k.rsplit("/",1)[-1]+".luau")).write_text(allsrc[k][0])
    summary={"base":BASE,"sha":sha(place.read_bytes()),"scripts":len(after),"changed":changes}
    (out/"v2.3-build.json").write_text(json.dumps(summary,indent=2)+"\n")
    print(json.dumps(summary,indent=2))

if __name__=="__main__":
    ap=argparse.ArgumentParser()
    for key in ("backup","out","evidence","deps","before-image","removals"):
        ap.add_argument("--"+key,type=Path,required=True)
    build(**vars(ap.parse_args()))

