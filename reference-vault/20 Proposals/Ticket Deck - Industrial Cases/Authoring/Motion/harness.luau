local Motion=(function()
-- Ticket Deck / Cases opening: deterministic, presentation only.
local RunService = game:GetService("RunService")
local Motion = {}

-- Times are seconds from confirmed preview. Lid = hinge start; reel = start of belt;
-- lock = winning artwork reaches the fixed pointer; finish = reward handoff.
-- pitch/gain tint local bundled cues only. Mass affects the 3D recoil transform.
local profiles = {
	Common    = {a=.12,b=.23,lid=.28,reel=.64,lock=2.35,finish=2.64,pitch=1.12,mass=.36,mode="paired-catch",heat=.22},
	Uncommon  = {a=.10,b=.29,lid=.32,reel=.69,lock=2.44,finish=2.76,pitch=1.22,mass=.32,mode="offset-catch",heat=.30},
	Rare      = {a=.14,b=.20,lid=.26,reel=.62,lock=2.42,finish=2.75,pitch=1.01,mass=.59,mode="linked-clamps",heat=.40},
	Epic      = {a=.16,b=.30,lid=.34,reel=.75,lock=2.55,finish=2.91,pitch=1.18,mass=.48,mode="rotary-release",heat=.52},
	Legendary = {a=.15,b=.35,lid=.40,reel=.86,lock=2.62,finish=3.04,pitch=.84,mass=.81,mode="heavy-bolt",heat=.62},
	Mythical  = {a=.11,b=.31,lid=.34,reel=.76,lock=2.62,finish=3.03,pitch=1.09,mass=.29,mode="sliding-sleeve",heat=.72},
	Ultimate  = {a=.16,b=.39,lid=.45,reel=.94,lock=2.80,finish=3.23,pitch=.76,mass=1,mode="bilateral-dogs",heat=.77},
}
local order = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local reducedEnd = .20
local minTickInterval = 1/9
local tickGate = .035
local function limit(x) return math.clamp(x,0,1) end
local function ease(x) return x*x*(3-2*x) end
local function smooth(a,b,t) return ease(limit((t-a)/(b-a))) end
local function cubic(x) return 1-(1-x)^3 end
local function gate(t) return 1-ease(limit(t)) end

local function forTier(tier)
	if typeof(tier) == "number" then return profiles[order[tier]] or profiles.Common end
	return profiles[tier] or profiles.Common
end
function Motion.Profile(tier) return table.clone(forTier(tier)) end
function Motion.Duration(tier,reduced) return if reduced then reducedEnd else forTier(tier).finish end

-- Normalized sample fields: latchA/latchB, latch, lid, lift, reel, landing, settle,
-- light, spark, reward are [0,1]; shake is signed [-1,1]. The reel endpoints are
-- exactly 0 and 1; multiply by current-layout start/end Δ to keep the winner pinned.
-- light is a warm in-case rig intensity, spark only a short masked dust plume.
-- No shader, full-screen flash or camera motion should be attached to either value.
-- "mode" is per-tier creative intent (pivot rig interpretation is a renderer choice).
function Motion.Sample(tier,elapsed,reduced)
	local p=forTier(tier)
	local t=math.max(0,elapsed)
	if reduced then
		local reward=smooth(.085,reducedEnd,t)
		-- Direct still-open pose on alternate static frame; no mechanical transform
		-- interpolation, lift, scroll, brightening, or transient particles.
		return {elapsed=t,latchA=1,latchB=1,latch=1,lid=1,lift=1,reel=1,reelFrame=1,
			landing=1,settle=1,light=0,spark=0,reward=reward,shake=0,mode=p.mode,
			phase=if t>=reducedEnd then "done" else "reduced",reduced=true}
	end
	local a=smooth(p.a,p.a+.065,t)
	local b=smooth(p.b,p.b+.075,t)
	local rawLid=limit((t-p.lid)/(p.reel-p.lid))
	local lid=if p.mode=="heavy-bolt" or p.mode=="bilateral-dogs"
		then ease(rawLid) else 1-(1-rawLid)^2
	local lift=smooth(p.lid+(p.reel-p.lid)*.51,p.reel+.18,t)
	local v=limit((t-p.reel)/(p.lock-p.reel))
	-- A slight 45–135 ms lead-in into smooth inertial cubic deceleration. Instead
	-- of tweening percentages in pieces, the one curve has equal slope at the join.
	local acceleration=.075
	local junction=3*acceleration/(2+acceleration)
	local reel=if v<acceleration then junction*(v/acceleration)^2 else
		junction+(1-junction)*cubic((v-acceleration)/(1-acceleration))
	local landing=smooth(p.lock-.16,p.lock,t)
	local settle=smooth(p.lock,p.finish,t)
	local valley=smooth(p.lid,p.reel+.03,t)*(1-smooth(p.lock,p.finish,t))
	local light=limit(p.heat*(.62*valley+.19*settle))
	local dust=limit((p.heat+.14)*smooth(p.lid+.025,p.lid+.095,t)*gate((t-(p.lid+.10))/.26))
	local n=t-p.b
	local shake=if n<=0 or n>.25 then 0 else p.mass*math.sin(n*38)*math.exp(-n*18)
	return {elapsed=t,latchA=a,latchB=b,latch=(a+b)*.5,lid=lid,lift=lift,reel=reel,reelFrame=v,
		landing=landing,settle=settle,light=light,spark=dust,reward=smooth(p.lock+.035,p.finish,t),
		shake=shake,mode=p.mode,phase=if t>=p.finish then "done" elseif t>=p.lock then
			"settle" elseif t>=p.reel then "reel" elseif t>=p.lid then "hinge" else "latch",reduced=false}
end

-- Begin({tier=string|1..7,reduced=bool,ticks=number,callbacks={
--   frame(frame), sound(cue,pitch,gain), complete(reason), hush()
-- }}) -> controller with :Skip(), :Reduce(), :Cancel(), :LastFrame(), :IsActive()
-- Any orientation/wallet/layout rebuild may reapply controller:LastFrame() to
-- a replacement renderer; never restart the clock, result, or sound sequence.
-- "ticks" = number of center distances crossed from starting item to winner
-- (16 default). No negative drift, no wrap and no fake near-miss.
function Motion.Begin(config)
	local p=forTier(config.tier)
	local cb=config.callbacks
	local ticks=math.clamp(math.floor(config.ticks or 16),1,64)
	local reduced=config.reduced==true
	local life=true
	local conn
	local elapsed=0
	local emitted={}
	local lastTick=-math.huge
	local tickIndex=0
	local lastFrame
	local controller={}
	local function slot(t,id,pitch,gain)
		if elapsed<t or emitted[id] or not life then return end
		emitted[id]=true
		-- Do not play late hinge cues over an already-visible later phase after a
		-- large frame hitch. Actual terminal reward remains correct regardless.
		if elapsed-t<.19 and cb.sound then cb.sound(id,pitch,gain) end
	end
	local function disconnect()
		if conn then conn:Disconnect();conn=nil end
	end
	local function stepFrame(t)
		lastFrame=Motion.Sample(config.tier,t,reduced)
		cb.frame(lastFrame)
		return lastFrame
	end
	local function finish(reason,alreadyFramed)
		if not life then return end
		life=false
		disconnect()
		if reason~="natural" and cb.hush then cb.hush() end
		if not alreadyFramed then stepFrame(Motion.Duration(config.tier,reduced)) end
		cb.complete(reason)
	end
	function controller:Cancel()
		if not life then return end
		life=false
		disconnect()
		if cb.hush then cb.hush() end
	end
	function controller:Skip() finish("skip",false) end
	function controller:Reduce()
		if not life or reduced then return end
		reduced=true
		elapsed=0
		if cb.hush then cb.hush() end
		stepFrame(0)
	end
	function controller:LastFrame() return lastFrame end
	function controller:IsActive() return life end
	local function step(dt)
		if not life then return end
		elapsed+=math.max(0,dt)
		local f=stepFrame(elapsed)
		if not life then return end
		if not reduced then
			slot(p.a,"catchA",p.pitch*1.16,.22)
			slot(p.b,"catchB",p.pitch*.88,.31)
			slot(p.lid+.065,"hinge",p.pitch*.84,.19+p.mass*.12)
			local n=math.min(ticks-1,math.floor(f.reel*ticks+.00001))
			if n>tickIndex then
				tickIndex=n -- never replay skipped ticks after a hitch or rAF pause
				if elapsed-lastTick>=minTickInterval and elapsed<p.lock-tickGate and cb.sound then
					lastTick=elapsed
					cb.sound("tick",p.pitch*(1.18-.21*f.reel),.13+.035*f.landing)
				end
			end
			slot(p.lock,"seat",p.pitch,.38)
			if p.finish-p.lock>.30 then slot(p.lock+.145,"accent",p.pitch*1.26,.17) end
		end
		if f.phase=="done" then finish("natural",true) end
	end
	stepFrame(0)
	if life then conn=(config.clockSignal or RunService.RenderStepped):Connect(step) end
	return controller
end

-- Local previews use files shipped with Roblox Studio; no network asset IDs.
-- Independent pooled short voices so a playing latch doesn't cut the next one.
-- Mute treats failures conservatively. It should read the HUD's existing toggle.
local click = "rbxasset://sounds/volume_slider.ogg"
local thunk = "rbxasset://sounds/action_jump_land.mp3"
local cueSource={catchA=click,catchB=click,hinge=thunk,tick=click,seat=thunk,accent=click}
local gainScale={catchA=.81,catchB=.82,hinge=.66,tick=.62,seat=.72,accent=.7}
function Motion.MakeAudio(parent, mutedGetter)
	local api={}
	local voices={}
	local cursor={}
	local destroyed=false
	for name,id in pairs(cueSource) do
		voices[name]={}
		for i=1,(if name=="tick" then 3 else 1) do
			local sound=Instance.new("Sound")
			sound.Name="Cases_"..name..i
			sound.SoundId=id
			sound.Volume=0
			sound.Parent=parent
			table.insert(voices[name],sound)
		end
	end
	function api:Stop()
		for _,bank in pairs(voices) do
			for _,sound in ipairs(bank) do sound:Stop() end
		end
	end
	function api:Play(cue,pitch,gain)
		local bank=voices[cue]
		if destroyed or not bank then return end
		if mutedGetter and mutedGetter() then self:Stop();return end
		local i=(cursor[cue] or 0)%#bank+1
		cursor[cue]=i
		local voice=bank[i]
		voice:Stop()
		voice.PlaybackSpeed=math.clamp(pitch,.6,1.65)
		voice.Volume=math.clamp(gain*gainScale[cue],0,.36)
		voice.TimePosition=0
		voice:Play()
	end
	function api:Loaded()
		if destroyed then return false end
		for _,bank in pairs(voices) do if not bank[1].IsLoaded then return false end end
		return true
	end
	function api:Destroy()
		if destroyed then return end
		self:Stop()
		destroyed=true
		for _,bank in pairs(voices) do
			for _,sound in ipairs(bank) do sound:Destroy() end
		end
		table.clear(voices)
	end
	return api
end

return Motion

end)()
local function expect(v,msg) if not v then error(msg,2) end end
local function channel()
	local subscribers={}
	local s={}
	function s:Connect(fn)
		subscribers[fn]=true
		return {Disconnect=function() subscribers[fn]=nil end}
	end
	function s:emit(dt)
		for k in pairs(subscribers) do k(dt) end
	end
	function s:count()
		local n=0
		for _ in pairs(subscribers) do n+=1 end
		return n
	end
	return s
