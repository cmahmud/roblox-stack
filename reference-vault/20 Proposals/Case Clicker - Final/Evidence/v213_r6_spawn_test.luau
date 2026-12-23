-- Evidence/v213_r6_spawn_test.luau
-- Offline rbx-headless verification for Case Clicker v2.1.3 R6 spawn enforcement.
-- Drives the ACTUAL extracted ServerScriptService/Services/R6SpawnService and
-- EquipService sources against deterministic fakes, plus a known failing control
-- reproducing the v2.1.2 R15 spawn failure (EQUIP_RIG_UNSUPPORTED).
-- Run: ~/.local/bin/rbx-headless --empty --jobs 2 Evidence/v213_r6_spawn_test.luau

local Sources = require("./place_sources")

local passed = 0
local function check(name, fn)
	local ok, err = pcall(fn)
	if not ok then
		error("[FAIL] " .. name .. ": " .. tostring(err), 0)
	end
	passed += 1
	print("[PASS] " .. name)
end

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
		listenerCount = function()
			return #listeners
		end,
	}
end

local function makeFakeRig(rigType)
	local hum = {
		RigType = rigType,
		Died = makeSignal(),
		WalkSpeed = 16,
		UseJumpPower = true,
		JumpPower = 50,
		JumpHeight = 7.2,
		MaxSlopeAngle = 89,
		BreakJointsOnDeath = true,
	}
	local model = {
		Name = "Rig",
		Parent = nil,
		destroyed = false,
		pivotedTo = nil,
		FindFirstChildOfClass = function(_, cls)
			if cls == "Humanoid" then return hum end
			return nil
		end,
		PivotTo = function(self, cf)
			self.pivotedTo = cf
		end,
		Destroy = function(self)
			self.destroyed = true
			self.Parent = nil
		end,
	}
	return model, hum
end

local function makeFakePlayer(userId, playersSvc)
	local charAdded = makeSignal()
	local charRemoving = makeSignal()
	local currentChar = nil
	local p = {
		UserId = userId,
		Name = "Player" .. tostring(userId),
		Parent = playersSvc,
		CharacterAdded = charAdded,
		CharacterRemoving = charRemoving,
		RespawnLocation = nil,
	}
	setmetatable(p, {
		__index = function(_, k)
			if k == "Character" then return currentChar end
			return nil
		end,
		__newindex = function(_, k, v)
			if k == "Character" then
				local old = currentChar
				if old ~= nil and old ~= v then
					charRemoving:Fire(old)
				end
				currentChar = v
				if v ~= nil then
					charAdded:Fire(v)
				end
			else
				rawset(p, k, v)
			end
		end,
	})
	return p
end

