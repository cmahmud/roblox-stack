from pathlib import Path
import json
out=Path(__file__).resolve().parent
old=Path('/private/tmp/caseclicker-live-l6-market/l6-release-review2-entry-fixture.luau').read_text()
start=old.index('local RunService=game:GetService("RunService")')
split=old.index('  exports={indexById',start)
pre,post=old[:start],old[split:]
src=(out/'TicketDeckLiveCatalogueL7FinalReview.client.luau').read_text()
modules={i.stem:i.read_text() for i in sorted(out.glob('L7CatalogueData*.luau'))}
assert len(modules)==9
loader=['local dataModules={']
for name,body in modules.items():
    loader += [' ["'+name+'"]=function()',body,'end,']
loader += ['}', '''local script={FindFirstChild=function(_,name)
 local value=dataModules[name]
 return value and {Name=name,IsA=function(_,k)return k=="ModuleScript" end} or nil
end}
local require=function(module)return dataModules[module.Name]() end''']
pre=pre.replace(' local exports\n do','\n'.join(loader)+'\n local exports\n do')
pre=pre.replace('   GetBatchItemDetailsAsync=function(_,ids,kind) calls.search+=1;return {} end,','''   GetBatchItemDetailsAsync=function(_,ids,kind)
    calls.search+=1
    if ids[1]==6803395856 then
     local x=row(6803395856,"Gucci Guitar Case",nil,"Limited",false,435,"Off Sale",true)
     x.AssetType="BackAccessory";return {x}
    end
    return {}
   end,''')
pre=pre.replace('    if id==111 then', '''    if id==6803395856 then return {AssetId=id,AssetTypeId=46,Creator={CreatorType="User",CreatorTargetId=1}} end
    if id==111 then''')
post=post.replace('marketplaceLayout=marketplaceLayout,cardGeometry=cardGeometry,called=calls',
       'marketplaceLayout=marketplaceLayout,cardGeometry=cardGeometry,called=calls,canWear=canWear,gridMediaAllowed=gridMediaAllowed,mediaAllowed=mediaAllowed,roleFor=roleFor,indexedRows=indexedRows,criteria=A5.criteria')
post=post.replace('TicketDeckLiveCatalogueL6','TicketDeckLiveCatalogueL7')
post=post.replace('assert(count==11)','assert(count==2320)')
post=post.replace('assert(d and d.observedUtc=="2026-12-18T22:10:38.840257Z")','assert(d and d.observedUtc=="2026-12-19T01:26:25Z" and d.robloxReportedRap==5726071)')
post=post.replace('Saved RAP: 13,577,229" and','Saved RAP: 13,577,229 R$" and')
post=post[:post.index('print("L6 actual')]
extra=(out/'l7-entry-extra.luau').read_text()
(out/'l7-entry-fixture.luau').write_text(pre+src+'\n'+post+extra)
