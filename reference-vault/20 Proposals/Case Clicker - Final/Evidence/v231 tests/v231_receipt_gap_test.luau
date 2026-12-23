-- Execute the production receipt dispatcher, intent timeout, revision handling,
-- snapshot restore and lock release in a deterministic transport fixture.
local sources=require("./place_sources")
local hud=assert(sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"])
local function between(first,last)
	local a=assert(hud:find(first,1,true),first)
	local b=assert(hud:find(last,a+1,true),last)
	return hud:sub(a,b-1)
end
local receipt=between("local function makeBatchResultQueue(","local function batchSummary(w,h)")
local networking=between("local function sendIntent(endpoint","local function resolveOpenRequestId")
local resume=between("surface.receiptActionsBusy=function()","surface.repeatCase=function")
local stream=between("local function releaseAllLocks()","NetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)")
local function loadClient(queueSource)
	local prefix=[=[
return function(env)
	local task={
		defer=function(fn) env.defer(0,fn) end,
		delay=env.defer,
		spawn=function(co,...)
			local ok,err=coroutine.resume(co,...);assert(ok,tostring(err))
		end,
	}
	local os={clock=env.now}
	local NetProtocol={MAX_SAFE=9007199254740991,INTENT_TIMEOUT_SECONDS=env.timeout,Messages={}}
	local sf={SetAttribute=function() end}
	local settings={}
	local upgrade={}
	local netToastHook=nil
	local pendingIntents={}
	local resyncLocked=false
	local openInFlight=false
	local pendingOpenRequestId,pendingOpenIntent,pendingOpenAbandoned,clientRefreshQuantity
	local surface={}
	local seenAckRequestIds={}
	local serverEquipped={}
	local serverStateRev=40
	local serverInvVersion=0
	local serverLastReceipt=env.receipt
	local lastPresentedReceiptId=env.receipt.id
	local function markAckSeen(id) seenAckRequestIds[id]=true end
	local repeatOpen={}
	local inventorySurface={rebirthData=function() return env.rows end}
	local NetRE={Sell={FireServer=function(_,p) env.send(p) end}}
	local function newRequestId() return env.newId() end
	local function active() return true end
	local function compact(v) return tostring(v) end
	local function soundMotion() env.sound+=1 end
	local function saleConfirmEnabled() return false end
	local function netErrorText(c) return c end
	local function showNetError(c) env.errors[#env.errors+1]=c end
	local function startSnapshotRetryLoop() env.polls+=1 end
	local function stopSnapshotRetryLoop() end
	local function layout() end
]=]
	local ending=[=[
	return {
		queue=batchActions,
		buy=function(id) queueBatchAction(serverLastReceipt,"Sell",id) end,
		stream=applyStreamMessage,
		state=function() return resyncLocked,serverInvVersion,pendingIntents end,
	}
end
]=]
	return assert(loadstring(prefix..networking..queueSource..resume..stream..ending))()
end
local function fixture(holdsPastTimeout,queueSource,lateCommit)
	local now,sequence=0,0
	local jobs={}
	local function defer(d,fn)
		sequence+=1;jobs[#jobs+1]={now+d,sequence,fn}
	end
	local function advance(to)
		while true do
			table.sort(jobs,function(a,b) return a[1]<b[1] or (a[1]==b[1] and a[2]<b[2]) end)
			local job=jobs[1]
			if not job or job[1]>to then now=to;return end
			table.remove(jobs,1);now=job[1]
			local ok,err=coroutine.resume(coroutine.create(job[3]));assert(ok,tostring(err))
		end
	end
	local r={id=71,groups={{901,1,0},{902,1,0},{903,1,0}}}
	local current={}
	for n=901,903 do current[n]={id=n,officialCopy={assetId="example_"..n}} end
	local snapshotLoaded=0
	local model={}
	function model:get(id) return current[id] end
	function model:replaceFromServer(inv,version)
		current=inv;snapshotLoaded=version
	end
	function model:applyServerQuantity(id,count) assert(count==0);current[id]=nil end
	local env={
		timeout=if holdsPastTimeout then 0.5 else 5,
		now=function() return now end,defer=defer,
		receipt=r,rows=model,polls=0,errors={},sound=0,
	}
	local trace,observed,paid={},{},{}
	local counter=0
	env.newId=function() counter+=1;return "receipt_gap_"..counter end
	local app
	local quoted,serverRev=0,42
	env.send=function(payload)
		local cmd=#trace+1
		trace[cmd]=payload
		assert(payload.receiptId==r.id)
		assert(payload.quoteVersion==quoted,"next action used stale inventory")
		assert(not paid[payload.requestId],"duplicate mutation")
		if lateCommit and cmd==1 then
			-- Deliberate lost acknowledgement and a server commit AFTER client timeout.
			defer(.72,function()
				assert(#trace==1 and not paid[payload.requestId],"advanced before the late commit")
				paid[payload.requestId]=payload.stackId-800
				quoted+=1
			end)
			return
		end
		paid[payload.requestId]=payload.stackId-800
		quoted+=1
		if cmd>1 then
			assert(snapshotLoaded==1,"second dispatch preceded authoritative snapshot")
			serverRev+=1
		end
		local rev,inv=serverRev,quoted
		defer(.25,function()
			app.stream({stateRev=rev,invVersion=inv,quoteVersion=inv,batchRows={},batchRemoved={payload.stackId},
				receiptSale=r.id,soldGroups={[tostring(payload.stackId)]=1},
				ack={ok=true,code="OK",endpoint="Sell",requestId=payload.requestId,
					data={receiptId=r.id,receiptSaleItem=payload.stackId,payout=paid[payload.requestId]}}})
		end)
	end
	app=loadClient(queueSource)(env)
	app.queue.watch=function()
		local last=app.queue.last
		if last then observed[#observed+1]=last.message end
	end
	app.buy(901);app.buy(902);app.buy(903)
	advance(.49)
	local locked,version,pending=app.state()
	if lateCommit then
		assert(not locked and version==0 and env.polls==0 and #trace==1 and not paid[trace[1].requestId])
		advance(.60)
		assert(app.state() and #trace==1 and app.queue:size()==2 and not paid[trace[1].requestId],
			"timeout did not fence the next row before the late server commit")
	else
		assert(locked and version==0 and env.polls==1 and #trace==1)
	end
	assert(pending[trace[1].requestId] and app.queue:size()==(lateCommit and 2 or 3) and env.sound==0,"unconfirmed action must not settle/add FX")
	if holdsPastTimeout then
		advance(.85)
		assert(app.state() and #trace==1 and app.queue:size()==2 and not app.queue.current,
			"an accepted queued action was lost during recovery")
	end
	serverRev=43
	app.stream({msgType="snapshot",stateRev=43,invVersion=1,quoteVersion=1,
		processedRequestIds={trace[1].requestId},lastReceipt={id=r.id,groups={{901,1,1},{902,1,0},{903,1,0}}},
		inventory={[902]=current[902],[903]=current[903]}})
	advance(2)
	local isLocked,v=app.state()
	assert(not isLocked and v==3 and #trace==3 and app.queue:size()==0 and env.sound==2)
	assert(trace[1].stackId==901 and trace[2].stackId==902 and trace[3].stackId==903)
	assert(paid[trace[1].requestId]+paid[trace[2].requestId]+paid[trace[3].requestId]==306)
	for _,status in ipairs(observed) do
		assert(not status:find("SOLD  +0",1,true) and not status:find("SOLD  +101",1,true))
		assert(not status:find("Not sent while",1,true))
	end
end
fixture(false,receipt)
fixture(true,receipt)
fixture(true,receipt,true)
local bad,n=receipt:gsub("if self%.current or %(ready and not ready%(%)%) then return end","if self.current then return end",1)
assert(n==1 and not pcall(fixture,true,bad),"negative control: timeout without pause drops queued receipt inputs")
assert(not pcall(fixture,true,bad,true),"negative control: timeout without pause drops late-commit actions")
print("PASS lost acknowledgment followed by late server commit after timeout; production gap suppression, real snapshot/timeout path, paused FIFO survives short and long recovery, exact once, no unknown payout FX; drop control failed as expected")

