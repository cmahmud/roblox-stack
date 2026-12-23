local S=require("./place_sources")
local code=S["ServerScriptService/Services/EntitlementService"]
local actual=assert(loadstring(code))()
local badCode,count=code:gsub("local TIMED_RETRY_SECONDS=30","local TIMED_RETRY_SECONDS=0",1)
assert(count==1)
local negative=assert(loadstring(badCode))()
local function run(Ent)
	local now,mono,id=10000000,0,0
	local uid,sku=15,3749185044
	local active={UserId=uid}
	local store,queue,prompts={}, {},0
	local open,quote,policy,failPrompt=true,50,false,false
	local afterWrite,failWrite=nil,false
	local function delay(sec,f) queue[#queue+1]={at=now+sec,f=f} end
	local function time(s)
		local stop=now+s
		while true do
			local i,earliest=nil,stop+1
			for j,v in ipairs(queue) do
				if v.at<=stop and v.at<earliest then i,earliest=j,v.at end
			end
			if not i then break end
			mono+=math.max(0,earliest-now);now=math.max(now,earliest)
			table.remove(queue,i).f()
		end
		mono+=stop-now;now=stop
	end
	local function make(offerApproved)
		return Ent.newSkipUnlock({
			active=function(p) return p==active end, player=function(n) return n==uid and active or nil end,
			configured=true,offerApproved=offerApproved,productId=sku,timed=true,fixedPrice=50,
			clock=function()return mono end,unix=function()return now end,delay=delay,spawn=function(f)f()end,
			version=function()return "v1:l0" end,legacy=function()return false end,
			policy=function()if policy=="err" then error("Policy unavailable") end return {ArePaidRandomItemsRestricted=policy} end,
			read=function(u)return store[u] end, update=function(u,f)
				local latest=f(store[u])
				if failWrite then error("DataStore unavailable") end
				if latest then store[u]=latest end
				if afterWrite then local callback=afterWrite;afterWrite=nil;callback() end
				return latest
			end,
			makeId=function() id+=1;return tostring(id) end,
			isOnSale=function(skuChecked) return skuChecked==sku and open and quote==50 end,
			prompt=function(p,skuChecked)
				assert(p==active and skuChecked==sku)
				prompts+=1
				if failPrompt then error("Native outcome ambiguous") end
			end,
		})
	end
	local function r(n,product,user) return {PlayerId=user or uid,ProductId=product or sku,PurchaseId=n} end
	local function request(s,price) return s.request(active,"v1:l0",price or 50) end
	local s=make(true);s.join(active)
	assert(not request(s).ok and prompts==0,"odds must be shown first")
	s.disclosed(active,"v1:l0")
	for _,badPolicy in ipairs({true,"false","err",0}) do policy=badPolicy;assert(not request(s).ok and prompts==0) end
	policy=false
	assert(not request(s,49).ok and not request(s,"50").ok and prompts==0,"never accept an altered price")
	quote=51;assert(not request(s).ok and prompts==0,"stale dashboard price")
	quote=50;open=false;assert(not request(s).ok and prompts==0,"platform off-sale")
	open=true
	assert(request(s).ok and prompts==1 and not s.status(active).owned)
	local persisted=store[uid].intent.id
	assert(s.status(active).promptOpen and s.status(active).retryAt==now+30,"durable timed lease")
	s.promptClosed(active)
	assert(store[uid].intent.id==persisted and not s.status(active).promptOpen and not s.status(active).owned,"closing alone neither clears a lease nor buys anything")
	time(29);assert(not request(s).ok and prompts==1,"retry remains locked before deadline")
	time(1);assert(s.status(active).ready and request(s).ok and prompts==2,"native close permits explicit retry at deadline")
	time(75);assert(not request(s).ok and prompts==2,"never duplicate a still-open prompt, even after durable cooldown")
	s.leave(active);active={UserId=uid};s.join(active);s.disclosed(active,"v1:l0")
	assert(request(s).ok and prompts==3,"lost close signal recovers on a new session")
	local latestIntent=store[uid].intent.id
	assert(s.receipt(r("late-first")) and store[uid].expiresAt==now+3600 and store[uid].intent.id==latestIntent,"late receipt cannot clear the newer purchase latch")
	assert(s.status(active).promptOpen and not request(s).ok and prompts==3,"receipt does not mean prompt closed")
	assert(s.receipt(r("late-first")) and store[uid].receiptCount==1)
	assert(not s.receipt(r("other-sku",sku+1)) and not s.receipt(r("bad-user",sku,-7)))
	s.promptClosed(active);local retained=store[uid].expiresAt
	assert(s.receipt(r("second")) and store[uid].expiresAt==retained+3600)
	policy="err"
	time(26);assert(not s.canUse(active,false),"policy outage fails closed while paid value persists")
	assert(store[uid].expiresAt==retained+3600)
	s.leave(active);active=nil
	assert(s.receipt(r("offline")) and store[uid].expiresAt==retained+7200,"valid paid receipt survives disconnect and policy failure")
	assert(s.receipt(r("offline")) and store[uid].receiptCount==3)
	active={UserId=uid};policy=false
	local stopped=make(false);stopped.join(active);stopped.disclosed(active,"v1:l0")
	assert(not request(stopped).ok and stopped.canUse(active,false))
	failWrite=true
	assert(not stopped.receipt(r("storage-failure")) and store[uid].receiptCount==3);failWrite=false
	assert(stopped.receipt(r("storage-failure")) and store[uid].receiptCount==4)
	local paid=store[uid].expiresAt
	afterWrite=function() assert(stopped.receipt(r("nested-six"))) end
	assert(stopped.receipt(r("older-five")) and store[uid].receiptCount==6 and stopped.status(active).expiresAt==paid+7200)
	stopped.leave(active);active={UserId=uid};time(31)
	s.join(active);s.disclosed(active,"v1:l0");failPrompt=true
	assert(not request(s).ok and prompts==4 and s.status(active).promptOpen,"ambiguous prompt failure blocks another attempt in same session")
	s.leave(active);active={UserId=uid};s.join(active);s.disclosed(active,"v1:l0")
	assert(not request(s).ok and prompts==4,"disconnect does not erase a fresh lease")
	failPrompt=false;time(30)
	assert(request(s).ok and prompts==5,"retry survives ambiguous failure/rejoin")
end
run(actual)
local ok,msg=pcall(run,negative)
assert(not ok and msg:find("durable timed lease",1,true),"intentional zero-lease mutation must fail the real lease test")
print("PASS hourly 50 Robux/odds/policy checks, native prompt-close-only, bounded cancellable retry, ambiguous disconnect recovery, no double prompt, late/offline/idempotent receipts, storage failure, out-of-order replies, and zero-lease failing control")
