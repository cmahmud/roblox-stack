-- Case Clicker · disposable local Studio economy. No persistence, network HTTP, real items or purchases.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() or game.PlaceId ~= 0 then
	return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
if ReplicatedStorage:FindFirstChild("CCNet") then
	warn("Case Clicker local server needs exclusive ownership of CCNet; duplicate disabled.")
	return
end

local NET = Instance.new("Folder")
NET.Name = "CCNet"
NET:SetAttribute("MockEconomy", true)
local REQUEST = Instance.new("RemoteFunction")
REQUEST.Name = "Request"
REQUEST.Parent = NET
local UPDATE = Instance.new("RemoteEvent")
UPDATE.Name = "Update"
UPDATE.Parent = NET

local tiers = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Ultimate" }
local cost = { 25, 120, 275, 600, 1000, 1600, 2300 }
local catalog = {
	{ "Harbor Cap", 1, 80 },
	{ "Circuit Visor", 2, 120 },
	{ "Sun Dial", 3, 190 },
	{ "Jetstream Wings", 4, 360 },
	{ "Gilded Horns", 5, 620 },
	{ "Tyrian Halo", 6, 900 },
	{ "Solar Crown", 7, 1450 },
	{ "Dockside Beanie", 1, 35 },
	{ "Bayside Shades", 1, 55 },
	{ "Kite Tail", 2, 105 },
	{ "Coral Headphones", 3, 220 },
	{ "Cloud Race Scarf", 2, 310 },
}
local pools = {
	{ 1, 8, 9 },
	{ 2, 10, 12, 1 },
	{ 3, 11, 2 },
	{ 4, 11, 3 },
	{ 5, 4, 11 },
	{ 6, 5, 4 },
	{ 7, 6, 5 },
}
local casesByName = {}
local publicCases = {}
for index, name in ipairs(tiers) do
	casesByName[name] = index
	local outcomes = {}
	for _, definition in ipairs(pools[index]) do
		local d = catalog[definition]
		table.insert(outcomes, {
			defId = string.format("D%02d", definition),
			name = d[1],
			tier = tiers[d[2]],
			rap = d[3],
			weight = 1,
		})
	end
	table.insert(publicCases, {
		id = name,
		name = name,
		tier = name,
		price = cost[index],
		cost = cost[index],
		outcomes = outcomes,
		totalWeight = #outcomes,
		scripted = true,
	})
end

local profiles = {}
local offers = {}
local listings = {}
local serials = {}
local revision = 0
local entity = 0
local serverNonce = HttpService:GenerateGUID(false) -- local ID generation; no HTTP request
local MAX_MOVE = 10000000
local MAX_SAFE = 9007199254740991
local MIN_TRADE_RAP = 250 -- local QA fixture, not progression approval
local REBIRTH_THRESHOLD = 3000 -- local QA fixture, not a historical or production number
local MAX_COMMANDS = 4096 -- refuse safely when this disposable session ledger is exhausted
local OFFER_LIFE = 90
local QUOTE_LIFE = 18

local function nextId(prefix)
	entity = entity + 1
	return prefix .. tostring(entity)
end

local function finiteInt(value, low, high)
	return type(value) == "number" and value >= low and value <= high and math.floor(value) == value
end

local function textKey(value)
	return type(value) == "string" and #value > 0 and #value <= 80 and string.match(value, "^[%w_:#%-]+$") ~= nil
end

local function publicCopy(copy)
	return {
		serial = copy.serial,
		defId = string.format("D%02d", copy.definition),
		name = copy.name,
		tier = copy.tier,
		locked = copy.locked,
		equipped = copy.equipped,
		worn = copy.equipped,
		rap = copy.rap,
		reserved = copy.hold ~= nil,
	}
end

local function grant(p, definition)
	local d = catalog[definition]
	serials[definition] = (serials[definition] or 0) + 1
	local serial = string.format("D%02d#%02d", definition, serials[definition])
	local copy = {
		serial = serial,
		definition = definition,
		name = d[1],
		tier = tiers[d[2]],
		rap = d[3],
		locked = false,
		equipped = false,
		owner = p.userId,
		version = 0,
		hold = nil,
	}
	p.inventory[serial] = copy
	return copy
end

