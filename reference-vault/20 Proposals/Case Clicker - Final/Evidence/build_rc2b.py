#!/usr/bin/env python3
"""Build Case Clicker Final v1.7 (RC2b client presenter) from verified v1.6.2 backup.

Changes:
  Server scripts (CDATA-only):
    1. ServerScriptService/Services/Bootstrap         — default ServerAuthority=true, pass highestUnit to PlayerDataService
    2. ServerScriptService/Services/EconomyService    — server-side display-only reelStrip + invRow + highestUnit on openCase
    3. ServerScriptService/Services/PlayerDataService — include highestUnit in snapshot()
  Removed client-visible instances (hidden odds):
    - StarterPlayer/StarterPlayerScripts/TicketDeckV4/CCOfficialCopyCaseConfig
    - StarterPlayer/StarterPlayerScripts/TicketDeckV4/CCOfficialCopyData01..08
  Client script (CDATA-only):
    - StarterPlayer/StarterPlayerScripts/TicketDeckV4 — strict server-authoritative presenter via RC2a remotes

Works in /private/tmp/cc-rc2b/ first. Only promotes to canonical when --promote is passed.
"""
import argparse
import hashlib
import os
import re
import sys
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.6.2 - verified before RC2b.rbxlx")
BACKUP_SHA = "45b98624e89010d8b3b748fa3afd4eb6ab33b664ee0aeb4e1ff97da513b227fd"
TMP_DIR = "/private/tmp/cc-rc2b"
TMP_OUT = os.path.join(TMP_DIR, "Case Clicker - Final.rbxlx")
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
EXTRACTED_OUT = os.path.join(ROOT, "Evidence", "place_sources.luau")

REMOVED_CLIENT_MODULES = {
    "CCOfficialCopyCaseConfig",
    "CCOfficialCopyData01",
    "CCOfficialCopyData02",
    "CCOfficialCopyData03",
    "CCOfficialCopyData04",
    "CCOfficialCopyData05",
    "CCOfficialCopyData06",
    "CCOfficialCopyData07",
    "CCOfficialCopyData08",
}

TARGET_MARKERS = {
    "ServerScriptService/Services/Bootstrap": "-- ServerScriptService/Services/Bootstrap.server.luau",
    "ServerScriptService/Services/EconomyService": "-- ServerScriptService/Services/EconomyService.luau",
    "ServerScriptService/Services/PlayerDataService": "-- ServerScriptService/Services/PlayerDataService.luau",
}


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def replace_exact(src, old, new, label, count=1):
    actual = src.count(old)
    assert actual == count, f"[{label}] expected {count} match(es), got {actual}"
    return src.replace(old, new)


def patch_bootstrap(src):
    src = replace_exact(
        src,
        """-- Feature flag default OFF in RC2a so existing client keeps working unchanged.
if ReplicatedStorage:GetAttribute(Protocol.SERVER_AUTHORITY_ATTR) == nil then
\tReplicatedStorage:SetAttribute(Protocol.SERVER_AUTHORITY_ATTR, false)
end""",
        """-- RC2b: server authority enabled by default.
if ReplicatedStorage:GetAttribute(Protocol.SERVER_AUTHORITY_ATTR) == nil then
\tReplicatedStorage:SetAttribute(Protocol.SERVER_AUTHORITY_ATTR, true)
end""",
        "Bootstrap.ServerAuthority",
    )
    src = replace_exact(
        src,
        """local playerData = PlayerDataService.new({
\tProtocol = Protocol,
\tQ3Credits = Q3Credits,
\tSettingsSchema = SettingsSchema,
\tUpgradeCatalog = UpgradeCatalog,
})""",
        """local playerData = PlayerDataService.new({
\tProtocol = Protocol,
\tQ3Credits = Q3Credits,
\tSettingsSchema = SettingsSchema,
\tUpgradeCatalog = UpgradeCatalog,
\thighestUnit = registry.highestUnit,
})""",
        "Bootstrap.PlayerDataService.highestUnit",
    )
    return src


def patch_player_data(src):
    src = replace_exact(
        src,
        """\t\t_clock = d.clock or os.time,
\t}, PlayerDataService)""",
        """\t\t_clock = d.clock or os.time,
\t\t_highestUnit = d.highestUnit or 0,
\t}, PlayerDataService)""",
        "PlayerDataService.new.highestUnit",
    )
    src = replace_exact(
        src,
        """\t\tsettings = profile.settingsObj and profile.settingsObj:snapshot() or {},
\t\tlastReceipt = profile.lastReceipt and table.clone(profile.lastReceipt) or nil,
\t}""",
        """\t\tsettings = profile.settingsObj and profile.settingsObj:snapshot() or {},
\t\tlastReceipt = profile.lastReceipt and table.clone(profile.lastReceipt) or nil,
\t\thighestUnit = self._highestUnit,
\t}""",
        "PlayerDataService.snapshot.highestUnit",
    )
    return src


def patch_economy(src):
    src = replace_exact(
        src,
        """\t-- Double-check exact stack capacity for the rolled entry.
\tlocal granted, grantErr = self._InventoryService:grantCopy(profile, entry, q.count)
\tif not granted then
\t\treturn false, grantErr or "CAPACITY_EXCEEDED"
\tend

\t-- Debit exact quote cost (InventoryService:grantCopy already bumped invVersion/quoteVersion).
\tprofile.wallet.balance = self._QtyQuote.debit(q)
\tprofile.receiptCounter += 1
\tlocal receiptId = profile.receiptCounter
\tlocal q3Result = self._Q3Credits.recordOpening(profile.q3, entry.localId, entry.rarity, caseId)

\tlocal receipt = {
\t\tid = receiptId,
\t\tcaseId = caseId,
\t\tqty = q.count,
\t\tcost = q.cost,
\t\titem = {
\t\t\tid = entry.localId,
\t\t\tcatalogueId = entry.id,
\t\t\tassetId = entry.assetId,
\t\t\tname = entry.name,
\t\t\trarity = entry.rarity,
\t\t\tunitValue = entry.unitValue or entry[3],
\t\t},
\t\tq3 = q3Result,
\t}
\tprofile.lastReceipt = {
\t\tid = receiptId,
\t\tcaseId = caseId,
\t\tqty = q.count,
\t}
\tprofile.lastOpenAt = self._clock()
\treturn true, nil, {
\t\treceipt = receipt,
\t\tbalance = profile.wallet.balance,
\t\tinvVersion = profile.invVersion,
\t\tquoteVersion = profile.quoteVersion,
\t\tq3 = {
\t\t\tqualified = profile.q3.qualified,
\t\t\tdiscoveryCount = profile.q3.discoveryCount,
\t\t\trarityCount = profile.q3.rarityCount,
\t\t\tcharges = profile.q3.charges,
\t\t},
\t}""",
        """\t-- Double-check exact stack capacity for the rolled entry.
\tlocal granted, grantErr, grantedRow = self._InventoryService:grantCopy(profile, entry, q.count)
\tif not granted then
\t\treturn false, grantErr or "CAPACITY_EXCEEDED"
\tend

\t-- Build display-only reel strip decoys server-side (no weights or odds exposed).
\tlocal reelStrip = self:buildReelStrip(rng, 8)

\t-- Debit exact quote cost (InventoryService:grantCopy already bumped invVersion/quoteVersion).
\tprofile.wallet.balance = self._QtyQuote.debit(q)
\tprofile.receiptCounter += 1
\tlocal receiptId = profile.receiptCounter
\tlocal q3Result = self._Q3Credits.recordOpening(profile.q3, entry.localId, entry.rarity, caseId)

\tlocal receipt = {
\t\tid = receiptId,
\t\tcaseId = caseId,
\t\tqty = q.count,
\t\tcost = q.cost,
\t\titem = {
\t\t\tid = entry.localId,
\t\t\tcatalogueId = entry.id,
\t\t\tassetId = entry.assetId,
\t\t\tname = entry.name,
\t\t\trarity = entry.rarity,
\t\t\tunitValue = entry.unitValue or entry[3],
\t\t},
\t\tq3 = q3Result,
\t}
\tlocal invRow = grantedRow and {
\t\tid = grantedRow.id,
\t\tcatalogueId = grantedRow.catalogueId,
\t\tassetId = grantedRow.assetId,
\t\tname = grantedRow.name,
\t\trarity = grantedRow.rarity,
\t\tvalue = grantedRow.value,
\t\tquantity = grantedRow.quantity,
\t\tlocked = grantedRow.locked,
\t\tequipped = grantedRow.equipped,
\t\trecent = grantedRow.recent,
\t} or nil
\tprofile.lastReceipt = {
\t\tid = receiptId,
\t\tcaseId = caseId,
\t\tqty = q.count,
\t}
\tprofile.lastOpenAt = self._clock()
\treturn true, nil, {
\t\treceipt = receipt,
\t\treelStrip = reelStrip,
\t\tinvRow = invRow,
\t\thighestUnit = self._registry.highestUnit,
\t\tbalance = profile.wallet.balance,
\t\tinvVersion = profile.invVersion,
\t\tquoteVersion = profile.quoteVersion,
\t\tlastReceipt = table.clone(profile.lastReceipt),
\t\tq3 = {
\t\t\tqualified = profile.q3.qualified,
\t\t\tdiscoveryCount = profile.q3.discoveryCount,
\t\t\trarityCount = profile.q3.rarityCount,
\t\t\tcharges = profile.q3.charges,
\t\t},
\t}""",
        "EconomyService.openCase.reelStrip",
    )
    src = replace_exact(
        src,
        """function EconomyService:openAgain(profile, overrideRng)""",
        """function EconomyService:buildReelStrip(rng, count)
\tlocal rows = self._registry.rows
\tlocal n = #rows
\tlocal slots = math.max(1, math.floor(tonumber(count) or 8))
\tlocal strip = table.create(slots)
\tif n == 0 then return strip end
\tfor i = 1, slots do
\t\tlocal idx = rng:NextInteger(1, n)
\t\tlocal e = rows[idx]
\t\tstrip[i] = {
\t\t\tid = e.localId,
\t\t\tcatalogueId = e.id,
\t\t\tassetId = e.assetId,
\t\t\tname = e.name,
\t\t\trarity = e.rarity,
\t\t\tunitValue = e.unitValue or e[3],
\t\t}
\tend
\treturn strip
end

function EconomyService:openAgain(profile, overrideRng)""",
        "EconomyService.buildReelStrip",
    )
    return src


