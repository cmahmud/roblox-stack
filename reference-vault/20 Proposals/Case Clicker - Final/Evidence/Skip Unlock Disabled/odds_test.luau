local s=require("./place_sources")
local function mod(p) return assert(loadstring(assert(s[p])))() end
local cfg=mod("ServerScriptService/Config/CaseConfig")
local shards={}
for i=1,8 do shards[i]=mod(string.format("ServerScriptService/Config/RewardPools/Data%02d",i)) end
local reg=mod("ServerScriptService/Config/PoolRegistry").build(cfg,shards)
local rng=mod("ServerScriptService/Config/LootRng")
local pages,items=0,0
for _,luck in {0,1,77,100} do for c=1,7 do
	local probs,check,sum,n={},{},0,0
	local maxPage=0;local page=1
	repeat
		local v=rng.skipOddsPage(c,luck,page,reg)
		assert(v.ok and v.page==page and v.luck==luck and v.oddsVersion==rng.skipOddsVersion(luck) and #v.items<=24)
		maxPage=v.pageCount
		for _,it in v.items do
			assert(not probs[it.id] and it.probability>0 and it.probability<=1)
			assert(reg.byId[it.id].name==it.name and reg.byId[it.id].rarity~=8)
			probs[it.id]=it.probability;sum+=it.probability;n+=1
		end
		assert(v.totalItems>=n and (if page==maxPage then v.nextCursor==nil and v.totalItems==n else v.nextCursor==page+1));page+=1;pages+=1
	until page>maxPage
	assert(math.abs(sum-1)<1e-11 and n>0)
	local tw,total={},0
	for t,slots in ipairs(reg.tiers) do
		tw[t]=if luck==0 then #slots*reg.widths[c][t] else reg.odds[c][t]*((1+.013*luck)^(t-1))
		total+=tw[t]
	end
	local cursor=0
	for t,slots in ipairs(reg.tiers) do
		for _,row in slots do
			local w=reg.widths[c][t];if luck==0 and w>0 then
				assert(reg.atTicket(c,cursor+1)==row and reg.atTicket(c,cursor+w)==row)
				cursor+=w
			end
			local id=reg.rows[row].localId
			check[id]=(check[id] or 0)+tw[t]/total/#slots
		end
	end
	if luck==0 then assert(cursor==reg.total(c)) end
	for id,p in check do assert(math.abs(p-(probs[id] or 0))<1e-12) end
	items+=n
end end
assert(not rng.skipOddsPage(8,0,1,reg).ok)
assert(not rng.skipOddsPage(1,0,0,reg).ok)
assert(not rng.skipOddsPage(1,0,99999999,reg).ok)
assert(not rng.skipOddsPage(1,0,0/0,reg).ok)
local fake={rows={{localId=9,name="A"},{localId=10,name="B"}},tiers={{1,2,1}},widths={{1}},odds={{1}},total=function()return 3 end}
local dup=rng.skipOddsPage(1,0,1,fake).items[1]
assert(dup.id==9 and math.abs(dup.probability-2/3)<1e-10)
local ok=pcall(function() assert(math.abs(dup.probability-.5)<1e-10,"intentional deduplication error") end)
assert(not ok)
assert(loadstring(s["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]))
print("28 case/luck matrices; "..pages.." pages; "..items.." item probabilities; invalid requests rejected; negative control caught; exact TicketDeck compiles.")