local function owned(p, serial)
	local copy = textKey(serial) and p.inventory[serial] or nil
	if copy and copy.owner == p.userId then
		return copy
	end
	return nil
end

local function liquid(p, serial)
	local copy = owned(p, serial)
	if not copy then
		return nil, "This copy is not in your inventory."
	elseif copy.hold then
		return nil, "This copy is reserved."
	elseif copy.locked then
		return nil, "Unlock this copy first."
	elseif copy.equipped then
		return nil, "Unequip this copy first."
	end
	return copy
end

local function touch(copy)
	copy.version = copy.version + 1
end

local function totalRap(p)
	local total = 0
	for _, copy in pairs(p.inventory) do
		total = total + copy.rap
	end
	return total
end

local function rebirth(p)
	local sacrifice, copies = p.bux, 0
	local pending = false
	for _, copy in pairs(p.inventory) do
		if not copy.locked then
			sacrifice = sacrifice + copy.rap
			copies = copies + 1
		end
		if copy.hold then
			pending = true
		end
	end
	return {
		threshold = REBIRTH_THRESHOLD,
		sacrifice = sacrifice,
		award = math.floor(sacrifice / 1000),
		itemsLost = copies,
		eligible = not pending and sacrifice >= REBIRTH_THRESHOLD,
		blockReason = pending and "Cancel listings and trades first." or nil,
	}
end

local function upgradeCosts(p)
	return { click = 50 + (p.power - 10) * 10, multi = p.multi + 1 }
end

local function journal(player)
	local byId, out = {}, {}
	local raw = player:GetAttribute("CCJournal")
	if type(raw) == "string" and #raw <= 4096 then
		-- JSON conversion only; HttpService makes no network request.
		local ok, records = pcall(HttpService.JSONDecode, HttpService, raw)
		if ok and type(records) == "table" then
			for _, record in ipairs(records) do
				if
					type(record) == "table"
					and textKey(record.id)
					and type(record.name) == "string"
					and #record.name > 0
					and #record.name <= 100
				then
					byId[record.id] = record.name
				end
			end
		end
	end
	for name, value in pairs(player:GetAttributes()) do
		local id = string.match(name, "^CC_Journal_(.+)$")
		if id and not byId[id] and (value == true or type(value) == "string") then
			byId[id] = type(value) == "string" and value or id
		end
	end
	for id, name in pairs(byId) do
		table.insert(out, { id = id, name = name })
	end
	table.sort(out, function(a, b)
		return a.id < b.id
	end)
	return out
end

local function listingView(l)
	return {
		id = l.id,
		listingId = l.id,
		sellerUserId = l.ownerId,
		sellerName = l.sellerName,
		serial = l.copy.serial,
		name = l.copy.name,
		tier = l.copy.tier,
		rap = l.copy.rap,
		price = l.price,
		fee = l.fee,
		sellerReceives = l.price - l.fee,
	}
end

local function offerView(o, userId)
	return {
		id = o.id,
		offerId = o.id,
		fromUserId = o.fromId,
		fromName = o.fromName,
		toUserId = o.toId,
		toName = o.toName,
		targetUserId = o.toId,
		serial = o.copy.serial,
		name = o.copy.name,
		rap = o.copy.rap,
		counterSerial = o.counter and o.counter.serial or nil,
		counterName = o.counter and o.counter.name or nil,
		counterRap = o.counter and o.counter.rap or nil,
		status = o.counter and "countered" or "offered",
		canAccept = (o.counter and userId == o.fromId) or (not o.counter and userId == o.toId),
		requiresSerial = not o.counter and userId == o.toId,
		expiresAt = o.expiresAt,
	}
end

