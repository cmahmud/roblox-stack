-- Signal Pier: local, same-place travel + volatile Heritage Journal.
-- Intent: this code only runs in an unpublished Studio scratch place. It never accesses
-- teleport, persistence, commerce, inventory, receipt, trade, catalog, or reward services.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() or game.PlaceId ~= 0 or game.GameId~=0 then return end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local area = Workspace:WaitForChild("CC Expansion", 20)
if not area then
	warn("CCTravel: CC Expansion is missing; no travel or journal enabled")
	return
end

local remote = ReplicatedStorage:FindFirstChild("CCTravel")
if remote and not remote:IsA("RemoteFunction") then
	warn("CCTravel: expected CCTravel to be a RemoteFunction")
	return
end
if not remote then
	remote = Instance.new("RemoteFunction")
	remote.Name = "CCTravel"
end

local V = Vector3.new
local Y = Vector3.yAxis
local PERIOD = 120
local SPECIAL_BLOCK = 8
local BERTH_RANGE = 14
local CLAIM_RANGE = 13
local GROUND_EPS = 0.45
local HOME_OFFSETS = {V(0,0,0), V(3.4,0,0), V(-3.4,0,0), V(0,0,3.4), V(0,0,-3.4), V(3.2,0,3.2), V(-3.2,0,-3.2)}
local OUT_OFFSETS = {V(0,0,0), V(2.9,0,0), V(-2.9,0,0), V(0,0,2.9), V(0,0,-2.9)}

local destinationList = {
	{id = "pier", name = "Signal Pier", marker = "PierArrival"},
	{id = "crossing", name = "Crossing Timbers", marker = "CrossingArrival", closed = "CCCloseCrossing"},
	{id = "parasol", name = "Parasol Court", marker = "ParasolArrival", closed = "CCCloseParasol"},
}
local entryList = {
	{id = "crossing_timbers", name = "Crossing Timbers", marker = "Discover_Crossing"},
	{id = "fountain_runabout", name = "Fountain Runabout", marker = "Discover_Fountain"},
	{id = "parasol_court", name = "Parasol Court", marker = "Discover_Parasol"},
}
local services = {
	regular = {name = "Greenfinch", berth = "RegularBerth", direction = V(-1,0,0), moor = 22},
	special = {name = "Visiting Mail Tender", berth = "SpecialBerth", direction = V(0,0,-1), moor = 13},
}
local destinations, entries = {}, {}
for _, destination in ipairs(destinationList) do destinations[destination.id] = destination end
for _, entry in ipairs(entryList) do entries[entry.id] = entry end

local function findMarker(name)
	local found = area:FindFirstChild(name, true)
	return found and found:IsA("BasePart") and found or nil
end

local function nowSeconds()
	-- Edit/Play-only QA hook. Server-controlled attribute; no client setter.
	local t = area:GetAttribute("CCTravelTestTime")
	if type(t) == "number" and t == t and t >= 0 and t < 4e9 then return t end
	return Workspace:GetServerTimeNow()
end

local function isOpen(id)
	local destination = destinations[id]
	if not destination then return false end
	if destination.closed and area:GetAttribute(destination.closed) == true then return false end
	if id == "pier" then return findMarker(destination.marker) ~= nil or findMarker("PierFallback") ~= nil end
	return findMarker(destination.marker) ~= nil
end

local function liveCharacter(player)
	local character = player.Character
	if not character or not character:IsDescendantOf(Workspace) then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then return end
	return character, root, humanoid
end

local function nearby(player, name, distance)
	local _, root = liveCharacter(player)
	local marker = findMarker(name)
	return root ~= nil and marker ~= nil and (root.Position - marker.Position).Magnitude <= distance
end

local function setOpenPanel(player, panel)
	player:SetAttribute("CCTravelPanel", panel)
	player:SetAttribute("CCTravelPanelRevision", (player:GetAttribute("CCTravelPanelRevision") or 0) + 1)
end

local sessions = {}
local function getSession(player)
	local current = sessions[player]
	if current then return current end
	current = {location = "pier", marks = {}, tickets = {}, busy = false, lastAt = -math.huge}
	sessions[player] = current
	player:SetAttribute("CCTravelLocation", "pier")
	player:SetAttribute("CCJournal", "[]")
	player:SetAttribute("CCJournalTitle", nil)
	player:SetAttribute("CCJournalCosmetic", nil)
	return current
end

