local Catalogue={}
local fixtures = {
    {"Harbor Cap",       1,1,18,       35},
    {"Marshlight Mask",   2,2,11,       55},
    {"Coral Headphones", 3,3, 5,       80},
    {"Solar Crown",      4,4, 4,      150},
    {"Glacier Forkhorns",  5,5, 3,      375},
    {"Brasswing Mantle", 6,6, 2,      750,true},
    {"Quaykeeper Tablet",   7,7, 1,    1_250},
    {"Willow Cap",       1,2,24,      120},
    {"Quarry Shades",    2,1, 9,       45},
    {"Tide Headphones",  3,4, 3,    2_700},
    {"Ember Crown",      4,7, 1,  837_500,true},
    {"Gullwing Visor",   5,3, 6,      840},
    {"Cobalt Mantle",    6,5, 2,   35_900},
    {"Vale Lantern",     7,6, 1,  131_500},
    {"Port Cap",         1,1,14,       25},
    {"Pier Shades",      2,4, 5,    1_500},
    {"Mist Headphones",  3,2, 8,      325,false,true},
    {"Gale Crown",       4,6, 1,  182_500,true},
    {"Drift Visor",      5,3, 5,    1_025},
    {"Twilight Mantle",  6,7, 1,1_425_000},
    {"Aurora Lantern",   7,5, 3,   27_500},
    {"Blackglass Signal",7,8,1,25000,true},
}
local references={}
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