NET_CLIENT_BOOTSTRAP = """-- RC2b: classic server-authoritative remote client presenter bridge.
-- Every economy mutation goes through ReplicatedStorage/Remotes.
-- No client-side RNG, debits, credits, grants, case pools, or odds weights.
local NetShared = RS:WaitForChild("Shared")
local NetProtocol = require(NetShared:WaitForChild("Protocol"))
local CaseDisplayCatalog = require(NetShared:WaitForChild("CaseDisplayCatalog"))
local RemotesFolder = RS:WaitForChild(NetProtocol.REMOTES_FOLDER)
local NetRF = {}
for _, rname in ipairs(NetProtocol.RemoteFunctions) do
\tNetRF[rname] = RemotesFolder:WaitForChild(rname)
end
local NetRE = {}
for _, rname in ipairs(NetProtocol.ClientEvents) do
\tNetRE[rname] = RemotesFolder:WaitForChild(rname)
end
for _, rname in ipairs(NetProtocol.ServerEvents) do
\tNetRE[rname] = RemotesFolder:WaitForChild(rname)
end

local serverInvVersion = 0
local serverQuoteVersion = 0
local serverHighestUnit = 1000000
local serverLastReceipt = nil
local serverEquipped = {}
local serverRequestSeq = 0
local serverClickSeq = 0
local activeReelStrip = {}
local serverItemCache = {}

local function newRequestId(tag)
\tserverRequestSeq += 1
\tlocal safeTag = tostring(tag or "req"):gsub("[^A-Za-z0-9_-]", "")
\tif #safeTag == 0 then safeTag = "req" end
\tlocal raw = string.format("%s_%d_%d", safeTag, serverRequestSeq, math.floor(os.clock() * 1000))
\tif #raw < NetProtocol.REQUEST_ID_MIN then
\t\traw = raw .. string.rep("0", NetProtocol.REQUEST_ID_MIN - #raw)
\tend
\tif #raw > NetProtocol.REQUEST_ID_MAX then
\t\traw = raw:sub(1, NetProtocol.REQUEST_ID_MAX)
\tend
\treturn raw
end

local function normalizeServerItem(item)
\tif type(item) ~= "table" then return nil end
\tlocal localId = tonumber(item.localId or item.id)
\tlocal assetId = tostring(item.assetId or localId or "")
\tlocal tier = tonumber(item.rarity or item.art or item[2]) or 1
\tlocal unit = tonumber(item.unitValue or item.value or item[3]) or 1
\tlocal nm = tostring(item.name or item[1] or "Item")
\tlocal key = item.catalogueId or (type(item.id) == "string" and item.id or ("reference:" .. assetId))
\tif not localId or assetId == "" then return nil end
\tlocal entry = table.freeze({
\t\tnm,
\t\ttier,
\t\tunit,
\t\tid = key,
\t\tlocalId = localId,
\t\tassetId = assetId,
\t\tname = nm,
\t\tart = tier,
\t\trarity = tier,
\t\tunitValue = unit,
\t\tnativeType = item.nativeType,
\t\tpermission = "local-experience-copy",
\t})
\tserverItemCache[localId] = entry
\treturn entry
end

local function netErrorText(code, msg)
\tif type(msg) == "string" and msg ~= "" and msg ~= code then
\t\treturn msg
\tend
\treturn NetProtocol.Messages[code] or "Request could not be processed."
end

local netToastHook
local function showNetError(code, msg)
\tlocal text = netErrorText(code, msg)
\tif sf then
\t\tsf:SetAttribute("LastNetErrorCode", tostring(code or "ERROR"))
\t\tsf:SetAttribute("LastNetError", text)
\tend
\tif netToastHook then
\t\tpcall(netToastHook, text, false)
\tend
\treturn text
end
"""