local function state(p)
	local inventory, players, visibleOffers, visibleListings = {}, {}, {}, {}
	for _, copy in pairs(p.inventory) do
		table.insert(inventory, publicCopy(copy))
	end
	for userId, profile in pairs(profiles) do
		table.insert(players, { userId = userId, name = profile.name })
	end
	for _, offer in pairs(offers) do
		if offer.fromId == p.userId or offer.toId == p.userId then
			table.insert(visibleOffers, offerView(offer, p.userId))
		end
	end
	for _, listing in pairs(listings) do
		table.insert(visibleListings, listingView(listing))
	end
	table.sort(inventory, function(a, b)
		return a.serial < b.serial
	end)
	table.sort(players, function(a, b)
		return a.userId < b.userId
	end)
	table.sort(visibleOffers, function(a, b)
		return a.offerId < b.offerId
	end)
	table.sort(visibleListings, function(a, b)
		return a.listingId < b.listingId
	end)
	return {
		mock = true,
		revision = revision,
		selfUserId = p.userId,
		bux = p.bux,
		tix = p.tix,
		power = p.power,
		multi = p.multi,
		rebirths = p.rebirths,
		inventory = inventory,
		players = players,
		offers = visibleOffers,
		listings = visibleListings,
		cases = publicCases,
		upgradeCosts = upgradeCosts(p),
		rebirth = rebirth(p),
		journal = journal(p.player),
	}
end

local function push(p)
	if p.player.Parent == Players then
		UPDATE:FireClient(p.player, state(p))
	end
end

local function publish(p, global)
	revision = revision + 1
	if global then
		for _, member in pairs(profiles) do
			push(member)
		end
	elseif p then
		push(p)
	end
end

local function releaseOffer(o)
	if o.copy.hold == o.id then
		o.copy.hold = nil
		touch(o.copy)
	end
	if o.counter and o.counter.hold == o.id then
		o.counter.hold = nil
		touch(o.counter)
	end
	offers[o.id] = nil
end

local function releaseListing(l)
	if l.copy.hold == l.id then
		l.copy.hold = nil
		touch(l.copy)
	end
	listings[l.id] = nil
end

local function record(p, action, data, fields, operation)
	if not textKey(data.id) then
		return nil, "Missing or invalid request ID."
	end
	-- Caller-controlled fields are exact bounded scalars before serialization.
	local parts = { action }
	for _, field in ipairs(fields) do
		local scalar = data[field]
		if scalar == nil and field == "sacrifice" then
			table.insert(parts, "none")
		elseif type(scalar) == "boolean" or finiteInt(scalar, 0, MAX_SAFE) or textKey(scalar) then
			table.insert(parts, scalar)
		else
			return nil, "Invalid " .. field .. "."
		end
	end
	local signature = HttpService:JSONEncode(parts)
	local prior = p.history[data.id]
	if prior then
		if prior.signature ~= signature then
			return nil, "That ID was already used for a different operation."
		end
		return prior.result, nil, false, true
	end
	if p.commands >= MAX_COMMANDS then
		return nil, "This local test session reached its command history limit. Restart Play."
	end
	local result, err, global = operation()
	if result then
		p.history[data.id] = { signature = signature, result = result }
		p.commands = p.commands + 1
	end
	return result, err, global
end

local function transferable(copy, owner, hold, version)
	return copy
		and copy.owner == owner.userId
		and owner.inventory[copy.serial] == copy
		and copy.hold == hold
		and not copy.locked
		and not copy.equipped
		and copy.version == version
end

local function move(copy, from, to)
	from.inventory[copy.serial] = nil
	copy.owner = to.userId
	copy.hold = nil
	touch(copy)
	to.inventory[copy.serial] = copy
end

