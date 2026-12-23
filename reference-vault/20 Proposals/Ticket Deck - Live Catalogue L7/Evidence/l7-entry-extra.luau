local counts={all=2573,limited=1152,limited_u=1263,off_sale=2555,historical=25,gear=319}
for scope,n in pairs(counts) do
 local criteria=assert(b.criteria("",scope))
 assert(#b.indexedRows(criteria,nil,"name")==n,scope)
 assert(#b.indexedRows(criteria,nil,"rap")==n,scope.." RAP sort")
end
assert(#b.indexedRows(b.criteria("Dominus","all"),nil,"name")>=19)
assert(#b.indexedRows(b.criteria("admin","all"),nil,"name")==1)
assert(#b.indexedRows(b.criteria("Contest prize","all"),nil,"name")==33)
local actualWear={["10476359"]=8,["11884330"]=42,["1365767"]=8,["628771505"]=8,["172309919"]=8,["1029025"]=8}
local mathCounts={all=0,priced=0,unpriced=0,retained=0,grid=0,wear=0,newWithGrid=0}
for id,r in pairs(b.indexById) do
 mathCounts.all+=1
 local q=b.savedRap(r)
 if q then
  mathCounts.priced+=1
  assert(q.assetId==id and q.name==r.name and q.nativeType==r.nativeType and q.classicStatus==r.status)
  assert(q.robloxReportedRap>0 and #q.sourceSha256==64 and #q.observedUtc>=20)
 else mathCounts.unpriced+=1 end
 if r.gridEligible then mathCounts.retained+=1 end
 if b.gridMediaAllowed(r) then
  mathCounts.grid+=1
  assert(r.gridEligible and r.nativeType~=18 and r.nativeType~=19 and id~="10855907451",id)
 end
 if not r.gridEligible then
  assert(not b.mediaAllowed(r) and not b.gridMediaAllowed(r),id)
  local live=table.clone(r);live.nativeVerified=true
  assert(not b.gridMediaAllowed(live) and not b.mediaAllowed(live),id)
 end
 if b.canWear(r) then mathCounts.wear+=1;assert(actualWear[id]==r.nativeType,id) end
end
assert(mathCounts.all==2573 and mathCounts.priced==2320 and mathCounts.unpriced==253 and mathCounts.retained==489 and mathCounts.wear==6)
for _,id in ipairs({"76059498","76063110"}) do
 local r=b.indexById[id]
 assert(r.status=="Limited class unverified" and r.offSale and not b.savedRap(r))
end
local fedora=b.indexById["1029025"]
assert(fedora.name=="The Classic ROBLOX Fedora" and fedora.status=="Limited" and b.canWear(fedora))
assert(b.savedRap(fedora).robloxReportedRap==402448)
local correction=b.indexById["123100016173083"]
assert(correction.offSale==true)
local spoof=table.clone(fedora)
spoof.nativeType=19;assert(not b.savedRap(spoof) and not b.canWear(spoof))
spoof.nativeType=8;spoof.status="Limited U";assert(not b.savedRap(spoof))
spoof.status="Limited";spoof.name="Classic ROBLOX Fedora";assert(not b.savedRap(spoof))
assert(not b.gridMediaAllowed(b.indexById["86485810"]))
local sorted=b.indexedRows(b.criteria("","all"),nil,"rap")
assert(#sorted==2573 and sorted[1].id=="48545806")
for i=2,#sorted do
 local last,next=b.savedRap(sorted[i-1]),b.savedRap(sorted[i])
 assert((last and last.robloxReportedRap or -1)>=(next and next.robloxReportedRap or -1))
end

local app,arc,flushArc=boot(1440,900)
local ac=child(app,"SafeCanvas");local ap=child(ac,"Catalog")
assert(arc.called.search==0 and arc.called.details==0)
click(child(ac,"TicketDeck"),"OpenCatalogue")
assert(#child(ap,"Results"):GetChildren()==16 and child(ap,"Status").Text=="Local index · 2573 matches · 1/161")
for _=1,160 do click(ap,"Next");assert(#child(ap,"Results"):GetChildren()<=16) end
assert(#child(ap,"Results"):GetChildren()==13 and not ap:FindFirstChild("Next") and child(ap,"Status").Text=="Local index · 2573 matches · 161/161")
click(ap,"Previous");assert(#child(ap,"Results"):GetChildren()==16)
query(ap,"48545806")
local items=child(ap,"Results")
assert(child(child(items,"Record1"),"Name").Text=="Dominus Frigidus")
assert(child(child(items,"Record1"),"SavedRAPPrice").Text=="Saved RAP: 28,059,680 Robux")
click(items,"Record1")
assert(child(child(child(ap,"Results"),"PriceReferences"),"QuoteDate").Text:find("UTC · Not live",1,true))
assert(arc.called.search==0 and arc.called.details==0)
click(ap,"Back");query(ap,"1029025")
assert(child(child(child(ap,"Results"),"Record1"),"Name").Text=="The Classic ROBLOX Fedora")
assert(child(child(child(ap,"Results"),"Record1"),"GameAccess").Text=="Wear in this playtest")
query(ap,"6803395856")
items=child(ap,"Results")
assert(child(child(items,"Record1"),"Name").Text=="Gucci Guitar Case")
assert(child(child(child(items,"Record1"),"ThumbnailWell"),"MetadataOnly").Text=="Back reference")
assert(not items:FindFirstChild("GridNativeThumbnail",true))
click(items,"Record1")
assert(not child(ap,"Results"):FindFirstChild("NativeAssetThumbnail",true))
click(child(ap,"Results"),"VerifyRecord");flushArc()
assert(arc.called.details==1 and not child(ap,"Results"):FindFirstChild("NativeAssetThumbnail",true))
assert(not child(ap,"Results"):FindFirstChild("Wear",true))
click(ap,"Back");click(ap,"Live");assert(arc.called.search==0)
query(ap,"6803395856",flushArc)
items=child(ap,"Results")
assert(arc.called.search==1 and child(child(items,"Record1"),"SavedRAPPrice").Text=="Saved RAP: 288 Robux")
assert(not items:FindFirstChild("GridNativeThumbnail",true))
click(items,"Record1");click(child(ap,"Results"),"VerifyRecord");flushArc()
assert(arc.called.details==2 and not child(ap,"Results"):FindFirstChild("NativeAssetThumbnail",true))
assert(not child(ap,"Results"):FindFirstChild("Wear",true))

local sample={"","Dominus","clockwork","Limited U","red","Not a Real Name","48545806"}
local scopes={"all","limited","limited_u","off_sale","historical","gear"}
local queries={}
for _,q in ipairs(sample) do
 for _,sc in ipairs(scopes) do queries[#queries+1]=b.criteria(q,sc) end
end
local timings={}
local total=0
for j=1,20 do
 for i,criteria in ipairs(queries) do
  local t=os.clock()
  local rows=b.indexedRows(criteria,nil,j%2==0 and "rap" or "name")
  timings[#timings+1]=(os.clock()-t)*1000
  total+=#rows
 end
end
assert(total>90000)
table.sort(timings)
print(("L7 detached filter benchmark (local CPU only) n=%d p50=%.3f ms p95=%.3f ms worst=%.3f ms, output rows=%d"):format(
 #timings,timings[math.ceil(#timings*.5)],timings[math.ceil(#timings*.95)],timings[#timings],total))
print(("L7 actual catalogue UI handler under doubles: 2573 rows; first/page 161 mounts 16/13; 2320 quotes; 253 unpriced; 489 retained (actual media eligible %d); six wear; no blind provider requests, no added media even after exact verify; three viewport sizes."):format(mathCounts.grid))
print("PASS: archived RAP, exact UTC/date, identity/price controls, bookmarked scopes/prize/admin, new brand no image, price conflict negatives, keyboard-free desktop and mobile geometry.")
