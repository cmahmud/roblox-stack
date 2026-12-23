#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v2.0.3 -> v2.1 (RC5 gamepass wiring).

Adds:
  * ServerScriptService/Config/PassConfig (universe-keyed pass IDs, off-sale flags)
  * ServerScriptService/Services/PassPerksService (Custom Tag filtering/persistence,
    Radio Audio API + MarketplaceService validation, VIP/tag overhead BillboardGui)

Updates:
  * ReplicatedStorage/Shared/Protocol (SetCustomTag, SetRadio, FILTER_FAILED,
    RADIO_INVALID_AUDIO, rate limits)
  * ServerScriptService/Services/EntitlementService (UserOwnsGamePassAsync + pcall +
    cache + backoff retry + PromptGamePassPurchaseFinished re-check + Studio-only
    CC_QA_PassOverrides QA hook)
  * ServerScriptService/Services/PlayerDataService (additive customTag persistence,
    optional entitlements snapshot)
  * ServerScriptService/Services/NetRouter (skip gating on OpenCase/OpenAgain,
    SetCustomTag, SetRadio endpoints)
  * ServerScriptService/Services/Bootstrap (PassConfig/PassPerksService wiring,
    DefaultListenerLocation=Character, PromptGamePassPurchaseFinished listener,
    StateDelta entitlement pushes, Studio QA override listener, respawn/cleanup)
  * StarterPlayer/StarterPlayerScripts/TicketDeckV4 (VIP chat prefix, AudioPlayer
    radio volume/mute listener, Skip toggle unblocked when owned, Shop S2 real perk
    copy/states, live Custom Tag editor, Radio UI)
"""
import argparse
import difflib
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v2.0.3 - verified before RC5 passes.rbxlx")
EXPECTED_BACKUP_SHA = "9fb1c6f84c33e14c9c07342f5e1b068053f17bce9ad13525311f41fb3ce8087d"
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
PLACE_SOURCES_PATH = os.path.join(ROOT, "Evidence", "place_sources.luau")
DIFF_PATH = os.path.join(ROOT, "Evidence", "v2.0.3-to-v2.1-RC5 passes.diff")
SHA_LOG_PATH = os.path.join(ROOT, "Evidence", "SHA256SUMS.txt")

PASS_CONFIG_REF = "RBXRC5A0000000000000000000000001"
PASS_PERKS_REF = "RBXRC5A0000000000000000000000002"

PASS_CONFIG_SRC = """-- ServerScriptService/Config/PassConfig.luau
-- Server-only gamepass configuration keyed by game.GameId.
-- Unknown universes (including GameId 0) return no pass IDs and fail closed.
local PassConfig = {}

PassConfig.KEYS = table.freeze({ "skip", "vip", "radio", "tag" })

local BY_UNIVERSE = table.freeze({
\t-- Case Clicker (Private Test)
\t[10791243107] = table.freeze({
\t\tskip = table.freeze({
\t\t\tid = 2132254734,
\t\t\tonSale = false,
\t\t\tprice = 1499,
\t\t\tname = "Skip Animation",
\t\t}),
\t\tvip = table.freeze({
\t\t\tid = 2129926683,
\t\t\tonSale = false,
\t\t\tprice = 499,
\t\t\tname = "VIP",
\t\t}),
\t\tradio = table.freeze({
\t\t\tid = 2130628928,
\t\t\tonSale = false,
\t\t\tprice = 249,
\t\t\tname = "Radio",
\t\t}),
\t\ttag = table.freeze({
\t\t\tid = 2130766771,
\t\t\tonSale = false,
\t\t\tprice = 249,
\t\t\tname = "Custom Tag",
\t\t\trequires = "vip",
\t\t}),
\t}),
})

function PassConfig.getUniverse(gameId)
\tif type(gameId) ~= "number" or gameId <= 0 then
\t\treturn nil
\tend
\treturn BY_UNIVERSE[gameId]
end

function PassConfig.getPass(gameId, key)
\tlocal u = PassConfig.getUniverse(gameId)
\tif not u or type(key) ~= "string" then
\t\treturn nil
\tend
\treturn u[key]
end

function PassConfig.getPassId(gameId, key)
\tlocal p = PassConfig.getPass(gameId, key)
\treturn p and p.id or nil
end

function PassConfig.isOnSale(gameId, key)
\tlocal p = PassConfig.getPass(gameId, key)
\treturn p ~= nil and p.onSale == true
end

function PassConfig.keyForPassId(gameId, passId)
\tif type(passId) ~= "number" or passId <= 0 then
\t\treturn nil
\tend
\tlocal u = PassConfig.getUniverse(gameId)
\tif not u then
\t\treturn nil
\tend
\tfor _, key in ipairs(PassConfig.KEYS) do
\t\tlocal p = u[key]
\t\tif p and p.id == passId then
\t\t\treturn key
\t\tend
\tend
\treturn nil
end

function PassConfig.getPublicMeta(gameId)
\tlocal onSale = {}
\tlocal passIds = {}
\tlocal u = PassConfig.getUniverse(gameId)
\tfor _, key in ipairs(PassConfig.KEYS) do
\t\tlocal p = u and u[key] or nil
\t\tonSale[key] = (p ~= nil and p.onSale == true)
\t\tif p and p.onSale == true and p.id then
\t\t\tpassIds[key] = p.id
\t\tend
\tend
\treturn onSale, passIds
end

return table.freeze(PassConfig)
"""

ENTITLEMENT_SERVICE_SRC = """-- ServerScriptService/Services/EntitlementService.luau
-- Server-side gamepass ownership service (RC5).
-- Checks MarketplaceService:UserOwnsGamePassAsync inside pcall, caches per session,
-- retries failed lookups with exponential backoff, fails closed on unknown universe
-- or lookup error, and re-checks ownership on PromptGamePassPurchaseFinished.
--
-- [QA-HOOK — REMOVE IN RELEASE PASS]
-- Studio-only override via ServerStorage attribute `CC_QA_PassOverrides`
-- (comma-separated keys e.g. "vip,tag,skip,radio", or "all", or "") or per-user
-- `CC_QA_PassOverrides_<userId>`. Strictly inactive when RunService:IsStudio() is false.
local EntitlementService = {}
EntitlementService.__index = EntitlementService

EntitlementService.QA_OVERRIDE_ATTR = "CC_QA_PassOverrides"
EntitlementService.RETRY_BACKOFF_BASE = 1.0
EntitlementService.RETRY_BACKOFF_MAX = 16.0
EntitlementService.RETRY_MAX_ATTEMPTS = 5
local PASS_KEYS = { "skip", "vip", "radio", "tag" }

local function parseOverrideString(raw)
\tif type(raw) ~= "string" then return nil end
\tlocal s = raw:match("^%s*(.-)%s*$")
\tif s == "" then return {} end
\tlocal out = {}
\tif string.lower(s) == "all" then
\t\tfor _, k in ipairs(PASS_KEYS) do out[k] = true end
\t\treturn out
\tend
\tfor token in string.gmatch(s, "[^,%s]+") do
\t\tlocal lk = string.lower(token)
\t\tfor _, k in ipairs(PASS_KEYS) do
\t\t\tif lk == k then
\t\t\t\tout[k] = true
\t\t\t\tbreak
\t\t\tend
\t\tend
\tend
\treturn out
end

function EntitlementService.new(deps)
\tlocal d = deps or {}
\tlocal isStudio = false
\tif d.isStudio ~= nil then
\t\tisStudio = (d.isStudio == true)
\telseif d.runService then
\t\tlocal okS, r = pcall(function() return d.runService:IsStudio() end)
\t\tif okS then isStudio = (r == true) end
\tend
\treturn setmetatable({
\t\t_PassConfig = d.PassConfig,
\t\t_gameId = d.gameId,
\t\t_getGameId = d.getGameId,
\t\t_marketplace = d.marketplaceService,
\t\t_serverStorage = d.serverStorage,
\t\t_isStudio = isStudio,
\t\t_clock = d.clock or os.clock,
\t\t_onChange = d.onChange,
\t\t_overrides = d.overrides or {},
\t\t_studioOverrides = {},
\t\t_cache = {},      -- [userId] = { [key] = bool }
\t\t_retryState = {}, -- [userId] = { [key] = { attempts = n, nextRetryAt = t } }
\t}, EntitlementService)
end

function EntitlementService:_resolveGameId()
\tif self._getGameId then
\t\tlocal ok, id = pcall(self._getGameId)
\t\tif ok and type(id) == "number" then return id end
\t\treturn 0
\tend
\tif type(self._gameId) == "number" then
\t\treturn self._gameId
\tend
\treturn 0
end

function EntitlementService:_getStudioOverrideMap(userId)
\t-- [QA-HOOK — REMOVE IN RELEASE PASS] Strictly gated on _isStudio == true.
\tif not self._isStudio then
\t\treturn nil
\tend
\tlocal direct = self._studioOverrides[userId]
\tif type(direct) == "table" then
\t\treturn direct
\tend
\tif self._serverStorage then
\t\tlocal okU, rawU = pcall(function()
\t\t\treturn self._serverStorage:GetAttribute(EntitlementService.QA_OVERRIDE_ATTR .. "_" .. tostring(userId))
\t\tend)
\t\tif okU and type(rawU) == "string" then
\t\t\treturn parseOverrideString(rawU)
\t\tend
\t\tlocal okG, rawG = pcall(function()
\t\t\treturn self._serverStorage:GetAttribute(EntitlementService.QA_OVERRIDE_ATTR)
\t\tend)
\t\tif okG and type(rawG) == "string" then
\t\t\treturn parseOverrideString(rawG)
\t\tend
\tend
\treturn nil
end

function EntitlementService:setStudioOverride(userId, overrideMap)
\t-- [QA-HOOK — REMOVE IN RELEASE PASS] No-op outside Studio.
\tif not self._isStudio then
\t\treturn false
\tend
\tif overrideMap == nil then
\t\tself._studioOverrides[userId] = nil
\telseif type(overrideMap) == "table" then
\t\tlocal clean = {}
\t\tfor _, k in ipairs(PASS_KEYS) do
\t\t\tclean[k] = (overrideMap[k] == true)
\t\tend
\t\tself._studioOverrides[userId] = clean
\telse
\t\treturn false
\tend
\tif self._onChange then
\t\tself._onChange(userId, self:getEntitlements(userId))
\tend
\treturn true
end

