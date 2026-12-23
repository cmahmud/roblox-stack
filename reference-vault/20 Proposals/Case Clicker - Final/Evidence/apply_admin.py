"""Exact v2.3.4 -> v2.3.5 scoped Regular Private Test owner admin port."""
from pathlib import Path
HERE=Path(__file__).resolve().parent
BOOT="ServerScriptService/Services/Bootstrap"
ENT="ServerScriptService/Services/EntitlementService"
PERKS="ServerScriptService/Services/PassPerksService"
HUD="StarterPlayer/StarterPlayerScripts/TicketDeckV4"
def one(s,a,b):
    assert s.count(a)==1, repr(a[:120])
    return s.replace(a,b,1)

def bootstrap(s):
    s=one(s,'local function pushEntitlements(uid, ent)','''local sessionPerks = {} -- effective cache keyed by this connection's Player
local joinAdminPerkStamps = {}
local function publishTag(profile,uid)
	if passPerks and profile then return passPerks:getDisplayTag(profile,uid) end
	return {text="",color="FFCC63",displayText=""}
end
local function pushEntitlements(uid, ent, grantedPerk)''')
    s=one(s,'''		local displayTag = profile and profile.customTagDisplay or ""
		local tagColor = profile and profile.customTag and profile.customTag.color or "FFCC63"
		PassPerksService.applyOverheadBadges(plr, ent, displayTag, tagColor)''','''		local tag = publishTag(profile,uid)
		PassPerksService.applyOverheadBadges(plr, ent, tag.displayText, tag.color)''')
    s=one(s,'local payload = { entitlements = ent }','''local payload = { entitlements = ent, adminPerkNotice = grantedPerk }
			if grantedPerk or next(ent.testPerks or {}) or (ent.realPasses and not (ent.realPasses.vip and ent.realPasses.tag)) then
				payload.customTag = tag
			end
			if not ent.radio then payload.radio={playing=false,soundId=""} end''')
    s=one(s,'	onChange = pushEntitlements,','''	getSessionTestPerks = function(uid)
		if not next(sessionPerks) then return nil end
		local ok,pl=pcall(function() return Players:GetPlayerByUserId(uid) end)
		local entry=ok and pl and pl.Parent==Players and sessionPerks[pl]
		if not entry then return nil end
		local now=os.time()
		local active={}
		for key,deadline in pairs(entry.perks) do
			if now<deadline then active[key]=true end
		end
		return active
	end,
	onChange = pushEntitlements,''')
    s=one(s,'	onTagChange = function(uid, displayTag, colorHex)',
        '''	isTagSessionCurrent = function(uid,profile)
		local pl=Players:GetPlayerByUserId(uid)
		return isActive() and pl~=nil and pl.Parent==Players and playerData:get(uid)==profile
			and profile.loaded and not profile.readOnly and playerData:isJoinActive(uid,profile.joinGen)
	end,
	onTagChange = function(uid, displayTag, colorHex)''')
    s=one(s,'local function onPlayerAdded(player)',(HERE/"BootstrapAdmin.luau").read_text()+'\nlocal function onPlayerAdded(player)')
    s=one(s,'	if not playerData:isJoinActive(uid, joinGen) or player.Parent ~= Players then','''	if adminEnabled() and generateGuid and validOrdinal(profile.saveSeq,0) and validOrdinal(profile.lockGen,1) then
		joinAdminPerkStamps[player]={saveSeq=profile.saveSeq,lockGen=profile.lockGen,fence=generateGuid()}
	end
	if not playerData:isJoinActive(uid, joinGen) or player.Parent ~= Players then''')
    s=one(s,'		sendStreamDirect(player, initSnap, "snapshot")','''		sendStreamDirect(player, initSnap, "snapshot")
		if adminEnabled() then
			task.defer(loadAdminPerks,player,profile,1)
			if uid==ADMIN_OWNER then task.defer(mountMainOwnerAdmin,player) end
		end''')
    s=one(s,'''					PassPerksService.applyOverheadBadges(player, entitlements:getEntitlements(uid), pNow and pNow.customTagDisplay or "", (pNow and pNow.customTag and pNow.customTag.color) or "FFCC63")''',
        '''					local tag=publishTag(pNow,uid)
					PassPerksService.applyOverheadBadges(player, entitlements:getEntitlements(uid),tag.displayText,tag.color)''')
    s=one(s,'local function onPlayerRemoving(player)\n	local uid = player.UserId','local function onPlayerRemoving(player)\n	sessionPerks[player]=nil\n	joinAdminPerkStamps[player]=nil\n	local uid = player.UserId')
    assert s.count('snap.entitlements = entitlements:getEntitlements(uid)')==2
    s=s.replace('local snap = playerData:snapshot(p)\n							snap.entitlements', 'local snap = playerData:snapshot(p)\n							snap.customTag=publishTag(p,uid)\n							snap.entitlements',1)
    s=s.replace('local snap = playerData:snapshot(profile)\n				snap.entitlements', 'local snap = playerData:snapshot(profile)\n				snap.customTag=publishTag(profile,uid)\n				snap.entitlements',1)
    assert s.count('snap.customTag=publishTag(')==2
    return s

