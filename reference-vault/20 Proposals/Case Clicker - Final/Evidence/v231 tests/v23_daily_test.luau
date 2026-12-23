-- Regression: run with rbx-headless --empty --jobs 2, next to the exact build's place_sources.luau.
local source=require("./place_sources")
local function mod(k) return assert(loadstring(assert(source[k]),"="..k))() end
local P=mod("ReplicatedStorage/Shared/Protocol")
local Data=mod("ServerScriptService/Services/PlayerDataService")
local Ad=mod("ServerScriptService/Services/DataStoreAdapter")
local Net=mod("ServerScriptService/Services/NetRouter")
local Settings=mod("ReplicatedStorage/Shared/SettingsSchema")
local DAY=86400
local now=21000*DAY+DAY-1
local real=Ad.newMemory({backing={},storeName="normal"})
local fake=Ad.newMemory({backing={},storeName="simulation"})
local data=Data.new({Protocol=P,SettingsSchema=Settings,clock=function() return now end,logger=function() end,isStudio=true,
	adapter=real,studioNegativeAdapter=fake,jobId="daily",placeId=1234,useDataStore=true})
local net=Net.new({Protocol=P,PlayerDataService=data,EconomyService={},InventoryService={},UpgradeService={},RebirthService={},EquipService={}})
local function eq(a,b,what) assert(a==b,what..": "..tostring(a).." vs "..tostring(b)) end
local uid=705
local profile=assert(data:loadAsync(uid))
local function claim(id,extra)
	local body=extra or {}
	body.requestId=id
	return net:handle(uid,"ClaimDaily",body)
end
local function checkBalance(v,m) eq(profile.wallet.balance,v,m) end
local rewards=P.DailyCaseBux
local base=profile.wallet.balance
eq(data:snapshot(profile).daily.streak,0,"fresh streak")
-- Source clock and amounts are not client arguments. Even a valid-looking date cannot change the server day.
local bad=claim("client_time_0",{serverUnix=now+DAY*20,amount=1000000})
eq(bad.code,P.Codes.INVALID_PAYLOAD,"client clock rejected"); checkBalance(base,"no forged time payout")
local one=claim("daily_test_1")
assert(one.ok);eq(one.delta.daily.serverUnix,now,"server timestamp");eq(one.delta.daily.streak,1,"day one");eq(one.delta.daily.lastDay,21000,"UTC date")
checkBalance(base+rewards[1],"day one balance")
eq(data:snapshot(profile).daily.streak,1,"snapshot")
for i=1,50 do
	local a=claim("distinct_"..tostring(i))
	assert(not a.ok and a.code==P.Codes.DAILY_CLAIMED,"second click cannot pay")
end
eq(claim("daily_test_1").code,P.Codes.DUPLICATE_IGNORED,"exact replay")
checkBalance(base+rewards[1],"50 rapid clicks stay once")
now+=1
local two=claim("next_day_2");assert(two.ok);eq(profile.daily.streak,2,"midnight UTC")
local balance=base+rewards[1]+rewards[2]
for i=3,8 do
	now+=DAY
	assert(claim("week_day_"..tostring(i)).ok)
	eq(profile.daily.streak,i,"streak counts beyond one week")
	balance+=rewards[((i-1)%7)+1];checkBalance(balance,"week reward")
	if i==7 then assert(rewards[7]>rewards[6],"seventh is bigger") end
end
eq(claim("repeat_day8").code,P.Codes.DAILY_CLAIMED,"cycle restart still one per day")
local saved=assert(data:serializeForSave(profile))
local clone=assert(data:deserializeProfile(uid,saved));eq(clone.daily.streak,8,"streak round-trip");eq(clone.daily.lastDay,profile.daily.lastDay,"date round-trip")
local old=table.clone(saved);old.daily=nil
local oldProfile=data:deserializeProfile(uid,old);eq(oldProfile.daily.lastDay,-1,"existing profile migration");eq(oldProfile.daily.streak,0,"old streak zero");eq(oldProfile.wallet.balance,profile.wallet.balance,"old wallet preserved")
local broken=table.clone(saved);broken.daily={lastDay=21000,streak=-1}
assert(not pcall(function() data:deserializeProfile(uid,broken) end),"malformed ledger must not reset itself")
now+=2*DAY
local _,can,current,day=P.dailyView(profile.daily.lastDay,profile.daily.streak,now)
assert(can);eq(current,0,"missed date no longer displays old streak");eq(day,1,"week resets")
assert(claim("after_gap_01").ok);eq(profile.daily.streak,1,"missed date resets");checkBalance(balance+rewards[1],"gap award")
assert(data:unloadAndSaveAsync(uid));profile=assert(data:loadAsync(uid));eq(profile.daily.streak,1,"saved rejoin")
eq(claim("rejoin_same").code,P.Codes.DAILY_CLAIMED,"no rejoin farming")
now+=DAY;local prior=profile.daily.lastDay
profile.wallet.balance=P.MAX_SAFE;eq(claim("full_wallet").code,P.Codes.CAPACITY_EXCEEDED,"precision guard");eq(profile.daily.lastDay,prior,"full wallet doesn't consume claim")
local n=assert(data:loadAsync(-2300));local a=net:handle(-2300,"ClaimDaily",{requestId="negative_user"});assert(a.ok)
assert(data:unloadAndSaveAsync(-2300));assert(not real:rawPeek("u_-2300"),"negative Studio Id must not reach real adapter");assert(fake:rawPeek("u_-2300"),"negative profile saved to memory only")
print("PASS v23_daily: authoritative midnight, 50 duplicate days, replay, rollover, 7-day wrap, gap, migration, conservation, negative Studio adapter and save/rejoin")

