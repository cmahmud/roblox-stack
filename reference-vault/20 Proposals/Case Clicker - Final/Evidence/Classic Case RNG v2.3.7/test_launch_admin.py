import json, os, subprocess, sys, pathlib, shutil, re
from pathlib import Path
D=Path('/private/tmp/cc-launch-admin-v237');O=Path(sys.argv[1]).resolve();assert O.is_relative_to(D)
r=O/'run';r.mkdir(exist_ok=True);t=r/'tests';shutil.copytree('/private/tmp/cc-v236-long62/tests',t,dirs_exist_ok=True);shutil.copy2(O/'place_sources.luau',t/'place_sources.luau')
manifest=json.loads((O/'manifest.json').read_text());ids=manifest['launchPassIds'];offerKeys=manifest.get('offerPasses',list(ids) if manifest['offerGate'] else [])
a=(t/'v235_admin_test.luau').read_text().replace('10791243107','10791834547').replace('133744165255328','119592737653995').replace('CCPrivateTestAdminGrantsV1','CCLaunchAdminGrantsV1')
a=a.replace('{hosted=true,placeId=123}, {hosted=true,gameId=123}', '{hosted=true,gameId=10791243107,placeId=133744165255328}, {hosted=true,gameId=10791243107,placeId=119592737653995}, {hosted=true,gameId=10791834547,placeId=133744165255328}, {hosted=true,placeId=123}, {hosted=true,gameId=123}')
if 'skip' in ids:a=a.replace('2132254734',str(ids['skip']))
else:
    a=a.replace('assert(not adminCall("prepare",cID,"perk:skip",true)) -- actual ownership cannot become a test grant','assert(not read(cID).passes.skip) -- no launch ID: old universe ownership grants nothing')
    a=a.replace('assert(read(cID).passes.skip and not read(cID).testPerks.skip)','assert(not read(cID).passes.skip and not read(cID).testPerks.skip)')
