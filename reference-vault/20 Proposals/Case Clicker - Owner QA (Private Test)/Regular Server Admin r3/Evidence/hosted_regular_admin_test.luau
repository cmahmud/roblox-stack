-- Evidence/rc2a_bootstrap_test.luau
-- Drives the ACTUAL ServerScriptService/Services/Bootstrap script source
-- extracted from Case Clicker - Final.rbxlx against a fake player, fake remotes,
-- fake RunService.Heartbeat, and deterministic virtual clock.
local Sources = require("./place_sources")

local function makeSignal()
	local listeners = {}
	return {
		Connect = function(_, fn)
			listeners[#listeners + 1] = fn
			return {
				Disconnect = function()
					for i, f in ipairs(listeners) do
						if f == fn then
							table.remove(listeners, i)
							break
						end
					end
				end,
			}
		end,
		Fire = function(_, ...)
			for _, fn in ipairs(table.clone(listeners)) do
				fn(...)
			end
		end,
	}
end

local function makeFakeInstance(className, name)
	local children = {}
	local inst
	inst = {
		ClassName = className,
		Name = name or className,
		Parent = nil,
		OnServerEvent = (className == "RemoteEvent") and makeSignal() or nil,
		OnServerInvoke = nil,
		_fired = (className == "RemoteEvent") and {} or nil,
		FindFirstChild = function(_, childName)
			return children[childName]
		end,
		WaitForChild = function(_, childName)
			return assert(children[childName], "Missing child " .. tostring(childName) .. " under " .. tostring(inst.Name))
		end,
		FireClient = function(_, player, payload)
			inst._fired[#inst._fired + 1] = { player = player, payload = payload }
		end,
	}
	return setmetatable(inst, {
		__index = function(t, k)
			local c = rawget(t, "_children") and rawget(t, "_children")[k]
			return c
		end,
		__newindex = function(t, k, v)
			if k == "Parent" then
				local old = rawget(t, "Parent")
				if old and old._children then
					old._children[t.Name] = nil
				end
				rawset(t, "Parent", v)
				if v then
					if not v._children then v._children = {} end
					v._children[t.Name] = t
				end
			else
				rawset(t, k, v)
			end
		end,
	})
end

-- Helper to attach a child tree with matching path keys for fake require().
local function makeNode(name, path)
	local node = {
		Name = name,
		_path = path,
		_children = {},
	}
	function node:FindFirstChild(childName)
		return self._children[childName]
	end
	function node:WaitForChild(childName)
		return assert(self._children[childName], "Missing node " .. tostring(childName) .. " in " .. tostring(self._path))
	end
	return setmetatable(node, {
		__index = function(t, k)
			return t._children[k]
		end,
	})
end

local function ensureNodePath(root, fullPath)
	local cur = root
	local acc = root.Name
	for seg in string.gmatch(fullPath, "[^/]+") do
		acc = (acc == "" and seg) or (acc .. "/" .. seg)
		if not cur._children[seg] then
			cur._children[seg] = makeNode(seg, acc)
		end
		cur = cur._children[seg]
	end
	return cur
end

local function buildHarness(mode)
	local now = 10.0
	mode=mode or {}
	local dsTouches=0
	local backing={}
	local teleportCalls=0
	local attributes = {}
	local playersList = {}
	local heartbeat = makeSignal()
	local playerAdded = makeSignal()
	local playerRemoving = makeSignal()

	local rs = makeNode("ReplicatedStorage", "ReplicatedStorage")
	rs.Name = "ReplicatedStorage"
	rs._path = ""
	function rs:GetAttribute(k) return attributes[k] end
	function rs:SetAttribute(k, v) attributes[k] = v end

	local sss = makeNode("ServerScriptService", "ServerScriptService")
	sss.Name = "ServerScriptService"
	sss._path = ""

	-- Register all extracted non-Bootstrap module paths into fake tree.
	for path in pairs(Sources) do
		if path:sub(1, 18) == "ReplicatedStorage/" then
			ensureNodePath(rs, path:sub(19))
		elseif path:sub(1, 20) == "ServerScriptService/" then
			ensureNodePath(sss, path:sub(21))
		end
	end

	-- Fix _path on children to match Sources keys.
	local function fixPaths(node, prefix)
		for name, child in pairs(node._children) do
			local p = prefix .. "/" .. name
			child._path = p
			child.Parent = node
			fixPaths(child, p)
		end
	end
	fixPaths(rs, "ReplicatedStorage")
	fixPaths(sss, "ServerScriptService")

	local loadedCache = {}
	local bootNode = sss._children.Services._children.Bootstrap
	bootNode.Parent = sss._children.Services
	local fakeEnv
	local function fakeRequire(node)
		local p = assert(node and node._path, "fakeRequire expected fake node")
		if loadedCache[p] ~= nil then return loadedCache[p] end
		local src = assert(Sources[p], "Missing extracted source for " .. p)
		local fn, err = loadstring(src, "=" .. p)
		assert(fn, "Compile error in " .. p .. ": " .. tostring(err))
		local modEnv = setmetatable({ script = node }, { __index = fakeEnv })
		setfenv(fn, modEnv)
		local res = fn()
		loadedCache[p] = res
		return res
	end

	local fakePlayers = {
		PlayerAdded = playerAdded,
		PlayerRemoving = playerRemoving,
		GetPlayers = function() return playersList end,
        GetPlayerByUserId = function(_, id)
            for _, p in ipairs(playersList) do if p.UserId==id then return p end end
        end,
	}
	local fakeRunService = {
		Heartbeat = heartbeat,
		IsStudio = function() return not mode.hosted end,
	}
	local fakeGame = {
        GameId=mode.gameId or 10791243107, PlaceId=mode.placeId or 133744165255328,
        CreatorType=Enum.CreatorType.User, CreatorId=mode.creatorId or 876031042,
        PrivateServerOwnerId=mode.vip or 0, PrivateServerId=mode.server or "",
        JobId="headless-test",
		GetService = function(_, name)
			if name == "HttpService" then
                return {GenerateGUID=function() return "test-edit-nonce" end,JSONEncode=function() return "{}" end}
            end
            if name == "DataStoreService" then
                dsTouches += 1
                return {GetDataStore=function()
                    return {
                        GetAsync=function(_,k) return backing[k] end,
                        SetAsync=function(_,k,v) backing[k]=v end,
                        UpdateAsync=function(_,k,fn)
                            local nextValue=fn(backing[k])
                            if nextValue~=nil then backing[k]=nextValue end
                            return nextValue
                        end,
                    }
                end}
            end
            if name=="TeleportService" then
                return {TeleportAsync=function(_,place,party,options)
                    assert(place==133744165255328 and #party==1 and party[1].UserId==876031042)
                    assert(options.ReservedServerId=="test-edit-nonce")
                    teleportCalls+=1
                end}
            end
            if name == "Players" then return fakePlayers end
			if name == "ReplicatedStorage" then return rs end
			if name == "ServerScriptService" then return sss end
			if name == "RunService" then return fakeRunService end
			error("Unexpected GetService: " .. tostring(name))
		end,
	}
	local fakeInstance = {
		new = function(cls)
			return makeFakeInstance(cls, cls)
		end,
	}
	local fakeOs = setmetatable({
		clock = function() return now end,
	}, { __index = os })
	local timers = {}
	local fakeTask = {
		spawn = function(fn, ...) return fn(...) end,
		defer = function(fn, ...) return fn(...) end,
		delay = function(sec, fn)
			timers[#timers + 1] = { at = now + (sec or 0), fn = fn, done = false }
		end,
	}

	fakeEnv = setmetatable({
		script = bootNode,
		game = fakeGame,
		require = fakeRequire,
		Instance = fakeInstance,
		os = fakeOs,
		task = fakeTask,
	}, { __index = getfenv() })

	local bootSrc = assert(Sources["ServerScriptService/Services/Bootstrap"], "Missing Bootstrap source")
	local bootFn, bootErr = loadstring(bootSrc, "=ServerScriptService/Services/Bootstrap")
	assert(bootFn, "Compile error in Bootstrap: " .. tostring(bootErr))
	setfenv(bootFn, fakeEnv)
	bootFn()

	local remotes = assert(rs._children["Remotes"], "Bootstrap must create ReplicatedStorage/Remotes")
	local function getRemote(name)
		return assert(remotes._children[name], "Missing remote " .. name)
	end

	return {
		rs = rs,
		dsTouches = function() return dsTouches end,
        teleportCalls=function() return teleportCalls end,
		attributes = attributes,
		playersList = playersList,
		playerAdded = playerAdded,
		playerRemoving = playerRemoving,
		heartbeat = heartbeat,
		getRemote = getRemote,
		now = function() return now end,
		advance = function(dt)
			now += dt
			local due = {}
			for i = #timers, 1, -1 do
				local t = timers[i]
				if not t.done and t.at <= now + 1e-9 then
					t.done = true
					due[#due + 1] = t.fn
					table.remove(timers, i)
				end
			end
			for _, fn in ipairs(due) do fn() end
			heartbeat:Fire(dt)
		end,
		joinPlayer = function(userId)
			local p = { UserId = userId, Name = "Player" .. tostring(userId), Parent = fakePlayers }
			local gui=makeFakeInstance("PlayerGui","PlayerGui")
            p.gui=gui
            gui.FindFirstChild=function(self,n) return self._children and self._children[n] end
            p.SetAttribute=function(self,k,v) self[k]=v end
            p.GetAttribute=function(self,k) return self[k] end
            p.WaitForChild=function(_,name) assert(name=="PlayerGui");return gui end
            p.Kick=function(self,msg) self.kicked=msg end
            playersList[#playersList + 1] = p
			playerAdded:Fire(p)
			return p
		end,
		leavePlayer = function(p)
			for i, pl in ipairs(playersList) do
				if pl == p then
					table.remove(playersList, i)
					break
				end
			end
			p.Parent = nil
			playerRemoving:Fire(p)
		end,
		deltaEvents = function()
			return getRemote("StateDelta")._fired
		end,
		snapshotEvents = function()
			assert(remotes._children["StateSnapshot"] == nil, "Obsolete StateSnapshot remote must not exist")
			return {}
		end,
		clearFired = function()
			table.clear(getRemote("StateDelta")._fired)
		end,
	}
end



local h=buildHarness({hosted=true})
local owner=h.joinPlayer(876031042)
local target=h.joinPlayer(555)
assert(not owner.kicked and not target.kicked and h.dsTouches()==1)
local admin=assert(owner.gui:FindFirstChild("CCOwnerAdmin"))
local qa=assert(owner.gui:FindFirstChild("CCPrivateOwnerQAEntry"))
assert(not owner.gui:FindFirstChild("CCPrivateOwnerQA"))
assert(not target.gui:FindFirstChild("CCOwnerAdmin"))
assert(not target.gui:FindFirstChild("CCPrivateOwnerQAEntry"))
assert(not qa.OnServerInvoke(target))
assert(qa.OnServerInvoke(owner) and h.teleportCalls()==1)
assert(not admin.OnServerInvoke(target,"list"))
local function adminCall(...)
    h.advance(.2)
    return admin.OnServerInvoke(owner,...)
end
local ok,d=adminCall("prepare",555,"balance",234567)
assert(ok and adminCall("commit",d.token))
local _,state=adminCall("read",555)
assert(state.fields.balance==234567 and not state.passes.skip)
local _,ownerState=adminCall("read",owner.UserId)
assert(ownerState.fields.balance==10000)
h.leavePlayer(target)
target=h.joinPlayer(555)
local _,rejoin=adminCall("read",555)
assert(rejoin.fields.balance==234567)
for _, mode in ipairs({
    {hosted=true,server="reserved"}, {hosted=true,server="VIP",vip=876031042},
    {hosted=true,placeId=123}, {hosted=true,gameId=123},
    {hosted=true,creatorId=123}, {hosted=false},
}) do
    local stub=buildHarness(mode)
    local actor=stub.joinPlayer(876031042)
    assert(not actor.gui:FindFirstChild("CCOwnerAdmin"))
    if mode.server=="reserved" then
        assert(actor.gui:FindFirstChild("CCPrivateOwnerQA") and stub.dsTouches()==0)
    end
end
print("PASS exact hosted regular server exposes both owner buttons, denies others, saves only the selected target with a fixture store, and leaves isolated QA and other servers segregated")