-- Exercise the actual mounted client closure with virtual frame/event adapters. This is not a Studio screenshot.
do
	local client=source["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
	local a=assert(client:find("-- Daily lives outside",1,true))
	local b=assert(client:find("-- RC2b v1.7.4:",a,true))
	local registry, callbacks, laid={}, {}, {}
	local function stub(name,parent)
		local o={Name=name,Parent=parent,Visible=true,Active=true,AbsoluteSize=Vector2.new(390,760)}
		o.Activated={Connect=function(_,fn) callbacks[o]=fn end}
		registry[name]=o
		if parent then parent[name]=o end
		return o
	end
	local ui=stub("SafeCanvas")
	local scale=100
	local settings={model={get=function() return scale end}}
	local reducedMotion,animationCount,sounds=true,0,0
	local nowLocal=0
	local uid2=706
	local user=assert(data:loadAsync(uid2))
	local pending
	local seq=0
	local env={
		root=ui,sf=stub("TicketDeck"),settings=settings,NetProtocol=P,resyncLocked=false,
		button=function(parent,n) return stub(n,parent) end,
		frame=function(parent,n) return stub(n,parent) end,
		crease=function() end,
		label=function(parent,n,v) local o=stub(n,parent);o.Text=v;return o end,
		box=function(o,x,y,w,h) laid[o]={x,y,w,h};o.Position=UDim2.fromOffset(x,y);o.Size=UDim2.fromOffset(w,h) end,
		C=Color3.fromHex,compact=function(n) return n==2500 and "2,500" or tostring(n) end,
		reduced=function()return reducedMotion end,
		tween=function()animationCount+=1 end,play=function() sounds+=1 end,
		task={spawn=function() end},os={clock=function()return nowLocal end},
		Instance={new=function(n)return stub(n) end},
		sendIntent=function(endpoint,args,opts)
			assert(endpoint=="ClaimDaily");assert(next(args)==nil,"client may not submit an amount/date")
			seq+=1
			pending=function()
				local res=net:handle(uid2,endpoint,{requestId="ui_daily_"..seq})
				if res.delta then settings.dailyState(res.delta.daily) end
				opts.callback(res)
			end
		end,
	}
	setmetatable(env,{__index=getfenv()})
	local fn=assert(loadstring(client:sub(a,b-1),"daily_ui"));setfenv(fn,env);fn()
	assert(not registry.DailyButton.Visible,"badge unavailable before snapshot")
	settings.dailyState(data:snapshot(user).daily);assert(registry.DailyButton.Visible and registry.Claimable.Visible)
	callbacks[registry.DailyButton]();assert(registry.DailyRewards.Visible and not registry.DailyButton.Visible)
	assert(registry.Reward.Text:find("2,500",1,true),"today amount")
	local claimButton=registry.Claim
	callbacks[claimButton]();callbacks[claimButton]()
	eq(seq,1,"pending repeated tap coalesced")
	pending()
	assert(not claimButton.Active and not registry.Claimable.Visible)
	assert(registry.Reward.Text:find("Collected +2,500",1,true),"server receipt amount")
	eq(animationCount,0,"Reduced Motion suppresses claim tween")
	nowLocal+=3;settings.dailyLayout(360,640,false)
	assert(registry.Reward.Text:find("Next claim in",1,true),"countdown follows receipt")
	for _,device in ipairs({{360,640,90},{390,844,115},{667,290,115},{1920,1080,100}}) do
		scale=device[3];settings.dailyLayout(device[1],device[2],false)
		local panel=registry.DailyRewards
		for i=1,7 do
			local bounds=assert(laid[registry["Day"..i]])
			assert(bounds[1]>=0 and bounds[1]+bounds[3]<=panel.Size.X.Offset)
			assert(bounds[2]+bounds[4]<laid[claimButton][2],"calendar cannot overlap claim")
		end
		assert(panel.Size.X.Offset*registry.UIScale.Scale<=device[1]-15 and panel.Size.Y.Offset*registry.UIScale.Scale<=device[2]-11)
	end
	settings.dailyLayout(390,844,true)
	assert(not registry.DailyRewards.Visible and not registry.DailyButton.Visible,"another modal hides daily panel")
	settings.dailyLayout(390,844,false);callbacks[registry.DailyButton]()
	now+=DAY;settings.dailyState(data:snapshot(user).daily);reducedMotion=false
	callbacks[claimButton]();pending()
	eq(animationCount,1,"standard mode runs claim effect")
	assert(sounds>=2)
	callbacks[registry.Close]();assert(not registry.DailyRewards.Visible)
	print("PASS daily mounted UI fixture: badge, layout bounds, server payout receipt, tap coalescing, UTC countdown, reduced/normal presentation")
end

