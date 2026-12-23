"""v2.3.5 -> v2.3.6: remove product cap without overflowing UTC storage."""
BOOT="ServerScriptService/Services/Bootstrap"
HUD="StarterPlayer/StarterPlayerScripts/TicketDeckV4"

def one(s,a,b):
    assert s.count(a)==1,repr(a)
    return s.replace(a,b,1)

def apply(sources):
    b,h=sources[BOOT],sources[HUD]
    a='local function decodeLedger(record,now)'
    b=one(b,a,'''local function safePerkDeadline(minutes,now)
	if not validOrdinal(minutes,1) or not validOrdinal(now,0) then return nil end
	if minutes>math.floor((Protocol.MAX_SAFE-now)/60) then return nil end
	local seconds=minutes*60
	local deadline=now+seconds
	if not validOrdinal(deadline,1) or deadline-now~=seconds then return nil end
	return deadline
end
local function parsePerkMinutes(input,now)
	-- The wire carries decimal text so exponent/fraction input never normalizes
	-- into a different value before authoritative validation.
	if type(input)~="string" or #input>32 or not input:match("^[0-9]+$") then return nil end
	local minutes=tonumber(input)
	if not safePerkDeadline(minutes,now) then return nil end
	return minutes
end
local function decodeLedger(record,now)''')
    b=one(b,'''		if not perks[key] or type(deadline)~="number" or deadline<0 or deadline%1~=0
			or deadline>now+86405 then return nil end''','''		if not perks[key] or not validOrdinal(deadline,1) then return nil end''')
    b=one(b,'local function queueExpiry(pl,profile,key,deadline)','''-- Keep scheduler intervals bounded even if the exact expiry is years away.
local ADMIN_PERK_RECHECK_SECONDS=60*60
local function queueExpiry(pl,profile,key,deadline)''')
    b=one(b,'if remaining>0 then task.delay(remaining,expire);return end','if remaining>0 then task.delay(math.min(remaining,ADMIN_PERK_RECHECK_SECONDS),expire);return end')
    b=one(b,'task.delay(math.max(0,deadline-os.time()),expire)','task.delay(math.min(ADMIN_PERK_RECHECK_SECONDS,math.max(0,deadline-os.time())),expire)')
    b=one(b,'local expiry=review.value and os.time()+review.minutes*60 or nil','''local expiry=review.value and safePerkDeadline(review.minutes,os.time()) or nil
					if review.value and not expiry then return Protocol.err("INVALID_PAYLOAD","That duration no longer fits an exact expiration. Enter fewer minutes.") end''')
    b=one(b,'''				if minutes==nil then minutes=30 end
				if not integer(minutes,1,1440) then return false,"Enter a whole duration of 1–1440 minutes." end''','''				minutes=parsePerkMinutes(minutes==nil and "30" or minutes,os.time())
				if not minutes then return false,"Enter positive whole minutes that fit an exact expiration." end''')
    b=one(b,'''local detail=val and string.format(" for %d min (continues offline)",minutes) or ""''','''local detail=val and string.format("\\n%.0f min · counts down offline",minutes) or ""''')
    h=one(h,'Test perks · 1–1440 min · timer continues offline','Timed test perks · continues offline')
    h=one(h,'''                                    local n=minutes and tonumber(minutes.Text)
                                    if minutes and (not n or n%1~=0 or n<1 or n>1440) then
                                        note("Enter a whole duration of 1–1440 minutes.");return
                                    end
                                    preview(id,"perk:"..key,not on,n)''','''                                    local raw=minutes and minutes.Text
                                    if raw then
                                        local n=#raw<=32 and raw:match("^[0-9]+$") and tonumber(raw)
                                        if not n or n<1 or n>math.floor((9007199254740991-os.time())/60) then
                                            note("Enter positive whole minutes that fit an exact expiration.");return
                                        end
                                    end
                                    preview(id,"perk:"..key,not on,raw)''')
    h=one(h,'timers[#timers+1]={label=remain,deadline=os.clock()+(result.remaining[key] or 0)}','timers[#timers+1]={label=remain,start=os.clock(),seconds=result.remaining[key] or 0}')
    h=one(h,'''                                    local seconds=math.max(0,math.ceil(t.deadline-os.clock()))
                                    t.label.Text=seconds>0 and string.format("%d:%02d",math.floor(seconds/60),seconds%60) or "Expired"''','''                                    local seconds=math.max(0,t.seconds-math.floor(os.clock()-t.start))
                                    local days=math.floor(seconds/86400)
                                    if seconds==0 then t.label.Text="Expired"
                                    elseif days>=1000000000 then t.label.Text=string.format("%.1fB d",days/1000000000)
                                    elseif days>=1000000 then t.label.Text=string.format("%.1fM d",days/1000000)
                                    elseif days>=1000 then t.label.Text=string.format("%.1fk d",days/1000)
                                    elseif days>0 then t.label.Text=string.format("%dd",days)
                                    elseif seconds>=3600 then t.label.Text=string.format("%dh %dm",math.floor(seconds/3600),math.floor(seconds/60)%60)
                                    else t.label.Text=string.format("%d:%02d",math.floor(seconds/60),seconds%60) end''')
    h=one(h,'%s granted for %d min. Timer continues offline.','%s granted for %.0f min. Timer continues offline.')
    h=one(h,'''	if type(minutes)~="number" or minutes<1 or minutes>1440 or minutes%1~=0 then return end''','''	if type(minutes)~="number" or minutes<1 or minutes>math.floor(9007199254740991/60) or minutes%1~=0 then return end''')
    h=one(h,'''	txt.ZIndex=119;txt.Position=UDim2.fromOffset(7,0);txt.Size=UDim2.new(1,-14,1,0);txt.TextWrapped=true
	local names={skip="Skip Animation",vip="VIP",radio="Radio",tag="Custom Tag"}''','''	txt.ZIndex=119;txt.Position=UDim2.fromOffset(7,0);txt.Size=UDim2.new(1,-14,1,0)
	txt.TextWrapped=true;txt.TextScaled=true
	local textLimits=Instance.new("UITextSizeConstraint");textLimits.MinTextSize=10;textLimits.MaxTextSize=14;textLimits.Parent=txt
	local names={skip="Skip Animation",vip="VIP",radio="Radio",tag="Custom Tag"}''')
    sources[BOOT],sources[HUD]=b,h
    return sources