function EntitlementService:_lookupOne(userId, key, force)
\tlocal cache = self._cache[userId]
\tif not cache then
\t\tcache = {}
\t\tself._cache[userId] = cache
\tend
\tif not force and cache[key] ~= nil then
\t\treturn cache[key], true
\tend
\tif not self._PassConfig or not self._marketplace then
\t\t-- Fail closed when config or marketplace service is missing.
\t\tcache[key] = nil
\t\treturn false, false
\tend
\tlocal gid = self:_resolveGameId()
\tlocal passId = self._PassConfig.getPassId(gid, key)
\tif not passId then
\t\t-- Unknown universe (including GameId 0) or unconfigured pass: fail closed.
\t\tcache[key] = false
\t\treturn false, true
\tend
\tlocal retryMap = self._retryState[userId]
\tif not retryMap then
\t\tretryMap = {}
\t\tself._retryState[userId] = retryMap
\tend
\tlocal now = self._clock()
\tlocal rs = retryMap[key]
\tif not force and rs and now < rs.nextRetryAt then
\t\treturn false, false
\tend
\tlocal ok, owned = pcall(function()
\t\treturn self._marketplace:UserOwnsGamePassAsync(userId, passId)
\tend)
\tif ok and type(owned) == "boolean" then
\t\tcache[key] = owned
\t\tretryMap[key] = nil
\t\treturn owned, true
\tend
\t-- Lookup error: fail closed (not owned) and record bounded exponential backoff.
\tlocal attempts = (rs and rs.attempts or 0) + 1
\tlocal delay = math.min(
\t\tEntitlementService.RETRY_BACKOFF_MAX,
\t\tEntitlementService.RETRY_BACKOFF_BASE * (2 ^ math.min(attempts - 1, 5))
\t)
\tretryMap[key] = {
\t\tattempts = math.min(attempts, EntitlementService.RETRY_MAX_ATTEMPTS),
\t\tnextRetryAt = now + delay,
\t}
\tcache[key] = nil
\treturn false, false
end

function EntitlementService:refreshPlayer(userId, opts)
\tlocal force = type(opts) == "table" and opts.force == true
\tlocal prev = self:getEntitlements(userId)
\tfor _, key in ipairs(PASS_KEYS) do
\t\tself:_lookupOne(userId, key, force)
\tend
\tlocal cur = self:getEntitlements(userId)
\tif self._onChange and (
\t\tprev.skip ~= cur.skip
\t\tor prev.vip ~= cur.vip
\t\tor prev.radio ~= cur.radio
\t\tor prev.tag ~= cur.tag
\t\tor (type(opts) == "table" and opts.notify == true)
\t) then
\t\tself._onChange(userId, cur)
\tend
\treturn cur
end

function EntitlementService:handlePurchaseFinished(userId, passId, wasPurchased)
\tif not wasPurchased then
\t\treturn false, nil
\tend
\tif not self._PassConfig then
\t\treturn false, nil
\tend
\tlocal gid = self:_resolveGameId()
\tlocal key = self._PassConfig.keyForPassId(gid, passId)
\tif not key then
\t\treturn false, nil
\tend
\t-- Re-verify ownership server-side; never grant purely from event argument.
\tlocal owned = self:_lookupOne(userId, key, true)
\tlocal snap = self:getEntitlements(userId)
\tif self._onChange then
\t\tself._onChange(userId, snap)
\tend
\treturn owned == true, snap
end

function EntitlementService:_rawOwned(userId, key)
\t-- Legacy headless test override table support (only used when explicitly injected).
\tlocal legacy = self._overrides[userId]
\tif legacy then
\t\tif key == "skip" and legacy.skipOwned ~= nil then
\t\t\treturn legacy.skipOwned == true
\t\tend
\t\tif legacy[key] ~= nil then
\t\t\treturn legacy[key] == true
\t\tend
\tend
\tlocal qa = self:_getStudioOverrideMap(userId)
\tif qa ~= nil then
\t\treturn qa[key] == true
\tend
\tlocal cache = self._cache[userId]
\tif cache and cache[key] ~= nil then
\t\treturn cache[key] == true
\tend
\treturn false
end

function EntitlementService:hasSkipPass(userId)
\treturn self:_rawOwned(userId, "skip")
end

function EntitlementService:hasVip(userId)
\treturn self:_rawOwned(userId, "vip")
end

function EntitlementService:hasRadio(userId)
\treturn self:_rawOwned(userId, "radio")
end

function EntitlementService:hasCustomTag(userId)
\t-- Custom Tag requires BOTH VIP and Custom Tag passes.
\treturn self:_rawOwned(userId, "vip") and self:_rawOwned(userId, "tag")
end

function EntitlementService:getEntitlements(userId)
\tlocal skip = self:hasSkipPass(userId)
\tlocal vip = self:hasVip(userId)
\tlocal radio = self:hasRadio(userId)
\tlocal tag = self:_rawOwned(userId, "tag")
\tlocal onSale = { skip = false, vip = false, radio = false, tag = false }
\tlocal passIds = {}
\tif self._PassConfig then
\t\tlocal gid = self:_resolveGameId()
\t\tonSale, passIds = self._PassConfig.getPublicMeta(gid)
\tend
\treturn {
\t\tskip = skip,
\t\tvip = vip,
\t\tradio = radio,
\t\ttag = tag,
\t\tcanCustomTag = (vip and tag),
\t\tonSale = onSale,
\t\tpassIds = passIds,
\t}
end

function EntitlementService:clearPlayer(userId)
\tself._cache[userId] = nil
\tself._retryState[userId] = nil
\tself._studioOverrides[userId] = nil
end

function EntitlementService:isPaidRandomItemsRestricted(_userId)
\t-- Case-Bux stays earn-only; no Robux path into random rewards.
\treturn false
end

return table.freeze(EntitlementService)
"""

PASS_PERKS_SERVICE_SRC = """-- ServerScriptService/Services/PassPerksService.luau
-- Server-side gamepass perk runtime (RC5):
--   * Custom Tag: length/char validation, 60s server cooldown (Roblox TextService guidance),
--     TextService:FilterStringAsync + GetNonChatStringForBroadcastAsync inside pcall,
--     fail closed (keep previous tag on error), refilter saved tag on join.
--   * Radio: numeric ID validation, MarketplaceService:GetProductInfo Audio asset check,
--     rate limit, session-only state, AudioPlayer + AudioEmitter + Wire rig helper.
--   * Overhead BillboardGui helper for gold VIP badge + filtered Custom Tag.
local PassPerksService = {}
PassPerksService.__index = PassPerksService

PassPerksService.MAX_TAG_LENGTH = 20
PassPerksService.TAG_COOLDOWN_SECONDS = 60.0
PassPerksService.AUDIO_ASSET_TYPE_ID = 3 -- Enum.AssetType.Audio.Value
PassPerksService.AUDIO_FAIL_MESSAGE = "That audio can't be played here."
PassPerksService.FILTER_FAIL_MESSAGE = "Couldn't verify your tag right now. Try again later."
PassPerksService.TAG_RATE_MESSAGE = "You can update your tag once per minute."
PassPerksService.TAG_REQUIRES_MESSAGE = "Requires both VIP and Custom Tag passes."
PassPerksService.RADIO_REQUIRES_MESSAGE = "Requires the Radio pass."
PassPerksService.RADIO_INVALID_ID_MESSAGE = "Enter a numeric Roblox audio ID."

local function trim(s)
\tif type(s) ~= "string" then return "" end
\treturn (s:match("^%s*(.-)%s*$"))
end

local function utf8Len(s)
\tif type(utf8) == "table" and type(utf8.len) == "function" then
\t\tlocal n = utf8.len(s)
\t\tif n ~= nil then return n end
\t\treturn nil
\tend
\treturn #s
end

function PassPerksService.validateTagInput(rawText, rawColor)
\tif type(rawText) ~= "string" then
\t\treturn false, nil, nil, "Enter tag text."
\tend
\tlocal text = trim(rawText)
\tif text == "" then
\t\treturn false, nil, nil, "Enter tag text."
\tend
\tif text:find("[%c]") then
\t\treturn false, nil, nil, "Tag contains invalid characters."
\tend
\tlocal len = utf8Len(text)
\tif not len or len < 1 or len > PassPerksService.MAX_TAG_LENGTH then
\t\treturn false, nil, nil, "Tag must be 1-" .. tostring(PassPerksService.MAX_TAG_LENGTH) .. " characters."
\tend
\tif type(rawColor) ~= "string" then
\t\treturn false, nil, nil, "Use six hex digits, e.g. #FFCC63."
\tend
\tlocal hex = trim(rawColor):match("^#?(%x%x%x%x%x%x)$")
\tif not hex then
\t\treturn false, nil, nil, "Use six hex digits, e.g. #FFCC63."
\tend
\treturn true, text, string.upper(hex), nil
end

function PassPerksService.validateAudioId(rawId)
\tlocal s = rawId
\tif type(s) == "number" then
\t\tif s ~= s or s <= 0 or math.floor(s) ~= s or s == math.huge then
\t\t\treturn false, nil, nil, PassPerksService.RADIO_INVALID_ID_MESSAGE
\t\tend
\t\ts = string.format("%.0f", s)
\tend
\tif type(s) ~= "string" then
\t\treturn false, nil, nil, PassPerksService.RADIO_INVALID_ID_MESSAGE
\tend
\tlocal trimmed = trim(s)
\tif #trimmed == 0 or #trimmed > 20 or not trimmed:match("^%d+$") then
\t\treturn false, nil, nil, PassPerksService.RADIO_INVALID_ID_MESSAGE
\tend
\tlocal num = tonumber(trimmed)
\tif not num or num <= 0 or num ~= num or num == math.huge then
\t\treturn false, nil, nil, PassPerksService.RADIO_INVALID_ID_MESSAGE
\tend
\treturn true, trimmed, num, nil
end

function PassPerksService.new(deps)
\tlocal d = deps or {}
\treturn setmetatable({
\t\t_EntitlementService = assert(d.EntitlementService, "PassPerksService requires EntitlementService"),
\t\t_textService = d.textService,
\t\t_marketplace = d.marketplaceService,
\t\t_clock = d.clock or os.clock,
\t\t_audioAssetTypeId = d.audioAssetTypeId or PassPerksService.AUDIO_ASSET_TYPE_ID,
\t\t_tagCooldown = d.tagCooldownSeconds or PassPerksService.TAG_COOLDOWN_SECONDS,
\t\t_lastTagAt = {},    -- [userId] = timestamp
\t\t_radios = {},       -- [userId] = { playing = true, soundId = "..." }
\t\t_onRadioChange = d.onRadioChange,
\t\t_onTagChange = d.onTagChange,
\t}, PassPerksService)
end

function PassPerksService:_filterBroadcast(text, userId)
\tif not self._textService then
\t\treturn false, nil
\tend
\tlocal okF, filterObj = pcall(function()
\t\tlocal ctxEnum = Enum and Enum.TextFilterContext and Enum.TextFilterContext.PublicChat or nil
\t\tif ctxEnum ~= nil then
\t\t\treturn self._textService:FilterStringAsync(text, userId, ctxEnum)
\t\tend
\t\treturn self._textService:FilterStringAsync(text, userId)
\tend)
\tif not okF or not filterObj then
\t\treturn false, nil
\tend
\tlocal okB, filtered = pcall(function()
\t\treturn filterObj:GetNonChatStringForBroadcastAsync()
\tend)
\tif not okB or type(filtered) ~= "string" then
\t\treturn false, nil
\tend
\treturn true, filtered
end