def patch_ticket_deck(src):
    # 1. Inject NetClient right after wallet vars.
    src = replace_exact(
        src,
        "local balance,tickets=STARTING_CASE_BUX,0",
        "local balance,tickets=STARTING_CASE_BUX,0\n" + NET_CLIENT_BOOTSTRAP,
        "TicketDeckV4.NetClient",
    )

    # 2. Remove client-side luck odds/tilt/pick functions (hidden odds).
    src = replace_exact(
        src,
        """-- Luck L2 formula A (rarity tilt 1.3%/level, max 100): w_i' = w_i * (1 + 0.013*k)^(i - lo), renormalised.
local function luckTiltWeights(weights, k)
\tlocal lo
\tfor i = 1, #weights do
\t\tif weights[i] > 0 then
\t\t\tlo = i
\t\t\tbreak
\t\tend
\tend
\tlocal tilted = table.create(#weights, 0)
\tif not lo then return tilted, 0 end
\tlocal factor = 1 + (0.013 * k)
\tlocal total = 0
\tfor i = 1, #weights do
\t\tlocal w = weights[i]
\t\tif w > 0 then
\t\t\tlocal tw = w * (factor ^ (i - lo))
\t\t\ttilted[i] = tw
\t\t\ttotal += tw
\t\tend
\tend
\treturn tilted, total
end

local function luckNormalizedOdds(weights, k)
\tlocal tilted, total = luckTiltWeights(weights, k)
\tlocal probs = table.create(#weights, 0)
\tif total <= 0 then return probs end
\tfor i = 1, #weights do
\t\tprobs[i] = tilted[i] / total
\tend
\treturn probs
end

local function luckPickRarity(weights, k, u)
\tlocal probs = luckNormalizedOdds(weights, k)
\tlocal acc = 0
\tlocal lastNonZero = 1
\tfor i = 1, #probs do
\t\tif probs[i] > 0 then
\t\t\tlastNonZero = i
\t\t\tacc += probs[i]
\t\t\tif u < acc then
\t\t\t\treturn i
\t\t\tend
\t\tend
\tend
\treturn lastNonZero
end""",
        """-- RC2b: hidden odds — rarity weighting/rolling lives exclusively on the server.""",
        "TicketDeckV4.RemoveLuckRng",
    )

    # 3. Remove client-side Q3 mutators (server computes qualification, credits, charges, and tap outcome).
    src = replace_exact(
        src,
        """local function q3ResetRun(st)
\tst.qualified = false
\tst.discoveries = {}
\tst.discoveryCount = 0
\tst.rarities = {}
\tst.rarityCount = 0
\tst.charges = 0
end""",
        """-- RC2b: server owns Q3 run state and resets on rebirth.""",
        "TicketDeckV4.RemoveQ3ResetRun",
    )

    src = replace_exact(
        src,
        """local function q3RecordOpening(st, itemId, rarity, caseIndex)
\t-- Quantity/Multi-Open is intentionally ignored: credit is per genuine accepted opening.
\tlocal newDiscovery = false
\tif itemId ~= nil and not st.discoveries[itemId] then
\t\tst.discoveries[itemId] = true
\t\tst.discoveryCount += 1
\t\tnewDiscovery = true
\tend
\tif rarity ~= nil and not st.rarities[rarity] then
\t\tst.rarities[rarity] = true
\t\tst.rarityCount += 1
\tend
\tlocal justQualified = false
\tif not st.qualified and st.discoveryCount >= Q3_DISCOVERY_MIN and st.rarityCount >= Q3_RARITY_MIN then
\t\tst.qualified = true
\t\tjustQualified = true
\tend
\tlocal credited = 0
\tif st.qualified then
\t\tlocal raw = q3ChargeCredit(caseIndex)
\t\tif raw > 0 then
\t\t\tlocal before = st.charges
\t\t\tst.charges = math.min(Q3_CHARGE_MAX, before + raw)
\t\t\tcredited = st.charges - before
\t\tend
\tend
\treturn {
\t\tnewDiscovery = newDiscovery,
\t\tjustQualified = justQualified,
\t\tcredited = credited,
\t\tcharges = st.charges,
\t\tqualified = st.qualified,
\t}
end

local Q3_CLICK_MULT = 1.93
local function q3ClickTotal(base, bonus)
\treturn math.floor((base + bonus) * Q3_CLICK_MULT + 0.5)
end

local function q3TapOutcome(st, rank, active, base)
\tlocal bonus = q3BonusForRank(rank)
\tlocal basePaid = q3ClickTotal(base, 0)
\tif active and st.charges > 0 and bonus > 0 then
\t\tst.charges -= 1
\t\tlocal total = q3ClickTotal(base, bonus)
\t\treturn {
\t\t\tbase = basePaid,
\t\t\tbonus = total - basePaid,
\t\t\ttotal = total,
\t\t\tboosted = true,
\t\t\tcharges = st.charges,
\t\t}
\tend
\treturn {
\t\tbase = basePaid,
\t\tbonus = 0,
\t\ttotal = basePaid,
\t\tboosted = false,
\t\tcharges = st.charges,
\t}
end""",
        """-- RC2b: read-only Q3 display helper; server owns discovery/qualification/charge mutation.
local Q3_CLICK_MULT = 1.93
local function q3ClickTotal(base, bonus)
\treturn math.floor((base + bonus) * Q3_CLICK_MULT + 0.5)
end""",
        "TicketDeckV4.RemoveQ3Mutators",
    )

    # 4. Replace minted() click handler so it fires Click remote instead of mutating local wallet/charges.
    src = replace_exact(
        src,
        """local function minted()
\t-- Larger Studio display fixtures are read-only: +10 is not exact above the safe integer limit.
\tif balance>=MAX then return end
\tlocal q3Base=upgrade.model and upgrade.model:quote("click").value or 10
\tlocal q3Rank=q3GetClickRank()
\tlocal q3Active=true
\tlocal q3Tap=q3TapOutcome(q3State,q3Rank,q3Active,q3Base)
\tlocal add=math.min(q3Tap.total,MAX-balance)
\tif add==0 then
\t\tif q3Tap.boosted then q3State.charges+=1 end
\t\treturn
\tend
\tbalance+=add;sf:SetAttribute("Balance",balance)
\tq3Log("tap",{boosted=q3Tap.boosted,amount=add,base=q3Tap.base,bonus=q3Tap.bonus,charges=q3Tap.charges})
\tif q3Tap.boosted then
\t\tq3Log("charge_spend",{rank=q3Rank,bonus=q3Tap.bonus,charges=q3Tap.charges})
\tend
\tq3RefreshHud()
\tif balance>=1e12 then tween(vv,{Value=balance},0) else tween(vv,{Value=balance},.24) end
\tcreditEpoch+=1;local epoch=creditEpoch
\tcredit.Text="+"..compact(add)""",
        """local function showClickFeedback(add)
\tif type(add)~="number" or add<=0 then return end
\tcreditEpoch+=1;local epoch=creditEpoch
\tcredit.Text="+"..compact(add)""",
        "TicketDeckV4.ClickFeedbackExtract",
    )
    # Find the end of the old minted() body and wrap the feedback display cleanly, then define minted() to send remote.
    old_minted_tail = """\tcredit.Position=UDim2.fromOffset(x,y)
\tif not reduced() then tween(credit,{Position=UDim2.fromOffset(x,y+(top and 13 or -13)),TextTransparency=1,TextStrokeTransparency=1},.43) end
\ttask.delay(reduced() and .18 or .44,function() if epoch==creditEpoch then credit.Visible=false end end)
\tplay(s1)
end"""
    new_minted_tail = """\tcredit.Position=UDim2.fromOffset(x,y)
\tif not reduced() then tween(credit,{Position=UDim2.fromOffset(x,y+(top and 13 or -13)),TextTransparency=1,TextStrokeTransparency=1},.43) end
\ttask.delay(reduced() and .18 or .44,function() if epoch==creditEpoch then credit.Visible=false end end)
\tplay(s1)
end
local function minted()
\tserverClickSeq+=1
\tNetRE.Click:FireServer({clientSeq=serverClickSeq})
end"""
    src = replace_exact(src, old_minted_tail, new_minted_tail, "TicketDeckV4.MintedRemote")

    # 5. Replace OfficialRegistry with an empty display-only proxy (zero pools, zero weights, zero CCOfficialCopy refs).
    old_reg_start = "local OfficialRegistry=(function()"
    old_reg_end = "\nend)()\n\nlocal InventoryModel=(function()"
    i0 = src.index(old_reg_start)
    i1 = src.index(old_reg_end, i0)
    src = src[:i0] + """local OfficialRegistry=table.freeze({byId=serverItemCache})""" + src[i1 + len("\nend)()") :]

    # 6. Replace InventoryModel mutators (grantCopy, lock, sell, rebirthReset) with server-mirror helpers.
    src = replace_exact(
        src,
        """function InventoryModel:grantCopy(entry,count)
    if type(entry)~="table" or OfficialRegistry.byId[entry.localId]~=entry then return false end
    local id,value=entry.localId,entry[3]
    if type(count)~="number" or not (count>=1 and count%1==0 and count<=self:capacityFor(value)) then return false end
    local row=self.rows[id]
    if row and (row.catalogueId~=entry.id or row.value~=value or row.quantity>MAX-count) then return false end
    self._recent+=1
    if row then
        row.quantity+=count
        row.recent=self._recent
    else
        self.rows[id]={id=id, catalogueId=entry.id, officialCopy=entry, name=entry.name, art=entry.art, rarity=entry.rarity,
            value=value, quantity=count, locked=false, equipped=false, recent=self._recent, search=entry.name:lower()}
    end
    self._version+=1
    return true
end""",
        """function InventoryModel:applyServerRow(raw)
    if type(raw)~="table" then return false end
    local entry=normalizeServerItem(raw)
    if not entry then return false end
    local id=entry.localId
    local qty=tonumber(raw.quantity) or 0
    if qty<=0 then
        self.rows[id]=nil
        self.picked[id]=nil
        if self.selected==id then self.selected=nil end
        self._version+=1
        return true
    end
    self.rows[id]={
        id=id,
        catalogueId=entry.id,
        officialCopy=entry,
        name=entry.name,
        art=entry.art,
        rarity=entry.rarity,
        value=entry.unitValue,
        quantity=qty,
        locked=raw.locked==true,
        equipped=raw.equipped==true,
        recent=tonumber(raw.recent) or 0,
        search=entry.name:lower(),
    }
    self._version+=1
    return true
end
function InventoryModel:replaceFromServer(invMap, invVer)
    table.clear(self.rows)
    table.clear(self.picked)
    table.clear(self._quotes)
    if type(invMap)=="table" then
        for _,raw in pairs(invMap) do
            self:applyServerRow(raw)
        end
    end
    if self.selected and not self.rows[self.selected] then self.selected=nil end
    if type(invVer)=="number" then self._version=invVer end
end
function InventoryModel:applyServerLock(id, locked)
    local row=self.rows[id]
    if row then
        row.locked=locked==true
        self._version+=1
    end
end
function InventoryModel:applyServerSell(id, soldQty)
    local row=self.rows[id]
    if not row then return end
    local q=tonumber(soldQty) or row.quantity
    row.quantity-=q
    if row.quantity<=0 then
        self.rows[id]=nil
        self.picked[id]=nil
        if self.selected==id then self.selected=nil end
    end
    self._version+=1
end""",
        "TicketDeckV4.InventoryModel.ServerMirror",
    )

    src = replace_exact(
        src,
        """function InventoryModel:lock(ids, locked)
    local changed = 0
    if type(locked) ~= "boolean" then return changed end
    for _, id in ipairs(ids) do
        local row = self.rows[id]
        if row and row.locked ~= locked then
            row.locked = locked
            changed += 1
        end
    end
    if changed > 0 then self._version += 1 end
    return changed
end""",
        """-- RC2b: lock mutations go through Remotes.SetLock and mirror via StateDelta.""",
        "TicketDeckV4.RemoveInventoryLockMutator",
    )

    src = replace_exact(
        src,
        """function InventoryModel:sell(q)
    local pending = self._quotes[q]
    if not pending then return false, "Invalid quote" end
    self._quotes[q] = nil
    if pending.version ~= self._version then return false, "Selection changed" end
    if q.quantity == 0 then return false, "No unlocked items" end
    -- Validate the entire batch before mutating any row. Confirmation
    -- preferences bypass only the prompt, never these checks.
    local total = 0
    for _, id in ipairs(q.ids) do
        local row, count = self.rows[id], pending.amounts[id]
        if not row or row.locked or count > row.quantity then
            return false, "Selection changed"
        end
        total += count * row.value
    end
    if total ~= q.total then return false, "Selection changed" end
    for _, id in ipairs(q.ids) do
        local row = self.rows[id]
        row.quantity -= pending.amounts[id]
        self.picked[id] = nil
        if row.quantity == 0 then
            self.rows[id] = nil
            if self.selected == id then self.selected = nil end
        end
    end
    self._version += 1
    return true, total
end""",
        """function InventoryModel:quoteAmounts(q)
    local pending = self._quotes[q]
    return pending and pending.amounts or nil
end
-- RC2b: sell mutations go through Remotes.Sell and mirror via server response/delta.""",
        "TicketDeckV4.RemoveInventorySellMutator",
    )

    src = replace_exact(
        src,
        """function InventoryModel:rebirthReset(expected)
    -- Verify current inventory against the receipt. Keep each actual locked
    -- row intact: not a regrant, recreation, unequip or different RAP value.
    if not expected or self._version~=expected.version then return false end
    local seen=self:rebirthSnapshot()
    if not seen or seen.rap~=expected.rap or seen.unlockedStacks~=expected.unlockedStacks
        or seen.lockedStacks~=expected.lockedStacks or seen.lockedEquipped~=expected.lockedEquipped then return false end
    for id,row in pairs(self.rows) do
        if not row.locked then self.rows[id]=nil end
    end
    self.selected=nil;table.clear(self.picked);table.clear(self._quotes)
    self._version+=1
    return true
end""",
        """-- RC2b: rebirth resets run atomically on the server and mirror via StateSnapshot.""",
        "TicketDeckV4.RemoveInventoryRebirthReset",
    )

    # 7. Collectible URI/image validation checks entry structure instead of OfficialRegistry.
    src = replace_exact(
        src,
        """local function collectibleUri(entry)
    assert(OfficialRegistry.byId[entry.localId]==entry)
    return ("rbxthumb://type=Asset&id=%s&w=150&h=150"):format(entry.assetId)
end
local function collectibleImage(host,entry,old,observe)
    assert(OfficialRegistry.byId[entry.localId]==entry)""",
        """local function collectibleUri(entry)
    assert(type(entry)=="table" and type(entry.assetId)=="string" and entry.assetId~="","Invalid display item")
    return ("rbxthumb://type=Asset&id=%s&w=150&h=150"):format(entry.assetId)
end
local function collectibleImage(host,entry,old,observe)
    assert(type(entry)=="table" and type(entry.assetId)=="string" and entry.assetId~="","Invalid display item")""",
        "TicketDeckV4.CollectibleValidation",
    )

    # 8. Replace OfficialRegistry.cfg/rows/odds/decoyEntry with CaseDisplayCatalog + serverItemCache + activeReelStrip.
    src = replace_exact(
        src,
        """local names={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Divine"}
local costs={}
for i,c in ipairs(OfficialRegistry.cfg) do costs[i]=c[1] end""",
        """local names={}
local costs={}
for i=1,CaseDisplayCatalog.COUNT do
    local c=CaseDisplayCatalog.get(i)
    names[i]=c.name
    costs[i]=c.price
end""",
        "TicketDeckV4.CaseDisplayCatalog",
    )

    src = replace_exact(
        src,
        """local pool=OfficialRegistry.rows
local odds=OfficialRegistry.odds
local reelSlots=8
local function decoyEntry(tier,slot)
    local total=OfficialRegistry.total(tier)
    local sampleTicket=math.floor((slot-.5)*total/reelSlots)+1
    return pool[assert(OfficialRegistry.atTicket(tier,sampleTicket))]
end""",
        """local pool=serverItemCache
local reelSlots=8
local function decoyEntry(_tier,slot)
    return activeReelStrip[slot]
end""",
        "TicketDeckV4.ServerDisplayReelPool",
    )

    # 9. Guard caseArt.useTier when activeReelStrip is not yet populated from server.
    src = replace_exact(
        src,
        """    function api.takeSamples(index,hosts)
        useTier(index)
        for i,part in ipairs(parts) do
            move(part,assert(hosts[i]))
        end
        strip.Visible=false
    end""",
        """    function api.resetSamples()
        tier=nil;purgeSamples()
    end
    function api.takeSamples(index,hosts)
        tier=nil;purgeSamples()
        for i=1,reelSlots do
            local d=decoyEntry(index,i)
            if d and hosts[i] then
                local p=create(d)
                parts[i]=p
                move(p,hosts[i])
            end
        end
        strip.Visible=false
    end""",
        "TicketDeckV4.CaseArtTakeSamples",
    )

    # 10. Remove Stack.roll & stackRng (client never rolls items).
    old_stack_block = """local Stack=(function()
-- U3: pure, local preview math. One weighted choice per receipt, no per-copy loop.
local Stack = {}
local MAX_SAFE = 9007199254740991
local function whole(n)
    return type(n) == "number" and n >= 0 and n <= MAX_SAFE and n % 1 == 0
end

function Stack.roll(receipt,count,case,rng,luckLevel)
    assert(whole(receipt) and whole(count) and count > 0,"Invalid local receipt")
    local id
    local k=tonumber(luckLevel) or 0
    if k>0 then
        local rarity=luckPickRarity(OfficialRegistry.odds[case],k,rng:NextNumber())
        local bucket=OfficialRegistry.tiers[rarity]
        id=assert(bucket[rng:NextInteger(1,#bucket)],"Invalid luck bucket entry")
    else
        id=assert(OfficialRegistry.atTicket(case,rng:NextInteger(1,OfficialRegistry.total(case))),"Invalid exact ticket")
    end
    local entry=assert(pool[id])
    local unit=entry[3]
    assert(whole(unit) and count<=math.floor(MAX_SAFE/unit),"Invalid exact value")
    return table.freeze({receipt=receipt,id=id,entry=entry,count=count,unit=unit,total=unit*count})
end

return table.freeze(Stack)

end)()
local stackRng=Random.new()
local currentStack
local highestUnit=0
for _,entry in ipairs(pool) do highestUnit=math.max(highestUnit,entry[3]) end"""
    new_stack_block = """-- RC2b: client never rolls cases or owns RNG; server returns rolled receipt + reelStrip.
local currentStack
local highestUnit=serverHighestUnit"""
    src = replace_exact(src, old_stack_block, new_stack_block, "TicketDeckV4.RemoveStackRoll")

    # 11. Remove Qty.debit / Qty.credit from client Qty module (preview quote only).
    src = replace_exact(
        src,
        """function Qty.debit(q)
    return type(q) == "table" and q.accepted and q.remaining or nil
end

function Qty.credit(balance,payout)
    if not whole(balance) or not whole(payout) or balance > MAX_SAFE - payout then return nil end
    return balance + payout
end""",
        """-- RC2b: client Qty module is preview-only; server performs all debits and credits.""",
        "TicketDeckV4.RemoveQtyMutators",
    )

    # 12. Make openingQuote use serverHighestUnit.
    src = replace_exact(
        src,
        """local function openingQuote(count)
    local q=Qty.quote(costs[index],stackCount(),balance,highestUnit,count)
    local inventory=inventorySurface.rebirthData and inventorySurface.rebirthData()
    local capacity=inventory and inventory:capacityFor(highestUnit) or 0""",
        """local function openingQuote(count)
    local hu=math.max(1,serverHighestUnit or highestUnit or 1)
    local q=Qty.quote(costs[index],stackCount(),balance,hu,count)
    local inventory=inventorySurface.rebirthData and inventorySurface.rebirthData()
    local capacity=inventory and inventory:capacityFor(hu) or 0""",
        "TicketDeckV4.OpeningQuoteServerHighestUnit",
    )

    # 13. Replace nextSample with server-authoritative OpenCase / OpenAgain remote call.
    old_next_sample = """local function nextSample(requested,from)
\t-- Re-quote at the action, never trust stale TextBox or prior-wallet state.
\tif q3ReopenBlocked(q3OpenLockEnd,os.clock(),instant) then
\t\tq3Log("blocked_reopen",{caseIndex=index,quantity=requested,remainingSeconds=math.max(0,q3OpenLockEnd-os.clock()),reason="spin_lock"})
\t\treturn false
\tend
\tif from and from~=0 and from~=receipt then return false end
\tlocal q,inventory=openingQuote(requested)
\tlocal remaining=Qty.debit(q)
\tif remaining==nil or receipt>=MAX or not inventory then return false end
\tlocal luckLevel=upgrade.model and upgrade.model:quote("luck").level or 0
\tlocal sample=Stack.roll(receipt+1,q.count,index,stackRng,luckLevel)
\t-- Commit the stock before showing any reveal frame. Closing cannot take back a paid reward.
\tif not inventory:grantCopy(sample.entry,sample.count) then return false end
\tq3CloseActiveOpen("interrupted")
\tcurrentStack=sample;receipt=sample.receipt;itemIndex=sample.id;quantity=sample.count
\tcommittedWinner=itemIndex
\topeningDuration=OpeningMotion.Duration(index,false,upgrade.model and upgrade.model:quote("speed").value)
\twinner=6+OpeningMotion.ReelTravel(openingDuration)
\t-- Request the exact committed item's native URI immediately, even without visible artwork.
\tcaseArt.hero(sample.entry) -- mounted before any motion or result widget
\tcaseThumbWarm.winner(sample.entry)
\tsf:SetAttribute("CaseOpeningDurationSeconds",instant and 0 or OpeningMotion.Duration(index,reduced(),openingDuration))
\tsetCaseBux(remaining)
\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\tdo
\t\tlocal q3Res=q3RecordOpening(q3State,sample.entry.id,sample.entry.rarity,index)
\t\tif q3Res.justQualified then
\t\t\tq3Log("qualification",{discoveries=q3State.discoveryCount,rarities=q3State.rarityCount,caseIndex=index})
\t\tend
\t\tif q3Res.credited>0 then
\t\t\tq3Log("charge_credit",{caseIndex=index,credited=q3Res.credited,charges=q3Res.charges})
\t\tend
\t\tq3RefreshHud()
\tend
\tsf:SetAttribute("MockReopenFrom",from or 0)
\tsf:SetAttribute("MockOpeningCost",q.cost)
\tsf:SetAttribute("MockOutcome",pool[itemIndex][1])
\tsf:SetAttribute("MockCatalogueId",pool[itemIndex].id)
\tsf:SetAttribute("MockUnitValue",currentStack.unit)
\tsf:SetAttribute("MockQuantity",quantity)
\tautoPreviewText=nil
\tsf:SetAttribute("MockValue",quote())
\tsf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
\tsf:SetAttribute("CaseCompletion",instant and "instant" or "")
\treturn true
end"""
    new_next_sample = """local applyServerDelta
local function nextSample(requested,from)
\tif q3ReopenBlocked(q3OpenLockEnd,os.clock(),instant) then
\t\tq3Log("blocked_reopen",{caseIndex=index,quantity=requested,remainingSeconds=math.max(0,q3OpenLockEnd-os.clock()),reason="spin_lock"})
\t\treturn false,"BUSY"
\tend
\tif from and from~=0 and from~=receipt then return false,"STALE_QUOTE" end
\tlocal okCall,res
\tif from and from~=0 then
\t\tokCall,res=pcall(function()
\t\t\treturn NetRF.OpenAgain:InvokeServer({requestId=newRequestId("again")})
\t\tend)
\telse
\t\tokCall,res=pcall(function()
\t\t\treturn NetRF.OpenCase:InvokeServer({caseId=index,qty=requested,requestId=newRequestId("open")})
\t\tend)
\tend
\tif not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" or type(res.data.receipt)~="table" then
\t\tlocal code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
\t\tlocal msg=(type(res)=="table" and res.message) or nil
\t\tshowNetError(code,msg)
\t\treturn false,code
\tend
\tlocal data=res.data
\tlocal r=data.receipt
\tif applyServerDelta then applyServerDelta(data) end
\tlocal entry=normalizeServerItem(r.item)
\tif not entry then
\t\tshowNetError("INVALID_PAYLOAD","Invalid reward item.")
\t\treturn false,"INVALID_PAYLOAD"
\tend
\tlocal nextStrip={}
\tif type(data.reelStrip)=="table" then
\t\tfor i,d in ipairs(data.reelStrip) do
\t\t\tlocal norm=normalizeServerItem(d)
\t\t\tif norm then nextStrip[i]=norm end
\t\tend
\tend
\tactiveReelStrip=nextStrip
\tlocal count=r.qty
\tlocal unit=entry.unitValue
\tlocal sample=table.freeze({receipt=r.id,id=entry.localId,entry=entry,count=count,unit=unit,total=unit*count})
\tq3CloseActiveOpen("interrupted")
\tcurrentStack=sample;receipt=sample.receipt;itemIndex=sample.id;quantity=sample.count
\tcommittedWinner=itemIndex
\topeningDuration=OpeningMotion.Duration(index,false,upgrade.model and upgrade.model:quote("speed").value)
\twinner=6+OpeningMotion.ReelTravel(openingDuration)
\tcaseArt.hero(sample.entry)
\tcaseThumbWarm.winner(sample.entry)
\tsf:SetAttribute("CaseOpeningDurationSeconds",instant and 0 or OpeningMotion.Duration(index,reduced(),openingDuration))
\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\tq3RefreshHud()
\tsf:SetAttribute("MockReopenFrom",from or 0)
\tsf:SetAttribute("MockOpeningCost",r.cost)
\tsf:SetAttribute("MockOutcome",entry[1])
\tsf:SetAttribute("MockCatalogueId",entry.id)
\tsf:SetAttribute("MockUnitValue",currentStack.unit)
\tsf:SetAttribute("MockQuantity",quantity)
\tautoPreviewText=nil
\tsf:SetAttribute("MockValue",quote())
\tsf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
\tsf:SetAttribute("CaseCompletion",instant and "instant" or "")
\treturn true,nil
end"""
    src = replace_exact(src, old_next_sample, new_next_sample, "TicketDeckV4.NextSampleRemote")

    # 14. Reward OpenAgain + buildSlip guard when decoy nil.
    src = replace_exact(
        src,
        """\tfor slot=1,reelSlots do
\t\tslips[slot],hosts[slot]=buildSlip("Decoy"..slot,decoyEntry(index,slot))
\tend""",
        """\tfor slot=1,reelSlots do
\t\tlocal d=decoyEntry(index,slot) or pool[itemIndex]
\t\tslips[slot],hosts[slot]=buildSlip("Decoy"..slot,d)
\tend""",
        "TicketDeckV4.BuildSlipServerDecoy",
    )

    src = replace_exact(
        src,
        """\t\t\t\tif not nextSample(count,k) then openQuantity(back,count,k);return end""",
        """\t\t\t\tlocal okOpen,errCode=nextSample(count,k)
\t\t\t\tif not okOpen then
\t\t\t\t\tif errCode=="INSUFFICIENT_FUNDS" then openQuantity(back,count,k) end
\t\t\t\t\treturn
\t\t\t\tend""",
        "TicketDeckV4.OpenAgainServerError",
    )

    src = replace_exact(
        src,
        """\tif not nextSample(count,from) then return end""",
        """\tlocal okOpen,errCode=nextSample(count,from)
\tif not okOpen then
\t\tif repeating and errCode=="INSUFFICIENT_FUNDS" then openQuantity(state,count,from) end
\t\treturn
\tend""",
        "TicketDeckV4.StartServerError",
    )

    # 15. Reward Sell (award) goes through Remotes.Sell.
    src = replace_exact(
        src,
        """\tif sale then
\t\tlocal credit=Qty.credit(balance,quoted)
\t\tlocal inventory=inventorySurface.rebirthData()
\t\tlocal saleQuote=inventory:quote({currentStack.entry.localId},quantity)
\t\t-- Only the confirmed, unprotected stock from this receipt can be cashed out.
\t\tif not credit or saleQuote.quantity~=quantity or saleQuote.total~=quoted or not inventory:sell(saleQuote) then
\t\t\tsaleErrorReceipt=k;state="Reward";event();showReward()
\t\t\treturn
\t\tend
\t\tsaleErrorReceipt=nil
\t\tstampReceipt=k
\t\tsetCaseBux(credit)
\t\tinventorySurface.rebirthChanged()
\tend""",
        """\tif sale then
\t\tlocal okCall,res=pcall(function()
\t\t\treturn NetRF.Sell:InvokeServer({
\t\t\t\tstackId=currentStack.entry.localId,
\t\t\t\tqty=quantity,
\t\t\t\tquoteVersion=serverInvVersion,
\t\t\t\trequestId=newRequestId("rsell"),
\t\t\t})
\t\tend)
\t\tif not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" then
\t\t\tlocal code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
\t\t\tshowNetError(code,type(res)=="table" and res.message or nil)
\t\t\tsaleErrorReceipt=k;state="Reward";event();showReward()
\t\t\treturn
\t\tend
\t\tif applyServerDelta then applyServerDelta(res.data) end
\t\tsaleErrorReceipt=nil
\t\tstampReceipt=k
\t\tinventorySurface.rebirthChanged()
\tend""",
        "TicketDeckV4.RewardSellRemote",
    )

    # 16. Swordpack local equip kept as-is (RC6 moves equip), removing OfficialRegistry check.
    src = replace_exact(
        src,
        """\t\tlocal id=19398258
\t\tlocal expected=OfficialRegistry.byId[id]
\t\tlocal M={}
\t\tlocal pending,inFlight,active,desired,prepared
\t\tlocal nextAt=0
\t\tlocal Marketplace=game:GetService("MarketplaceService")
\t\tlocal function earned(row)
\t\t\treturn RS:IsStudio() and game.PlaceId==0 and row~=nil
\t\t\t\tand row.id==id and data:get(id)==row and row.quantity>0 and expected~=nil
\t\t\t\tand row.officialCopy==expected and expected.assetId=="19398258"
\t\t\t\tand expected.name=="Swordpack" and expected.nativeType==46
\t\tend""",
        """\t\tlocal id=19398258
\t\tlocal M={}
\t\tlocal pending,inFlight,active,desired,prepared
\t\tlocal nextAt=0
\t\tlocal Marketplace=game:GetService("MarketplaceService")
\t\tlocal function earned(row)
\t\t\treturn RS:IsStudio() and game.PlaceId==0 and row~=nil
\t\t\t\tand row.id==id and data:get(id)==row and row.quantity>0
\t\t\t\tand row.officialCopy~=nil and row.officialCopy.assetId=="19398258"
\t\t\t\tand row.officialCopy.name=="Swordpack"
\t\tend""",
        "TicketDeckV4.SwordpackKeepLocal",
    )

    # 17. Inventory copy image assert uses entry shape instead of OfficialRegistry.
    src = replace_exact(
        src,
        """\t\t\tif row.officialCopy then
\t\t\t\tlocal def=row.officialCopy
\t\t\t\tassert(OfficialRegistry.byId[row.id]==def)""",
        """\t\t\tif row.officialCopy then
\t\t\t\tlocal def=row.officialCopy
\t\t\t\tassert(type(def)=="table" and type(def.assetId)=="string" and def.assetId~="")""",
        "TicketDeckV4.InventoryCopyImageAssert",
    )

    # 18. Inventory toggleLock goes through Remotes.SetLock.
    src = replace_exact(
        src,
        """\tlocal function toggleLock(ids)
\t\tif pop or #ids==0 then return end
\t\tlocal locked=true
\t\tfor _,id in ipairs(ids) do if not data:get(id).locked then locked=false;break end end
\t\tlocal count=data:lock(ids,not locked)
\t\tpaint(false);sound(locked and "catchB" or "catchA")
\t\treport(locked and "Unlocked" or "Locked")
\t\tif count>0 then notice((locked and "UNLOCKED   " or "LOCKED   ")..(#ids==1 and data:get(ids[1]).name or compact(count).." stacks"),true) end
\tend""",
        """\tlocal function toggleLock(ids)
\t\tif pop or #ids==0 then return end
\t\tlocal locked=true
\t\tfor _,id in ipairs(ids) do
\t\t\tlocal r=data:get(id)
\t\t\tif r and not r.locked then locked=false;break end
\t\tend
\t\tlocal target=not locked
\t\tfor _,id in ipairs(ids) do
\t\t\tNetRE.SetLock:FireServer({stackId=id,locked=target})
\t\tend
\t\tsound(locked and "catchB" or "catchA")
\t\treport(locked and "Unlocking" or "Locking")
\tend""",
        "TicketDeckV4.InventoryLockRemote",
    )

    # 19. Inventory doneSale goes through Remotes.Sell.
    src = replace_exact(
        src,
        """\t\tlocal payout=q.total
\t\tlocal credit=type(payout)=="number" and payout>=0 and payout<=MAX and payout%1==0
\t\t\tand balance>=0 and balance<=MAX-payout and balance%1==0 and balance+payout or nil
\t\tlocal ok,amount=false,nil
\t\tif credit then
\t\t\tok,amount=data:sell(q)
\t\t\tif ok then
\t\t\t\tbalance=credit
\t\t\t\tsf:SetAttribute("Balance",balance)
\t\t\t\ttween(vv,{Value=balance},balance>=1e12 and 0 or .16)
\t\t\tend
\t\tend""",
        """\t\tlocal amounts=data:quoteAmounts(q)
\t\tlocal ok,amount=false,0
\t\tlocal lastErr=nil
\t\tif amounts then
\t\t\tfor _,id in ipairs(q.ids) do
\t\t\t\tlocal qty=amounts[id]
\t\t\t\tlocal okCall,res=pcall(function()
\t\t\t\t\treturn NetRF.Sell:InvokeServer({
\t\t\t\t\t\tstackId=id,
\t\t\t\t\t\tqty=qty,
\t\t\t\t\t\tquoteVersion=serverInvVersion,
\t\t\t\t\t\trequestId=newRequestId("isell"),
\t\t\t\t\t})
\t\t\t\tend)
\t\t\t\tif okCall and type(res)=="table" and res.ok and type(res.data)=="table" then
\t\t\t\t\tok=true
\t\t\t\t\tamount+=tonumber(res.data.payout) or 0
\t\t\t\t\tif applyServerDelta then applyServerDelta(res.data) end
\t\t\t\telse
\t\t\t\t\tlastErr=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
\t\t\t\t\tshowNetError(lastErr,type(res)=="table" and res.message or nil)
\t\t\t\tend
\t\t\tend
\t\tend""",
        "TicketDeckV4.InventorySellRemote",
    )

    # 20. Upgrades Model removes buy/resetStandard mutators; try(r) calls Remotes.BuyUpgrade / BuyMultiOpen.
    src = replace_exact(
        src,
        """function Model:buy(id)
    -- Always re-quote: a stale card cannot overdraw the mock wallet.
    local q = self:quote(id)
    if q.reason or self.updating then return false, q end
    if id == "multi" and (q.level < 1 or q.level % 1 ~= 0 or q.cost > 9007199254740991
        or q.balance > 9007199254740991 or q.balance % 1 ~= 0) then return false, q end
    self.updating = true
    self.levels[id] = q.level + 1
    self.io.set(q.currency, q.balance - q.cost)
    self.updating = false
    return true, self:quote(id)
end

function Model:resetStandard()
    for _,item in ipairs(catalog) do
        if not item.permanent then self.levels[item.id]=0 end
    end
end""",
        """-- RC2b: upgrades are purchased and reset exclusively on the server.""",
        "TicketDeckV4.RemoveUpgradeMutators",
    )

    src = replace_exact(
        src,
        """    local function try(r)
        local id=r.item.id
        local qBefore=model:quote(id)
        local ok,q=model:buy(id)
        api.Refresh()
        local action=ok and "upgraded" or q.reason or "busy"
        attr("LastItem",id);attr("LastResult",action)
        if ok then
            q3Log("upgrade",q3UpgradeLogPayload(id,qBefore,q,r.item.currency))
            q3RefreshHud()
            hits+=1;attr("PurchaseCount",hits)
            cue("success")
            notice(r.item.title.."  ·  Lv. "..fmt(q.level),leaf)
        elseif q.reason=="insufficient" then
            cue("error")
            notice("Need "..fmt(q.shortfall).." more "..r.item.currency,rust)
        else return end""",
        """    local function try(r)
        local id=r.item.id
        local qBefore=model:quote(id)
        local okCall,res
        if id=="multi" then
            okCall,res=pcall(function()
                return NetRF.BuyMultiOpen:InvokeServer({requestId=newRequestId("multi")})
            end)
        else
            okCall,res=pcall(function()
                return NetRF.BuyUpgrade:InvokeServer({kind=id,requestId=newRequestId("upg")})
            end)
        end
        local ok=okCall and type(res)=="table" and res.ok and type(res.data)=="table"
        if ok and applyServerDelta then applyServerDelta(res.data) end
        local q=model:quote(id)
        api.Refresh()
        local errCode=(not ok and type(res)=="table" and res.code) or nil
        local action=ok and "upgraded" or errCode or q.reason or "busy"
        attr("LastItem",id);attr("LastResult",action)
        if ok then
            q3Log("upgrade",q3UpgradeLogPayload(id,qBefore,q,r.item.currency))
            q3RefreshHud()
            hits+=1;attr("PurchaseCount",hits)
            cue("success")
            notice(r.item.title.."  ·  Lv. "..fmt(q.level),leaf)
        elseif errCode=="INSUFFICIENT_FUNDS" or q.reason=="insufficient" then
            cue("error")
            notice(netErrorText(errCode or "INSUFFICIENT_FUNDS",type(res)=="table" and res.message or nil),rust)
        else
            cue("error")
            notice(showNetError(errCode or "UNAVAILABLE",type(res)=="table" and res.message or nil),rust)
            return
        end""",
        "TicketDeckV4.UpgradeBuyRemote",
    )

    # 21. Rebirth snapshotRebirth / commitRebirth go through Remotes.RebirthQuote / RebirthCommit.
    old_rebirth = """local function snapshotRebirth()
    local inventory=inventorySurface.rebirthData()
    local inventoryQuote=inventory:rebirthSnapshot()
    if not inventoryQuote then return nil end
    local arithmetic=rebirth.arith.quote(balance,inventoryQuote.rap,tickets,rebirth.fraction)
    if not arithmetic then return nil end
    arithmetic.unlockedRap=inventoryQuote.rap
    arithmetic.inv=inventory
    arithmetic.invQuote=inventoryQuote
    arithmetic.cash=balance
    arithmetic.tix=tickets
    arithmetic.fraction=rebirth.fraction
    arithmetic.generation=rebirth.count
    arithmetic.spendable=type(arithmetic.nextWhole)=="number" and rebirth.count<MAX
    return table.freeze(arithmetic)
end
local function commitRebirth(offer)
    -- This is a local transaction, not a purchase. Check every shared input
    -- before mutating anything; no waits, animations, callbacks-as-authority.
    if not rebirth.active or not offer or not offer.eligible or not offer.spendable
        or offer.generation~=rebirth.count or offer.cash~=balance
        or offer.tix~=tickets or offer.fraction~=rebirth.fraction then return nil end
    local inventory=inventorySurface.rebirthData()
    if inventory~=offer.inv or not inventory:rebirthReset(offer.invQuote) then return nil end
    upgrade.model:resetStandard()
    q3CloseActiveOpen("interrupted")
    q3Log("rebirth",{count=rebirth.count+1,previousDiscoveries=q3State.discoveryCount,previousRarities=q3State.rarityCount,previousCharges=q3State.charges})
    q3ResetRun(q3State)
    q3RefreshHud()
    rebirth.count+=1
    rebirth.fraction=offer.nextFraction
    balance=0
    creditEpoch+=1;credit.Visible=false
    tween(vv,{Value=0},0)
    sf:SetAttribute("DisplayedBalance",0)
    sf:SetAttribute("Balance",0)
    setWholeTix(offer.nextWhole)
    inventorySurface.rebirthChanged()
    sf:SetAttribute("RebirthCount",rebirth.count)
    sf:SetAttribute("RebirthAwardedWhole",offer.earnedWhole)
    sf:SetAttribute("RebirthAwardExact",rebirth.arith.exactTix(offer.projectedWhole,offer.projectedFraction))
    sf:SetAttribute("RebirthResetUnlocked",offer.invQuote.unlockedStacks)
    sf:SetAttribute("RebirthKeptLocked",offer.invQuote.lockedStacks)
    sf:SetAttribute("RebirthKeptLockedEquipped",offer.invQuote.lockedEquipped)
    return offer
end"""
    new_rebirth = """local function snapshotRebirth()
    local okCall,res=pcall(function()
        return NetRF.RebirthQuote:InvokeServer({})
    end)
    if not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" or type(res.data.quote)~="table" then
        return nil
    end
    local q=res.data.quote
    return table.freeze({
        eligible=q.eligible==true,
        wealth=q.wealth,
        shortfall=q.shortfall,
        projectedWhole=q.projectedWhole,
        projectedFraction=q.projectedFraction,
        earnedWhole=q.earnedWhole,
        nextWhole=q.nextWhole,
        nextFraction=q.nextFraction,
        progress=q.progress,
        quoteVersion=q.quoteVersion,
        invQuote={
            unlockedStacks=q.unlockedStacks or 0,
            lockedStacks=q.lockedStacks or 0,
            lockedEquipped=q.lockedEquipped or 0,
        },
        spendable=type(q.nextWhole)=="number" and rebirth.count<MAX,
    })
end
local applyServerSnapshot
local function commitRebirth(offer)
    if not rebirth.active or not offer or not offer.eligible or not offer.spendable then return nil end
    if type(offer.quoteVersion)~="number" then return nil end
    local okCall,res=pcall(function()
        return NetRF.RebirthCommit:InvokeServer({
            quoteVersion=offer.quoteVersion,
            requestId=newRequestId("rebirth"),
        })
    end)
    if not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" then
        local code=(type(res)=="table" and res.code) or "STALE_QUOTE"
        showNetError(code,type(res)=="table" and res.message or nil)
        return nil
    end
    local data=res.data
    q3CloseActiveOpen("interrupted")
    if data.snapshot and applyServerSnapshot then
        applyServerSnapshot(data.snapshot)
    else
        rebirth.count=data.rebirthCount or (rebirth.count+1)
        rebirth.fraction=data.fraction or 0
        setCaseBux(0)
        setWholeTix(data.tickets or 0)
    end
    creditEpoch+=1;credit.Visible=false
    sf:SetAttribute("RebirthCount",rebirth.count)
    sf:SetAttribute("RebirthAwardedWhole",data.awardedWhole or offer.earnedWhole)
    sf:SetAttribute("RebirthAwardExact",data.awardedExact or "")
    sf:SetAttribute("RebirthResetUnlocked",offer.invQuote and offer.invQuote.unlockedStacks or 0)
    sf:SetAttribute("RebirthKeptLocked",offer.invQuote and offer.invQuote.lockedStacks or 0)
    sf:SetAttribute("RebirthKeptLockedEquipped",offer.invQuote and offer.invQuote.lockedEquipped or 0)
    return offer
end"""
    src = replace_exact(src, old_rebirth, new_rebirth, "TicketDeckV4.RebirthRemote")

    # 22. Settings.set syncs to server via Remotes.SetSetting while keeping local UI preview.
    src = replace_exact(
        src,
        """    if next(updates) then
        sf:SetAttribute("SettingsLastChanged",key)
        settings.apply(updates)
    end
    return true,nil,updates""",
        """    if next(updates) then
        sf:SetAttribute("SettingsLastChanged",key)
        settings.apply(updates)
        if NetRE and NetRE.SetSetting then
            NetRE.SetSetting:FireServer({key=key,value=value})
        end
    end
    return true,nil,updates""",
        "TicketDeckV4.SettingsSyncRemote",
    )

    # 23. Wire StateSnapshot & StateDelta listeners at the bottom of TicketDeckV4.
    server_sync_block = """
-- RC2b: authoritative server snapshot & delta presenter binding.
local function syncBalanceMirror(v)
\tif type(v)~="number" then return end
\tbalance=v
\tsf:SetAttribute("Balance",v)
\ttween(vv,{Value=v},(instant or v>=1e12) and 0 or .16)
end

applyServerSnapshot=function(snap)
\tif type(snap)~="table" then return end
\tif type(snap.invVersion)=="number" then serverInvVersion=snap.invVersion end
\tif type(snap.quoteVersion)=="number" then serverQuoteVersion=snap.quoteVersion end
\tif type(snap.highestUnit)=="number" and snap.highestUnit>0 then
\t\tserverHighestUnit=snap.highestUnit
\t\thighestUnit=snap.highestUnit
\tend
\tif type(snap.lastReceipt)=="table" then serverLastReceipt=snap.lastReceipt end
\tif type(snap.equipped)=="table" then serverEquipped=snap.equipped end
\tif type(snap.rebirth)=="table" and type(snap.rebirth.count)=="number" then
\t\trebirth.count=snap.rebirth.count
\t\tsf:SetAttribute("RebirthCount",rebirth.count)
\tend
\tif type(snap.wallet)=="table" then
\t\tif type(snap.wallet.fraction)=="number" then rebirth.fraction=snap.wallet.fraction end
\t\tif type(snap.wallet.balance)=="number" then syncBalanceMirror(snap.wallet.balance) end
\t\tif type(snap.wallet.tickets)=="number" then setWholeTix(snap.wallet.tickets) end
\tend
\tif type(snap.upgrades)=="table" and upgrade.model then
\t\tfor k,v in pairs(snap.upgrades) do
\t\t\tif upgrade.model.levels[k]~=nil then upgrade.model.levels[k]=v end
\t\tend
\tend
\tif type(snap.q3)=="table" then
\t\tq3State.qualified=snap.q3.qualified==true
\t\tq3State.discoveryCount=tonumber(snap.q3.discoveryCount) or 0
\t\tq3State.rarityCount=tonumber(snap.q3.rarityCount) or 0
\t\tq3State.charges=tonumber(snap.q3.charges) or 0
\t\tq3RefreshHud()
\tend
\tif type(snap.inventory)=="table" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.replaceFromServer then
\t\t\tinvData:replaceFromServer(snap.inventory,serverInvVersion)
\t\tend
\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\tend
\tif type(snap.settings)=="table" and settings.model and settings.apply then
\t\tlocal changed={}
\t\tfor k,v in pairs(snap.settings) do
\t\t\tif settings.model:get(k)~=v then
\t\t\t\tlocal okSet,_,d=settings.model:set(k,v)
\t\t\t\tif okSet and type(d)=="table" then
\t\t\t\t\tfor dk,dv in pairs(d) do changed[dk]=dv end
\t\t\t\tend
\t\t\tend
\t\tend
\t\tif next(changed) then settings.apply(changed) end
\tend
\tsf:SetAttribute("ServerAuthorityActive",true)
\tif up and upgrade.active and up.Refresh then up.Refresh() end
\ttask.defer(layout)
end

applyServerDelta=function(delta)
\tif type(delta)~="table" then return end
\tif delta.error then
\t\tshowNetError(delta.error.code,delta.error.message)
\t\treturn
\tend
\tif type(delta.invVersion)=="number" then serverInvVersion=delta.invVersion end
\tif type(delta.quoteVersion)=="number" then serverQuoteVersion=delta.quoteVersion end
\tif type(delta.highestUnit)=="number" and delta.highestUnit>0 then
\t\tserverHighestUnit=delta.highestUnit
\t\thighestUnit=delta.highestUnit
\tend
\tif type(delta.lastReceipt)=="table" then serverLastReceipt=delta.lastReceipt end
\tif type(delta.equipped)=="table" then serverEquipped=delta.equipped end
\tif type(delta.fraction)=="number" then rebirth.fraction=delta.fraction end
\tif type(delta.balance)=="number" then
\t\tsyncBalanceMirror(delta.balance)
\t\tif type(delta.earned)=="number" and delta.earned>0 then
\t\t\tshowClickFeedback(delta.earned)
\t\tend
\tend
\tif type(delta.tickets)=="number" then setWholeTix(delta.tickets) end
\tif type(delta.kind)=="string" and type(delta.newLevel)=="number" and upgrade.model then
\t\tif upgrade.model.levels[delta.kind]~=nil then upgrade.model.levels[delta.kind]=delta.newLevel end
\t\tif up and upgrade.active and up.Refresh then up.Refresh() end
\tend
\tif type(delta.q3)=="table" then
\t\tq3State.qualified=delta.q3.qualified==true
\t\tq3State.discoveryCount=tonumber(delta.q3.discoveryCount) or q3State.discoveryCount
\t\tq3State.rarityCount=tonumber(delta.q3.rarityCount) or q3State.rarityCount
\t\tq3State.charges=tonumber(delta.q3.charges) or q3State.charges
\t\tq3RefreshHud()
\telseif type(delta.charges)=="number" then
\t\tq3State.charges=delta.charges
\t\tq3RefreshHud()
\tend
\tif type(delta.invRow)=="table" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerRow then
\t\t\tinvData:applyServerRow(delta.invRow)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\tend
\tif type(delta.stackId)=="number" and type(delta.locked)=="boolean" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerLock then
\t\t\tinvData:applyServerLock(delta.stackId,delta.locked)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\tend
\tif type(delta.stackId)=="number" and type(delta.soldQty)=="number" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerSell then
\t\t\tinvData:applyServerSell(delta.stackId,delta.soldQty)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\tend
\tif type(delta.settings)=="table" and settings.model and settings.apply then
\t\tlocal changed={}
\t\tfor k,v in pairs(delta.settings) do
\t\t\tif settings.model:get(k)~=v then
\t\t\t\tlocal okSet,_,d=settings.model:set(k,v)
\t\t\t\tif okSet and type(d)=="table" then
\t\t\t\t\tfor dk,dv in pairs(d) do changed[dk]=dv end
\t\t\t\tend
\t\t\tend
\t\tend
\t\tif next(changed) then settings.apply(changed) end
\tend
\tif type(delta.rebirth)=="table" and type(delta.rebirth.count)=="number" then
\t\trebirth.count=delta.rebirth.count
\t\tsf:SetAttribute("RebirthCount",rebirth.count)
\tend
\tif delta.inventory then
\t\tapplyServerSnapshot(delta)
\tend
end

NetRE.StateSnapshot.OnClientEvent:Connect(applyServerSnapshot)
NetRE.StateDelta.OnClientEvent:Connect(applyServerDelta)
"""
    src = src.rstrip() + "\n" + server_sync_block
    return src