def entitlement(s):
    s=one(s,'		_onChange = d.onChange,','		_onChange = d.onChange,\n		_getSessionTestPerks = d.getSessionTestPerks,')
    s=one(s,'		or prev.tag ~= cur.tag\n','''		or prev.tag ~= cur.tag
		or prev.realPasses.skip ~= cur.realPasses.skip
		or prev.realPasses.vip ~= cur.realPasses.vip
		or prev.realPasses.radio ~= cur.realPasses.radio
		or prev.realPasses.tag ~= cur.realPasses.tag
''')
    a=s.index('function EntitlementService:hasSkipPass')
    b=s.index('	local onSale =',a)
    s=s[:a]+'''function EntitlementService:_testPerks(userId)
	local get=self._getSessionTestPerks
	return get and get(userId) or nil
end

function EntitlementService:_effective(userId,key)
	local test=self:_testPerks(userId)
	return self:_rawOwned(userId,key) or (test~=nil and test[key]==true)
end

function EntitlementService:hasSkipPass(userId)
	return self:_effective(userId,"skip")
end

function EntitlementService:hasVip(userId)
	return self:_effective(userId,"vip")
end

function EntitlementService:hasRadio(userId)
	return self:_effective(userId,"radio")
end

function EntitlementService:hasRealCustomTag(userId)
	return self:_rawOwned(userId,"vip") and self:_rawOwned(userId,"tag")
end

function EntitlementService:hasCustomTag(userId)
	-- Custom Tag still requires BOTH the VIP and Custom Tag perks.
	return self:hasVip(userId) and self:_effective(userId,"tag")
end

function EntitlementService:getEntitlements(userId)
	local skip = self:hasSkipPass(userId)
	local vip = self:hasVip(userId)
	local radio = self:hasRadio(userId)
	local tag = self:_effective(userId,"tag")
	local real,test = {},{}
	local session = self:_testPerks(userId)
	for _,key in ipairs(PASS_KEYS) do
		real[key]=self:_rawOwned(userId,key)
		if session and session[key]==true then test[key]=true end
	end
'''+s[b:]
    s=one(s,'		canCustomTag = (vip and tag),','		canCustomTag = (vip and tag),\n		realPasses = real,\n		testPerks = test,')
    return s

def perks(s):
    s=one(s,'		_lastTagAt = {},','		_lastTagAt = {},\n		_sessionTags = {},')
    s=one(s,'		_onTagChange = d.onTagChange,','		_onTagChange = d.onTagChange,\n		_isTagSessionCurrent = d.isTagSessionCurrent,')
    a=s.index('	profile.customTag = {',s.index('function PassPerksService:setCustomTag'))
    b=s.index('	if self._onTagChange',a)
    s=s[:a]+'''	-- Filtering yields; do not write into a disconnected or replaced session.
	if self._isTagSessionCurrent and not self._isTagSessionCurrent(userId,profile) then
		return false, "STALE_QUOTE", nil, "That session ended. Please try again."
	end
	if not self._EntitlementService:hasCustomTag(userId) then
		return false, "GAMEPASS_REQUIRED", nil, PassPerksService.TAG_REQUIRES_MESSAGE
	end
	local realCheck=self._EntitlementService.hasRealCustomTag
	local temporary=realCheck and not realCheck(self._EntitlementService,userId)
	if temporary then
		self._sessionTags[userId]={text=cleanText,color=upperHex,displayText=filtered}
	else
		self._sessionTags[userId]=nil
		profile.customTag={text=cleanText,color=upperHex}
		profile.customTagDisplay=filtered
		profile.dirty=true
		profile.dirtyRev=(profile.dirtyRev or 0)+1
	end
	profile.stateRev=(profile.stateRev or 0)+1
	local payload={customTag={text=cleanText,color=upperHex,displayText=filtered},stateRev=profile.stateRev}
'''+s[b:]
    s=one(s,'function PassPerksService:clearPlayer(userId)','''function PassPerksService:clearSessionTag(userId)
	self._sessionTags[userId]=nil
end

function PassPerksService:getDisplayTag(profile,userId)
	local test=self._sessionTags[userId]
	if test and self._EntitlementService:hasCustomTag(userId) and not self._EntitlementService:hasRealCustomTag(userId) then
		return table.clone(test)
	end
	return {text=(profile.customTag and profile.customTag.text) or "",
		color=(profile.customTag and profile.customTag.color) or "FFCC63",
		displayText=profile.customTagDisplay or ""}
end

function PassPerksService:clearPlayer(userId)
	self:clearSessionTag(userId)''')
    return s