end
local fields={"latchA","latchB","latch","lid","lift","reel","landing","settle","light","spark","reward"}
local tiers={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local samples=0
local maxTick=0
for i,tier in ipairs(tiers) do
	local n=Motion.Profile(tier)
	local d=Motion.Duration(tier,false)
	local prev=0
	expect(d>=2.5 and d<=3.25,tier.." needs 3.25-second cap")
	expect(n.a<=n.b and n.b<=n.lid and n.lid<n.reel and n.reel<n.lock and n.lock<d,"bad phase order")
	for ix=0,1000 do
		local v=Motion.Sample(i,(d+.003)*ix/1000,false)
		for _,field in ipairs(fields) do expect(0<=v[field] and v[field]<=1,field.." out of range") end
		expect(-1<=v.shake and v.shake<=1,"shake out of range")
		expect(prev-1e-12<=v.reel,"reel reversed")
		prev=v.reel
		samples+=1
	end
	expect(Motion.Sample(tier,n.reel,false).reel==0,"start not exact")
	expect(Motion.Sample(tier,n.lock,false).reel==1,"stop not exact")
	expect(Motion.Sample(tier,d,false).reward==1,"reward not complete")
	local reduced=Motion.Sample(tier,.1,true)
	expect(reduced.lid==1 and reduced.reel==1 and reduced.shake==0 and reduced.spark==0 and reduced.light==0,"reduced transforms")
	for _,hz in ipairs({15,24,30,60,90,144}) do
		local sig=channel()
		local times={}
		local e,done,hushed=0,0,0
		local c=Motion.Begin({tier=tier,ticks=64,clockSignal=sig,callbacks={
			frame=function()end,
			sound=function(cue) if cue=="tick" then table.insert(times,e) end end,
			hush=function()hushed+=1 end,
			complete=function(reason) expect(reason=="natural","wrong reason");done+=1 end}})
		expect(sig:count()==1 and c:IsActive(),"didn't start")
		for _=1,math.ceil(d*hz)+2 do e+=1/hz;sig:emit(1/hz) end
		expect(done==1 and hushed==0 and sig:count()==0 and not c:IsActive(),"didn't finish exactly once")
		expect(c:LastFrame().reel==1 and c:LastFrame().reward==1,"final sample")
		for j=2,#times do expect(times[j]-times[j-1]>=1/9-1e-9,"tick rate exceeded") end
		for _,t in ipairs(times) do expect(n.reel<t and t<n.lock,"ticks outside reel") end
		maxTick=math.max(maxTick,#times)
	end
end
local function lifecycle(action,expected)
	local sig=channel()
	local frames,voices,hushed,done=0,0,0,0
	local c=Motion.Begin({tier="Ultimate",clockSignal=sig,callbacks={
		frame=function()frames+=1 end,
		sound=function()voices+=1 end,
		hush=function()hushed+=1 end,
		complete=function(reason)expect(reason==expected,"wrong close reason");done+=1 end}})
	for _=1,73 do sig:emit(1/60) end
	expect(voices>0,"no fixture cue")
	local before=voices
	action(c)
	sig:emit(.02)
	sig:emit(.3)
	sig:emit(5)
	sig:emit(5)
	expect(voices==before and hushed==1,"delayed voice or missing hush")
	expect(not c:IsActive() and sig:count()==0,"orphan frame")
	expect(done==(if expected then 1 else 0),"not idempotent")
end
lifecycle(function(c)c:Skip();c:Skip();c:Cancel() end,"skip")
lifecycle(function(c)c:Cancel();c:Cancel();c:Skip() end,nil)
lifecycle(function(c)c:Reduce();c:Reduce()end,"natural")
-- Reported test covers mocked step scheduling and pure Luau behavior only.
print("OpeningMotion OK",samples,"samples; 42 natural runs; 3 lifecycle controls; largest per-run tick count",maxTick)