local function dispatch(p, action, data)
	if action == "state" then
		return {}, nil, false, true
	elseif action == "click" then
		local now = time()
		if now - p.lastClick < 0.10 then
			return nil, "That click is too soon."
		end
		if p.bux > MAX_SAFE - p.power then
			return nil, "This local wallet cannot represent a larger amount."
		end
		p.lastClick = now
		p.bux = p.bux + p.power
		return { amount = p.power }
	elseif action == "open" then
		local index = type(data.case) == "string" and casesByName[data.case] or nil
		if not index or not finiteInt(data.quantity, 1, 32) then
			return nil, "Choose an available case and valid quantity."
		end
		return record(p, action, data, { "case", "quantity" }, function()
			local quantity = data.quantity
			if quantity > p.multi then
				return nil, "Unlock this multi-open quantity first."
			end
			local debit = cost[index] * quantity
			if debit > p.bux then
				return nil, "Not enough Case-Bux."
			end
			local winners, pool = {}, pools[index]
			local count = p.opens[index] or 0
			p.bux = p.bux - debit
			for offset = 1, quantity do
				local copy = grant(p, pool[(count + offset - 1) % #pool + 1])
				table.insert(winners, publicCopy(copy))
			end
			p.opens[index] = count + quantity
			return {
				receiptId = data.id,
				case = data.case,
				cost = debit,
				winners = winners,
				items = winners,
				winner = winners[1],
				scripted = true,
			}
		end)
	elseif action == "quote" then
		local copy, err = liquid(p, data.serial)
		if not copy then
			return nil, err
		end
		p.quote = {
			token = serverNonce .. ":" .. nextId("Q"),
			serial = copy.serial,
			amount = copy.rap,
			version = copy.version,
			expiresAt = time() + QUOTE_LIFE,
		}
		return {
			token = p.quote.token,
			serial = copy.serial,
			name = copy.name,
			amount = copy.rap,
			fee = 0,
			expiresAt = p.quote.expiresAt,
		},
			nil,
			false,
			true
	elseif action == "cancel_quote" then
		if p.quote and data.token == p.quote.token then
			p.quote = nil
		end
		return {}, nil, false, true
	elseif action == "sell" then
		return record(p, action, data, { "serial", "token" }, function()
			local copy, err = liquid(p, data.serial)
			if not copy then
				return nil, err
			end
			local quote = p.quote
			if
				not quote
				or quote.token ~= data.token
				or quote.serial ~= copy.serial
				or time() >= quote.expiresAt
				or copy.version ~= quote.version
				or copy.rap ~= quote.amount
			then
				return nil, "Quicksell confirmation expired or this copy changed. Request a new quote."
			end
			if p.bux > MAX_SAFE - quote.amount then
				return nil, "This local wallet cannot represent a larger amount."
			end
			p.inventory[copy.serial] = nil
			p.quote = nil
			p.bux = p.bux + quote.amount
			return { receiptId = data.id, serial = copy.serial, amount = quote.amount, fee = 0 }
		end)
	elseif action == "lock" or action == "equip" then
		local copy = owned(p, data.serial)
		if not copy then
			return nil, "This copy is not in your inventory."
		elseif copy.hold then
			return nil, "This copy is reserved."
		elseif data.on ~= nil and type(data.on) ~= "boolean" then
			return nil, "Invalid selection."
		end
		local flag = action == "lock" and "locked" or "equipped"
		local value = data.on
		if value == nil then
			value = not copy[flag]
		end
		if value == copy[flag] then
			return publicCopy(copy), nil, false, true
		end
		copy[flag] = value
		touch(copy)
		return publicCopy(copy)
	elseif action == "upgrade" then
		local prices = upgradeCosts(p)
		if data.kind == "click" then
			if p.bux < prices.click then
				return nil, "Not enough Case-Bux for that upgrade."
			end
			p.bux = p.bux - prices.click
			p.power = p.power + 5
			return { power = p.power, cost = prices.click, currency = "Case-Bux" }
		elseif data.kind == "multi" then
			if p.tix < prices.multi then
				return nil, "Not enough Tix for that upgrade."
			end
			if p.multi >= 32 then
				return nil, "The local mock supports batches up to 32."
			end
			p.tix = p.tix - prices.multi
			p.multi = p.multi + 1
			return { multi = p.multi, cost = prices.multi, currency = "Tix" }
		end
		return nil, "Unknown upgrade."
	elseif action == "rebirth" then
		if data.confirm ~= true then
			return nil, "Confirm rebirth explicitly."
		end
		if not finiteInt(data.sacrifice, 0, MAX_SAFE) or not finiteInt(data.previewRevision, 0, MAX_SAFE) then
			return nil, "Review the current rebirth preview before confirming."
		end
		return record(p, action, data, { "confirm", "sacrifice", "previewRevision" }, function()
			if data.previewRevision ~= revision then
				return nil, "Inventory or wallet changed. Review the new rebirth preview."
			end
			local plan = rebirth(p)
			if not plan.eligible then
				return nil, plan.blockReason or "Not enough unlocked value for this mock rebirth."
			end
			if data.sacrifice ~= nil and data.sacrifice ~= plan.sacrifice then
				return nil, "Sacrifice changed. Review the new preview."
			end
			if p.tix > MAX_SAFE - plan.award then
				return nil, "This local wallet cannot represent a larger amount."
			end
			local retained = {}
			for serial, copy in pairs(p.inventory) do
				if copy.locked then
					retained[serial] = copy
				end
			end
			p.inventory = retained
			p.bux = 0
			p.power = 10
			p.quote = nil
			p.tix = p.tix + plan.award
			p.rebirths = p.rebirths + 1
			return { receiptId = data.id, tixAwarded = plan.award, sacrifice = plan.sacrifice, rebirths = p.rebirths }
		end)
	elseif action == "trade_offer" then
		local target = finiteInt(data.targetUserId, -MAX_SAFE, MAX_SAFE) and profiles[data.targetUserId] or nil
		if not target or target == p then
			return nil, "Choose another player in this local server."
		end
		if totalRap(p) < MIN_TRADE_RAP or totalRap(target) < MIN_TRADE_RAP then
			return nil, "Both players need the local mock trade minimum RAP."
		end
		local copy, err = liquid(p, data.serial)
		if not copy then
			return nil, err
		end
		local id = nextId("T")
		copy.hold = id
		touch(copy)
		local offer = {
			id = id,
			fromId = p.userId,
			fromName = p.name,
			toId = target.userId,
			toName = target.name,
			copy = copy,
			version = copy.version,
			expiresAt = time() + OFFER_LIFE,
		}
		offers[id] = offer
		return offerView(offer, p.userId), nil, true
	elseif action == "trade_accept" or action == "trade_cancel" then
		local o = textKey(data.offerId) and offers[data.offerId] or nil
		if not o or (o.fromId ~= p.userId and o.toId ~= p.userId) then
			return nil, "No active offer for you by that ID."
		end
		if action == "trade_cancel" then
			releaseOffer(o)
			return { offerId = o.id, status = "cancelled" }, nil, true
		end
		if time() >= o.expiresAt then
			return nil, "Trade offer expired."
		end
		local from, to = profiles[o.fromId], profiles[o.toId]
		if
			not from
			or not to
			or totalRap(from) < MIN_TRADE_RAP
			or totalRap(to) < MIN_TRADE_RAP
			or not transferable(o.copy, from, o.id, o.version)
		then
			return nil, "Trade terms are no longer valid. Cancel and try again."
		end
		if not o.counter and p == to then
			local copy, err = liquid(to, data.serial)
			if not copy then
				return nil, data.serial and err or "Select your own copy to counter. No gifting."
			end
			copy.hold = o.id
			touch(copy)
			o.counter, o.counterVersion = copy, copy.version
			return offerView(o, p.userId), nil, true
		end
		if not o.counter or p ~= from or data.serial ~= nil then
			return nil, "Wait for the other player to accept the exact exchange."
		end
		if
			not transferable(o.counter, to, o.id, o.counterVersion)
			or from.inventory[o.counter.serial]
			or to.inventory[o.copy.serial]
		then
			return nil, "Trade ownership changed. Cancel this offer."
		end
		-- No yielding functions below: both moves are one local server transition.
		move(o.copy, from, to)
		move(o.counter, to, from)
		offers[o.id] = nil
		return { offerId = o.id, status = "completed" }, nil, true
	elseif action == "list" then
		if not finiteInt(data.price, 1, MAX_MOVE) then
			return nil, "Enter a positive whole-number Case-Bux price."
		end
		local copy, err = liquid(p, data.serial)
		if not copy then
			return nil, err
		end
		local id = nextId("L")
		copy.hold = id
		touch(copy)
		local listing = {
			id = id,
			ownerId = p.userId,
			sellerName = p.name,
			copy = copy,
			version = copy.version,
			price = data.price,
			fee = math.floor(data.price / 100), -- integer rounding down, seller pays in local demo
		}
		listings[id] = listing
		return listingView(listing), nil, true
	elseif action == "buy" or action == "unlist" then
		return record(p, action, data, { "listingId" }, function()
			local l = listings[data.listingId]
			if not l then
				return nil, "This listing is no longer available."
			end
			local seller = profiles[l.ownerId]
			if not seller or not transferable(l.copy, seller, l.id, l.version) then
				return nil, "Listing ownership changed."
			end
			if action == "unlist" then
				if seller ~= p then
					return nil, "Only the seller can remove this listing."
				end
				releaseListing(l)
				return { receiptId = data.id, listingId = l.id, status = "removed" }, nil, true
			end
			local payout = l.price - l.fee
			if seller == p or p.inventory[l.copy.serial] then
				return nil, "You cannot buy your own listing."
			elseif p.bux < l.price then
				return nil, "Not enough Case-Bux for this listing."
			elseif seller.bux > MAX_SAFE - payout then
				return nil, "The seller's local wallet cannot accept this amount."
			end
			p.bux = p.bux - l.price
			seller.bux = seller.bux + payout
			move(l.copy, seller, p)
			listings[l.id] = nil
			return { receiptId = data.id, listingId = l.id, item = publicCopy(l.copy), amount = l.price, fee = l.fee },
				nil,
				true
		end)
	end
	return nil, "Unknown local demo action."
end

local fields = {
	state = {},
	click = {},
	open = { case = true, id = true, quantity = true },
	quote = { serial = true },
	cancel_quote = { token = true },
	sell = { serial = true, id = true, token = true },
	lock = { serial = true, on = true },
	equip = { serial = true, on = true },
	upgrade = { kind = true },
	rebirth = { confirm = true, id = true, sacrifice = true, previewRevision = true },
	trade_offer = { targetUserId = true, serial = true },
	trade_accept = { offerId = true, serial = true },
	trade_cancel = { offerId = true },
	list = { serial = true, price = true },
	buy = { listingId = true, id = true },
	unlist = { listingId = true, id = true },
}

local function joined(player)
	if profiles[player.UserId] then
		return
	end
	local p = {
		player = player,
		userId = player.UserId,
		name = player.DisplayName,
		bux = 1000,
		tix = 7,
		power = 10,
		multi = 1,
		rebirths = 0,
		inventory = {},
		opens = {},
		history = {},
		commands = 0,
		lastClick = -1,
	}
	profiles[p.userId] = p
	for definition = 1, #catalog do
		local copy = grant(p, definition)
		copy.locked = definition == 1
	end
	p.attributeListener = player.AttributeChanged:Connect(function(key)
		if profiles[p.userId] == p and (key == "CCJournal" or string.sub(key, 1, 11) == "CC_Journal_") then
			publish(p, false)
		end
	end)
	publish(nil, true)
end

local function leaving(player)
	local p = profiles[player.UserId]
	if not p then
		return
	end
	p.attributeListener:Disconnect()
	for _, offer in pairs(offers) do
		if offer.fromId == p.userId or offer.toId == p.userId then
			releaseOffer(offer)
		end
	end
	for _, listing in pairs(listings) do
		if listing.ownerId == p.userId then
			releaseListing(listing)
		end
	end
	profiles[p.userId] = nil
	publish(nil, true)
end

REQUEST.OnServerInvoke = function(player, action, data)
	local p = profiles[player.UserId]
	if not p or p.player ~= player then
		return { ok = false, error = "Local profile is not ready." }
	end
	local allowed = type(action) == "string" and fields[action] or nil
	if not allowed or (data ~= nil and type(data) ~= "table") then
		return { ok = false, error = "Invalid local demo request.", state = state(p) }
	end
	data = data or {}
	for key in pairs(data) do
		if not allowed[key] then
			return { ok = false, error = "Unexpected request field.", state = state(p) }
		end
	end
	local result, err, global, alreadyPresented = dispatch(p, action, data)
	if not result then
		return { ok = false, error = err, state = state(p) }
	end
	if not alreadyPresented then
		publish(p, global)
	end
	return { ok = true, state = state(p), result = result }
end

Players.PlayerAdded:Connect(joined)
Players.PlayerRemoving:Connect(leaving)
NET.Parent = ReplicatedStorage
for _, player in ipairs(Players:GetPlayers()) do
	joined(player)
end

task.spawn(function()
	while NET.Parent == ReplicatedStorage do
		task.wait(2)
		local expired = false
		for _, offer in pairs(offers) do
			if time() >= offer.expiresAt then
				releaseOffer(offer)
				expired = true
			end
		end
		if expired then
			publish(nil, true)
		end
	end
end)