local function journalRows(session)
	local rows = {}
	for _, entry in ipairs(entryList) do
		if session.marks[entry.id] then table.insert(rows, {id = entry.id, name = entry.name}) end
	end
	return rows
end

local function mirrorJournal(player, session)
	local rows = journalRows(session)
	player:SetAttribute("CCJournal", #rows == 0 and "[]" or HttpService:JSONEncode(rows))
	if #rows == #entryList then
		player:SetAttribute("CCJournalTitle", "Pier Historian")
		player:SetAttribute("CCJournalCosmetic", "Signal Chart Cover")
	end
end

-- Build 02: the Greenfinch is a single server-owned double-ended vessel.
-- EastSteps and TrestleSteps share one deck, one departure clock and four seats.
local line=assert(area:FindFirstChild("TidalLine"),"Install local wharves first")
local boat=assert(line:FindFirstChild("Greenfinch"))
local keel=assert(boat.PrimaryPart)
local places={}
for i=1,4 do places[i]=assert(boat:FindFirstChild("Seat"..i)) end
for _,p in ipairs(boat:GetDescendants()) do
 if p:IsA("BasePart") and p~=keel then
  p.Massless=true
  local weld=Instance.new("WeldConstraint")
  weld.Part0=keel;weld.Part1=p;weld.Parent=p
  p.Anchored=false
 end
end

local LOAD,SAIL=22,14
local LEG=LOAD+SAIL
local LOOP=2*LEG
local ports={pier="RegularBerth",crossing="CrossingBerth"}
local reserved={}
local function timetable(t)
 local leg=math.floor(t/LEG)
 local start=leg*LEG
 local from=leg%2==0 and "pier" or "crossing"
 local to=from=="pier" and "crossing" or "pier"
 return {leg=leg,source=from,target=to,start=start,depart=start+LOAD,arrival=start+LEG,
   open=t<start+LOAD,progress=math.clamp((t-start-LOAD)/SAIL,0,1)}
end

local function track(f)
 -- Clockwise north channel via two tangent straights and a half-circle.
 -- Reverse sailing follows the same rails; orientation never flips in port.
 local r=10.9
 local arc=math.pi*r
 local d=(18+arc+12)*f*f*(3-2*f)
 local x,z,angle
 if d<18 then x=83.2;z=-15-d;angle=0
 elseif d<18+arc then
  angle=(d-18)/r
  x=94.1-r*math.cos(angle);z=-33-r*math.sin(angle)
 else x=105;z=-33+(d-18-arc);angle=math.pi end
 return CFrame.new(x,0,z)*CFrame.Angles(0,-angle,0)
end
local function positionBoat(s)
 local target=track(s.source=="pier" and s.progress or 1-s.progress)
 if (keel.Position-target.Position).Magnitude>.0001 then keel.CFrame=target end
end
positionBoat(timetable(nowSeconds()))
local function nextPlace()
 for _,seat in ipairs(places) do
  if not reserved[seat] and not seat.Occupant and not seat:FindFirstChild("SeatWeld") then return seat end
 end
end

local function sailingOffer(player,session,t)
 local s=timetable(t)
 local from=(session.location=="crossing") and "crossing" or "pier"
 local dest=from=="pier" and "crossing" or "pier"
 local here=s.source==from
 local near=session.location==from and nearby(player,ports[from],10)
 local avail=here and s.open and isOpen(dest) and isOpen(from) and not session.ride and nextPlace()~=nil
 local phase=here and s.open and (avail and "boarding" or "full") or (s.open and "away" or "sailing")
 if not isOpen(dest) or not isOpen(from) then phase="closed" end
 local nextAt=here and (s.open and s.start or s.start+LOOP) or s.arrival
 local ticket
 if avail and near then
  local prior=session.tickets.regular
  if not prior or prior.leg~=s.leg then
   prior={leg=s.leg,ticket=HttpService:GenerateGUID(false)}
   session.tickets.regular=prior
  end
  ticket=prior.ticket
 else session.tickets.regular=nil end
 return {id="regular",name="Greenfinch",dest=dest,destination=destinations[dest].name,
  phase=phase,atBerth=near,available=avail,ticket=ticket,nextAt=nextAt,
  departureAt=nextAt+LOAD,closeAt=here and s.open and s.depart or nil,
  berthName=from=="pier" and "East promenade" or "West pier"}
end

local function specialSlot(block)
	local mixed = bit32.bxor(block, 0x9e3779b9)
	mixed = bit32.bxor(mixed, bit32.lshift(mixed, 13))
	mixed = bit32.bxor(mixed, bit32.rshift(mixed, 17))
	mixed = bit32.bxor(mixed, bit32.lshift(mixed, 5))
	-- Mix different bits so different slot choices don't themselves dictate the route.
	return block * SPECIAL_BLOCK + bit32.band(mixed, 7), (bit32.band(bit32.rshift(mixed, 15), 1) == 0 and "parasol" or "crossing")
end

local function vesselClock(service, t)
	local cycle = math.floor(t / PERIOD)
	local base = cycle * PERIOD
	local offset = t - base
	local block = math.floor(cycle / SPECIAL_BLOCK)
	local activeSlot, target = specialSlot(block)
	if cycle == activeSlot and isOpen(target) and area:GetAttribute("CCCloseSpecial") ~= true then
		if offset >= 15 and offset < 25 then
			return "approach", nil, base + 25, base + 55, (25 - offset) / 10, cycle
		end
		if offset >= 25 and offset < 55 then return "boarding", target, base + 25, base + 55, 0, cycle end
		if offset >= 55 and offset < 65 then return "departing", target, nil, base + 55, (offset - 55) / 10, cycle end
	end
	return "away", nil, nil, nil, 1, cycle
end

local function serviceView(player, session, id, t)
 if id=="regular" then return sailingOffer(player,session,t) end
	local config = services[id]
	local phase, dest, nextAt, departureAt, _, cycle = vesselClock(id, t)
	local atBerth = nearby(player, config.berth, BERTH_RANGE)
	local available = phase == "boarding" and dest ~= nil and isOpen(dest) and findMarker(config.berth) ~= nil
	local ticket
	if atBerth and available and session.location == "pier" and not session.ride then
		local key = id .. ":" .. tostring(cycle) .. ":" .. dest
		local offer = session.tickets[id]
		if not offer or offer.key ~= key then
			offer = {key = key, ticket = HttpService:GenerateGUID(false)}
			session.tickets[id] = offer
		end
		ticket = offer.ticket
	else
		session.tickets[id] = nil
	end
	return {
		id = id, name = config.name, phase = phase, atBerth = atBerth, available = available,
		dest = dest, destination = dest and destinations[dest].name or nil, ticket = ticket,
		nextAt = nextAt, departureAt = departureAt, closeAt = phase == "boarding" and departureAt or nil,
	}
end

local function claimVia(player, entry)
	if nearby(player, entry.marker, CLAIM_RANGE) then return "site" end
	if nearby(player, "Discover_Archive", CLAIM_RANGE) then return "archive" end
	return nil
end

local function snapshot(player, session, ok, err, action, changed)
	local t = nowSeconds()
	local options = {}
	for _, d in ipairs(destinationList) do
		local open = isOpen(d.id)
		table.insert(options, {id = d.id, name = d.name, open = open, goNow = open and d.id~="crossing" and not session.ride, free = true})
	end
	local journalOptions = {}
	for _, entry in ipairs(entryList) do
		local via = claimVia(player, entry)
		local discovered = session.marks[entry.id] == true
		table.insert(journalOptions, {id = entry.id, name = entry.name, discovered = discovered, claimable = not discovered and via ~= nil, via = via})
	end
	local journal = journalRows(session)
	return {
		ok = ok, error = err, changed = changed == true, action = action, serverNow = t,
		location = session.location, destinations = options,
  riding=session.ride and {dest=session.ride.target,destination=destinations[session.ride.target].name,departureAt=session.ride.depart,arrivalAt=session.ride.arrival} or nil,
		journal = journal, journalOptions = journalOptions, journalTotal = #entryList,
		title = #journal == #entryList and "Pier Historian" or nil,
		cosmetic = #journal == #entryList and "Signal Chart Cover" or nil,
		regular = serviceView(player, session, "regular", t), special = serviceView(player, session, "special", t),
	}
end


local function groundHit(location, params)
	local result = Workspace:Raycast(location + Y * 3, -Y * 12, params)
	if not result or result.Normal.Y < 0.82 or result.Material == Enum.Material.Water then return end
	local hit = result.Instance
	if hit:IsA("BasePart") and (not hit.CanCollide or not hit.Anchored) then return end
	if not hit:IsA("BasePart") and not hit:IsA("Terrain") then return end
	if math.abs(result.Position.Y - location.Y) > 8 then return end
	return result.Position.Y
end

local function landing(character, root, humanoid, anchor, offsets)
	if not anchor or anchor:GetAttribute("CCBlockLanding") == true then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	params.IgnoreWater = false
	params.RespectCanCollide = true

	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = {character}
	overlap.RespectCanCollide = true

	local leg = character:FindFirstChild("Left Leg")
	local r6Extra = humanoid.RigType == Enum.HumanoidRigType.R6 and ((leg and leg:IsA("BasePart")) and leg.Size.Y or 2) or 0
	local rootAboveFloor = math.clamp(root.Size.Y / 2 + humanoid.HipHeight + r6Extra, 2.2, 9)
	local bodyHeight = math.clamp(rootAboveFloor * 1.75, 4.7, 16)
	local bodyWidth = math.clamp(math.max(root.Size.X, root.Size.Z) + 0.65, 2.45, 6)
	local corners = {V(-0.75,0,-0.75),V(0.75,0,-0.75),V(-0.75,0,0.75),V(0.75,0,0.75)}
	local facing = V(anchor.CFrame.LookVector.X, 0, anchor.CFrame.LookVector.Z)
	if facing.Magnitude < 0.1 then facing = V(0,0,-1) end
	facing = facing.Unit
	for _, offset in ipairs(offsets) do
		local sample = anchor.Position + offset
		local floorY = groundHit(sample, params)
		if floorY then
			local footingOK = true
			for _, corner in ipairs(corners) do
				local otherY = groundHit(sample + corner, params)
				if not otherY or math.abs(otherY - floorY) > GROUND_EPS then footingOK = false break end
			end
			if footingOK then
				local floor = V(sample.X, floorY, sample.Z)
				local clear = true
				local box = CFrame.new(floor + Y * (bodyHeight / 2 + 0.18))
				for _, part in ipairs(Workspace:GetPartBoundsInBox(box, V(bodyWidth, bodyHeight, bodyWidth), overlap)) do
					if part.CanCollide then clear = false break end
				end
				-- Person-to-person overlap has separate checking because character collision can be disabled.
				if clear then
					for _, other in ipairs(Players:GetPlayers()) do
						local _, otherRoot = liveCharacter(other)
						if otherRoot and other.Character ~= character then
							local delta = otherRoot.Position - floor
							if delta.Y >= 0 and delta.Y < bodyHeight and V(delta.X,0,delta.Z).Magnitude < bodyWidth * 0.82 then clear = false break end
						end
					end
				end
				if clear then
					local position = floor + Y * (rootAboveFloor + 0.08)
					return CFrame.lookAt(position, position + facing)
				end
			end
		end
	end
end

local function locateSafe(character, root, humanoid, dest)
	local spec = destinations[dest]
	local point = findMarker(spec.marker)
	local pose = landing(character, root, humanoid, point, dest == "pier" and HOME_OFFSETS or OUT_OFFSETS)
	if pose or dest ~= "pier" then return pose end

	-- An alternative authored central landing, never the optional island spawn.
	local fallback = findMarker("PierFallback")
	if fallback and fallback ~= point then
		pose = landing(character, root, humanoid, fallback, HOME_OFFSETS)
		if pose then return pose end
	end
	local spawn = findMarker("SignalPierSpawn") or findMarker("PierSpawn")
	if spawn and (not point or (point.Position - spawn.Position).Magnitude <= 32) then
		return landing(character, root, humanoid, spawn, HOME_OFFSETS)
	end
	return nil
end

local function movePlayer(player, session, dest, revalidate)
	local character, root, humanoid = liveCharacter(player)
	if not character then return false, "Your character is not ready. Try again after respawning." end
	if humanoid.SeatPart or humanoid.Sit then
		humanoid.Sit = false
		for _ = 1, 4 do
			if not humanoid.SeatPart then break end
			RunService.Heartbeat:Wait()
		end
		if humanoid.SeatPart then return false, "Stand up first, then choose your route again." end
	end
	if player.Character ~= character or humanoid.Health <= 0 then return false, "Your character changed before departure." end
	if revalidate and not revalidate() then return false, "That boarding offer expired or changed. Check the destination again." end
	if dest ~= "pier" and not isOpen(dest) then return false, "That destination is closed. You have not moved." end
	local pose = locateSafe(character, root, humanoid, dest)
	if not pose then
		if dest == "pier" then return false, "The home landing is temporarily blocked. You have not moved; try Return again or respawn at Signal Pier." end
		return false, "There is no safe landing for that trip. You have not moved."
	end
	local rootToPivot = root.CFrame:ToObjectSpace(character:GetPivot())
	character:PivotTo(pose * rootToPivot)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	session.location = dest
	session.tickets = {}
	player:SetAttribute("CCTravelLocation", dest)
	return true, nil, true
end

local function claim(player, session, id)
	local entry = type(id) == "string" and entries[id] or nil
	if not entry then return false, "Unknown discovery." end
	if not claimVia(player, entry) then return false, "Inspect the matching exhibit or the permanent archive in person." end
	if session.marks[id] then return true, nil, false end
	session.marks[id] = true
	mirrorJournal(player, session)
	return true, nil, true
end


-- Native seat welds carry every rider with the same keel, not separate tweens.
local function release(player,session,v)
 if session.ride~=v then return end
 session.ride=nil
 if reserved[v.seat]==v then reserved[v.seat]=nil end
 local weld=v.seat:FindFirstChild("SeatWeld")
 if weld and weld.Part1 and weld.Part1:IsDescendantOf(v.character) then weld:Destroy() end
 if v.hum.Parent and (v.hum.SeatPart==v.seat or not v.hum.SeatPart) then v.hum.Sit=false end
 player:SetAttribute("CCFerryRide",nil)
 player:SetAttribute("CCFerryUnderway",nil)
 session.tickets={}
end
local function setNotice(player,s)
 player:SetAttribute("CCFerryNotice",s)
 task.delay(5,function()
  if player.Parent and player:GetAttribute("CCFerryNotice")==s then player:SetAttribute("CCFerryNotice",nil) end
 end)
end
local function walkOff(player,session,v,dest)
 local character,root,h=liveCharacter(player)
 if character~=v.character or not h then return false end
 if not isOpen(dest) then return false end
 local home=dest=="pier"
 local marker=findMarker(home and "PierExit" or "CrossingExit")
 local row=home and -3.45 or 3.45
 local pose=landing(character,root,h,marker,{V(0,0,-1.65),V(0,0,1.65),V(row,0,-1.65),V(row,0,1.65)})
 if not pose then return false end
 local parent=root.CFrame:ToObjectSpace(character:GetPivot())
 character:PivotTo(pose*parent)
 root.AssemblyLinearVelocity=Vector3.zero
 root.AssemblyAngularVelocity=Vector3.zero
 session.location=dest
 player:SetAttribute("CCTravelLocation",dest)
 return true
end
local function stopRide(player,session,v,dest,reason)
 if session.ride~=v or v.closing then return end
 v.closing=true
 session.busy=true
 release(player,session,v)
 task.spawn(function()
  -- Allow the SeatPart link to clear before moving only the avatar.
  for _=1,5 do
   if not v.hum.SeatPart then break end
   RunService.Heartbeat:Wait()
  end
  if player.Parent and sessions[player]==session and player.Character==v.character and v.hum.Health>0 then
   local ok,status=pcall(function()
    if not v.hum.SeatPart and walkOff(player,session,v,dest) then return true end
    if not isOpen(dest) or not movePlayer(player,session,dest) then return movePlayer(player,session,"pier") end
    return true
   end)
   if not ok or not status then
    setNotice(player,"Landing blocked · use free Return to Pier or respawn")
    warn("Greenfinch: landing blocked; use emergency Return")
    player:SetAttribute("CCFerryRecovery",true)
   else
    setNotice(player,(reason or "Arrived").." · "..destinations[session.location].name)
    player:SetAttribute("CCFerryRecovery",nil)
   end
  end
  session.busy=false
 end)
end

local function boardLine(player,session)
 local c,root,h=liveCharacter(player)
 local t=nowSeconds()
 local s=timetable(t)
 local seat=nextPlace()
 if not c or h.Sit or h.SeatPart or root.Anchored or not seat or session.ride then
  return false,"Stand near the boarding rail and choose a vacant sailing."
 end
 if not s.open or s.source~=session.location or not nearby(player,ports[s.source],10)
  or not isOpen(s.target) or not isOpen(s.source) then return false,"This sailing has closed." end
 local ride={seat=seat,character=c,hum=h,source=s.source,target=s.target,arrival=s.arrival,depart=s.depart,
  leg=s.leg,started=os.clock(),sailing=false,attached=false}
 session.ride=ride;session.tickets={};reserved[seat]=ride
 player:SetAttribute("CCFerryRide",s.target)
 player:SetAttribute("CCFerryRecovery",nil)
 player:SetAttribute("CCFerryNotice",nil)
 positionBoat(s)
 local ok=pcall(function() seat:Sit(h) end)
 if not ok then release(player,session,ride);return false,"Seat unavailable. You have not been charged." end
 -- Attachment is verified in the update loop. No user can claim an already reserved place.
 return true,nil,true
end

local boards={
 {port="pier",deck=line.EastSteps},
 {port="crossing",deck=line.TrestleSteps},
}
for _,b in ipairs(boards) do
 b.labels={}
 for _,p in ipairs(b.deck:GetDescendants()) do if p.Name=="Departure" and p:IsA("TextLabel") then table.insert(b.labels,p) end end
end
local previousSecond
local function updateLine()
 local t=nowSeconds()
 local s=timetable(t)
 positionBoat(s)
 if math.floor(t)~=previousSecond then
  previousSecond=math.floor(t)
  local serviceOpen=isOpen("pier") and isOpen("crossing")
  for _,b in ipairs(boards) do
   local active=serviceOpen and s.source==b.port and s.open
   local when=active and s.depart or (s.source==b.port and s.start+LOOP or s.arrival)
   local prefix=active and (nextPlace() and "BOARD" or "FULL") or "DUE"
   b.deck.Brow.Transparency=active and 0 or 1
   for _,label in ipairs(b.labels) do label.Text=not serviceOpen and "CLOSED" or (prefix.."  /  "..math.ceil(when-t).." s") end
  end
 end
 for player,session in pairs(sessions) do
  local v=session.ride
  if v then
   local c,root,h=liveCharacter(player)
   if not player.Parent or c~=v.character or not h then
    release(player,session,v)
   elseif t>=v.arrival then
    stopRide(player,session,v,v.target)
   elseif t<v.depart-LOAD or os.clock()-v.started>LEG+4 then
    stopRide(player,session,v,v.source,"Sailing interrupted")
   elseif v.seat.Occupant==h and h.SeatPart==v.seat then
    v.attached=true
    if not v.sailing and t>=v.depart then
     v.sailing=true;player:SetAttribute("CCFerryUnderway",true)
    end
   elseif v.attached or os.clock()-v.started>1 then
    stopRide(player,session,v,v.source,"Left seat")
   end
  end
 end
end
RunService.Heartbeat:Connect(updateLine)

local function routeAction(player, session, action, payload)
 if session.ride then
  if action=="return" then
   local v=session.ride
   release(player,session,v)
   local ok,err,changed=movePlayer(player,session,"pier")
   if ok then player:SetAttribute("CCFerryRecovery",nil);setNotice(player,"Free return · Signal Pier") else player:SetAttribute("CCFerryRecovery",true) end
   return ok,err,changed
  end
  return false,"Please finish your sailing first."
 end
	if action == "claim" then return claim(player, session, payload.id) end
	if action == "return" then
  local ok,err,changed=movePlayer(player,session,"pier")
  if ok then player:SetAttribute("CCFerryRecovery",nil) end
  return ok,err,changed
 end
	if action == "go" then
		local dest = payload.dest
  if dest=="crossing" then return false,"Board the free Greenfinch at the East promenade." end
		if type(dest) ~= "string" or not destinations[dest] then return false, "Choose a listed destination." end
		if not isOpen(dest) then return false, "That destination is currently closed." end
		return movePlayer(player, session, dest)
	end
	if action == "board" then
		local service, dest, ticket = payload.service, payload.dest, payload.ticket
		if type(service) ~= "string" or not services[service] or type(dest) ~= "string" or not destinations[dest] or type(ticket) ~= "string" or #ticket ~= 36 then
			return false, "Review the disclosed destination and confirm boarding."
		end
		local function matchesOffer()
			local offer = serviceView(player, session, service, nowSeconds())
			return offer.atBerth and offer.available and offer.dest == dest and offer.ticket == ticket
		end
		if not matchesOffer() then return false, "That offer is no longer valid. Be at the berth and review the route again." end
		if service=="regular" then return boardLine(player,session) end
  -- The optional Mail Tender retains the Build 01 direct transfer for now.
		return movePlayer(player, session, dest, matchesOffer)
	end
	return false, "Unknown travel action."
end

-- The valley joins places that used to be islands. Resolve reached land on
-- the authoritative character; never change a rider's route mid-crossing.
local function syncLandRegion(player, session)
 if session.ride or session.busy then return end
 local _,root,h=liveCharacter(player)
 if not root or not h or h.FloorMaterial==Enum.Material.Air or h.FloorMaterial==Enum.Material.Water then return end
 local p=root.Position
 local region
 if nearby(player,"RegularBerth",10) then region="pier"
 elseif nearby(player,"CrossingBerth",10) then region="crossing"
 elseif p.X>=85.6 and p.X<=279 and p.Z>=41.45 and p.Z<=105 then region="parasol"
 elseif p.X>=119 and p.X<=267 and p.Z<=-11 and p.Z>=-165 then region="crossing"
 elseif p.X<=69 and p.Z<=67 then region="pier" end
 if region and region~=session.location then
  session.location=region
  session.tickets={}
  player:SetAttribute("CCTravelLocation",region)
 end
end
local landAccumulator=0
RunService.Heartbeat:Connect(function(dt)
 landAccumulator+=dt
 if landAccumulator<.70 then return end
 landAccumulator=0
 for player,session in pairs(sessions) do
  if player.Parent then syncLandRegion(player,session) end
 end
end)
local knownActions = {state = true, go = true, ["return"] = true, board = true, claim = true}
local function invoke(player, action, payload)
	local session = getSession(player)
 syncLandRegion(player,session)
	if type(action) ~= "string" or not knownActions[action] then
		return snapshot(player, session, false, "Unknown travel action.", nil, false)
	end
	if action == "state" then return snapshot(player, session, true, nil, action, false) end
	if type(payload) ~= "table" then payload = {} end
	if session.busy then return snapshot(player, session, false, "Another travel action is still finishing.", action, false) end
	local t = os.clock()
	if action == "go" and t - session.lastAt < 0.10 then
		return snapshot(player, session, false, "Give the last action a moment.", action, false)
	end
	session.busy = true
	local ran, ok, err, changed = pcall(routeAction, player, session, action, payload)
	session.busy = false
	if not ran then
		warn("CCTravel: local action failed: " .. tostring(ok))
		return snapshot(player, session, false, "The local action could not finish.", action, false)
	end
	if ok and action == "go" then session.lastAt = t end
	return snapshot(player, session, ok == true, err, action, changed)
end

remote.OnServerInvoke = function(player, action, payload)
	local data = invoke(player, action, payload)
	data.locationName = destinations[data.location].name
	return data
end
if not remote.Parent then remote.Parent = ReplicatedStorage end

local function initializePlayer(player)
	local session = getSession(player)
	player.CharacterRemoving:Connect(function(c)
  if session.ride and session.ride.character==c then release(player,session,session.ride) end
 end)
 player.CharacterAdded:Connect(function()
  if session.ride then release(player,session,session.ride) end
  player:SetAttribute("CCFerryRecovery",nil)
  player:SetAttribute("CCFerryNotice",nil)
		session.location = "pier"
		session.tickets = {}
		player:SetAttribute("CCTravelLocation", "pier")
	end)
	-- Physical start is the authored SpawnLocation. Connecting/respawning doesn't
	-- run a trip, claim a mark, open an overlay, or override the user's chosen spawn.
end
Players.PlayerAdded:Connect(initializePlayer)
Players.PlayerRemoving:Connect(function(player)
 local s=sessions[player]
 if s and s.ride then release(player,s,s.ride) end
 sessions[player]=nil
end)
for _, player in ipairs(Players:GetPlayers()) do initializePlayer(player) end

local function promptAt(markerName, promptId, actionText, objectText, callback)
	local anchor = findMarker(markerName)
	if not anchor then return end
	local prompt = anchor:FindFirstChild(promptId)
	if prompt and not prompt:IsA("ProximityPrompt") then return end
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = promptId
	end
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.Triggered:Connect(function(player)
		if nearby(player, markerName, CLAIM_RANGE) then callback(player) end
	end)
	if not prompt.Parent then prompt.Parent = anchor end
end
for _, entry in ipairs(entryList) do
	local id = entry.id
	promptAt(entry.marker, "CCInspect", "Inspect heritage exhibit", entry.name, function(player)
		local result = invoke(player, "claim", {id = id})
		if result.ok then setOpenPanel(player, "journal") end
	end)
end
promptAt("Discover_Archive", "CCBrowseArchive", "Browse Heritage Journal", "Permanent archive", function(player) setOpenPanel(player, "journal") end)
promptAt("RegularBerth", "CCOpenRegular", "Free sailing • Crossing Timbers", "Greenfinch", function(player) setOpenPanel(player, "travel") end)
promptAt("SpecialBerth", "CCOpenSpecial", "Open free route options", "Visiting berth", function(player) setOpenPanel(player, "travel") end)
promptAt("CrossingBerth", "CCShowReturn", "Free sailing • Signal Pier", "Greenfinch", function(player) setOpenPanel(player, "travel") end)
promptAt("ParasolArrival", "CCShowReturn", "Show return to Signal Pier", "Free return", function(player) setOpenPanel(player, "travel") end)


-- Special Mail Tender retains its Build 01 visual announcement.
local visuals = Instance.new("Folder")
visuals.Name = "CCTravelRuntimeVessels"
visuals.Parent = area
local actors = {}
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
for id, cfg in pairs({special=services.special}) do
	local berth = findMarker(cfg.berth)
	if berth then
		local guest = id == "special"
		local away = cfg.direction
		local dry = berth.Position
		local model = Instance.new("Model")
		model.Name = guest and "Mail Tender - decorative" or "Signal Belle service - decorative"
		local tangent = guest and V(1,0,0) or V(0,0,-1)
		local p = V(dry.X,-0.75,dry.Z) + away * cfg.moor
		local cf = CFrame.lookAt(p,p+tangent)
		local parts = {}
		local cream = rgb(233,224,191)
		local paint = guest and rgb(147,67,41) or rgb(27,77,114)
		local function part(n,size,offset,color,kind)
			local b = Instance.new(kind or "Part")
			b.Name = n
			b.Size = size
			b.CFrame = cf * CFrame.new(offset)
			b.Color = color
			b.Anchored = true
			b.CanCollide = false
			b.CanTouch = false
			b.CanQuery = false
			b.Transparency = 1
			b.Parent = model
			table.insert(parts,b)
			return b
		end
		model.PrimaryPart = part("Hull",V(4.1,1.1,6.6),V(0,0,0.24),paint)
		local bow = part("Bow",V(4.08,1.1,2.25),V(0,0,-4.15),paint,"WedgePart")
		bow.CFrame *= CFrame.Angles(0,math.pi,0)
		part("Deck",V(4.2,0.21,6.75),V(0,0.63,0.12),cream)
		part("Passenger house",V(3.3,1.55,3.2),V(0,1.43,-0.38),cream)
		part("Oxblood roof",V(3.85,0.25,3.7),V(0,2.31,-0.38),rgb(161,56,46))
		for _, x in ipairs({-1.66,1.66}) do
			for j = 1,3 do part("Glazing",V(0.08,0.66,0.55),V(x,1.50,-1.71+j*0.69),rgb(52,93,107)) end
			part("Stern rail",V(0.11,0.13,2.02),V(x,1.22,2.38),cream)
			part("Stern stanchion",V(0.11,0.63,0.11),V(x,0.95,3.35),cream)
		end
		part("Wheelhouse window",V(2.5,0.59,0.07),V(0,1.48,-1.99),rgb(52,93,107))
		part("Funnel",V(0.54,guest and 1.27 or 0.59,0.50),V(0,guest and 2.99 or 2.64,0.24),rgb(48,55,59))
		if guest then part("Funnel stripe",V(0.56,0.17,0.52),V(0,3.22,0.24),rgb(235,192,94)) end
		model.Parent = visuals
		actors[id] = {model=model, docked=model:GetPivot(), parts=parts, away=away, shown=false}
	end
end
task.spawn(function()
	while script.Parent and visuals:IsDescendantOf(Workspace) do
		local t = nowSeconds()
		for id, actor in pairs(actors) do
			local phase, _, _, _, f = vesselClock(id,t)
			local shown = phase ~= "away"
			if shown ~= actor.shown then
				for _, part in ipairs(actor.parts) do part.Transparency = shown and 0 or 1 end
				actor.shown = shown
			end
			if shown then
				local ease = math.clamp(f,0,1)
				ease = ease*ease*(3-2*ease)
				actor.model:PivotTo(actor.docked + actor.away * (ease * (id=="regular" and 29 or 22)))
			end
		end
		task.wait(0.16)
	end
end)