function PassPerksService:setCustomTag(profile, userId, rawText, rawColor)
\tif not self._EntitlementService:hasCustomTag(userId) then
\t\treturn false, "GAMEPASS_REQUIRED", nil, PassPerksService.TAG_REQUIRES_MESSAGE
\tend
\tlocal now = self._clock()
\tlocal last = self._lastTagAt[userId]
\tif last ~= nil and (now - last) < self._tagCooldown then
\t\treturn false, "RATE_LIMITED", nil, PassPerksService.TAG_RATE_MESSAGE
\tend
\tlocal okIn, cleanText, upperHex, inErr = PassPerksService.validateTagInput(rawText, rawColor)
\tif not okIn then
\t\treturn false, "INVALID_PAYLOAD", nil, inErr
\tend
\tlocal okFilter, filtered = self:_filterBroadcast(cleanText, userId)
\tif not okFilter then
\t\t-- Fail closed: preserve previous tag without mutating profile or stateRev.
\t\treturn false, "FILTER_FAILED", nil, PassPerksService.FILTER_FAIL_MESSAGE
\tend
\tself._lastTagAt[userId] = now
\tprofile.customTag = {
\t\ttext = cleanText,
\t\tcolor = upperHex,
\t}
\tprofile.customTagDisplay = filtered
\tprofile.dirty = true
\tprofile.dirtyRev = (profile.dirtyRev or 0) + 1
\tprofile.stateRev = (profile.stateRev or 0) + 1
\tlocal payload = {
\t\tcustomTag = {
\t\t\ttext = cleanText,
\t\t\tcolor = upperHex,
\t\t\tdisplayText = filtered,
\t\t},
\t\tstateRev = profile.stateRev,
\t}
\tif self._onTagChange then
\t\tself._onTagChange(userId, filtered, upperHex)
\tend
\treturn true, nil, payload, nil
end

function PassPerksService:refilterSavedTag(profile, userId)
\tif not profile or type(profile.customTag) ~= "table" then
\t\treturn ""
\tend
\tlocal savedText = trim(profile.customTag.text or "")
\tif savedText == "" then
\t\tprofile.customTagDisplay = ""
\t\treturn ""
\tend
\tlocal okFilter, filtered = self:_filterBroadcast(savedText, userId)
\tif okFilter and type(filtered) == "string" then
\t\tprofile.customTagDisplay = filtered
\t\treturn filtered
\tend
\t-- Fail closed on refilter failure: display nothing, keep saved text intact.
\tprofile.customTagDisplay = ""
\treturn ""
end

function PassPerksService:setRadio(_profile, userId, action, rawSoundId)
\tif not self._EntitlementService:hasRadio(userId) then
\t\treturn false, "GAMEPASS_REQUIRED", nil, PassPerksService.RADIO_REQUIRES_MESSAGE
\tend
\tif action == "stop" then
\t\tself._radios[userId] = nil
\t\tif self._onRadioChange then
\t\t\tself._onRadioChange(userId, nil)
\t\tend
\t\treturn true, nil, {
\t\t\tradio = { playing = false, soundId = "" },
\t\t}, nil
\tend
\tif action ~= "play" then
\t\treturn false, "INVALID_PAYLOAD", nil, "Invalid radio action."
\tend
\tlocal okId, idStr, idNum, idErr = PassPerksService.validateAudioId(rawSoundId)
\tif not okId then
\t\treturn false, "INVALID_PAYLOAD", nil, idErr
\tend
\tif not self._marketplace then
\t\treturn false, "RADIO_INVALID_AUDIO", nil, PassPerksService.AUDIO_FAIL_MESSAGE
\tend
\tlocal okInfo, info = pcall(function()
\t\tlocal infoType = Enum and Enum.InfoType and Enum.InfoType.Asset or nil
\t\tif infoType ~= nil then
\t\t\treturn self._marketplace:GetProductInfo(idNum, infoType)
\t\tend
\t\treturn self._marketplace:GetProductInfo(idNum)
\tend)
\tif not okInfo or type(info) ~= "table" or info.AssetTypeId ~= self._audioAssetTypeId then
\t\treturn false, "RADIO_INVALID_AUDIO", nil, PassPerksService.AUDIO_FAIL_MESSAGE
\tend
\tself._radios[userId] = { playing = true, soundId = idStr }
\tif self._onRadioChange then
\t\tself._onRadioChange(userId, idStr)
\tend
\treturn true, nil, {
\t\tradio = { playing = true, soundId = idStr },
\t}, nil
end

function PassPerksService:getRadio(userId)
\treturn self._radios[userId]
end

function PassPerksService:clearRadio(userId)
\tself._radios[userId] = nil
\tif self._onRadioChange then
\t\tself._onRadioChange(userId, nil)
\tend
end

function PassPerksService:clearPlayer(userId)
\tself._lastTagAt[userId] = nil
\tself._radios[userId] = nil
end

-- Engine helper: updates server-replicated player attributes and overhead VIP/CustomTag BillboardGui.
function PassPerksService.applyOverheadBadges(player, ent, displayTag, tagColorHex)
\tif not player then return end
\tpcall(function()
\t\tplayer:SetAttribute("CC_VIP", ent.vip == true)
\t\tplayer:SetAttribute("CC_CustomTagAllowed", ent.canCustomTag == true)
\t\tplayer:SetAttribute("CC_RadioOwned", ent.radio == true)
\t\tplayer:SetAttribute("CC_SkipOwned", ent.skip == true)
\tend)
\tlocal char = player.Character
\tif not char then return end
\tlocal head = char:FindFirstChild("Head")
\tif not head or not head:IsA("BasePart") then return end
\tlocal existing = head:FindFirstChild("CC_OverheadBadges")
\tlocal showVip = (ent.vip == true)
\tlocal showTag = (ent.canCustomTag == true) and type(displayTag) == "string" and displayTag ~= ""
\tif not showVip and not showTag then
\t\tif existing then existing:Destroy() end
\t\treturn
\tend
\tlocal gui = existing
\tif not gui or not gui:IsA("BillboardGui") then
\t\tif existing then existing:Destroy() end
\t\tgui = Instance.new("BillboardGui")
\t\tgui.Name = "CC_OverheadBadges"
\t\tgui.Size = UDim2.fromOffset(220, 26)
\t\t-- Positioned above TicketTag_ (0, 2.08, 0) so @Username and RAP remain untouched.
\t\tgui.StudsOffsetWorldSpace = Vector3.new(0, 3.05, 0)
\t\tgui.MaxDistance = 66
\t\tgui.AlwaysOnTop = false
\t\tgui.ResetOnSpawn = false
\t\tgui.Adornee = head
\t\tgui.Parent = head
\tend
\tlocal row = gui:FindFirstChild("Row")
\tif not row then
\t\trow = Instance.new("Frame")
\t\trow.Name = "Row"
\t\trow.BackgroundTransparency = 1
\t\trow.Size = UDim2.fromScale(1, 1)
\t\trow.Parent = gui
\t\tlocal layout = Instance.new("UIListLayout")
\t\tlayout.FillDirection = Enum.FillDirection.Horizontal
\t\tlayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
\t\tlayout.VerticalAlignment = Enum.VerticalAlignment.Center
\t\tlayout.Padding = UDim.new(0, 5)
\t\tlayout.Parent = row
\tend
\tlocal vipLbl = row:FindFirstChild("VIPBadge")
\tif showVip then
\t\tif not vipLbl then
\t\t\tvipLbl = Instance.new("TextLabel")
\t\t\tvipLbl.Name = "VIPBadge"
\t\t\tvipLbl.AutomaticSize = Enum.AutomaticSize.X
\t\t\tvipLbl.Size = UDim2.fromOffset(36, 20)
\t\t\tvipLbl.BackgroundColor3 = Color3.fromHex("3A2A08")
\t\t\tvipLbl.BackgroundTransparency = 0.15
\t\t\tvipLbl.BorderSizePixel = 0
\t\t\tvipLbl.Font = Enum.Font.SourceSansBold
\t\t\tvipLbl.TextSize = 14
\t\t\tvipLbl.TextColor3 = Color3.fromHex("FFD166")
\t\t\tvipLbl.TextStrokeColor3 = Color3.fromHex("07101A")
\t\t\tvipLbl.TextStrokeTransparency = 0.15
\t\t\tvipLbl.Text = "  VIP  "
\t\t\tlocal c = Instance.new("UICorner")
\t\t\tc.CornerRadius = UDim.new(0, 5)
\t\t\tc.Parent = vipLbl
\t\t\tlocal st = Instance.new("UIStroke")
\t\t\tst.Color = Color3.fromHex("FFD166")
\t\t\tst.Thickness = 1
\t\t\tst.Transparency = 0.25
\t\t\tst.Parent = vipLbl
\t\t\tvipLbl.Parent = row
\t\tend
\t\tvipLbl.LayoutOrder = 1
\t\tvipLbl.Visible = true
\telseif vipLbl then
\t\tvipLbl:Destroy()
\tend
\tlocal tagLbl = row:FindFirstChild("CustomTagLabel")
\tif showTag then
\t\tif not tagLbl then
\t\t\ttagLbl = Instance.new("TextLabel")
\t\t\ttagLbl.Name = "CustomTagLabel"
\t\t\ttagLbl.AutomaticSize = Enum.AutomaticSize.X
\t\t\ttagLbl.Size = UDim2.fromOffset(40, 20)
\t\t\ttagLbl.BackgroundColor3 = Color3.fromHex("0B1320")
\t\t\ttagLbl.BackgroundTransparency = 0.25
\t\t\ttagLbl.BorderSizePixel = 0
\t\t\ttagLbl.Font = Enum.Font.SourceSansBold
\t\t\ttagLbl.TextSize = 14
\t\t\ttagLbl.TextStrokeColor3 = Color3.fromHex("07101A")
\t\t\ttagLbl.TextStrokeTransparency = 0.12
\t\t\tlocal c = Instance.new("UICorner")
\t\t\tc.CornerRadius = UDim.new(0, 5)
\t\t\tc.Parent = tagLbl
\t\t\ttagLbl.Parent = row
\t\tend
\t\tlocal safeHex = (type(tagColorHex) == "string" and tagColorHex:match("^%x%x%x%x%x%x$")) or "FFCC63"
\t\ttagLbl.TextColor3 = Color3.fromHex(safeHex)
\t\ttagLbl.Text = "  [" .. displayTag .. "]  "
\t\ttagLbl.LayoutOrder = 2
\t\ttagLbl.Visible = true
\telseif tagLbl then
\t\ttagLbl:Destroy()
\tend
end

-- Engine helper: plays a validated Roblox audio ID from the owner's character
-- using the modern Audio API (AudioPlayer -> Wire -> AudioEmitter).
function PassPerksService.applyCharacterRadio(player, soundId, onLoadFailed)
\tif not player then return end
\tlocal char = player.Character
\tif not char then return end
\tlocal rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
\tfor _, oldParent in ipairs({ char:FindFirstChild("HumanoidRootPart"), char:FindFirstChild("Head") }) do
\t\tif oldParent then
\t\t\tlocal old = oldParent:FindFirstChild("CC_RadioRig")
\t\t\tif old then old:Destroy() end
\t\tend
\tend
\tif not soundId or soundId == "" or not rootPart then
\t\treturn
\tend
\tlocal okBuild, err = pcall(function()
\t\tlocal rig = Instance.new("Folder")
\t\trig.Name = "CC_RadioRig"
\t\tlocal audioPlayer = Instance.new("AudioPlayer")
\t\taudioPlayer.Name = "CC_RadioPlayer"
\t\taudioPlayer.Asset = "rbxassetid://" .. tostring(soundId)
\t\taudioPlayer.Looping = true
\t\taudioPlayer.AutoLoad = true
\t\taudioPlayer.Volume = 1
\t\taudioPlayer:SetAttribute("CC_RadioOwnerUserId", player.UserId)
\t\taudioPlayer.Parent = rig

\t\tlocal emitter = Instance.new("AudioEmitter")
\t\temitter.Name = "CC_RadioEmitter"
\t\tpcall(function()
\t\t\temitter.DistanceAttenuationMode = Enum.DistanceAttenuationMode.Inverse
\t\tend)
\t\temitter.Parent = rootPart

\t\tlocal wire = Instance.new("Wire")
\t\twire.Name = "CC_RadioWire"
\t\twire.SourceInstance = audioPlayer
\t\twire.TargetInstance = emitter
\t\twire.Parent = rig

\t\trig.Destroying:Once(function()
\t\t\tif emitter and emitter.Parent then emitter:Destroy() end
\t\tend)

\t\tlocal failed = false
\t\tlocal function handleFail()
\t\t\tif failed then return end
\t\t\tfailed = true
\t\t\tif rig.Parent then rig:Destroy() end
\t\t\tif onLoadFailed then onLoadFailed(PassPerksService.AUDIO_FAIL_MESSAGE) end
\t\tend
\t\tpcall(function()
\t\t\taudioPlayer.AssetLoadFailed:Connect(handleFail)
\t\tend)
\t\trig.Parent = rootPart
\t\taudioPlayer:Play()
\tend)
\tif not okBuild and onLoadFailed then
\t\tonLoadFailed(PassPerksService.AUDIO_FAIL_MESSAGE)
\tend
end