local function makeFakeClock()
	local now = 0
	local timers = {}
	return {
		now = function() return now end,
		timers = timers,
		delay = function(sec, fn)
			timers[#timers + 1] = { at = now + (sec or 0), delaySec = sec or 0, fn = fn, done = false }
		end,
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
		end,
	}
end

local function loadModule(path, envExtras)
	local src = assert(Sources[path], "Missing source for " .. path)
	local fn, err = loadstring(src, "=" .. path)
	assert(fn, "Compile error in " .. path .. ": " .. tostring(err))
	local env = setmetatable(envExtras or {}, { __index = getfenv() })
	setfenv(fn, env)
	return fn()
end

local R6SpawnService = loadModule("ServerScriptService/Services/R6SpawnService", {
	Enum = { HumanoidRigType = { R6 = "R6", R15 = "R15" } },
	CFrame = { new = function(x, y, z) return { x = x, y = y, z = z } end },
})

local EquipService = loadModule("ServerScriptService/Services/EquipService")
local EquipAllowlist = loadModule("ServerScriptService/Config/EquipAllowlist")
local InventoryService = loadModule("ServerScriptService/Services/InventoryService")

local FAKE_R6 = { __rig = "R6" }
local FAKE_R15 = { __rig = "R15" }
local FAKE_WS = { Name = "Workspace" }

-- 1. Spawn creates R6, sets name/pivot/parent, sets player.Character, disables auto-loads.
check("spawn uses R6 and fires CharacterAdded consumers once", function()
	local players = { CharacterAutoLoads = true, RespawnTime = 5 }
	local clock = makeFakeClock()
	local createdModels = {}
	local spawner = R6SpawnService.new({
		Players = players,
		Workspace = FAKE_WS,
		spawn = function(fn) return fn() end,
		delay = clock.delay,
		isR6Humanoid = function(hum) return hum and hum.RigType == FAKE_R6 end,
		getSpawnCFrame = function() return { x = -23.7, y = 4.6, z = 49.2 } end,
		createModel = function()
			local m = makeFakeRig(FAKE_R6)
			createdModels[#createdModels + 1] = m
			return m, nil
		end,
	})
	spawner:disableAutoLoads()
	assert(players.CharacterAutoLoads == false, "CharacterAutoLoads must be false")

	local p = makeFakePlayer(101, players)
	local addedCount = 0
	local addedChar = nil
	local removingCount = 0
	local reconcilerCount = 0
	p.CharacterAdded:Connect(function(c)
		addedCount += 1
		addedChar = c
	end)
	p.CharacterAdded:Connect(function()
		reconcilerCount += 1
	end)
	p.CharacterRemoving:Connect(function()
		removingCount += 1
	end)

	assert(spawner:spawnPlayer(p) == true)
	assert(#createdModels == 1, "expected 1 model created")
	assert(addedCount == 1, "CharacterAdded consumer 1 should fire once, got " .. tostring(addedCount))
	assert(reconcilerCount == 1, "CharacterAdded consumer 2 should fire once, got " .. tostring(reconcilerCount))
	assert(removingCount == 0, "CharacterRemoving should not fire on initial spawn")
	assert(p.Character == createdModels[1] and addedChar == createdModels[1])
	assert(p.Character.Name == p.Name)
	assert(p.Character.Parent == FAKE_WS)
	assert(p.Character.pivotedTo.x == -23.7)
end)

-- 2. Respawn after death respects RespawnTime, destroys old char, fires CharacterRemoving/Added once each.
check("respawn after death waits RespawnTime and replaces with R6", function()
	local players = { CharacterAutoLoads = false, RespawnTime = 4 }
	local clock = makeFakeClock()
	local created = {}
	local spawner = R6SpawnService.new({
		Players = players,
		Workspace = FAKE_WS,
		spawn = function(fn) return fn() end,
		delay = clock.delay,
		isR6Humanoid = function(hum) return hum and hum.RigType == FAKE_R6 end,
		getSpawnCFrame = function() return { x = 0, y = 5, z = 0 } end,
		createModel = function()
			local m, h = makeFakeRig(FAKE_R6)
			created[#created + 1] = { model = m, hum = h }
			return m, nil
		end,
	})

	local p = makeFakePlayer(102, players)
	local added, removed = 0, 0
	p.CharacterAdded:Connect(function() added += 1 end)
	p.CharacterRemoving:Connect(function() removed += 1 end)

	spawner:spawnPlayer(p)
	assert(added == 1 and removed == 0 and #created == 1)

	-- Kill the character; must NOT respawn immediately.
	created[1].hum.Died:Fire()
	assert(added == 1 and #created == 1, "must wait RespawnTime before respawn")
	clock.advance(3.9)
	assert(added == 1 and #created == 1, "must not respawn early")

	clock.advance(0.2)
	assert(#created == 2, "expected respawn after RespawnTime")
	assert(added == 2, "CharacterAdded should fire once per spawn, got " .. tostring(added))
	assert(removed == 1, "CharacterRemoving should fire once on respawn, got " .. tostring(removed))
	assert(created[1].model.destroyed == true, "old character must be destroyed")
	assert(p.Character == created[2].model)
	assert(created[2].hum.RigType == FAKE_R6)

	-- Duplicate Died on old humanoid must be ignored.
	created[1].hum.Died:Fire()
	clock.advance(10)
	assert(#created == 2, "stale Died must not trigger respawn")
end)

-- 3. Creation failure retries with exponential backoff and succeeds once creator recovers.
check("creation failure retries with backoff and recovers", function()
	local players = { CharacterAutoLoads = false, RespawnTime = 5 }
	local clock = makeFakeClock()
	local logs = {}
	local attempts = 0
	local spawner = R6SpawnService.new({
		Players = players,
		Workspace = FAKE_WS,
		spawn = function(fn) return fn() end,
		delay = clock.delay,
		log = function(level, event, details)
			logs[#logs + 1] = { level = level, event = event, details = details }
		end,
		isR6Humanoid = function(hum) return hum and hum.RigType == FAKE_R6 end,
		getSpawnCFrame = function() return { x = 0, y = 5, z = 0 } end,
		createModel = function()
			attempts += 1
			if attempts == 1 then
				return nil, "transient_failure_1"
			elseif attempts == 2 then
				-- Return an R15 rig; R6SpawnService must reject, destroy, and retry.
				local bad = makeFakeRig(FAKE_R15)
				return bad, nil
			end
			local good = makeFakeRig(FAKE_R6)
			return good, nil
		end,
	})

	local p = makeFakePlayer(103, players)
	local added = 0
	p.CharacterAdded:Connect(function() added += 1 end)

	spawner:spawnPlayer(p)
	assert(attempts == 1 and p.Character == nil and added == 0)
	assert(#logs == 1 and logs[1].details.retryIn == 1, "first retry delay must be 1s")

	clock.advance(1)
	assert(attempts == 2 and p.Character == nil and added == 0)
	assert(#logs == 2 and logs[2].details.retryIn == 2, "second retry delay must be 2s")
	assert(logs[2].details.err == "non_r6_rig", "R15 model must be rejected as non_r6_rig")

	clock.advance(2)
	assert(attempts == 3 and p.Character ~= nil and added == 1, "third attempt should succeed and fire CharacterAdded once")
	assert(p.Character:FindFirstChildOfClass("Humanoid").RigType == FAKE_R6)
end)

-- 4. Leaving player cancels pending retries cleanly.
check("player removing cancels pending retry", function()
	local players = { CharacterAutoLoads = false, RespawnTime = 5 }
	local clock = makeFakeClock()
	local attempts = 0
	local spawner = R6SpawnService.new({
		Players = players,
		Workspace = FAKE_WS,
		spawn = function(fn) return fn() end,
		delay = clock.delay,
		log = function() end,
		isR6Humanoid = function(hum) return hum and hum.RigType == FAKE_R6 end,
		getSpawnCFrame = function() return { x = 0, y = 5, z = 0 } end,
		createModel = function()
			attempts += 1
			return nil, "still_down"
		end,
	})
	local p = makeFakePlayer(104, players)
	spawner:spawnPlayer(p)
	assert(attempts == 1)
	p.Parent = nil
	spawner:clearPlayer(p)
	clock.advance(60)
	assert(attempts == 1, "must not retry after clearPlayer")
end)

-- 5. Pre-existing R6 character is adopted (no double spawn) and respawns after death.
check("pre-existing R6 character adopted then respawns after death", function()
	local players = { CharacterAutoLoads = false, RespawnTime = 3 }
	local clock = makeFakeClock()
	local created = 0
	local spawner = R6SpawnService.new({
		Players = players,
		Workspace = FAKE_WS,
		spawn = function(fn) return fn() end,
		delay = clock.delay,
		isR6Humanoid = function(hum) return hum and hum.RigType == FAKE_R6 end,
		getSpawnCFrame = function() return { x = 0, y = 5, z = 0 } end,
		createModel = function()
			created += 1
			local m, h = makeFakeRig(FAKE_R6)
			return m, nil
		end,
	})
	local p = makeFakePlayer(105, players)
	local preChar, preHum = makeFakeRig(FAKE_R6)
	preHum.Health = 100
	p.Character = preChar
	local added = 0
	p.CharacterAdded:Connect(function() added += 1 end)

	assert(spawner:adoptCharacter(p, preChar) == true)
	assert(created == 0, "adoptCharacter must not spawn a replacement R6")
	assert(added == 0, "adoptCharacter must not re-fire CharacterAdded")
	assert(p.Character == preChar)

	-- Kill adopted character -> must wait RespawnTime and spawn fresh R6.
	preHum.Died:Fire()
	assert(created == 0)
	clock.advance(2.9)
	assert(created == 0)
	clock.advance(0.2)
	assert(created == 1 and added == 1, "adopted char death must respawn R6 once")
	assert(preChar.destroyed == true)
	assert(p.Character ~= preChar)
end)

-- 6. Team/neutral SpawnLocation selection respects Neutral and TeamColor with safe fallbacks.
check("team and neutral SpawnLocation selection", function()
	local players = { CharacterAutoLoads = false, RespawnTime = 5 }
	local function makePad(name, enabled, neutral, teamColor, x)
		return {
			Name = name,
			Enabled = enabled,
			Neutral = neutral,
			TeamColor = teamColor,
			CFrame = { x = x, y = 1, z = 0 },
			Size = { X = 12, Y = 1, Z = 12 },
			IsA = function(_, cls) return cls == "SpawnLocation" end,
			IsDescendantOf = function() return true end,
		}
	end
	local pads = {}
	local fakeWS = {
		GetDescendants = function() return pads end,
	}
	local spawner = R6SpawnService.new({
		Players = players,
		Workspace = fakeWS,
		spawn = function(fn) return fn() end,
		delay = function() end,
		isR6Humanoid = function(hum) return hum and hum.RigType == FAKE_R6 end,
		createModel = function() return makeFakeRig(FAKE_R6), nil end,
	})
	-- CFrame.new mock supports multiplying CF * offset via simple __mul
	local redPad = makePad("RedPad", true, false, "Bright red", 100)
	local bluePad = makePad("BluePad", true, false, "Bright blue", 200)
	local neutralPad = makePad("NeutralPad", true, true, "Medium stone grey", 300)
	local disabledRed = makePad("DisabledRed", false, false, "Bright red", 400)
	-- Add __mul to fake CFrames
	for _, pad in ipairs({ redPad, bluePad, neutralPad, disabledRed }) do
		setmetatable(pad.CFrame, {
			__mul = function(a, b) return { x = a.x + b.x, y = a.y + b.y, z = a.z + b.z } end,
		})
	end
	pads = { disabledRed, redPad, bluePad, neutralPad }

	local redPlayer = makeFakePlayer(201, players)
	redPlayer.Neutral = false
	redPlayer.Team = { TeamColor = "Bright red" }
	spawner:spawnPlayer(redPlayer)
	assert(redPlayer.Character.pivotedTo.x == 100, "Red player must spawn on enabled RedPad, got " .. tostring(redPlayer.Character.pivotedTo.x))

	local neutralPlayer = makeFakePlayer(202, players)
	neutralPlayer.Neutral = true
	neutralPlayer.Team = { TeamColor = "Bright red" }
	spawner:spawnPlayer(neutralPlayer)
	assert(neutralPlayer.Character.pivotedTo.x == 300, "Neutral player must use NeutralPad, got " .. tostring(neutralPlayer.Character.pivotedTo.x))

	local greenPlayer = makeFakePlayer(203, players)
	greenPlayer.Neutral = false
	greenPlayer.Team = { TeamColor = "Bright green" }
	spawner:spawnPlayer(greenPlayer)
	assert(greenPlayer.Character.pivotedTo.x == 300, "Team without matching pad must fall back to NeutralPad")

	-- No neutral pad: falls back to any enabled pad.
	pads = { disabledRed, bluePad }
	spawner:spawnPlayer(greenPlayer)
	assert(greenPlayer.Character.pivotedTo.x == 200, "Without neutral/team pads, fall back to any enabled pad")

	-- No enabled pads: falls back to safe default CFrame.new(0, 5, 0).
	pads = { disabledRed }
	spawner:spawnPlayer(greenPlayer)
	assert(greenPlayer.Character.pivotedTo.x == 0 and greenPlayer.Character.pivotedTo.y == 5, "Without any enabled pad, fall back to (0, 5, 0)")
end)

-- 7. No spawn, retry, or respawn after shutdown begins.
check("no spawn after shutdown begins", function()
	local players = { CharacterAutoLoads = false, RespawnTime = 2 }
	local clock = makeFakeClock()
	local attempts = 0
	local created = {}
	local spawner = R6SpawnService.new({
		Players = players,
		Workspace = FAKE_WS,
		spawn = function(fn) return fn() end,
		delay = clock.delay,
		log = function() end,
		isR6Humanoid = function(hum) return hum and hum.RigType == FAKE_R6 end,
		getSpawnCFrame = function() return { x = 0, y = 5, z = 0 } end,
		createModel = function()
			attempts += 1
			if attempts == 1 then
				return nil, "fail_before_shutdown"
			end
			local m = makeFakeRig(FAKE_R6)
			created[#created + 1] = m
			return m, nil
		end,
	})
	local p = makeFakePlayer(301, players)
	spawner:spawnPlayer(p)
	assert(attempts == 1 and p.Character == nil)

	-- Trigger shutdown before retry fires.
	spawner:shutdown()
	assert(spawner:isShuttingDown() == true)
	clock.advance(60)
	assert(attempts == 1, "pending retry must not run after shutdown")
	assert(spawner:spawnPlayer(p) == false, "spawnPlayer must return false after shutdown")
	assert(#created == 0)
end)

-- 8. Known failing control: R15 spawn reproduces EQUIP_RIG_UNSUPPORTED in EquipService.
check("failing control: R15 character is rejected by EquipService", function()
	local r15Char, r15Hum = makeFakeRig(FAKE_R15)
	local fakeInv = {
		get = function(_, p, id)
			return p.inventory[id]
		end,
	}
	local equip = EquipService.new({
		EquipAllowlist = EquipAllowlist,
		InventoryService = fakeInv,
		getHumanoid = function(_, char)
			if not char then return nil, "no_char" end
			local h = char:FindFirstChildOfClass("Humanoid")
			if not h then return nil, "no_hum" end
			if h.RigType ~= FAKE_R6 then return nil, "rig_unsupported" end
			return h, nil
		end,
	})
	local profile = {
		inventory = {
			s1 = { stackId = "s1", assetId = "152980754", quantity = 1, equipped = false },
		},
		equipped = {},
		invVersion = 1,
		stateRev = 1,
	}
	local fakePlayer = { Character = r15Char }
	local ok, errCode = equip:equip(profile, "s1", fakePlayer)
	assert(ok == false and errCode == "EQUIP_RIG_UNSUPPORTED", "R15 control must fail with EQUIP_RIG_UNSUPPORTED, got " .. tostring(errCode))
	assert(#profile.equipped == 0)

	-- Positive contrast: R6 character succeeds.
	local r6Char = makeFakeRig(FAKE_R6)
	fakePlayer.Character = r6Char
	local ok2, err2 = equip:equip(profile, "s1", fakePlayer)
	assert(ok2 == true and err2 == nil, "R6 equip must succeed, got " .. tostring(err2))
	assert(#profile.equipped == 1 and profile.equipped[1] == "152980754")
	assert(r15Hum.RigType == FAKE_R15)
end)

print("ALL " .. tostring(passed) .. " v2.1.3 R6 spawn tests PASSED")
