local Motion={}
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
local openingSeconds,fastestSeconds = 8,3
local settleSeconds = .52
local reelTiles = 96
for _,p in pairs(profiles) do
 local ratio=openingSeconds/p.finish
 for _,phase in ipairs({"a","b","lid","reel"}) do p[phase]*=ratio end
 p.lock=openingSeconds-settleSeconds
 p.finish=openingSeconds
end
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
function Motion.Duration(tier,reduced,requested)
    if reduced then return reducedEnd end
    if type(requested)~="number" or requested~=requested then requested=openingSeconds end
    return math.clamp(requested,fastestSeconds,forTier(tier).finish)
end
function Motion.ReelTravel(duration)
    return math.round(reelTiles*Motion.Duration(nil,false,duration)/openingSeconds)
end
-- A short pickup, fast cruise through the midpoint, then continuous braking.
-- Integrating the velocity keeps the exact committed winner centered at the lock.
local function reelDistance(elapsed,span)
 local midpoint=span*.5
 local ramp=math.min(.18,span*.1)
 local t=math.clamp(elapsed,0,span)
 if t==0 then return 0 end
 if t==span then return 1 end
 local brake=span-midpoint
 local distance=midpoint-ramp*.5+brake*(2/3)
 if t<ramp then return (t*t/(2*ramp))/distance end
 if t<=midpoint then return (t-ramp*.5)/distance end
 local u=(t-midpoint)/brake
 return (midpoint-ramp*.5+brake*(u-u*u*u/3))/distance
end
function Motion.ReelCell(first,slot,period)
 return first+(slot-1-first)%period
end

-- Normalized sample fields: latchA/latchB, latch, lid, lift, reel, landing, settle,
-- light, spark, reward are [0,1]; shake is signed [-1,1]. The reel endpoints are
-- exactly 0 and 1; multiply by current-layout start/end Δ to keep the winner pinned.
-- light is a warm in-case rig intensity, spark only a short masked dust plume.
-- No shader, full-screen flash or camera motion should be attached to either value.
-- "mode" is per-tier creative intent (pivot rig interpretation is a renderer choice).
function Motion.Sample(tier,elapsed,reduced,duration)
	local p=forTier(tier)
	local seconds=math.max(0,elapsed)
	local length=Motion.Duration(tier,reduced,duration)
	local t=reduced and seconds or (seconds>=length and p.finish or seconds*(p.finish/length))
	if reduced then
		local reward=smooth(.085,reducedEnd,t)
		-- Direct still-open pose on alternate static frame; no mechanical transform
		-- interpolation, lift, scroll, brightening, or transient particles.
		return {elapsed=seconds,latchA=1,latchB=1,latch=1,lid=1,lift=1,reel=1,reelFrame=1,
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
	local reel=reelDistance(t-p.reel,p.lock-p.reel)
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
	return {elapsed=seconds,latchA=a,latchB=b,latch=(a+b)*.5,lid=lid,lift=lift,reel=reel,reelFrame=v,
		landing=landing,settle=settle,light=light,spark=dust,reward=smooth(p.lock+.035,p.finish,t),
		shake=shake,mode=p.mode,phase=if t>=p.finish then "done" elseif t>=p.lock then
			"settle" elseif t>=p.reel then "reel" elseif t>=p.lid then "hinge" else "latch",reduced=false}
end

-- Begin({tier=string|1..7,reduced=bool,duration=seconds,ticks=number,callbacks={
--   frame(frame), sound(cue,pitch,gain), complete(reason), hush()
-- }}) -> controller with :Reduce(), :Cancel(), :LastFrame(), :IsActive()
-- Any orientation/wallet/layout rebuild may reapply controller:LastFrame() to
-- a replacement renderer; never restart the clock, result, or sound sequence.

local tiers={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local eps=1e-10
local near=function(a,b) assert(math.abs(a-b)<eps, string.format("%0.13f != %0.13f",a,b)) end
local count=0
for _,tier in ipairs(tiers) do
 for level=0,50 do
  local duration=(80-level)/10
  local p=Motion.Profile(tier)
  local a,b=p.reel*duration/p.finish,p.lock*duration/p.finish
  local span=b-a
  local function pos(u) return Motion.Sample(tier,a+span*u,false,duration).reel end
  near(Motion.Duration(tier,false,duration),duration)
  near(pos(0),0); near(pos(1),1)
  assert(Motion.Sample(tier,duration,false,duration).phase=="done")
  local speed=pos(.31)-pos(.30)
  for i=20,49 do near(pos((i+1)/100)-pos(i/100),speed) end
  local prev=speed
  for i=50,99 do
   local delta=pos((i+1)/100)-pos(i/100)
   assert(delta>0 and delta<prev, "braking failed at "..i)
   prev=delta
  end
  assert(prev<speed*.03)
  local reduced=Motion.Sample(tier,0,true,duration)
  assert(reduced.reel==1 and reduced.reduced and Motion.Duration(tier,true,duration)==.20)
  count+=1
 end
end
print("PASS "..count.." real motion profiles: flat fast first half, strictly declining speed after midpoint, exact lock, unchanged 8-to-3-second duration and reduced motion.")
