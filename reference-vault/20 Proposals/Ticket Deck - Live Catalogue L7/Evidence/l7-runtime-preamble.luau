-- Audited saved catalogue metadata. No data module can make a network call or award an item.
local indexById,indexOrder,indexRapOrder,indexKey,indexTokens,indexRap={}, {}, {}, {}, {}, {}
local function folded(str)
 if utf8.len(str)==#str then return str:lower() end
 local out={}
 for _,c in utf8.codes(str) do
  out[#out+1]=c<128 and string.char(c):lower() or (c==201 and "é" or utf8.char(c))
 end
 return table.concat(out)
end
local categories=table.freeze({
 [8]="Hat",[18]="Classic face",[19]="Gear",[41]="Hair",[42]="Face accessory",
 [43]="Neck",[44]="Shoulder",[45]="Front",[46]="Back",[47]="Waist",
 [67]="Jacket",[68]="Sweater",[72]="Dress or skirt",
})
for i=1,__L7_MODULE_COUNT__ do
 local child=script:FindFirstChild(("L7CatalogueData%02d"):format(i))
 assert(child and child:IsA("ModuleScript"),"Missing audited catalogue shard")
 for _,t in ipairs(require(child)) do
  local id,name,nativeType,status,offSale,hasResellers,iconicFamily,retained,alias,role,rap,observedUtc,receipt=t[1],t[2],t[3],t[4],t[5],t[6],t[7],t[8],t[9],t[10],t[11],t[12],t[13]
  local category=categories[nativeType]
  assert(not indexById[id] and category,"Invalid audited catalogue identity")
  local row=table.freeze({id=id,name=name,nativeType=nativeType,status=status,category=category,offSale=offSale,
   hasResellers=hasResellers,iconicFamily=iconicFamily,gridEligible=retained==true,role=role})
  indexById[id]=row
  indexKey[id]=folded(name)
  indexTokens[id]=indexKey[id].." "..folded(category.." "..status.." "..(iconicFamily or "").." "..(alias or ""))
  indexOrder[#indexOrder+1]=id
  indexRapOrder[#indexRapOrder+1]=id
  if rap then
   indexRap[id]=table.freeze({assetId=id,name=name,nativeType=nativeType,classicStatus=status,
    robloxReportedRap=rap,observedUtc=observedUtc,sourceSha256=receipt})
  end
 end
end
local function nameBefore(a,b)
 local ak,bk=indexKey[a],indexKey[b]
 return ak~=bk and ak<bk or (ak==bk and tonumber(a)<tonumber(b))
end
table.sort(indexOrder,nameBefore)
table.sort(indexRapOrder,function(a,b)
 local aRap,bRap=indexRap[a],indexRap[b]
 local av,bv=aRap and aRap.robloxReportedRap or -1,bRap and bRap.robloxReportedRap or -1
 if av~=bv then return av>bv end
 return nameBefore(a,b)
end)
table.freeze(indexById);table.freeze(indexOrder);table.freeze(indexRapOrder);table.freeze(indexTokens);table.freeze(indexRap)
local function savedRap(r)
 if type(r)~="table" then return nil end
 local q=indexRap[r.id]
 if not q or q.assetId~=r.id or q.name~=r.name or q.nativeType~=r.nativeType or q.classicStatus~=r.status then return nil end
 return q
end
