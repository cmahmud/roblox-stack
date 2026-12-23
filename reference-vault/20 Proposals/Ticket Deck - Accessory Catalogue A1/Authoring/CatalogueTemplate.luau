local Catalogue={}
__STOCK__
local references=__REFERENCES__
local ids,keywords={},{}
local originals={}
local categories={"Caps","Face accessories","Headphones","Crowns","Visors","Wings and mantles","Gear"}
for i,f in ipairs(fixtures) do
 local a=table.freeze({id="original:"..string.lower(f[1]):gsub("[^%w]+","-"),name=f[1],category=i==5 and "Horns" or i==7 and "Cosmetic gear" or categories[f[2]],creator="Case Clicker prototype",rarity=f[3],inGameRap=f[5],art=f[2],role=({[2]="mask",[5]="horns",[7]="tablet"})[i],permission="original-local",availability="Local",playable=true,status="Original",thumbnail="Native viewport",model="Local geometry",equipment="Viewport only"})
 originals[i]=a;ids[a.id]=a
 keywords[a.id]=string.lower(a.name.." "..a.category.." "..a.creator)
end
for _,a in ipairs(references) do assert(not ids[a.id]);ids[a.id]=table.freeze(a);keywords[a.id]=string.lower(a.name.." "..a.category.." "..a.creator) end
Catalogue.stock=table.freeze(fixtures)
Catalogue.originals=table.freeze(originals)
Catalogue.research=table.freeze(references)
function Catalogue.find(id) return ids[id] end
function Catalogue.isPlayable(a)
 return type(a)=="table" and ids[a.id]==a and a.playable==true and a.permission=="original-local" and not a.robloxAssetId
end
function Catalogue.casePool()
 local p={}
 for i=1,7 do
  local a=originals[i]
  assert(Catalogue.isPlayable(a) and a.rarity==i and a.art==i)
  p[i]=table.freeze({a.name,a.rarity,a.inGameRap,id=a.id,art=a.art})
 end
 return table.freeze(p)
end
function Catalogue.query(raw,rarity)
 local result={}
 local needle=string.lower(raw or ""):sub(1,80)
 for _,group in ipairs({originals,references}) do
  for _,a in ipairs(group) do
   if (not rarity or rarity==0 or a.rarity==rarity)
       and string.find(keywords[a.id],needle,1,true) then
    result[#result+1]=a
   end
  end
 end
 return result
end
return table.freeze(Catalogue)
