local Sources=require("./place_sources")
local function mod(k) return assert(loadstring(assert(Sources[k]),"="..k))() end
local P=mod("ReplicatedStorage/Shared/Protocol")
local S=mod("ServerScriptService/Services/InventoryService")
local Router=mod("ServerScriptService/Services/NetRouter")
local D=mod("ServerScriptService/Services/PlayerDataService")
local nTouch=0
local inv=S.new({Protocol=P,onMutate=function() nTouch+=1 end})
local profile={loaded=true,userId=12345,wallet={balance=123},recentById={},recentRequests={},inFlight=false,
	inventory={},invVersion=3,quoteVersion=4,stateRev=5,rateBuckets={},equipped={}}
local data=D.new({Protocol=P, isStudio=true})
data.get=function() return profile end
local router=Router.new({Protocol=P,PlayerDataService=data,InventoryService=inv,UpgradeService={},RebirthService={},EconomyService={},EquipService={}})
local step=0
local function sell(ids,version,id)
	step+=1
	return router:handle(12345,"SellAll",{requestId=id or ("bulk_test_"..step),quoteVersion=version or profile.invVersion,stackIds=ids})
end
local function seed(n)
	profile.inventory={}
	profile.wallet.balance=123
	profile.equipped={}
	for i=1,n do
		profile.inventory[i]={id=i,quantity=i+3,value=13+i,assetId=tostring(100000+i)}
	end
end
for _,n in ipairs({1,100,2081}) do
	seed(n)
	local expected,qty,count=0,0,0
	if n>1 then
		profile.inventory[2].locked=true
		profile.inventory[5].equipped=true
		profile.equipped={100011}
	end
	for id,row in pairs(profile.inventory) do
		if n==1 or not (id==2 or id==5 or id==11) then
			expected+=row.quantity*row.value;qty+=row.quantity;count+=1
		end
	end
	local rev=profile.invVersion
	local touches=nTouch
	local id="bulk_n_"..n
	local res=sell(nil,rev,id)
	assert(res.ok and res.data.payout==expected and res.data.soldQty==qty and res.data.soldStacks==count)
	assert(res.delta.balance==123+expected and #res.delta.removedStackIds==count and profile.wallet.balance==123+expected)
	assert(profile.invVersion==rev+1 and nTouch==touches+1)
	assert(inv:get(profile,1)==nil)
	if n>1 then assert(inv:get(profile,2) and inv:get(profile,5) and inv:get(profile,11)) end
	local again=sell(nil,rev,id)
	assert(again.ok and again.code=="DUPLICATE_IGNORED" and not again.delta)
	local empty=sell(nil)
	assert(empty.ok and empty.data.payout==0 and #empty.delta.removedStackIds==0 and profile.invVersion==rev+1 and nTouch==touches+1)
	print("PASS sale rows",n,count,qty,expected)
end
seed(20)
local start=profile.invVersion
assert(sell(nil,start-1).code=="STALE_QUOTE")
assert(profile.wallet.balance==123 and inv:get(profile,8))
local result=sell({1,4})
assert(result.ok and #result.delta.removedStackIds==2 and not inv:get(profile,1) and not inv:get(profile,4) and inv:get(profile,8))
assert(sell({[2]=2}).code=="INVALID_PAYLOAD")
assert(sell({2,2}).code=="INVALID_PAYLOAD")
assert(sell({-1}).code=="INVALID_PAYLOAD")
seed(3)
profile.wallet.balance=P.MAX_SAFE-60
local before=nTouch
assert(sell(nil).code=="CAPACITY_EXCEEDED" and nTouch==before and inv:get(profile,1) and inv:get(profile,3))
local function occurrence(s,n) local _,x=s:gsub(n,""); return x end
local scriptText=Sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
local done=assert(scriptText:match("doneSale=function%(q%)(.-)%-%- I2:"))
assert(occurrence(done,'awaitIntent%("SellAll"')==1 and not done:find('ipairs(q.ids)',1,true))
assert(scriptText:find('rows:applyServerQuantity(id,0)',1,true) and table.find(P.ClientEvents,"SellAll"))
assert(loadstring(scriptText,"=TicketDeckV4"))
print("PASS selected subset, stale quote, invalid IDs, overflow atomicity, no duplicate decrement, client dispatch wiring")


-- The active receipt retains Open Again metadata, but a full-stack inventory
-- sale consumes those units. Reacquiring that exact catalogue ID later does
-- not resurrect an old receipt action.
seed(3)
local receipt={id=77,caseId=1,qty=9,groups={{1,4,0},{2,3,0},{3,2,0}}}
profile.lastReceipt=receipt
profile.inventory[2].locked=true
local deltaResult=sell(nil)
assert(deltaResult.ok and deltaResult.delta.receiptSale==77)
assert(deltaResult.delta.soldGroups["1"]==4 and deltaResult.delta.soldGroups["3"]==2 and deltaResult.delta.soldGroups["2"]==nil)
assert(profile.lastReceipt==receipt and receipt.caseId==1 and receipt.qty==9)
assert(receipt.groups[1][3]==4 and receipt.groups[2][3]==0 and receipt.groups[3][3]==2)
assert(inv:get(profile,2).locked)
-- Internal service fixture for separately re-acquired units, no runtime grant.
profile.inventory[1]={id=1,quantity=100,value=14,assetId="100001"}
if inv.sellReceipt then
	local oldBalance=profile.wallet.balance
	local okSale,code=inv:sellReceipt(profile,77,1,profile.invVersion)
	assert(not okSale and code=="NOT_FOUND")
	assert(profile.wallet.balance==oldBalance and profile.inventory[1].quantity==100)
end
print("PASS Inventory Sell All consumes only sold grouped receipt units and cannot sell reacquired stock")