def hud(s):
    a='        for i=1,2 do corner(closeButton,"CloseSlash"..i,i==1 and 45 or -45,15,20,17,C.ink).Size=U2(17,2) end\n'
    s=one(s,a,a+(HERE/"SettingsAdmin.luau").read_text())
    s=one(s,'    local function amount(p,item,x,y,w,h,large)','''    local function passStatus(item)
        local owned=clientEntitlements.realPasses or clientEntitlements
        local test=clientEntitlements.testPerks
        local isOwned=item.kind=="pass" and owned[item.id]==true
        local testOnly=item.kind=="pass" and not isOwned and test and test[item.id]==true
        local isOnSale=item.kind=="pass" and clientEntitlements.onSale and clientEntitlements.onSale[item.id]==true
        return isOwned,testOnly,isOnSale
    end
    local function amount(p,item,x,y,w,h,large)''')
    a='''        local isOwned=item.kind=="pass" and clientEntitlements[item.id]==true
        if item.id=="tag" then isOwned=clientEntitlements.canCustomTag==true end
        local isOnSale=item.kind=="pass" and clientEntitlements.onSale and clientEntitlements.onSale[item.id]==true'''
    assert s.count(a)==2
    s=s.replace(a,'        local isOwned,testOnly,isOnSale=passStatus(item)')
    assert s.count('isOwned and "Owned" or isOnSale and')==2
    s=s.replace('isOwned and "Owned" or isOnSale and','isOwned and "Owned" or testOnly and "Admin test perk" or isOnSale and')
    s=one(s,'isOwned and "Owned on your account." or (isOffSale','isOwned and "Owned on your account." or testOnly and "Admin test perk · Temporary" or (isOffSale')
    s=one(s,'''        local caption=clientEntitlements.skip and "Owned · Toggle in Settings or Cases" or''','''        local owned,testOnly=passStatus(item)
        local caption=(owned or testOnly) and (owned and "Owned · Toggle in Settings or Cases" or "Admin test perk · Temporary") or''')
    s=one(s,'local function releaseAllLocks()','''local showAdminPerkNotice
do
	local banner=frame(root,"AdminPerkNotice",C("253649"),.045)
	banner.ZIndex=118;banner.Visible=false;banner.AnchorPoint=Vector2.new(.5,0)
	banner.Position=UDim2.new(.5,0,0,99);banner.Size=UDim2.new(.9,0,0,39)
	local cap=Instance.new("UISizeConstraint");cap.MaxSize=Vector2.new(382,39);cap.Parent=banner
	local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,5);round.Parent=banner
	local txt=label(banner,"Text","","bold",14,white,Enum.TextXAlignment.Center)
	txt.ZIndex=119;txt.Position=UDim2.fromOffset(7,0);txt.Size=UDim2.new(1,-14,1,0);txt.TextWrapped=true
	local names={skip="Skip Animation",vip="VIP",radio="Radio",tag="Custom Tag"}
	local queue,playing={},false
	local function nextNotice()
		local notice=table.remove(queue,1)
		if not notice then banner.Visible=false;playing=false;return end
		playing=true
		txt.Text=string.format("%s granted for %d min. Timer continues offline.",names[notice.perk],notice.minutes)
		banner.Visible=true
		task.delay(3.2,nextNotice)
	end
	showAdminPerkNotice=function(notice)
		if type(notice)~="table" or type(notice.perk)~="string" or not names[notice.perk] then return end
		local minutes=notice.minutes
		if type(minutes)~="number" or minutes<1 or minutes>1440 or minutes%1~=0 then return end
		queue[#queue+1]={perk=notice.perk,minutes=minutes}
		if not playing then nextNotice() end
	end
end
local function releaseAllLocks()''')
    s=one(s,'''		if surface.resumeReceiptActions then surface.resumeReceiptActions() end
		return
	end
	if type(msg.invVersion)=="number" then serverInvVersion=msg.invVersion end''','''		if surface.resumeReceiptActions then surface.resumeReceiptActions() end
		return
	end
	-- Rejected/duplicate revisions and snapshot responses never replay a grant notice.
	if msg.msgType=="delta" and type(msg.stateRev)=="number" and msg.adminPerkNotice then
		showAdminPerkNotice(msg.adminPerkNotice)
	end
	if type(msg.invVersion)=="number" then serverInvVersion=msg.invVersion end''')
    s=one(s,'''	local count=r.qty
	if not instant then''','''	local count=r.qty
	-- Resolve the mode of this next action, never change an in-progress reel.
	if not openInFlight and not repeatOpen.running then
		instant=clientEntitlements.skip==true and settings.model:get("skipAnimation")==true
	end
	if not instant then''')
    return s

def apply(sources):
    for key,fn in [(BOOT,bootstrap),(ENT,entitlement),(PERKS,perks),(HUD,hud)]:
        sources[key]=fn(sources[key])
    return sources
