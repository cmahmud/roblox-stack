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
	local lift=smooth(p.lid+.045,p.reel+.085,t)
	local v=limit((t-p.reel)/(p.lock-p.reel))
	-- Match speeds at the join. Short eased take-up, then a long brake with a
	-- moving final ticket rather than a cubic's near-stationary last third.
	local accel,power=.071,2.06
	local junction=power*accel/(2*(1-accel)+power*accel)
	local reel=if v<accel then junction*(v/accel)^2 else
		1-(1-junction)*(1-(v-accel)/(1-accel))^power
	local landing=smooth(p.lock-.21,p.lock,t)
	local settle=smooth(p.lock,p.finish,t)
	-- Steel catches turn under the key light; a softer warm fill rises as the
	-- lid clears and dies before the reel is fully out. No camera or world FX.
	local key=smooth(p.b-.02,p.b+.06,t)*(1-smooth(p.b+.06,p.b+.17,t))
	local bloom=smooth(p.lid+.015,p.lid+.16,t)*(1-smooth(p.reel-.035,p.reel+.085,t))
	local light=limit(.085*key+(.15+.44*p.heat)*bloom)
	local dust=limit((.53+.53*p.heat)*smooth(p.lid+.04,p.lid+.115,t)*(1-smooth(p.reel-.115,p.reel+.035,t)))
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
			slot(p.a,"catchA",p.pitch*1.16,.24)
			slot(p.b,"catchB",p.pitch*.88,.32)
			slot(p.lid+.05,"hinge",p.pitch*.84,.21+p.mass*.14)
			-- The ribbon takes weight just as the lid reaches its stop.
			slot(p.reel-.042,"feed",1.28-p.mass*.18,.15+.12*p.heat)
			local n=math.min(ticks-1,math.floor(f.reel*ticks+.00001))
			if n>tickIndex then
				tickIndex=n -- never replay skipped ticks after a hitch or rAF pause
				if elapsed-lastTick>=minTickInterval and elapsed<p.lock-tickGate and cb.sound then
					lastTick=elapsed
					cb.sound("tick",(1.41-.25*f.reel)*(1+.025*(n%2)),.145+.048*f.reel)
				end
			end
			-- Resolve at exactly the fixed index. The extra upper partial is
			-- reserved for the three brass tiers, never a longer celebration.
			slot(p.lock,"seat",1+.14*p.heat,.37+.06*p.heat)
			if p.heat>=.62 then slot(p.lock+.082,"chord",1.26,.17) end
			slot(p.lock+.143,"accent",if p.heat>=.52 then 1.50 else 1.335,.24+.09*p.heat)
		end
		if f.phase=="done" then finish("natural",true) end
	end
	stepFrame(0)
	if life then conn=(config.clockSignal or RunService.RenderStepped):Connect(step) end
	return controller
end

-- A local cut-up of three bundled, non-spatial samples. The first 20–55ms
-- of the two percussion files are mostly silence. Trim those at the source;
-- no external assets, SoundService mix changes, loops or upload dependencies.
local click="rbxasset://sounds/volume_slider.ogg"
local body="rbxasset://sounds/action_jump_land.mp3"
local pin="rbxasset://sounds/action_jump.mp3"
function Motion.MakeAudio(parent, mutedGetter)
	local api={}
	local destroyed=false
	local generation=0
	local pools={}
	local samples={}
	local function bank(key,asset,n,seek)
		local pack={next=1,voices={},seek=seek}
		for i=1,n do
			local v=Instance.new("Sound")
			v.Name="Cases_"..key..i;v.SoundId=asset;v.Volume=0;v.Parent=parent
			table.insert(pack.voices,v)
		end
		pools[key]=pack
		table.insert(samples,pack.voices[1])
	end
	bank("Steel",pin,3,.057)
	bank("Oak",body,2,.018)
	bank("Bell",click,4,0)
	if ContentProvider then
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync(samples) end) end)
	end
	local function hit(key,rate,gain)
		local pool=pools[key]
		local voice=pool.voices[pool.next]
		pool.next=pool.next%#pool.voices+1
		voice:Stop()
		voice.PlaybackSpeed=math.clamp(rate,.60,2.18)
		voice.Volume=math.clamp(gain,0,.92)
		voice.TimePosition=pool.seek
		voice:Play()
	end
	function api:Stop()
		generation+=1
		for _,pool in pairs(pools) do
			for _,voice in ipairs(pool.voices) do voice:Stop() end
		end
	end
	function api:Play(cue,pitch,gain)
		if destroyed then return end
		if mutedGetter and mutedGetter() then self:Stop();return end
		if cue=="catchA" then
			hit("Steel",pitch*1.40,gain*2.22)
			hit("Bell",pitch*1.04,gain*.36)
		elseif cue=="catchB" then
			hit("Oak",pitch*1.63,gain*1.79)
			hit("Steel",pitch*1.39,gain*2.04)
		elseif cue=="hinge" then
			hit("Oak",pitch,gain*2.3)
		elseif cue=="feed" then
			hit("Steel",pitch*1.25,gain*2.6)
			hit("Bell",pitch*.75,gain*.32)
		elseif cue=="tick" then
			-- Keep the pulse dry. High register and no pitched stock menu
			-- beeps on each ticket; the brass interval belongs to the winner.
			hit("Steel",pitch*1.36,gain*2.83)
		elseif cue=="seat" then
			hit("Oak",1.34,gain*1.83)
			hit("Bell",pitch,gain*.59)
		elseif cue=="chord" or cue=="accent" then
			hit("Bell",pitch,gain*.63)
		elseif cue=="kept" then
			hit("Steel",pitch*1.4,gain*2.08)
			hit("Bell",pitch*.90,gain*.38)
		elseif cue=="sold" then
			-- A two-part cash drawer and high coin reply. No queued sound can
			-- escape a close, a new preview, or a mute/unmute in between.
			hit("Oak",1.8,gain*1.58)
			hit("Bell",pitch*1.335,gain*.52)
			local id=generation
			task.delay(.079,function()
				if destroyed or generation~=id or (mutedGetter and mutedGetter()) then return end
				hit("Bell",pitch*2,gain*.50)
			end)
		end
	end
	function api:Loaded()
		if destroyed then return false end
		for _,voice in ipairs(samples) do if not voice.IsLoaded then return false end end
		return true
	end
	function api:Destroy()
		if destroyed then return end
		self:Stop()
		destroyed=true
		for _,pool in pairs(pools) do
			for _,voice in ipairs(pool.voices) do voice:Destroy() end
		end
		table.clear(pools);table.clear(samples)
	end
	return api
end

return Motion
