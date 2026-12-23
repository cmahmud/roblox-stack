"""Composable v2.3 changes for daily rewards only. No writes on import.
apply_daily(path, source) returns a transformed script for paths in DAILY_PATHS.
A caller may apply other nonoverlapping transforms to the same module."""
from pathlib import Path
HERE=Path(__file__).resolve().parent
PROTO="ReplicatedStorage/Shared/Protocol"
PDS="ServerScriptService/Services/PlayerDataService"
ROUTER="ServerScriptService/Services/NetRouter"
UI="StarterPlayer/StarterPlayerScripts/TicketDeckV4"
DAILY_PATHS=(PROTO,PDS,ROUTER,UI)

def once(s,a,b):
    n=s.count(a)
    if n!=1: raise ValueError(f"Daily anchor {a[:75]!r} matched {n}, expected 1")
    return s.replace(a,b,1)

def before(s,a,b):
    return once(s,a,b+a)

def apply_daily(path,s):
    if path==PROTO:
        s=before(s,'Protocol.RemoteFunctions =', '''-- v2.3: proposed Case-Bux amounts. This is the sole payout configuration.
Protocol.DailyCaseBux = table.freeze({2500, 3500, 5000, 6500, 8500, 12500, 50000})

-- Pure calendar projection shared by the HUD and the authoritative claim transaction.
-- Client projection is display-only. Claims never accept a date, streak or reward from a client.
function Protocol.dailyView(lastDay, streak, serverUnix)
	local day = math.floor(serverUnix / 86400)
	local claimable = day > lastDay
	local current = (lastDay < day - 1) and 0 or streak
	local step = ((claimable and current or math.max(0, current-1)) % #Protocol.DailyCaseBux) + 1
	return day, claimable, current, step, Protocol.DailyCaseBux[step]
end

''')
        s=before(s,'\tOK = "OK",','\tDAILY_CLAIMED = "DAILY_CLAIMED",\n')
        return before(s,'\t"RebirthQuote",','\t"ClaimDaily",\n')
    if path==PDS:
        s=before(s,'\t-- customTag (optional additive RC5 field; absent loads cleanly)', '''	-- Additive profile data: old records have no claim ledger and start unclaimed.
	-- Malformed new records fail closed rather than silently resetting the payout guard.
	if record.daily ~= nil then
		local d = record.daily
		if type(d) ~= "table" or type(d.lastDay) ~= "number" or d.lastDay % 1 ~= 0
			or d.lastDay < -1 or d.lastDay > 100000000
			or not isNonNegInt(d.streak) or d.streak > d.lastDay + 1
			or ((d.lastDay == -1) ~= (d.streak == 0)) then
			return false, "daily_ledger"
		end
	end

''')
        s=before(s,'\t\tcustomTagDisplay = "",','\t\tdaily = { lastDay = -1, streak = 0 },\n')
        s=before(s,'\tif type(record.customTag) == "table" then','\tif record.daily then profile.daily = { lastDay = record.daily.lastDay, streak = record.daily.streak } end\n')
        s=before(s,'\t\tprocessedRequestIds = reqLog,','\t\tdaily = { lastDay = profile.daily.lastDay, streak = profile.daily.streak },\n')
        s=before(s,'\t\tprocessedRequestIds = processedIds,','\t\tdaily = self:dailySnapshot(profile),\n')
        return before(s,'function PlayerDataService:touchQuoteVersion(profile)', '''function PlayerDataService:dailySnapshot(profile)
	return { lastDay = profile.daily.lastDay, streak = profile.daily.streak, serverUnix = self._clock() }
end

function PlayerDataService:claimDaily(profile)
	local P = self._Protocol
	local now = self._clock() -- production defaults to server os.time
	local d = profile.daily
	local day, available, current, _, amount = P.dailyView(d.lastDay, d.streak, now)
	if not available then return P.err(P.Codes.DAILY_CLAIMED, "Already collected for this UTC day.") end
	if profile.wallet.balance > P.MAX_SAFE - amount then return P.err(P.Codes.CAPACITY_EXCEEDED, "Make room in your Case-Bux balance first.") end
	-- No yielding or external calls between validation, ledger update, and wallet credit.
	d.lastDay, d.streak = day, current + 1
	profile.wallet.balance += amount
	profile.stateRev = (profile.stateRev or 0) + 1
	self:touchQuoteVersion(profile)
	local delta = { balance = profile.wallet.balance, quoteVersion = profile.quoteVersion,
		stateRev = profile.stateRev, daily = { lastDay = day, streak = d.streak, serverUnix = now, paid = amount } }
	return P.ok(nil, delta)
end

''')
    if path==ROUTER:
        return before(s,'\telseif endpoint == "RebirthQuote" then', '''	elseif endpoint == "ClaimDaily" then
		if type(payload) ~= "table" or not hasOnlyKeys(payload, { requestId = true })
			or not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then
			return P.err(C.INVALID_PAYLOAD)
		end
		return withSingleFlight(self, profile, payload.requestId, function()
			return self._PlayerDataService:claimDaily(profile)
		end)

''')
    if path==UI:
        s=before(s,'\tlocal browsingCatalogue=inventorySurface.catalogueActive==true','\tif settings.dailyLayout then settings.dailyLayout(w,h,modal~=nil or inventorySurface.catalogueActive==true) end\n')
        s=before(s,'\tif type(snap.customTag)=="table" then','\tif type(snap.daily)=="table" then settings.dailyState(snap.daily) end\n')
        s=before(s,'\tif type(msg.customTag)=="table" then','\tif type(msg.daily)=="table" then settings.dailyState(msg.daily) end\n')
        return before(s,'-- RC2b v1.7.4: events-only authoritative server stream & ack presenter.',(HERE/"daily_view.luau").read_text()+"\n")
    return s