def extract_sources(rbxlx_path, out_path):
    tree = ET.parse(rbxlx_path)
    root = tree.getroot()
    found = {}

    def walk(elem, prefix=""):
        cls = elem.attrib.get("class", "")
        props = elem.find("Properties")
        name = ""
        src = None
        if props is not None:
            for c in props:
                if c.attrib.get("name") == "Name":
                    name = c.text or ""
                elif c.attrib.get("name") == "Source":
                    src = c.text or ""
        cur = f"{prefix}/{name}" if name else prefix
        if cls in ("Script", "LocalScript", "ModuleScript") and src is not None:
            if cur.startswith("/ReplicatedStorage/Shared/") or \
               cur.startswith("/ServerScriptService/Config/") or \
               cur.startswith("/ServerScriptService/Services/"):
                found[cur.lstrip("/")] = src
        for c in elem.findall("Item"):
            walk(c, cur)

    for c in root.findall("Item"):
        walk(c, "")

    lines = [
        "-- Auto-generated from Studio Test Build/Case Clicker - Final.rbxlx",
        "-- Do not hand-edit. Regenerate via /private/tmp/cc-rc2b/build_rc2b.py",
        "return {",
    ]
    for path_key in sorted(found.keys()):
        src = found[path_key]
        # Choose a long-bracket delimiter not present in src.
        eq = "=" * 2
        while f"]{eq}]" in src or f"[{eq}[" in src:
            eq += "="
        lines.append(f"\t[\"{path_key}\"] = [{eq}[\n{src}\n]{eq}],")
    lines.append("}\n")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    return len(found)