return table.freeze(PassPerksService)
"""


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def replace_once(src, old, new, label):
    count = src.count(old)
    assert count == 1, f"{label}: expected 1 match, found {count} for snippet:\n{old[:180]}"
    return src.replace(old, new, 1)


def get_script_source(xml_text, script_name):
    root = ET.fromstring(xml_text)
    matches = []
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        src_el = props.find("./ProtectedString[@name='Source']")
        if name_el is not None and name_el.text == script_name and src_el is not None:
            matches.append(src_el.text or "")
    assert len(matches) == 1, f"get_script_source({script_name}): found {len(matches)}"
    return matches[0]


def replace_script_cdata(xml_text, script_name, transform_fn, label):
    root = ET.fromstring(xml_text)
    matches = []
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        if name_el is not None and name_el.text == script_name:
            src_el = props.find("./ProtectedString[@name='Source']")
            if src_el is not None:
                matches.append((item.attrib.get("referent"), src_el.text or ""))
    assert len(matches) == 1, f"{label}: expected 1 script named {script_name}, found {len(matches)}"
    referent, old_src = matches[0]
    new_src = transform_fn(old_src)
    assert "]]>" not in new_src, f"{label}: new source contains ']]>'"

    ref_marker = f'referent="{referent}"'
    ref_idx = xml_text.find(ref_marker)
    assert ref_idx != -1, f"{label}: referent {referent} not found"
    ps_open = '<ProtectedString name="Source"><![CDATA['
    ps_start = xml_text.find(ps_open, ref_idx)
    assert ps_start != -1, f"{label}: ProtectedString CDATA start not found"
    cdata_start = ps_start + len(ps_open)
    cdata_end = xml_text.find("]]></ProtectedString>", cdata_start)
    assert cdata_end != -1, f"{label}: ProtectedString CDATA end not found"
    assert xml_text[cdata_start:cdata_end] == old_src, f"{label}: raw CDATA mismatch"
    return xml_text[:cdata_start] + new_src + xml_text[cdata_end:], old_src, new_src


def insert_module_before_script(xml_text, anchor_script_name, new_ref, new_name, new_src):
    assert "]]>" not in new_src, f"{new_name}: source contains ']]>'"
    root = ET.fromstring(xml_text)
    anchor_ref = None
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        if name_el is not None and name_el.text == anchor_script_name:
            anchor_ref = item.attrib.get("referent")
            break
    assert anchor_ref is not None, f"Anchor script {anchor_script_name} not found"
    marker = f'<Item class="ModuleScript" referent="{anchor_ref}">'
    idx = xml_text.find(marker)
    if idx == -1:
        marker = f'<Item class="Script" referent="{anchor_ref}">'
        idx = xml_text.find(marker)
    assert idx != -1, f"Raw XML marker for {anchor_script_name} ({anchor_ref}) not found"

    module_xml = (
        f'<Item class="ModuleScript" referent="{new_ref}">\n'
        f'\t\t\t\t<Properties>\n'
        f'\t\t\t\t\t<string name="Name">{new_name}</string>\n'
        f'\t\t\t\t\t<ProtectedString name="Source"><![CDATA[{new_src}]]></ProtectedString>\n'
        f'\t\t\t\t</Properties>\n'
        f'\t\t\t</Item>\n\t\t\t'
    )
    return xml_text[:idx] + module_xml + xml_text[idx:]


def patch_protocol(src):
    src = replace_once(
        src,
        '\t"ResetSettings",\n\t"RequestSnapshot",',
        '\t"ResetSettings",\n\t"RequestSnapshot",\n\t"SetCustomTag",\n\t"SetRadio",',
        "Protocol.ClientEvents",
    )
    src = replace_once(
        src,
        '\tGAMEPASS_REQUIRED = "GAMEPASS_REQUIRED",\n\tNOT_ELIGIBLE = "NOT_ELIGIBLE",',
        '\tGAMEPASS_REQUIRED = "GAMEPASS_REQUIRED",\n\tFILTER_FAILED = "FILTER_FAILED",\n\tRADIO_INVALID_AUDIO = "RADIO_INVALID_AUDIO",\n\tNOT_ELIGIBLE = "NOT_ELIGIBLE",',
        "Protocol.Codes",
    )
    src = replace_once(
        src,
        '\tGAMEPASS_REQUIRED = "Requires the Skip Animation pass.",\n\tNOT_ELIGIBLE = "Need 1B eligible wealth to rebirth.",',
        '\tGAMEPASS_REQUIRED = "Requires the Skip Animation pass.",\n\tFILTER_FAILED = "Couldn\'t verify your tag right now. Try again later.",\n\tRADIO_INVALID_AUDIO = "That audio can\'t be played here.",\n\tNOT_ELIGIBLE = "Need 1B eligible wealth to rebirth.",',
        "Protocol.Messages",
    )
    src = replace_once(
        src,
        '\tEquip = table.freeze({ burst = 4, refillPerSec = 2 }),\n\tDefault = table.freeze({ burst = 10, refillPerSec = 4 }),',
        '\tEquip = table.freeze({ burst = 4, refillPerSec = 2 }),\n\tSetCustomTag = table.freeze({ minInterval = 60.0 }),\n\tSetRadio = table.freeze({ burst = 3, refillPerSec = 0.2 }),\n\tDefault = table.freeze({ burst = 10, refillPerSec = 4 }),',
        "Protocol.RateLimits",
    )
    return src


def patch_player_data(src):
    src = replace_once(
        src,
        '\t-- settings\n\tif type(record.settings) ~= "table" then\n\t\treturn false, "settings_type"\n\tend',
        '\t-- settings\n\tif type(record.settings) ~= "table" then\n\t\treturn false, "settings_type"\n\tend\n\n\t-- customTag (optional additive RC5 field; absent loads cleanly)\n\tif record.customTag ~= nil then\n\t\tif type(record.customTag) ~= "table" then\n\t\t\treturn false, "customTag_type"\n\t\tend\n\t\tif record.customTag.text ~= nil and (type(record.customTag.text) ~= "string" or #record.customTag.text > 80) then\n\t\t\treturn false, "customTag_text"\n\t\tend\n\t\tif record.customTag.color ~= nil and (type(record.customTag.color) ~= "string" or not record.customTag.color:match("^#?%x%x%x%x%x%x$")) then\n\t\t\treturn false, "customTag_color"\n\t\tend\n\tend',
        "PlayerDataService.validateV1Record.customTag",
    )
    src = replace_once(
        src,
        '\t\tsettingsObj = settingsObj,\n\t\tskipOwned = o.skipOwned == true,',
        '\t\tsettingsObj = settingsObj,\n\t\tskipOwned = o.skipOwned == true,\n\t\tcustomTag = { text = "", color = "FFCC63" },\n\t\tcustomTagDisplay = "",',
        "PlayerDataService.createProfile.customTag",
    )
    src = replace_once(
        src,
        '\tprofile.dirty = false\n\tprofile.dirtyRev = 0',
        '\tif type(record.customTag) == "table" then\n\t\tlocal ctText = type(record.customTag.text) == "string" and record.customTag.text or ""\n\t\tlocal ctColor = type(record.customTag.color) == "string" and record.customTag.color:match("^#?(%x%x%x%x%x%x)$") or "FFCC63"\n\t\tprofile.customTag = { text = ctText, color = string.upper(ctColor) }\n\t\t-- Never display saved text unfiltered; Bootstrap refilters on join.\n\t\tprofile.customTagDisplay = ""\n\tend\n\n\tprofile.dirty = false\n\tprofile.dirtyRev = 0',
        "PlayerDataService.deserializeProfile.customTag",
    )
    src = replace_once(
        src,
        '\t\tequipped = table.clone(profile.equipped),\n\t\tsettings = {',
        '\t\tequipped = table.clone(profile.equipped),\n\t\tcustomTag = {\n\t\t\ttext = (profile.customTag and profile.customTag.text) or "",\n\t\t\tcolor = (profile.customTag and profile.customTag.color) or "FFCC63",\n\t\t},\n\t\tsettings = {',
        "PlayerDataService.serializeForSave.customTag",
    )
    src = replace_once(
        src,
        '\t\tsettings = profile.settingsObj and profile.settingsObj:snapshot() or {},\n\t\tlastReceipt = profile.lastReceipt and table.clone(profile.lastReceipt) or nil,',
        '\t\tsettings = profile.settingsObj and profile.settingsObj:snapshot() or {},\n\t\tcustomTag = {\n\t\t\ttext = (profile.customTag and profile.customTag.text) or "",\n\t\t\tcolor = (profile.customTag and profile.customTag.color) or "FFCC63",\n\t\t\tdisplayText = profile.customTagDisplay or "",\n\t\t},\n\t\tlastReceipt = profile.lastReceipt and table.clone(profile.lastReceipt) or nil,',
        "PlayerDataService.snapshot.customTag",
    )
    return src


def patch_net_router(src):
    src = replace_once(
        src,
        '\t\t_EquipService = assert(d.EquipService, "NetRouter requires EquipService"),\n\t\t_clock = d.clock or os.clock,',
        '\t\t_EquipService = assert(d.EquipService, "NetRouter requires EquipService"),\n\t\t_EntitlementService = d.EntitlementService,\n\t\t_PassPerksService = d.PassPerksService,\n\t\t_clock = d.clock or os.clock,',
        "NetRouter.new.deps",
    )
    src = replace_once(
        src,
        '\telseif endpoint == "OpenCase" then\n\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { caseId = true, qty = true, requestId = true }) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not isFiniteInt(payload.caseId) or payload.caseId < 1 or payload.caseId > 7 then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not isFiniteInt(payload.qty) or payload.qty < 1 or payload.qty > P.MAX_SAFE then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\t-- Allow duplicate requestId replay and reject concurrent in-flight opens before cooldown\n\t\tlocal cached = self._PlayerDataService:findRequest(profile, payload.requestId)\n\t\tif cached then\n\t\t\treturn P.ok(cached.response and cached.response.data or nil, nil, C.DUPLICATE_IGNORED)\n\t\tend\n\t\tif profile.inFlight then\n\t\t\treturn P.err(C.BUSY)\n\t\tend\n\t\tif not checkMinInterval(profile, "Open", P.RateLimits.OpenCase.minInterval, now) then\n\t\t\treturn P.err(C.RATE_LIMITED)\n\t\tend\n\t\treturn withSingleFlight(self, profile, payload.requestId, function()\n\t\t\tlocal ok, errCode, data = self._EconomyService:openCase(profile, payload.caseId, payload.qty, overrideRng, payload.requestId)\n\t\t\treturn toResult(self, ok, errCode, data, data)\n\t\tend)',
        '\telseif endpoint == "OpenCase" then\n\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { caseId = true, qty = true, requestId = true, skip = true }) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif payload.skip ~= nil and type(payload.skip) ~= "boolean" then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not isFiniteInt(payload.caseId) or payload.caseId < 1 or payload.caseId > 7 then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not isFiniteInt(payload.qty) or payload.qty < 1 or payload.qty > P.MAX_SAFE then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tlocal skipOwned = (self._EntitlementService and self._EntitlementService:hasSkipPass(userId))\n\t\t\tor (not self._EntitlementService and profile.settingsObj and profile.settingsObj:get("skipOwned") == true)\n\t\tif payload.skip == true and not skipOwned then\n\t\t\treturn P.err(C.GAMEPASS_REQUIRED)\n\t\tend\n\t\t-- Allow duplicate requestId replay and reject concurrent in-flight opens before cooldown\n\t\tlocal cached = self._PlayerDataService:findRequest(profile, payload.requestId)\n\t\tif cached then\n\t\t\treturn P.ok(cached.response and cached.response.data or nil, nil, C.DUPLICATE_IGNORED)\n\t\tend\n\t\tif profile.inFlight then\n\t\t\treturn P.err(C.BUSY)\n\t\tend\n\t\tif not checkMinInterval(profile, "Open", P.RateLimits.OpenCase.minInterval, now) then\n\t\t\treturn P.err(C.RATE_LIMITED)\n\t\tend\n\t\treturn withSingleFlight(self, profile, payload.requestId, function()\n\t\t\tlocal ok, errCode, data = self._EconomyService:openCase(profile, payload.caseId, payload.qty, overrideRng, payload.requestId)\n\t\t\tif ok and data and payload.skip == true then\n\t\t\t\tdata.skipApplied = true\n\t\t\t\tif data.lastReceipt then data.lastReceipt.skipApplied = true end\n\t\t\t\tif data.receipt then data.receipt.skipApplied = true end\n\t\t\tend\n\t\t\treturn toResult(self, ok, errCode, data, data)\n\t\tend)',
        "NetRouter.OpenCase",
    )
    src = replace_once(
        src,
        '\telseif endpoint == "OpenAgain" then\n\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { requestId = true }) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tlocal cached = self._PlayerDataService:findRequest(profile, payload.requestId)\n\t\tif cached then\n\t\t\treturn P.ok(cached.response and cached.response.data or nil, nil, C.DUPLICATE_IGNORED)\n\t\tend\n\t\tif profile.inFlight then\n\t\t\treturn P.err(C.BUSY)\n\t\tend\n\t\tif not checkMinInterval(profile, "Open", P.RateLimits.OpenAgain.minInterval, now) then\n\t\t\treturn P.err(C.RATE_LIMITED)\n\t\tend\n\t\treturn withSingleFlight(self, profile, payload.requestId, function()\n\t\t\tlocal ok, errCode, data = self._EconomyService:openAgain(profile, overrideRng, payload.requestId)\n\t\t\treturn toResult(self, ok, errCode, data, data)\n\t\tend)',
        '\telseif endpoint == "OpenAgain" then\n\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { requestId = true, skip = true }) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif payload.skip ~= nil and type(payload.skip) ~= "boolean" then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tlocal skipOwned = (self._EntitlementService and self._EntitlementService:hasSkipPass(userId))\n\t\t\tor (not self._EntitlementService and profile.settingsObj and profile.settingsObj:get("skipOwned") == true)\n\t\tif payload.skip == true and not skipOwned then\n\t\t\treturn P.err(C.GAMEPASS_REQUIRED)\n\t\tend\n\t\tlocal cached = self._PlayerDataService:findRequest(profile, payload.requestId)\n\t\tif cached then\n\t\t\treturn P.ok(cached.response and cached.response.data or nil, nil, C.DUPLICATE_IGNORED)\n\t\tend\n\t\tif profile.inFlight then\n\t\t\treturn P.err(C.BUSY)\n\t\tend\n\t\tif not checkMinInterval(profile, "Open", P.RateLimits.OpenAgain.minInterval, now) then\n\t\t\treturn P.err(C.RATE_LIMITED)\n\t\tend\n\t\treturn withSingleFlight(self, profile, payload.requestId, function()\n\t\t\tlocal ok, errCode, data = self._EconomyService:openAgain(profile, overrideRng, payload.requestId)\n\t\t\tif ok and data and payload.skip == true then\n\t\t\t\tdata.skipApplied = true\n\t\t\t\tif data.lastReceipt then data.lastReceipt.skipApplied = true end\n\t\t\t\tif data.receipt then data.receipt.skipApplied = true end\n\t\t\tend\n\t\t\treturn toResult(self, ok, errCode, data, data)\n\t\tend)',
        "NetRouter.OpenAgain",
    )
    src = replace_once(
        src,
        '\t\tlocal data = { changed = changed, settings = profile.settingsObj:snapshot(), stateRev = profile.stateRev }\n\t\treturn P.ok(data, data)\n\tend\n\n\treturn P.err(C.INVALID_PAYLOAD, "Unknown endpoint.")',
        '\t\tlocal data = { changed = changed, settings = profile.settingsObj:snapshot(), stateRev = profile.stateRev }\n\t\treturn P.ok(data, data)\n\n\telseif endpoint == "SetCustomTag" then\n\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { text = true, color = true, requestId = true }) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif payload.requestId ~= nil and not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not self._PassPerksService then\n\t\t\treturn P.err(C.UNAVAILABLE)\n\t\tend\n\t\treturn withSingleFlight(self, profile, payload.requestId, function()\n\t\t\tlocal ok, errCode, data, errMsg = self._PassPerksService:setCustomTag(profile, userId, payload.text, payload.color)\n\t\t\tif ok then return P.ok(data, data) end\n\t\t\treturn P.err(errCode or C.INVALID_PAYLOAD, errMsg)\n\t\tend)\n\n\telseif endpoint == "SetRadio" then\n\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { action = true, soundId = true, requestId = true }) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif payload.requestId ~= nil and not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then\n\t\t\treturn P.err(C.INVALID_PAYLOAD)\n\t\tend\n\t\tif not self._PassPerksService then\n\t\t\treturn P.err(C.UNAVAILABLE)\n\t\tend\n\t\tlocal rl = P.RateLimits.SetRadio or P.RateLimits.Default\n\t\tif not checkTokenBucket(profile, "SetRadio", rl.burst, rl.refillPerSec, now) then\n\t\t\treturn P.err(C.RATE_LIMITED)\n\t\tend\n\t\treturn withSingleFlight(self, profile, payload.requestId, function()\n\t\t\tlocal ok, errCode, data, errMsg = self._PassPerksService:setRadio(profile, userId, payload.action, payload.soundId)\n\t\t\tif ok then return P.ok(data, data) end\n\t\t\treturn P.err(errCode or C.INVALID_PAYLOAD, errMsg)\n\t\tend)\n\tend\n\n\treturn P.err(C.INVALID_PAYLOAD, "Unknown endpoint.")',
        "NetRouter.SetCustomTag_SetRadio",
    )
    return src


def patch_bootstrap(src):
    src = replace_once(
        src,
        'local EquipAllowlist = require(Config:WaitForChild("EquipAllowlist"))',
        'local EquipAllowlist = require(Config:WaitForChild("EquipAllowlist"))\nlocal PassConfig = require(Config:WaitForChild("PassConfig"))',
        "Bootstrap.require_PassConfig",
    )
    src = replace_once(
        src,
        'local EntitlementService = require(Services:WaitForChild("EntitlementService"))\nlocal EquipService = require(Services:WaitForChild("EquipService"))',
        'local EntitlementService = require(Services:WaitForChild("EntitlementService"))\nlocal PassPerksService = require(Services:WaitForChild("PassPerksService"))\nlocal EquipService = require(Services:WaitForChild("EquipService"))',
        "Bootstrap.require_PassPerksService",
    )
    src = replace_once(
        src,
        'local entitlements = EntitlementService.new()\nlocal equip = EquipService.new({\n\tEquipAllowlist = EquipAllowlist,\n\tInventoryService = inventory,\n})\nlocal router = NetRouter.new({\n\tProtocol = Protocol,\n\tPlayerDataService = playerData,\n\tEconomyService = economy,\n\tInventoryService = inventory,\n\tUpgradeService = upgrades,\n\tRebirthService = rebirth,\n\tEquipService = equip,\n})',
        '''local okMP, MarketplaceService = pcall(function() return game:GetService("MarketplaceService") end)
local okTS, TextService = pcall(function() return game:GetService("TextService") end)
local okSS, ServerStorage = pcall(function() return game:GetService("ServerStorage") end)
local okSnd, SoundService = pcall(function() return game:GetService("SoundService") end)
if okSnd and SoundService then
\t-- Audio API 3D listening for character-mounted radios.
\tpcall(function() SoundService.DefaultListenerLocation = Enum.ListenerLocation.Character end)
end

local isActive
local sendStream
local passPerks
local entitlements
local function pushEntitlements(uid, ent)
\tlocal plr = nil
\tlocal okP, resP = pcall(function() return Players:GetPlayerByUserId(uid) end)
\tif okP then plr = resP end
\tlocal profile = playerData:get(uid)
\tif profile and profile.settingsObj then
\t\tprofile.settingsObj:setSkipOwned(ent.skip == true)
\t\tprofile.skipOwned = (ent.skip == true)
\tend
\tif plr then
\t\tlocal displayTag = profile and profile.customTagDisplay or ""
\t\tlocal tagColor = profile and profile.customTag and profile.customTag.color or "FFCC63"
\t\tPassPerksService.applyOverheadBadges(plr, ent, displayTag, tagColor)
\t\tif not ent.radio and passPerks then
\t\t\tpassPerks:clearRadio(uid)
\t\tend
\t\tif isActive() and sendStream then
\t\t\tlocal payload = { entitlements = ent }
\t\t\tif profile and profile.settingsObj then
\t\t\t\tpayload.settings = profile.settingsObj:snapshot()
\t\t\tend
\t\t\tsendStream(plr, payload, "delta")
\t\tend
\tend
end

entitlements = EntitlementService.new({
\tPassConfig = PassConfig,
\tgetGameId = function()
\t\tlocal okG, gid = pcall(function() return game.GameId end)
\t\treturn okG and gid or 0
\tend,
\tmarketplaceService = (okMP and MarketplaceService) or nil,
\tserverStorage = (okSS and ServerStorage) or nil,
\tisStudio = isStudio,
\tonChange = pushEntitlements,
})

passPerks = PassPerksService.new({
\tEntitlementService = entitlements,
\ttextService = (okTS and TextService) or nil,
\tmarketplaceService = (okMP and MarketplaceService) or nil,
\tonTagChange = function(uid, displayTag, colorHex)
\t\tlocal okP, plr = pcall(function() return Players:GetPlayerByUserId(uid) end)
\t\tif okP and plr then
\t\t\tPassPerksService.applyOverheadBadges(plr, entitlements:getEntitlements(uid), displayTag, colorHex)
\t\tend
\tend,
\tonRadioChange = function(uid, soundId)
\t\tlocal okP, plr = pcall(function() return Players:GetPlayerByUserId(uid) end)
\t\tif okP and plr then
\t\t\tPassPerksService.applyCharacterRadio(plr, soundId, function(msg)
\t\t\t\tpassPerks:clearRadio(uid)
\t\t\t\tif isActive() and sendStream then
\t\t\t\t\tsendStream(plr, { radio = { playing = false, soundId = "" }, radioNotice = msg }, "delta")
\t\t\t\tend
\t\t\tend)
\t\tend
\tend,
})

local equip = EquipService.new({
\tEquipAllowlist = EquipAllowlist,
\tInventoryService = inventory,
})
local router = NetRouter.new({
\tProtocol = Protocol,
\tPlayerDataService = playerData,
\tEconomyService = economy,\n\tInventoryService = inventory,
\tUpgradeService = upgrades,
\tRebirthService = rebirth,
\tEquipService = equip,
\tEntitlementService = entitlements,
\tPassPerksService = passPerks,
})''',
        "Bootstrap.services_init",
    )
    src = replace_once(
        src,
        'local function sendStream(player, msg, kind)',
        'sendStream = function(player, msg, kind)',
        "Bootstrap.sendStream_forward",
    )
    src = replace_once(
        src,
        'local function isActive()',
        'isActive = function()',
        "Bootstrap.isActive_forward",
    )
    src = replace_once(
        src,
        '\tlocal skipOwned = entitlements:hasSkipPass(uid)\n\tlocal profile, loadErr = playerData:loadAsync(uid, {',
        '\tentitlements:refreshPlayer(uid, { force = true })\n\tlocal skipOwned = entitlements:hasSkipPass(uid)\n\tlocal profile, loadErr = playerData:loadAsync(uid, {',
        "Bootstrap.onPlayerAdded_entitlements",
    )
    src = replace_once(
        src,
        '\t\tequip:sanitizeProfile(profile)\n\t\tsendStreamDirect(player, playerData:snapshot(profile), "snapshot")\n\t\tlocal reconciler = createReconciler(player, uid)\n\t\tif player.Character then\n\t\t\treconciler:requestReconcile("initial")\n\t\tend',
        '\t\tequip:sanitizeProfile(profile)\n\t\tlocal ent = entitlements:getEntitlements(uid)\n\t\tif profile.settingsObj then profile.settingsObj:setSkipOwned(ent.skip == true) end\n\t\t-- Refilter saved custom tag on join (author is in the server).\n\t\tpassPerks:refilterSavedTag(profile, uid)\n\t\tlocal initSnap = playerData:snapshot(profile)\n\t\tinitSnap.entitlements = ent\n\t\tsendStreamDirect(player, initSnap, "snapshot")\n\t\tPassPerksService.applyOverheadBadges(player, ent, profile.customTagDisplay or "", (profile.customTag and profile.customTag.color) or "FFCC63")\n\t\tif player.CharacterAdded then\n\t\t\tplayer.CharacterAdded:Connect(function(char)\n\t\t\t\tchar:WaitForChild("Head", 12)\n\t\t\t\tlocal pNow = playerData:get(uid)\n\t\t\t\tif player.Parent == Players and player.Character == char then\n\t\t\t\t\tPassPerksService.applyOverheadBadges(player, entitlements:getEntitlements(uid), pNow and pNow.customTagDisplay or "", (pNow and pNow.customTag and pNow.customTag.color) or "FFCC63")\n\t\t\t\tend\n\t\t\tend)\n\t\tend\n\t\tif player.CharacterRemoving then\n\t\t\tplayer.CharacterRemoving:Connect(function()\n\t\t\t\tpassPerks:clearRadio(uid)\n\t\t\tend)\n\t\tend\n\t\tlocal reconciler = createReconciler(player, uid)\n\t\tif player.Character then\n\t\t\treconciler:requestReconcile("initial")\n\t\tend',
        "Bootstrap.onPlayerAdded_badges_snapshot",
    )
    src = replace_once(
        src,
        '\tplayerData:unloadAndSaveAsync(uid, { joinGen = leavingGen })\nend',
        '\tentitlements:clearPlayer(uid)\n\tpassPerks:clearPlayer(uid)\n\tplayerData:unloadAndSaveAsync(uid, { joinGen = leavingGen })\nend',
        "Bootstrap.onPlayerRemoving_cleanup",
    )
    src = replace_once(
        src,
        'for _, player in ipairs(Players:GetPlayers()) do\n\ttask.spawn(onPlayerAdded, player)\nend',
        '''if okMP and MarketplaceService then
\tpcall(function()
\t\tMarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, wasPurchased)
\t\t\tif player and player.UserId then
\t\t\t\tentitlements:handlePurchaseFinished(player.UserId, passId, wasPurchased)
\t\t\tend
\t\tend)
\tend)
end

-- [QA-HOOK — REMOVE IN RELEASE PASS] Studio-only live override watcher.
if isStudio and okSS and ServerStorage then
\tpcall(function()
\t\tServerStorage:GetAttributeChangedSignal(EntitlementService.QA_OVERRIDE_ATTR):Connect(function()
\t\t\tfor _, plr in ipairs(Players:GetPlayers()) do
\t\t\t\tpushEntitlements(plr.UserId, entitlements:getEntitlements(plr.UserId))
\t\t\tend
\t\tend)
\tend)
end

for _, player in ipairs(Players:GetPlayers()) do
\ttask.spawn(onPlayerAdded, player)
end''',
        "Bootstrap.purchase_and_qa_watchers",
    )
    src = replace_once(
        src,
        '\t\t\t\t\t\t\tlocal snap = playerData:snapshot(p)\n\t\t\t\t\t\t\tif reqId then',
        '\t\t\t\t\t\t\tlocal snap = playerData:snapshot(p)\n\t\t\t\t\t\t\tsnap.entitlements = entitlements:getEntitlements(uid)\n\t\t\t\t\t\t\tif reqId then',
        "Bootstrap.RequestSnapshot_delayed_entitlements",
    )
    src = replace_once(
        src,
        '\t\t\t\tlocal snap = playerData:snapshot(profile)\n\t\t\t\tif reqId then',
        '\t\t\t\tlocal snap = playerData:snapshot(profile)\n\t\t\t\tsnap.entitlements = entitlements:getEntitlements(uid)\n\t\t\t\tif reqId then',
        "Bootstrap.RequestSnapshot_entitlements",
    )
    return src


def patch_ticket_deck(src):
    # 1. Server-synced entitlement / customTag / radio state mirrors near the top of client state.
    src = replace_once(
        src,
        'local presentStreamReceipt = nil',
        '''local presentStreamReceipt = nil
local clientEntitlements = {
\tskip = false, vip = false, radio = false, tag = false, canCustomTag = false,
\tonSale = { skip = false, vip = false, radio = false, tag = false },
\tpassIds = {},
}
local clientCustomTag = { text = "", color = "FFCC63", displayText = "" }
local clientRadio = { playing = false, soundId = "", notice = "" }
local muteOtherRadios = false
local applyRadioAudioGain = nil
local refreshShopIfOpen = nil
''',
        "TicketDeckV4.client_entitlement_state",
    )

    # 2. VIP chat prefix via TextChatService reading speaker's server-set CC_VIP attribute.
    src = replace_once(
        src,
        'local function billboard(who, char)',
        '''do
\tlocal okTCS, TCS = pcall(function() return game:GetService("TextChatService") end)
\tif okTCS and TCS then
\t\tpcall(function()
\t\t\tTCS.OnIncomingMessage = function(message)
\t\t\t\tlocal props = Instance.new("TextChatMessageProperties")
\t\t\t\tlocal ts = message.TextSource
\t\t\t\tif ts then
\t\t\t\t\tlocal speaker = Players:GetPlayerByUserId(ts.UserId)
\t\t\t\t\tif speaker and speaker:GetAttribute("CC_VIP") == true then
\t\t\t\t\t\tprops.PrefixText = '<font color="#FFD166"><b>[VIP]</b></font> ' .. (message.PrefixText or "")
\t\t\t\t\tend
\t\t\t\tend
\t\t\t\treturn props
\t\t\tend
\t\tend)
\tend
end

local function billboard(who, char)''',
        "TicketDeckV4.vip_chat_prefix",
    )

    # 3. Skip animation: respect server skipApplied flag and pass skip intent.
    src = replace_once(
        src,
        '\tsf:SetAttribute("CaseCompletion",(instant or skipAnim) and "instant" or "")\n\tif skipAnim then',
        '\tlocal doSkip = skipAnim or (r.skipApplied == true)\n\tsf:SetAttribute("CaseCompletion",(instant or doSkip) and "instant" or "")\n\tif doSkip then',
        "TicketDeckV4.applyOpenReceipt_skipApplied",
    )
    src = replace_once(
        src,
        '\t\tack=awaitIntent("OpenAgain",{},{requestId=reqId,isOpen=true})\n\telse\n\t\tack=awaitIntent("OpenCase",{caseId=index,qty=requested},{requestId=reqId,isOpen=true})',
        '\t\tlocal wantSkip=(settings.model and settings.model:get("skipOwned")==true and settings.model:get("skipAnimation")==true) or nil\n\t\tack=awaitIntent("OpenAgain",{skip=wantSkip},{requestId=reqId,isOpen=true})\n\telse\n\t\tlocal wantSkip=(settings.model and settings.model:get("skipOwned")==true and settings.model:get("skipAnimation")==true) or nil\n\t\tack=awaitIntent("OpenCase",{caseId=index,qty=requested,skip=wantSkip},{requestId=reqId,isOpen=true})',
        "TicketDeckV4.send_skip_intent",
    )

    # 4. Shop S2 descriptions and summaries (real perk text, zero concept/proposed/sample copy).
    src = replace_once(
        src,
        '''    {id="vip", name="VIP", price=0,
        description="VIP perks are not available yet."},
    {id="double", name="Double Case-Bux", price=0, offSale=true,
        description="Off sale. Not currently available."},
    {id="radio", name="Radio", price=0,
        description="In-game radio is not available yet."},
    {id="tag", name="Custom Tag", price=0, requires="vip",
        description="Requires VIP. Custom tags are not available yet."},''',
        '''    {id="vip", name="VIP", price=0,
        description="Gold VIP overhead tag, VIP chat prefix, and unlocks Custom Tag."},
    {id="double", name="Double Case-Bux", price=0, offSale=true,
        description="Off sale. Not currently available."},
    {id="radio", name="Radio", price=0,
        description="Play your own permitted Roblox audio ID from your character."},
    {id="tag", name="Custom Tag", price=0, requires="vip",
        description="Set a filtered custom overhead tag. Requires VIP."},''',
        "TicketDeckV4.shop_descriptions",
    )
    src = replace_once(
        src,
        '''    local summaries = {
        unobtainables="Off sale", vip="Not available yet", double="Off sale",
        radio="Not available yet", tag="Requires VIP · Not available",
    }''',
        '''    local summaries = {
        unobtainables="Off sale", vip="Gold tag & chat prefix", double="Off sale",
        radio="Play your audio ID", tag="Requires VIP · Custom tag",
    }''',
        "TicketDeckV4.shop_summaries",
    )
    src = replace_once(
        src,
        'local function sampleTag(text,hex)\n if type(text)~="string" or #text>64 then return false,"Use 1–12 letters, digits, spaces, - or _." end',
        'local function sampleTag(text,hex)\n if type(text)~="string" then return false,"Enter tag text." end\n local trimmed=text:match("^%s*(.-)%s*$")\n if trimmed=="" or #trimmed>20 then return false,"Use 1–20 characters." end',
        "TicketDeckV4.tag_validator",
    )
    # Remove leftover doc comment words ("concepts", "private sample", "proposed") inside Shop S2
    src = replace_once(
        src,
        '-- Native Shop S2 presentation, connected only to read-only concepts and the private sample.',
        '-- Native Shop S2 presentation connected to server-authoritative entitlements.',
        "TicketDeckV4.shop_header_comment",
    )
    src = replace_once(
        src,
        '    -- A price is information, not a green purchase button. The ticket itself\n    -- opens a clearly named preview. Show the proposed regular in that preview.',
        '    -- Show Owned when owned, Buy when onSale, or Not available yet when off sale.',
        "TicketDeckV4.shop_amount_comment",
    )

    # 5. Shop amount() shows Owned / Not available yet / Buy
    src = replace_once(
        src,
        '''        local labelText=(item.offSale or item.kind=="pack" or item.kind=="boost") and "Off sale" or "Not available yet"
        text(b,"Price",labelText,1,0,w-2,top,large and 16 or 13,muted)
        local cta="Details"''',
        '''        local isOwned=item.kind=="pass" and clientEntitlements[item.id]==true
        if item.id=="tag" then isOwned=clientEntitlements.canCustomTag==true end
        local isOnSale=item.kind=="pass" and clientEntitlements.onSale and clientEntitlements.onSale[item.id]==true
        local labelText=isOwned and "Owned" or (item.offSale or item.kind=="pack" or item.kind=="boost") and "Off sale" or (isOnSale and "Available" or "Not available yet")
        text(b,"Price",labelText,1,0,w-2,top,large and 16 or 13,isOwned and sea or muted)
        local cta=(item.id=="tag" and clientEntitlements.canCustomTag) and "Customize" or (item.id=="radio" and clientEntitlements.radio) and "Open Radio" or "Details"''',
        "TicketDeckV4.shop_amount_state",
    )

    # 6. Shop flagship caption respects ownership
    src = replace_once(
        src,
        '        local caption=w>=625 and "Instantly reveal case rewards · Not available yet" or "Not available yet"',
        '        local caption=clientEntitlements.skip and "Owned · Toggle in Settings or Cases" or (w>=625 and "Instantly reveal case rewards · Not available yet" or "Not available yet")',
        "TicketDeckV4.shop_flagship_caption",
    )

    # 7. Shop pick(): open live Tag editor when user owns VIP + Custom Tag
    src = replace_once(
        src,
        '''        -- Custom Tag has no live nameplate/VIP check yet; show the unavailable details card.
        product=item;state="Preview"''',
        '''        if item.id=="tag" and clientEntitlements.canCustomTag==true then
            product=item;state="Tag"
            draft={text=(clientCustomTag.text~="" and clientCustomTag.text) or "VIP",color=clientCustomTag.color or Model.colors[1],chroma=false,mode="Solid"}
            ctx.play("open")
            redraw(true,"TagEditor")
            return
        end
        product=item;state="Preview"''',
        "TicketDeckV4.shop_pick_tag",
    )

    # 8. Shop preview(): show Owned / Buy / Radio controls / Not available yet
    src = replace_once(
        src,
        '''        local isOffSale=item.offSale or item.kind=="pack" or item.kind=="boost"
        local line=isOffSale and "Off sale" or "Not available yet"
        text(p,"PreviewPrice",line,left,base+titleH,tw,23,20,muted,bold,L)
        text(p,"PreviewBenefit",item.description,left,base+titleH+24,tw,descH,17,muted,body,L,true)
        local yy=y+areaH
        text(p,"PreviewNote",isOffSale and "Off sale. Not available for purchase." or "Not available for purchase yet.",x,yy,stageW,26,15,muted,body)
        yy+=27
        action(p,"PreviewCancel","Back",x,yy,stageW,hit,shell,back)
        return yy+hit+2''',
        '''        local isOffSale=item.offSale or item.kind=="pack" or item.kind=="boost"
        local isOwned=item.kind=="pass" and clientEntitlements[item.id]==true
        if item.id=="tag" then isOwned=clientEntitlements.canCustomTag==true end
        local isOnSale=item.kind=="pass" and clientEntitlements.onSale and clientEntitlements.onSale[item.id]==true
        local passId=item.kind=="pass" and clientEntitlements.passIds and clientEntitlements.passIds[item.id] or nil
        local line=isOwned and "Owned" or isOffSale and "Off sale" or (isOnSale and "Available" or "Not available yet")
        text(p,"PreviewPrice",line,left,base+titleH,tw,23,20,isOwned and sea or muted,bold,L)
        text(p,"PreviewBenefit",item.description,left,base+titleH+24,tw,descH,17,muted,body,L,true)
        local yy=y+areaH
        if item.id=="radio" and clientEntitlements.radio==true then
            local ridBox=field(p,"RadioIdInput",clientRadio.soundId or "","Roblox audio ID",x,yy,stageW-128,hit,function(val)
                clientRadio.soundId=val
            end)
            ridBox.TextSize=16
            action(p,"RadioPlay","Play",x+stageW-124,yy,60,hit,mint,function()
                if NetRE and NetRE.SetRadio then
                    clientRadio.notice="Checking audio..."
                    NetRE.SetRadio:FireServer({action="play",soundId=ridBox.Text})
                end
            end)
            action(p,"RadioStop","Stop",x+stageW-60,yy,60,hit,peach,function()
                if NetRE and NetRE.SetRadio then
                    NetRE.SetRadio:FireServer({action="stop"})
                end
            end)
            yy+=hit+4
            local statusMsg=(clientRadio.notice~="" and clientRadio.notice) or (clientRadio.playing and ("Playing ID "..tostring(clientRadio.soundId)) or "Enter a numeric Roblox audio ID.")
            text(p,"RadioStatus",statusMsg,x,yy,stageW,22,14,muted,body)
            yy+=24
            local muteW=math.floor((stageW-6)/2)
            action(p,"RadioMuteOthers",muteOtherRadios and "Others: Muted" or "Mute Others",x,yy,muteW,hit,muteOtherRadios and peach or shell,function()
                muteOtherRadios=not muteOtherRadios
                if applyRadioAudioGain then applyRadioAudioGain() end
                redraw(false,"RadioMute")
            end)
            action(p,"PreviewCancel","Back",x+muteW+6,yy,stageW-muteW-6,hit,shell,back)
            return yy+hit+2
        end
        if isOnSale and not isOwned and passId then
            text(p,"PreviewNote","Purchase securely via Roblox.",x,yy,stageW,26,15,muted,body)
            yy+=27
            local bw=math.floor((stageW-6)/2)
            action(p,"PreviewCancel","Back",x,yy,bw,hit,shell,back)
            action(p,"PreviewBuy","Buy Pass",x+bw+6,yy,stageW-bw-6,hit,mint,function()
                local okM,MP=pcall(function() return game:GetService("MarketplaceService") end)
                if okM and MP then pcall(function() MP:PromptGamePassPurchase(lp,passId) end) end
            end)
            return yy+hit+2
        end
        local noteText=isOwned and "Owned on your account." or (isOffSale and "Off sale. Not available for purchase." or "Not available for purchase yet.")
        text(p,"PreviewNote",noteText,x,yy,stageW,26,15,isOwned and sea or muted,body)
        yy+=27
        action(p,"PreviewCancel","Back",x,yy,stageW,hit,shell,back)
        return yy+hit+2''',
        "TicketDeckV4.shop_preview_controls",
    )

    # 9. Custom Tag editor copy & server submit ("Save Tag")
    src = replace_once(
        src,
        '        outlined("SampleScope","Private sample",top+banner,rapH,15,rgb("C7E8FF"))',
        '        outlined("SampleScope","Live tag",top+banner,rapH,15,rgb("C7E8FF"))',
        "TicketDeckV4.tag_scope_label",
    )
    src = replace_once(
        src,
        '            local note="Private sample only. Never changes your nameplate."',
        '            local note="Filtered and shown above your character."',
        "TicketDeckV4.tag_note",
    )
    src = replace_once(
        src,
        '''            savedSample={text=value,color=draft.color,chroma=draft.chroma,mode=draft.mode}
            hint="Sample saved for this Shop visit.";bad=false
            ctx.play("success");update();report("Sample saved");pulse(status,left,fy,3)''',
        '''            savedSample={text=value,color=draft.color,chroma=draft.chroma,mode=draft.mode}
            if NetRE and NetRE.SetCustomTag then
                hint="Saving tag...";bad=false
                NetRE.SetCustomTag:FireServer({text=value,color=draft.color})
                ctx.play("tap");update();report("Tag submitted")
            else
                hint="Tag service unavailable.";bad=true;update()
            end''',
        "TicketDeckV4.tag_apply_server",
    )
    src = replace_once(
        src,
        '        action(p,"TagApply","Save sample",left+backW+5,bottom,picW-backW-5,hit,shell,apply)',
        '        action(p,"TagApply","Save Tag",left+backW+5,bottom,picW-backW-5,hit,shell,apply)',
        "TicketDeckV4.tag_save_button",
    )
    # Hook Shop redraw on server entitlement/tag/radio updates
    src = replace_once(
        src,
        '    local sections={catalog,boosts,catalog,codes}',
        '    refreshShopIfOpen=function()\n        if surface.active and redraw then redraw(false,"EntitlementUpdate") end\n    end\n    local sections={catalog,boosts,catalog,codes}',
        "TicketDeckV4.shop_refresh_hook",
    )

    # 10. Audio API radio listener volume & mute hook
    src = replace_once(
        src,
        '            owner:SetAttribute("SettingsRadiosGain",groups.radios.Volume)',
        '            owner:SetAttribute("SettingsRadiosGain",groups.radios.Volume)\n            if applyRadioAudioGain then applyRadioAudioGain(groups.radios.Volume) end',
        "TicketDeckV4.radios_gain_hook",
    )
    src = replace_once(
        src,
        '        if o:IsA("Sound") then route(o);return end',
        '        if o:IsA("AudioPlayer") and o:GetAttribute("CC_RadioOwnerUserId")~=nil then\n            local isOther=o:GetAttribute("CC_RadioOwnerUserId")~=lp.UserId\n            o.Volume=(isOther and muteOtherRadios) and 0 or groups.radios.Volume\n            return\n        end\n        if o:IsA("Sound") then route(o);return end',
        "TicketDeckV4.watch_audio_player_radio",
    )
    src = replace_once(
        src,
        '    function api.apply(values,changed)',
        '''    applyRadioAudioGain=function(gain)
        local g=type(gain)=="number" and gain or groups.radios.Volume
        for _,o in ipairs(workspaceRef:GetDescendants()) do
            if o:IsA("AudioPlayer") and o:GetAttribute("CC_RadioOwnerUserId")~=nil then
                local isOther=o:GetAttribute("CC_RadioOwnerUserId")~=lp.UserId
                o.Volume=(isOther and muteOtherRadios) and 0 or g
            end
        end
    end
    function api.apply(values,changed)''',
        "TicketDeckV4.apply_radio_gain_fn",
    )

    # 11. Unblock skipAnimation and radiosVolume on client settings.set (server still gates skipAnimation!)
    src = replace_once(
        src,
        '    if key=="skipAnimation" or key=="tradeRequests" or key=="radiosVolume" or key=="autoSell" or key=="autoSellMaxRap" or key=="autoSellRarities" then return false,"unavailable" end',
        '    if key=="tradeRequests" or key=="autoSell" or key=="autoSellMaxRap" or key=="autoSellRarities" then return false,"unavailable" end',
        "TicketDeckV4.unblock_skip_and_radios",
    )

    # 12. Apply entitlements, customTag, radio, radioNotice on snapshot and delta
    src = replace_once(
        src,
        '\tif type(snap.settings)=="table" and settings.applyServerSnapshot then',
        '\tif type(snap.entitlements)=="table" then\n\t\tclientEntitlements=snap.entitlements\n\t\tif settings.setSkipOwned then settings.setSkipOwned(snap.entitlements.skip==true) end\n\t\tif refreshShopIfOpen then refreshShopIfOpen() end\n\tend\n\tif type(snap.customTag)=="table" then\n\t\tclientCustomTag=snap.customTag\n\tend\n\tif type(snap.settings)=="table" and settings.applyServerSnapshot then',
        "TicketDeckV4.snapshot_entitlements",
    )
    src = replace_once(
        src,
        '\t\telseif type(ack.receipt)=="table" then\n\t\t\tlocal skipAnim=(entry and entry.abandoned) or false',
        '\t\telseif type(ack.receipt)=="table" then\n\t\t\tlocal skipAnim=(entry and entry.abandoned) or (ack.receipt.skipApplied==true) or false',
        "TicketDeckV4.ack_skipApplied",
    )
    src = replace_once(
        src,
        '\tif type(msg.settings)=="table" and settings.applyServerSnapshot then\n\t\tsettings.applyServerSnapshot(msg.settings)\n\t\tif settings.model then clientInstantFlag=settings.model:get("skipAnimation") end\n\tend\n\tif type(msg.rebirth)=="table"',
        '\tif type(msg.entitlements)=="table" then\n\t\tclientEntitlements=msg.entitlements\n\t\tif settings.setSkipOwned then settings.setSkipOwned(msg.entitlements.skip==true) end\n\t\tif refreshShopIfOpen then refreshShopIfOpen() end\n\tend\n\tif type(msg.customTag)=="table" then\n\t\tclientCustomTag=msg.customTag\n\t\tif refreshShopIfOpen then refreshShopIfOpen() end\n\tend\n\tif type(msg.radio)=="table" then\n\t\tclientRadio.playing=msg.radio.playing==true\n\t\tclientRadio.soundId=msg.radio.soundId or ""\n\t\tclientRadio.notice=""\n\t\tif refreshShopIfOpen then refreshShopIfOpen() end\n\tend\n\tif type(msg.radioNotice)=="string" and msg.radioNotice~="" then\n\t\tclientRadio.notice=msg.radioNotice\n\t\tclientRadio.playing=false\n\t\tif refreshShopIfOpen then refreshShopIfOpen() end\n\tend\n\tif type(msg.settings)=="table" and settings.applyServerSnapshot then\n\t\tsettings.applyServerSnapshot(msg.settings)\n\t\tif settings.model then clientInstantFlag=settings.model:get("skipAnimation") end\n\tend\n\tif type(msg.rebirth)=="table"',
        "TicketDeckV4.delta_entitlements",
    )

    return src


def extract_sources(rbxlx_path, out_path):
    root = ET.fromstring(open(rbxlx_path, "r", encoding="utf-8").read())
    entries = []

    def walk(node, path_parts):
        cls = node.attrib.get("class")
        props = node.find("Properties")
        name = None
        src = None
        if props is not None:
            name_el = props.find("./string[@name='Name']")
            if name_el is not None:
                name = name_el.text or ""
            src_el = props.find("./ProtectedString[@name='Source']")
            if src_el is not None:
                src = src_el.text or ""
        cur = path_parts + ([name] if name and cls != "DataModel" else [])
        if cls in ("ModuleScript", "Script", "LocalScript") and src is not None:
            entries.append(("/".join(cur), src))
        for child in node.findall("Item"):
            walk(child, cur)

    walk(root, [])
    entries.sort(key=lambda pair: pair[0])

    lines = ["return {"]
    for path, src in entries:
        eq = "=="
        while f"]{eq}]" in src or f"[{eq}[" in src:
            eq += "="
        lines.append(f'\t["{path}"] = [{eq}[')
        lines.append(src)
        lines.append(f"]{eq}],")
    lines.append("}")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    return len(entries)


def lint_no_runservice_child_lookup(xml_text):
    hits = []
    root = ET.fromstring(xml_text)
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        src_el = props.find("./ProtectedString[@name='Source']")
        if name_el is None or src_el is None:
            continue
        src = src_el.text or ""
        if re.search(r"RunService\s*:\s*(?:WaitForChild|FindFirstChild)\s*\(", src):
            hits.append(name_el.text)
    return hits


def lint_label_font_keys(xml_text):
    hits = []
    td = get_script_source(xml_text, "TicketDeckV4")
    for m in re.finditer(r'\blabel\s*\([^)]*,\s*"([A-Za-z0-9_]+)"\s*\)', td):
        key = m.group(1)
        if key not in ("bold", "medium", "regular", "mono", "black", "heavy", "semibold"):
            hits.append(key)
    return hits


def run_lints(xml_text):
    assert not lint_no_runservice_child_lookup(xml_text), "RunService child lookup violation"
    assert not lint_label_font_keys(xml_text), "Invalid label() font key violation"
    td = get_script_source(xml_text, "TicketDeckV4")
    assert "CCLocalEarnedSwordpack" not in td
    assert "sign.TextScaled=true;sign.TextWrapped=false" not in td
    assert td.count("sign.TextWrapped=true;sign.TextScaled=true") == 1
    assert "Private sample" not in td
    assert "Save sample" not in td
    assert "Private sample only." not in td
    assert "Sample saved for this Shop visit." not in td
    eq_src = get_script_source(xml_text, "EquipService")
    assert "_appliedIds" not in eq_src
    # Confirm new modules exist
    pc = get_script_source(xml_text, "PassConfig")
    assert "10791243107" in pc and "2132254734" in pc and "2129926683" in pc
    assert "2130628928" in pc and "2130766771" in pc
    pp = get_script_source(xml_text, "PassPerksService")
    assert "FilterStringAsync" in pp and "GetNonChatStringForBroadcastAsync" in pp
    assert "AudioPlayer" in pp and "AudioEmitter" in pp and "Wire" in pp
    es = get_script_source(xml_text, "EntitlementService")
    assert "UserOwnsGamePassAsync" in es and "CC_QA_PassOverrides" in es
    print("Lint OK: RC5 v2.1 (service-alias, font-key, equip, label-fit, Shop copy, PassConfig/Perks/Entitlements)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lint-only", action="store_true")
    args = ap.parse_args()

    if args.lint_only:
        xml_text = open(CANONICAL_PATH, "r", encoding="utf-8").read()
        run_lints(xml_text)
        return

    assert os.path.exists(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    xml_text = open(BACKUP_PATH, "r", encoding="utf-8").read()
    diffs = []

    # Insert new server-only ModuleScripts
    xml_text = insert_module_before_script(xml_text, "EquipAllowlist", PASS_CONFIG_REF, "PassConfig", PASS_CONFIG_SRC)
    print(f"Inserted ModuleScript: ServerScriptService/Config/PassConfig ({len(PASS_CONFIG_SRC)} bytes)")
    diffs.extend(difflib.unified_diff(
        [], PASS_CONFIG_SRC.splitlines(True),
        fromfile="/dev/null",
        tofile="b/ServerScriptService/Config/PassConfig.luau (v2.1)",
        n=3,
    ))

    xml_text = insert_module_before_script(xml_text, "EquipService", PASS_PERKS_REF, "PassPerksService", PASS_PERKS_SERVICE_SRC)
    print(f"Inserted ModuleScript: ServerScriptService/Services/PassPerksService ({len(PASS_PERKS_SERVICE_SRC)} bytes)")
    diffs.extend(difflib.unified_diff(
        [], PASS_PERKS_SERVICE_SRC.splitlines(True),
        fromfile="/dev/null",
        tofile="b/ServerScriptService/Services/PassPerksService.luau (v2.1)",
        n=3,
    ))

    patches = [
        ("Protocol", "ReplicatedStorage/Shared/Protocol.luau", patch_protocol),
        ("EntitlementService", "ServerScriptService/Services/EntitlementService.luau", lambda _old: ENTITLEMENT_SERVICE_SRC),
        ("PlayerDataService", "ServerScriptService/Services/PlayerDataService.luau", patch_player_data),
        ("NetRouter", "ServerScriptService/Services/NetRouter.luau", patch_net_router),
        ("Bootstrap", "ServerScriptService/Services/Bootstrap.server.luau", patch_bootstrap),
        ("TicketDeckV4", "StarterPlayer/StarterPlayerScripts/TicketDeckV4.luau", patch_ticket_deck),
    ]

    for script_name, rel_path, fn in patches:
        xml_text, old_src, new_src = replace_script_cdata(xml_text, script_name, fn, script_name)
        print(f"Patched CDATA: {script_name} ({len(old_src)} -> {len(new_src)} bytes)")
        diffs.extend(difflib.unified_diff(
            old_src.splitlines(True), new_src.splitlines(True),
            fromfile=f"a/{rel_path} (v2.0.3)",
            tofile=f"b/{rel_path} (v2.1)",
            n=3,
        ))

    run_lints(xml_text)

    # Parse final XML to ensure well-formedness
    ET.fromstring(xml_text)
    tmp_path = CANONICAL_PATH + ".tmp"
    with open(tmp_path, "w", encoding="utf-8") as f:
        f.write(xml_text)
    os.replace(tmp_path, CANONICAL_PATH)

    with open(DIFF_PATH, "w", encoding="utf-8") as f:
        f.writelines(diffs)
    print(f"Wrote diff: {DIFF_PATH} ({len(diffs)} lines)")

    new_sha = sha256_file(CANONICAL_PATH)
    n_scripts = extract_sources(CANONICAL_PATH, PLACE_SOURCES_PATH)
    print(f"Wrote canonical v2.1 SHA: {new_sha}")
    print(f"Extracted {n_scripts} scripts to {PLACE_SOURCES_PATH}")

    with open(SHA_LOG_PATH, "a", encoding="utf-8") as f:
        f.write(f"{new_sha}  Studio Test Build/Case Clicker - Final.rbxlx (v2.1 RC5 gamepasses)\n")
    print(f"Appended SHA to {SHA_LOG_PATH}")


if __name__ == "__main__":
    main()
