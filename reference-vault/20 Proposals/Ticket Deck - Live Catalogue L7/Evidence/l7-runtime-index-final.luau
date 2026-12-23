-- The explicit historic labels are separate from market class, sale state and wear.
local auditRoles=table.freeze({
 admin={nil,"Admin reference","admin"},staff={nil,"Staff program","staff"},
 prize={nil,"Contest prize","prize"},event={nil,"Event reference","event"},
})
local function roleFor(r)
 local role=roleRefs[r.id]
 if role and role[1]==r.nativeType then return role end
 local audited=indexById[r.id]
 if audited and audited.nativeType==r.nativeType then return auditRoles[audited.role] end
 return nil
end
local function classMatches(r,which)
 if which=="all" then return true end
 if which=="limited" then return r.status=="Limited" end
 if which=="limited_u" then return r.status=="Limited U" end
 if which=="off_sale" then return r.offSale==true end
 if which=="gear" then return r.nativeType==19 end
 return which=="historical" and historySeeds[r.id]~=nil
end
local function indexedRows(criteria,types,order)
 local rows={}
 local searchText=folded(criteria.keyword or "")
 local function add(r)
  if not classMatches(r,criteria.scope) or (types and criteria.id==nil and not types[r.nativeType]) then return end
  if criteria.id~=nil or searchText=="" then rows[#rows+1]=r;return end
  local role=roleFor(r)
  if searchText=="iconic" then
   if r.iconicFamily then rows[#rows+1]=r end
   return
  elseif searchText=="admin" then
   if role and role[3]=="admin" then rows[#rows+1]=r end
   return
  end
  if indexTokens[r.id]:find(searchText,1,true)
   or (historySeeds[r.id] and folded(historySeeds[r.id]):find(searchText,1,true))
   or (role and role[2]:lower():find(searchText,1,true)) then rows[#rows+1]=r end
 end
 if criteria.id~=nil then
  local r=indexById[string.format("%.0f",criteria.id)]
  if r then add(r) end
 else
  for _,id in ipairs(order=="rap" and indexRapOrder or indexOrder) do add(indexById[id]) end
 end
 return rows
end
local function localModel(criteria)
 local full=indexedRows(criteria,indexCategories[indexCategory].types,indexSort)
 return {criteria=criteria,indexed=true,full=full,head=1,tail=math.max(1,math.ceil(#full/PAGE_SIZE)),page=1,finished=true}
end
local function localPage(model)
 local rows={}
 local first=(model.page-1)*PAGE_SIZE+1
 for i=first,math.min(first+PAGE_SIZE-1,#model.full) do rows[#rows+1]=model.full[i] end
 return rows
end