def replace_cdata_source(xml_text, marker, patch_fn, label):
    pattern = re.compile(
        r'(<ProtectedString name="Source"><!\[CDATA\[)('
        + re.escape(marker)
        + r'.*?)(\]\]></ProtectedString>)',
        re.DOTALL,
    )
    matches = list(pattern.finditer(xml_text))
    assert len(matches) == 1, f"Expected 1 CDATA block for {label}, got {len(matches)}"
    m = matches[0]
    old_src = m.group(2)
    new_src = patch_fn(old_src)
    assert "]]>" not in new_src, f"CDATA terminator appeared in patched {label}"
    assert new_src != old_src, f"No change produced for {label}"
    return xml_text[: m.start(2)] + new_src + xml_text[m.end(2) :], new_src


def remove_module_item(xml_text, module_name):
    # Find the exact <string name="Name">module_name</string> inside a ModuleScript Item.
    name_tag = f'<string name="Name">{module_name}</string>'
    idx = xml_text.find(name_tag)
    assert idx != -1, f"Module not found in XML: {module_name}"
    assert xml_text.find(name_tag, idx + 1) == -1, f"Multiple matches for module: {module_name}"
    # Walk backward to its enclosing <Item class="ModuleScript"
    start = xml_text.rfind('<Item class="ModuleScript"', 0, idx)
    assert start != -1, f"Could not find opening <Item> for {module_name}"
    # Walk forward counting nested <Item / </Item>
    pos = start
    depth = 0
    end = -1
    while pos < len(xml_text):
        next_open = xml_text.find("<Item ", pos)
        next_close = xml_text.find("</Item>", pos)
        assert next_close != -1, f"Unclosed <Item> for {module_name}"
        if next_open != -1 and next_open < next_close:
            depth += 1
            pos = next_open + 6
        else:
            depth -= 1
            pos = next_close + 7
            if depth == 0:
                end = pos
                break
    assert end != -1, f"Could not match closing </Item> for {module_name}"
    # Also trim a single trailing newline if present for tidy XML.
    if end < len(xml_text) and xml_text[end : end + 1] == "\n":
        end += 1
    return xml_text[:start] + xml_text[end:]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--promote", action="store_true", help="Copy verified tmp build to canonical path")
    args = parser.parse_args()

    os.makedirs(TMP_DIR, exist_ok=True)
    actual_sha = sha256_file(BACKUP_PATH)
    assert actual_sha == BACKUP_SHA, f"Backup SHA mismatch: {actual_sha} != {BACKUP_SHA}"
    print(f"[OK] Backup SHA verified: {actual_sha}")

    with open(BACKUP_PATH, "r", encoding="utf-8") as f:
        xml_text = f.read()

    # 1. Patch server scripts (CDATA-only).
    xml_text, _ = replace_cdata_source(
        xml_text,
        "-- ServerScriptService/Services/Bootstrap.server.luau",
        patch_bootstrap,
        "ServerScriptService/Services/Bootstrap",
    )
    print("[PATCH] /ServerScriptService/Services/Bootstrap")

    xml_text, _ = replace_cdata_source(
        xml_text,
        "-- ServerScriptService/Services/EconomyService.luau",
        patch_economy,
        "ServerScriptService/Services/EconomyService",
    )
    print("[PATCH] /ServerScriptService/Services/EconomyService")

    xml_text, _ = replace_cdata_source(
        xml_text,
        "-- ServerScriptService/Services/PlayerDataService.luau",
        patch_player_data,
        "ServerScriptService/Services/PlayerDataService",
    )
    print("[PATCH] /ServerScriptService/Services/PlayerDataService")

    # 2. Patch TicketDeckV4 (CDATA-only).
    # Locate TicketDeckV4's exact ProtectedString Source by finding its Name tag first.
    td_name_idx = xml_text.find('<string name="Name">TicketDeckV4</string>')
    assert td_name_idx != -1, "TicketDeckV4 not found"
    src_open = '<ProtectedString name="Source"><![CDATA['
    src_close = ']]></ProtectedString>'
    s0 = xml_text.rfind(src_open, 0, td_name_idx)
    assert s0 != -1 and (td_name_idx - s0) < 2000000, "Could not locate TicketDeckV4 Source CDATA"
    # Actually in Roblox .rbxlx, Source may appear before or after Name inside Properties.
    prop_start = xml_text.rfind("<Properties>", 0, td_name_idx)
    prop_end = xml_text.find("</Properties>", td_name_idx)
    s0 = xml_text.find(src_open, prop_start, prop_end)
    assert s0 != -1, "TicketDeckV4 Source not inside its <Properties>"
    s1 = xml_text.find(src_close, s0 + len(src_open), prop_end)
    assert s1 != -1, "TicketDeckV4 Source CDATA closing tag missing"
    td_old = xml_text[s0 + len(src_open) : s1]
    td_new = patch_ticket_deck(td_old)
    assert "]]>" not in td_new, "CDATA terminator appeared in patched TicketDeckV4"
    xml_text = xml_text[: s0 + len(src_open)] + td_new + xml_text[s1:]
    with open(os.path.join(TMP_DIR, "TicketDeckV4.patched.luau"), "w", encoding="utf-8") as f:
        f.write(td_new)
    print(f"[PATCH] /StarterPlayer/StarterPlayerScripts/TicketDeckV4 ({len(td_old)} -> {len(td_new)} bytes)")

    # 3. Remove the 9 replicated odds/pool child ModuleScripts.
    for mod_name in sorted(REMOVED_CLIENT_MODULES):
        xml_text = remove_module_item(xml_text, mod_name)
        print(f"[REMOVE] /StarterPlayer/StarterPlayerScripts/TicketDeckV4/{mod_name}")

    # Write tmp output and validate XML parse.
    with open(TMP_OUT, "w", encoding="utf-8") as f:
        f.write(xml_text)
    ET.parse(TMP_OUT)
    tmp_sha = sha256_file(TMP_OUT)
    print(f"[OK] Wrote tmp build: {TMP_OUT}")
    print(f"[OK] Tmp SHA: {tmp_sha}")

    if args.promote:
        import shutil
        shutil.copy2(TMP_OUT, CANONICAL_PATH)
        canon_sha = sha256_file(CANONICAL_PATH)
        assert canon_sha == tmp_sha
        n_ext = extract_sources(CANONICAL_PATH, EXTRACTED_OUT)
        print(f"[OK] Promoted to canonical: {CANONICAL_PATH} ({canon_sha})")
        print(f"[OK] Extracted {n_ext} scripts to {EXTRACTED_OUT}")


if __name__ == "__main__":
    main()
