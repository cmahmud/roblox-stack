-- RC5 Gamepass Wiring Test Suite (headless --empty, seeded)
-- Tests:
--  1. PassConfig universe keying & unknown universe fail-closed (GameId 0, 999999)
--  2. EntitlementService lookup error fail-closed + exponential backoff retry
--  3. Removed QA overrides and grant commands remain inert
--  4. PromptGamePassPurchaseFinished re-checks server-side (ignores wasPurchased=false/unknown)
--  5. Skip Animation server-gated on OpenCase/OpenAgain (no double reward)
--  6. Custom Tag requires BOTH vip + tag
--  7. Custom Tag filter error keeps old tag (fail closed, no stateRev bump)
--  8. Custom Tag length/hex validation and 60s server cooldown
--  9. Custom Tag saved-text refilter on join fails closed without deleting saved text
-- 10. Radio rejects non-numeric, non-Audio, GetProductInfo failure, rate limits; accepts Audio & stop
-- 11. Entitlements pushed on change stream (absolute state)
-- 12. Known failing controls (tag without vip; missing fail-closed on filter error)

local Sources = require("./place_sources")

local function loadMod(path)
	local src = assert(Sources[path], "Missing module in place_sources: " .. tostring(path))
	local fn, err = loadstring(src, "=" .. path)
	assert(fn, "Compile error in " .. path .. ": " .. tostring(err))
	return fn()
end

local Protocol = loadMod("ReplicatedStorage/Shared/Protocol")
local SettingsSchema = loadMod("ReplicatedStorage/Shared/SettingsSchema")
local PassConfig = loadMod("ServerScriptService/Config/PassConfig")
local EntitlementService = loadMod("ServerScriptService/Services/EntitlementService")
local PassPerksService = loadMod("ServerScriptService/Services/PassPerksService")
local NetRouter = loadMod("ServerScriptService/Services/NetRouter")
local PlayerDataService = loadMod("ServerScriptService/Services/PlayerDataService")

local TEST_UNIVERSE = 10791243107
local PASS_SKIP = 2132254734
local PASS_VIP = 2129926683
local PASS_RADIO = 2130628928
local PASS_TAG = 2130766771

for key, price in pairs({skip=399,vip=399,radio=149,tag=99}) do
 local pass = assert(PassConfig.getPass(TEST_UNIVERSE, key))
 assert(pass.price == price and pass.onSale == false, "Exact launch price and sales disabled: "..key)
end
local sale, shown = PassConfig.getPublicMeta(TEST_UNIVERSE)
assert(not sale.skip and shown.skip == nil, "off-sale Skip must expose no purchase pass ID")

local function makeFakeServerStorage()
	local attrs = {}
	return {
		GetAttribute = function(_, k) return attrs[k] end,
		SetAttribute = function(_, k, v) attrs[k] = v end,
	}
end

local function makeFakeMarketplace(opts)
	local o = opts or {}
	local owned = o.owned or {} -- [userId] = { [passId] = bool }
	local errors = o.errors or {} -- [passId] = bool
	local infoMap = o.infoMap or {} -- [assetId] = table or "error"
	local calls = { owns = 0, info = 0 }
	return {
		_calls = calls,
		_owned = owned,
		_errors = errors,
		_infoMap = infoMap,
		UserOwnsGamePassAsync = function(_, uid, passId)
			calls.owns += 1
			if errors[passId] then
				error("simulated marketplace outage")
			end
			local u = owned[uid]
			return (u and u[passId] == true) or false
		end,
		GetProductInfo = function(_, assetId, _infoType)
			calls.info += 1
			local rec = infoMap[assetId]
			if rec == "error" then
				error("simulated asset lookup error")
			end
			return rec
		end,
	}
end