if 'skip' in offerKeys:a=a.replace('assert(not x.entitlements.onSale.skip)','assert(x.entitlements.onSale.skip==true) -- launch config permission, independently gated on actual Roblox metadata')
(t/'v235_admin_test.luau').write_text(a)
x="""local Sources=require("./place_sources")
local cfg=assert(loadstring(Sources["ServerScriptService/Config/PassConfig"]))()
local L,T=10791834547,10791243107
local expected={MAPPING}
local offers={OFFERS}
local mapped=0
for _,k in ipairs(cfg.KEYS) do
 local id=expected[k]
 assert(cfg.getPassId(L,k)==id)
 assert(cfg.isOnSale(L,k)==(offers[k]==true and id~=nil))
 local sale,pids=cfg.getPublicMeta(L);assert(sale[k]==(offers[k]==true and id~=nil) and pids[k]==id)
 local old=assert(cfg.getPassId(T,k));assert(old~=id and not cfg.isOnSale(T,k)); assert(cfg.keyForPassId(L,old)==nil)
 if id then mapped+=1; assert(cfg.keyForPassId(T,id)==nil and cfg.keyForPassId(L,id)==k) end
 assert(not cfg.isOnSale(0,k) and not cfg.getPassId(1,k))
end
assert(mapped==COUNT)
local h=Sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
if expected.skip and not offers.skip then
 assert(not h:find("Passes are not available yet",1,true))
 assert(h:find("Requires the Skip Animation pass.",1,true) and not h:find("Skip Animation pass (not available",1,true))
end
local code=h:sub(assert(h:find("local function buildPassQuotes",1,true)),assert(h:find("-- End v2.3.3 quote factory",1,true))-1).." return buildPassQuotes"
local factory=assert(loadstring(code))()
local results,callbacks,sale,price,refreshes={}, {}, false, 399, 0
local q=factory(function() return price,sale end,function(f) f() end,function(_,f) table.insert(callbacks,f) end,function(_,changed) if changed then refreshes+=1 end end)
q.open();q.request(42);assert(q.get(42)==399 and not q.listed(42) and refreshes==0)
q.close();sale=true;q.open();assert(not q.listed(42));q.request(42);assert(q.listed(42) and refreshes==1)
q.close();assert(not q.listed(42));q.open();q.request(42);assert(q.listed(42) and refreshes==2)
q.close();price=nil;q.open();q.request(42);assert(q.get(42)==nil and not q.listed(42))
local hstats=h:sub(assert(h:find("    local function purchasePrerequisite(item)",1,true)),assert(h:find("    local function amount(p,item",1,true))-1).." return passStatus"
local flags={onSale={tag=true,skip=true},passIds={tag=17,skip=20},testPerks={vip=true},realPasses={vip=false}}
local quoted=true
local statFn=assert(loadstring(hstats));setfenv(statFn,setmetatable({clientEntitlements=flags,quotes={listed=function() return quoted end}},{__index=getfenv()}));local passState=statFn()
assert(not select(3,passState({kind="pass",id="tag"})));assert(select(3,passState({kind="pass",id="skip"})));flags.realPasses.vip=true;assert(select(3,passState({kind="pass",id="tag"})))
quoted=false;assert(not select(3,passState({kind="pass",id="tag"})))
local preview=h:sub(assert(h:find('        if isOnSale and not isOwned and passId then',1,true)),assert(h:find('        local noteText=isOwned',1,true))-1)
local bought=0; local serverCfg=true; local purchased=false; local current=true; local item={id="skip"}; local sku={IsForSale=false}
local mp={GetProductInfoAsync=function() return sku end,PromptGamePassPurchase=function() bought+=1 end}
local env=setmetatable({isOnSale=true,isOwned=false,passId=4,text=function() end,action=function(_,n,_,_,_,_,_,_,f) if n=="PreviewBuy" then f() end end,stageW=300,yy=0,x=0,hit=40,
 surface={active=true},state="Preview",product=item,item=item,passStatus=function() return purchased,false,serverCfg end,game={GetService=function() return mp end}}, {__index=getfenv()})
local f=assert(loadstring(preview));setfenv(f,env);f();assert(bought==0)
sku.IsForSale=true;serverCfg=false;f();assert(bought==0);serverCfg=true;purchased=true;f();assert(bought==0);purchased=false;f();assert(bought==1)
env.product={id="vip"};f();assert(bought==1)
assert(not pcall(function() assert(cfg.keyForPassId(L,cfg.getPassId(T,"vip"))=="vip") end))
print("PASS launch-specific native IDs; legacy/unknown IDs denied; sales, known failing control, scoped async metadata, off-sale denial, offer gate, buy click recheck and stale selection")
""".replace('MAPPING',','.join(k+'='+str(v) for k,v in ids.items())).replace('OFFERS',','.join(k+'=true' for k in offerKeys)).replace('COUNT',str(len(ids)))
(t/'launch_passes_test.luau').write_text(x)
def run(cmd,dest,cwd,check=True):
    with (r/dest).open('w') as f:rval=subprocess.run(cmd,cwd=cwd,stdout=f,stderr=subprocess.STDOUT).returncode
    if check and rval:print((r/dest).read_text()[-600:]);raise SystemExit(dest+' failed')
    return rval
bin=Path.home()/'.local/bin';place=O/'Classic Case RNG - final owner admin.rbxlx'
run([bin/'rbx-headless','-p',place,'--check'],'place-check.log',r)
run([bin/'rbx-headless','--empty','--jobs','2',*sorted(t.glob('*test.luau'))],'headless.log',r)
unknown=[]
for side in ('base','new'):
    run([bin/'luau-lsp','analyze',*sorted((O/('lsp-'+side)).glob('*.luau'))],'lsp-'+side+'.log',r,False)
    lg=(r/('lsp-'+side+'.log')).read_text();assert 'SyntaxError:' not in lg
    unknown.append(set(re.findall(r"Unknown global '([^']+)'",lg)))
assert not unknown[1]-unknown[0],unknown[1]-unknown[0]
print((r/'place-check.log').read_text()[-330:]);print((r/'headless.log').read_text().splitlines()[-1]);print('No new unknown globals; no syntax errors.')