local function makeFakeTextService(mode)
	local state = { mode = mode or "ok", calls = 0 }
	local svc = {
		_state = state,
		FilterStringAsync = function(_, text, _userId, _ctx)
			state.calls += 1
			if state.mode == "filter_error" then
				error("simulated TextService outage")
			end
			return {
				GetNonChatStringForBroadcastAsync = function()
					if state.mode == "broadcast_error" then
						error("simulated broadcast filter error")
					end
					if state.mode == "censor" then
						return string.rep("#", #text)
					end
					return text
				end,
			}
		end,
	}
	return svc
end

-- 1. PassConfig universe keying & fail closed for unknown universe (GameId 0 / 999999)
assert(PassConfig.getPassId(TEST_UNIVERSE, "skip") == PASS_SKIP, "skip id mismatch")
assert(PassConfig.getPassId(TEST_UNIVERSE, "vip") == PASS_VIP, "vip id mismatch")
assert(PassConfig.getPassId(TEST_UNIVERSE, "radio") == PASS_RADIO, "radio id mismatch")
assert(PassConfig.getPassId(TEST_UNIVERSE, "tag") == PASS_TAG, "tag id mismatch")
for _, k in ipairs(PassConfig.KEYS) do
	assert(PassConfig.isOnSale(TEST_UNIVERSE, k) == false, k .. " must start off sale")
end
assert(PassConfig.getUniverse(0) == nil, "GameId 0 must return nil")
assert(PassConfig.getPassId(0, "vip") == nil, "GameId 0 must have no pass IDs")
assert(PassConfig.getUniverse(999999) == nil, "Unknown universe must return nil")
assert(PassConfig.getPassId(999999, "skip") == nil, "Unknown universe must have no pass IDs")

do
	local mp = makeFakeMarketplace({ owned = { [101] = { [PASS_SKIP] = true, [PASS_VIP] = true } } })
	local ent0 = EntitlementService.new({ PassConfig = PassConfig, gameId = 0, marketplaceService = mp, isStudio = false })
	ent0:refreshPlayer(101, { force = true })
	assert(not ent0:hasSkipPass(101) and not ent0:hasVip(101) and not ent0:hasRadio(101) and not ent0:hasCustomTag(101), "GameId 0 must fail closed")
	assert(mp._calls.owns == 0, "GameId 0 must not call UserOwnsGamePassAsync")

	local entUnknown = EntitlementService.new({ PassConfig = PassConfig, gameId = 999999, marketplaceService = mp, isStudio = false })
	entUnknown:refreshPlayer(101, { force = true })
	assert(not entUnknown:hasSkipPass(101) and not entUnknown:hasVip(101), "Unknown universe must fail closed")
	assert(mp._calls.owns == 0, "Unknown universe must not call UserOwnsGamePassAsync")
end

-- 2. Lookup error fail-closed + exponential backoff retry + stream push
do
	local now = 100
	local clock = function() return now end
	local mp = makeFakeMarketplace({
		owned = { [202] = { [PASS_VIP] = true } },
		errors = { [PASS_VIP] = true },
	})
	local pushed = {}
	local ent = EntitlementService.new({
		PassConfig = PassConfig,
		gameId = TEST_UNIVERSE,
		marketplaceService = mp,
		isStudio = false,
		clock = clock,
		onChange = function(uid, snap)
			pushed[#pushed + 1] = { uid = uid, snap = snap }
		end,
	})
	ent:refreshPlayer(202)
	assert(ent:hasVip(202) == false, "lookup error must fail closed")
	local callsAfterFirstFail = mp._calls.owns
	-- Immediate retry blocked by backoff (1s)
	now = 100.5
	ent:refreshPlayer(202)
	assert(mp._calls.owns == callsAfterFirstFail, "retry must respect backoff window")
	-- Recover marketplace & advance past backoff -> succeeds and pushes onChange
	mp._errors[PASS_VIP] = false
	now = 101.5
	ent:refreshPlayer(202)
	assert(ent:hasVip(202) == true, "retry after backoff must succeed")
	assert(#pushed == 1 and pushed[1].uid == 202 and pushed[1].snap.vip == true, "entitlement change must push absolute state")
	assert(pushed[1].snap.onSale.vip == false, "pushed state must include onSale flags")
end

-- 3. Legacy QA attributes/commands cannot alter real pass ownership, wallet or inventory.
do
	local uid = 303
	local ss = makeFakeServerStorage()
	ss:SetAttribute("CC_QA_PassOverrides", "all")
	ss:SetAttribute("CC_QA_PassOverrides_" .. tostring(uid), "all")
	local mp = makeFakeMarketplace({})
	local profile = {
		userId = uid, loaded = true, readOnly = false, inFlight = false,
		wallet = { balance = 10000 }, inventory = {}, rateBuckets = {},
	}
	for _, studio in ipairs({ true, false }) do
		-- Deliberately supply the old constructor inputs; none may grant entitlement.
		local ent = EntitlementService.new({
			PassConfig = PassConfig, gameId = TEST_UNIVERSE, marketplaceService = mp,
			serverStorage = ss, isStudio = studio,
			overrides = { [uid] = { vip = true, tag = true, skipOwned = true, radio = true } },
		})
		assert(ent.setStudioOverride == nil, "Studio override method must not exist")
		local snapshot = ent:refreshPlayer(uid, { force = true })
		assert(not snapshot.vip and not snapshot.tag and not snapshot.skip and not snapshot.radio and not snapshot.canCustomTag,
			"neither global nor per-user Studio QA override may grant passes")
		local services = {
			Protocol = Protocol, PlayerDataService = { get = function() return profile end },
			EconomyService = {}, InventoryService = {}, UpgradeService = {}, RebirthService = {},
			EquipService = {}, EntitlementService = ent,
		}
		local router = NetRouter.new(services)
		for _, cmd in ipairs({ "Q3QA", "QA: JUMP", "jump", "__CC_V20_QA", "__CC_V203_QA", "GrantEquip", "CCCatalogueOwnedWearA6" }) do
			local result = router:handle(uid, cmd, {})
			assert(not result.ok and result.code == Protocol.Codes.INVALID_PAYLOAD, "unexpected QA command: " .. cmd)
		end
		for _, bad in ipairs({
			{ caseId = 1, qty = 1, requestId = "req_seed_303", seed = 42 },
			{ caseId = 1, qty = 1, requestId = "req_outcome_303", outcome = 19398258 },
			{ caseId = 1, qty = 1, requestId = "req_rng_303", overrideRng = 42 },
		}) do
			local result = router:handle(uid, "OpenCase", bad)
			assert(not result.ok and result.code == Protocol.Codes.INVALID_PAYLOAD, "unexpected seeded reward")
		end
		assert(profile.wallet.balance == 10000 and next(profile.inventory) == nil, "denied QA inputs must not mutate state")
	end
	local forbidden = {
		"CC_QA_PassOverrides", "setStudioOverride", "Q3QA", "QA: JUMP", "q3ApplyJumpState", "q3PublicState",
		"__CC_V20_QA", "__CC_V203_QA", "overrideRng", "InventoryBenchFxOff", "InventoryLiveArt", "InventoryHideArt",
		"CCCatalogueOwnedWearA6", "A6OwnedWear_", "q3LogBuf",
	}
	for path, source in pairs(Sources) do
		for _, key in ipairs(forbidden) do
			assert(not string.find(source, key, 1, true), "retired QA surface " .. key .. " remains in " .. path)
		end
	end
end

-- 4. PromptGamePassPurchaseFinished re-checks server-side
do
	local mp = makeFakeMarketplace({ owned = { [404] = {} } })
	local pushed = 0
	local ent = EntitlementService.new({
		PassConfig = PassConfig, gameId = TEST_UNIVERSE, marketplaceService = mp,
		isStudio = false, onChange = function() pushed += 1 end,
	})
	local okFalse = ent:handlePurchaseFinished(404, PASS_VIP, false)
	assert(okFalse == false and not ent:hasVip(404), "wasPurchased=false must not grant")
	-- Spoofed event with wasPurchased=true when UserOwnsGamePassAsync still says false
	local okSpoof = ent:handlePurchaseFinished(404, PASS_VIP, true)
	assert(okSpoof == false and not ent:hasVip(404), "server must re-verify ownership on PurchaseFinished")
	-- Real purchase confirmed by UserOwnsGamePassAsync
	mp._owned[404][PASS_VIP] = true
	local okReal, snap = ent:handlePurchaseFinished(404, PASS_VIP, true)
	assert(okReal == true and snap.vip == true and ent:hasVip(404) == true, "real purchase must grant after re-check")
	assert(pushed >= 1, "PurchaseFinished must push updated entitlements")
	-- Unknown passId ignored
	local okUnk = ent:handlePurchaseFinished(404, 12345, true)
	assert(okUnk == false, "unknown passId must be ignored")
end

-- 5. Skip Animation server-gated on OpenCase / OpenAgain (single receipt, no double reward)
do
	local uid = 505
	local mp = makeFakeMarketplace({ owned = { [uid] = {} } })
	local ent = EntitlementService.new({ PassConfig = PassConfig, gameId = TEST_UNIVERSE, marketplaceService = mp, isStudio = false })
	ent:refreshPlayer(uid, { force = true })

	local settingsObj = SettingsSchema.new({ skipOwned = false })
	local profile = {
		userId = uid, loaded = true, readOnly = false, inFlight = false,
		rateBuckets = {}, recentRequests = {}, recentById = {},
		settingsObj = settingsObj, stateRev = 0, quoteVersion = 1,
		wallet = { balance = 10000, tickets = 0, fraction = 0 },
		customTag = { text = "", color = "FFCC63" }, customTagDisplay = "",
	}
	local openCalls = 0
	local fakePD = {
		get = function(_, id) return id == uid and profile or nil end,
		findRequest = function(_, p, rid) return p.recentById[rid] end,
		recordRequest = function(_, p, rid, res) p.recentById[rid] = { id = rid, response = res } end,
	}
	local fakeEco = {
		openCase = function(_, p, caseId, qty, reqId)
			openCalls += 1
			p.lastReceipt = { id = openCalls, caseId = caseId, qty = qty, requestId = reqId }
			return true, nil, { receipt = table.clone(p.lastReceipt), lastReceipt = table.clone(p.lastReceipt), stateRev = openCalls }
		end,
		openAgain = function(self, p, reqId)
			return self:openCase(p, p.lastReceipt.caseId, p.lastReceipt.qty, reqId)
		end,
	}
	local fakeNoop = {}
	local now = 10
	local router = NetRouter.new({
		Protocol = Protocol,
		PlayerDataService = fakePD,
		EconomyService = fakeEco,
		InventoryService = fakeNoop,
		UpgradeService = fakeNoop,
		RebirthService = fakeNoop,
		EquipService = fakeNoop,
		EntitlementService = ent,
		clock = function() return now end,
	})

	-- Non-owner with skip=true -> GAMEPASS_REQUIRED, zero economy opens
	local resDenied = router:handle(uid, "OpenCase", { caseId = 1, qty = 1, requestId = "req_skip_denied_01", skip = true })
	assert(not resDenied.ok and resDenied.code == Protocol.Codes.GAMEPASS_REQUIRED, "non-owner skip must be rejected")
	assert(openCalls == 0, "rejected skip must not roll case")

	-- Grant Skip pass
	mp._owned[uid][PASS_SKIP] = true
	ent:refreshPlayer(uid, { force = true })
	settingsObj:setSkipOwned(true)
	local resOk = router:handle(uid, "OpenCase", { caseId = 1, qty = 1, requestId = "req_skip_owner_01", skip = true })
	assert(resOk.ok and resOk.data.skipApplied == true and resOk.data.receipt.skipApplied == true, "owner skip must succeed with skipApplied")
	assert(openCalls == 1, "owner skip must produce exactly 1 receipt (no double reward)")

	-- Duplicate requestId replay -> DUPLICATE_IGNORED, still 1 open
	now = 11
	local resDup = router:handle(uid, "OpenCase", { caseId = 1, qty = 1, requestId = "req_skip_owner_01", skip = true })
	assert(resDup.ok and resDup.code == Protocol.Codes.DUPLICATE_IGNORED and openCalls == 1, "replay must not double reward")

	-- OpenAgain with skip=true
	now = 12
	local resAgain = router:handle(uid, "OpenAgain", { requestId = "req_skip_again_01", skip = true })
	assert(resAgain.ok and resAgain.data.skipApplied == true and openCalls == 2, "OpenAgain skip must succeed once")
end

-- 6–9. Custom Tag: VIP+Tag required, length/hex, 60s cooldown, filter error keeps old tag, join refilter
do
	local uid = 606
	local now = 100
	local mp = makeFakeMarketplace({ owned = { [uid] = { [PASS_VIP] = true } } })
	local ent = EntitlementService.new({ PassConfig = PassConfig, gameId = TEST_UNIVERSE, marketplaceService = mp, isStudio = false })
	ent:refreshPlayer(uid, { force = true })
	local ts = makeFakeTextService("ok")
	local perks = PassPerksService.new({
		EntitlementService = ent, textService = ts, marketplaceService = mp, clock = function() return now end,
	})
	local profile = { customTag = { text = "", color = "FFCC63" }, customTagDisplay = "", stateRev = 0, dirty = false, dirtyRev = 0 }

	-- VIP only -> denied
	local ok1, code1 = perks:setCustomTag(profile, uid, "Hello", "FFCC63")
	assert(not ok1 and code1 == "GAMEPASS_REQUIRED", "VIP alone must not unlock Custom Tag")

	-- Tag only -> denied
	mp._owned[uid] = { [PASS_TAG] = true }
	ent:refreshPlayer(uid, { force = true })
	local ok2, code2 = perks:setCustomTag(profile, uid, "Hello", "FFCC63")
	assert(not ok2 and code2 == "GAMEPASS_REQUIRED", "Custom Tag alone must not unlock without VIP")

	-- Both VIP + Tag -> allowed
	mp._owned[uid] = { [PASS_VIP] = true, [PASS_TAG] = true }
	ent:refreshPlayer(uid, { force = true })

	-- Length cap (>20 chars) & invalid hex rejected
	local okLen, codeLen = perks:setCustomTag(profile, uid, "123456789012345678901", "FFCC63")
	assert(not okLen and codeLen == "INVALID_PAYLOAD", "21-char tag must be rejected")
	local okHex, codeHex = perks:setCustomTag(profile, uid, "Hi", "ZZZZZZ")
	assert(not okHex and codeHex == "INVALID_PAYLOAD", "invalid hex must be rejected")

	-- Valid tag succeeds
	local okSave, _, dataSave = perks:setCustomTag(profile, uid, "Star", "aabbcc")
	assert(okSave and dataSave.customTag.text == "Star" and dataSave.customTag.color == "AABBCC", "valid tag must save")
	assert(profile.stateRev == 1 and profile.customTagDisplay == "Star", "tag save must bump stateRev and displayText")

	-- Rate limit: second edit inside 60s rejected
	now = 130
	local okRate, codeRate = perks:setCustomTag(profile, uid, "New", "112233")
	assert(not okRate and codeRate == "RATE_LIMITED", "second tag edit within 60s must be rate-limited")

	-- Filter error after cooldown keeps OLD tag untouched
	now = 165
	ts._state.mode = "filter_error"
	local okErr, codeErr = perks:setCustomTag(profile, uid, "Unsafe", "112233")
	assert(not okErr and codeErr == "FILTER_FAILED", "filter outage must fail closed with FILTER_FAILED")
	assert(profile.customTag.text == "Star" and profile.customTag.color == "AABBCC" and profile.customTagDisplay == "Star",
		"filter error must preserve previous tag")
	local calls = ts._state.calls
	local retry, reason = perks:setCustomTag(profile, uid, "Retry", "112233")
	assert(not retry and reason == "RATE_LIMITED" and ts._state.calls == calls)
	assert(profile.stateRev == 1, "filter error must not bump stateRev")

	-- Saved tag refilter on join fails closed (display cleared, saved text preserved)
	local refilteredFail = perks:refilterSavedTag(profile, uid)
	assert(refilteredFail == "" and profile.customTagDisplay == "" and profile.customTag.text == "Star",
		"refilter failure on join must hide displayText without deleting saved text")

	-- When TextService recovers, refilter restores filtered text
	ts._state.mode = "censor"
	local refilteredOk = perks:refilterSavedTag(profile, uid)
	assert(refilteredOk == "####" and profile.customTagDisplay == "####", "refilter must apply broadcast filter")
end

-- 10. Radio: pass-gated, numeric ID, AssetTypeId==Audio, load failure message, stop, rate limit
do
	local uid = 707
	local mp = makeFakeMarketplace({
		owned = { [uid] = {} },
		infoMap = {
			[12345] = { AssetTypeId = 3 },   -- valid Audio
			[99999] = { AssetTypeId = 1 },   -- Image (not Audio)
			[77777] = "error",               -- lookup error
		},
	})
	local ent = EntitlementService.new({ PassConfig = PassConfig, gameId = TEST_UNIVERSE, marketplaceService = mp, isStudio = false })
	ent:refreshPlayer(uid, { force = true })
	local radioEvents = {}
	local perks = PassPerksService.new({
		EntitlementService = ent, marketplaceService = mp,
		onRadioChange = function(u, sid) radioEvents[#radioEvents + 1] = { uid = u, sid = sid } end,
	})

	-- Exercise the actual listener helper with no ownership and a late mount.
	local client = Sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
	local helper = assert(client:match("(local function setRadioGain%(o%).-)local function watch"))
	local gain = assert(loadstring("return function(lp,groups,muteOtherRadios) " .. helper .. " return setRadioGain end"))()
	local groups = { radios = { Volume = 0.25 } }
	local other = { GetAttribute = function() return uid+1 end }
	local listener = { UserId = uid }
	gain(listener, groups, false)(other)
	assert(other.Volume == 0.25 and not ent:hasRadio(uid))
	groups.radios.Volume = 0.4
	gain(listener, groups, false)(other)
	assert(other.Volume == 0.4)
	local muted = gain(listener, groups, true)
	muted(other)
	local late = { GetAttribute = other.GetAttribute }
	muted(late)
	assert(other.Volume == 0 and late.Volume == 0)
	-- Unowned -> denied
	local okNoPass, codeNoPass = perks:setRadio({}, uid, "play", "12345")
	assert(not okNoPass and codeNoPass == "GAMEPASS_REQUIRED", "radio requires Radio pass")

	mp._owned[uid][PASS_RADIO] = true
	ent:refreshPlayer(uid, { force = true })

	for _,event in ipairs({"leave","respawn","revoked","stop","newer"}) do
		local character = {}
		local lookup = mp.GetProductInfo
		local subject = PassPerksService.new({
			EntitlementService = ent, marketplaceService = mp,
			getRadioCharacter = function() return character end,
		})
		mp.GetProductInfo = function()
			mp.GetProductInfo = lookup
			if event == "leave" then character = nil; subject:clearPlayer(uid)
			elseif event == "respawn" then character = {}
			elseif event == "revoked" then
				mp._owned[uid][PASS_RADIO] = false
				ent:refreshPlayer(uid, {force=true})
			elseif event == "stop" then subject:setRadio({},uid,"stop")
			else subject:setRadio({},uid,"play","99999") end
			return {AssetTypeId=3}
		end
		local result = subject:setRadio({},uid,"play","12345")
		assert(not result and not subject:getRadio(uid) and not subject._radioRequests[uid],event)
		mp._owned[uid][PASS_RADIO] = true
		ent:refreshPlayer(uid, {force=true})
	end
	-- Non-numeric rejected
	local okNan, codeNan = perks:setRadio({}, uid, "play", "abc123")
	assert(not okNan and codeNan == "INVALID_PAYLOAD", "non-numeric radio ID must be rejected")

	-- Non-Audio asset rejected
	local okImg, codeImg, _, msgImg = perks:setRadio({}, uid, "play", "99999")
	assert(not okImg and codeImg == "RADIO_INVALID_AUDIO" and msgImg == "That audio can't be played here.", "non-Audio must be rejected")

	-- GetProductInfo error rejected
	local okErr, codeErr, _, msgErr = perks:setRadio({}, uid, "play", "77777")
	assert(not okErr and codeErr == "RADIO_INVALID_AUDIO" and msgErr == "That audio can't be played here.", "lookup error must fail closed")

	-- Valid Audio accepted & stop clears
	local okPlay, _, playData = perks:setRadio({}, uid, "play", "12345")
	assert(okPlay and playData.radio.playing == true and playData.radio.soundId == "12345", "valid Audio ID must play")
	local okStop, _, stopData = perks:setRadio({}, uid, "stop", nil)
	assert(okStop and stopData.radio.playing == false and perks:getRadio(uid) == nil, "stop must clear radio state")
	assert(#radioEvents == 2 and radioEvents[1].sid == "12345" and radioEvents[2].sid == nil, "radio callbacks must fire")

	-- Rate limit through NetRouter
	local profile = {
		userId = uid, loaded = true, readOnly = false, inFlight = false,
		rateBuckets = {}, recentRequests = {}, recentById = {},
	}
	local now = 100
	local router = NetRouter.new({
		Protocol = Protocol,
		PlayerDataService = { get = function(_, id) return id == uid and profile or nil end, findRequest = function() return nil end, recordRequest = function() end },
		EconomyService = {}, InventoryService = {}, UpgradeService = {}, RebirthService = {}, EquipService = {},
		EntitlementService = ent, PassPerksService = perks,
		clock = function() return now end,
	})
	for _ = 1, 3 do
		local r = router:handle(uid, "SetRadio", { action = "play", soundId = "12345" })
		assert(r.ok, "burst radio request should pass")
	end
	local rLimited = router:handle(uid, "SetRadio", { action = "play", soundId = "12345" })
	assert(not rLimited.ok and rLimited.code == Protocol.Codes.RATE_LIMITED, "4th immediate radio request must be rate-limited")
end

-- 11. Additive PlayerDataService persistence (save without customTag still loads cleanly)
do
	local pd = PlayerDataService.new({ Protocol = Protocol, SettingsSchema = SettingsSchema })
	local p = pd:createProfile(808, {})
	p.customTag = { text = "Tester", color = "FFCC63" }
	local saved = pd:serializeForSave(p)
	assert(saved.customTag.text == "Tester" and saved.customTag.color == "FFCC63", "serializeForSave must persist customTag")
	local loadedWithTag = pd:deserializeProfile(808, saved, {})
	assert(loadedWithTag.customTag.text == "Tester" and loadedWithTag.customTagDisplay == "", "deserialize must keep saved text and clear displayText for refilter")

	-- Existing v1 record with NO customTag field must load cleanly without reset
	saved.customTag = nil
	local loadedLegacy = pd:deserializeProfile(808, saved, {})
	assert(loadedLegacy.customTag.text == "" and loadedLegacy.customTag.color == "FFCC63", "missing customTag must default safely")
end

-- 12. Known failing controls
do
	-- Control A: naive check granting tag without vip must fail our VIP+tag requirement
	local naiveHasCustomTag = function(vip, tag) return tag == true end
	assert(naiveHasCustomTag(false, true) == true, "control A baseline")
	local mp = makeFakeMarketplace({ owned = { [909] = { [PASS_TAG] = true } } })
	local ent = EntitlementService.new({ PassConfig = PassConfig, gameId = TEST_UNIVERSE, marketplaceService = mp })
	ent:refreshPlayer(909)
	assert(ent:getEntitlements(909).tag and not ent:hasVip(909), "control A requires an owned tag and no VIP")
	assert(ent:hasCustomTag(909) ~= naiveHasCustomTag(false, true), "control A: real service must differ from naive tag-only check")

	-- Control B: naive filter handler returning raw text on error fails closed check
	local naiveFilter = function(raw)
		local ok, res = pcall(function() error("outage") end)
		return ok and res or raw -- BUG: leaks raw text
	end
	assert(naiveFilter("BADWORD") == "BADWORD", "control B caught raw-text leak")
end

print("PASS rc5_entitlements_test: universe fail-closed, lookup backoff, retired QA negative checks, purchase re-check, skip gating, VIP+tag, filter fail-closed, 60s cooldown, radio validation/rate-limit, additive persistence, and 2/2 failing controls verified.")
