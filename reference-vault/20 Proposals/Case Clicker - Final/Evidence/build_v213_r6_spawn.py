#!/usr/bin/env python3
"""Offline CDATA & property patcher: Case Clicker Final v2.1.2 -> v2.1.3 (R6 spawn enforcement).

Adds:
  * ServerScriptService/Services/R6SpawnService (deterministic server-side R6
    character spawning via CreateHumanoidModelFromDescriptionAsync with clean
    HumanoidDescription, SpawnLocation placement, Died -> RespawnTime respawn,
    exponential backoff retry, and generation-guarded cancellation)

Updates:
  * ServerScriptService/Services/Bootstrap (disables CharacterAutoLoads, wires
    R6SpawnService in onPlayerAdded AFTER CharacterAdded/Removing + reconciler
    bindings so consumers fire once per spawn, cleans up in onPlayerRemoving)
  * Players.CharacterAutoLoads XML property: true -> false
"""
import argparse
import difflib
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

import build_rc5_v21 as base

root = Path(base.ROOT)
backup = root / "Backups/Final v2.1.2 - verified before R6 enforcement.rbxlx"
place = Path(base.CANONICAL_PATH)
diff_path = root / "Evidence/v2.1.2-to-v2.1.3-R6 spawn.diff"
expected_backup_sha = "abc4c7111bf821338cdadfe1852645dbaf7a4713b86d075ab2309e6f6a0ec8db"

R6_SPAWN_REF = "RBXRC6R6000000000000000000000001"

R6_SPAWN_SERVICE_SRC = """-- ServerScriptService/Services/R6SpawnService.luau
-- Guarantees native R6 characters regardless of the universe avatar setting.
-- Uses Players:CreateHumanoidModelFromDescriptionAsync with a clean
-- HumanoidDescription (consistent with StarterPlayer.LoadCharacterAppearance=false),
-- places the character at an enabled SpawnLocation, respawns on Humanoid.Died
-- after Players.RespawnTime, and retries creation failures with capped exponential
-- backoff so a player is never permanently stranded without a character.
local R6SpawnService = {}
R6SpawnService.__index = R6SpawnService

local BACKOFF_SCHEDULE = table.freeze({ 1, 2, 4, 8, 15, 30 })
local DEFAULT_RESPAWN_TIME = 5

R6SpawnService.BACKOFF_SCHEDULE = BACKOFF_SCHEDULE
R6SpawnService.DEFAULT_RESPAWN_TIME = DEFAULT_RESPAWN_TIME

local function defaultLog(level, event, details)
	local parts = { "[R6Spawn]", "event=" .. tostring(event) }
	if type(details) == "table" then
		for k, v in pairs(details) do
			parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
		end
	end
	local msg = table.concat(parts, " ")
	if level == "warn" or level == "error" then
		if warn then
			warn(msg)
		else
			print(msg)
		end
	else
		print(msg)
	end
end

local function isEnabledSpawnLocation(inst)
	if not inst then return false end
	local okIs, isSp = pcall(function() return inst:IsA("SpawnLocation") end)
	if not okIs or not isSp then return false end
	local okEn, en = pcall(function() return inst.Enabled end)
	return okEn and en == true
end

local function cframeAboveSpawn(sp)
	local okCF, cf = pcall(function() return sp.CFrame end)
	local okSz, sz = pcall(function() return sp.Size end)
	if okCF and cf then
		local halfY = (okSz and sz and sz.Y) and (sz.Y * 0.5) or 0.5
		return cf * CFrame.new(0, halfY + 3, 0)
	end
	return CFrame.new(0, 5, 0)
end

local function applyStarterPlayerDefaults(starterPlayer, hum)
	if not starterPlayer or not hum then return end
	pcall(function() hum.WalkSpeed = starterPlayer.CharacterWalkSpeed end)
	pcall(function() hum.UseJumpPower = starterPlayer.CharacterUseJumpPower end)
	pcall(function() hum.JumpPower = starterPlayer.CharacterJumpPower end)
	pcall(function() hum.JumpHeight = starterPlayer.CharacterJumpHeight end)
	pcall(function() hum.MaxSlopeAngle = starterPlayer.CharacterMaxSlopeAngle end)
	pcall(function() hum.BreakJointsOnDeath = starterPlayer.CharacterBreakJointsOnDeath end)
end

function R6SpawnService.new(deps)
	local d = deps or {}
	local players = assert(d.Players, "R6SpawnService requires Players")
	local ws = d.Workspace
	local starterPlayer = d.StarterPlayer

	local self = setmetatable({
		_Players = players,
		_Workspace = ws,
		_StarterPlayer = starterPlayer,
		_spawn = d.spawn or task.spawn,
		_delay = d.delay or task.delay,
		_log = d.log or defaultLog,
		_backoff = d.backoffSchedule or BACKOFF_SCHEDULE,
		_states = {},
		_spawnIndex = 0,
	}, R6SpawnService)

	self._isPlayerPresent = d.isPlayerPresent or function(player)
		return player ~= nil and player.Parent == self._Players
	end

	self._getRespawnTime = d.getRespawnTime or function()
		local okR, rt = pcall(function() return self._Players.RespawnTime end)
		if okR and type(rt) == "number" and rt == rt and rt >= 0 and rt < math.huge then
			return rt
		end
		return DEFAULT_RESPAWN_TIME
	end

	self._isR6Humanoid = d.isR6Humanoid or function(hum)
		if not hum then return false end
		local okT, rt = pcall(function() return hum.RigType end)
		return okT and rt == Enum.HumanoidRigType.R6
	end

	self._createModel = d.createModel or function(_player)
		local okDesc, desc = pcall(function()
			return Instance.new("HumanoidDescription")
		end)
		if not okDesc or not desc then
			return nil, "description_new_failed:" .. tostring(desc)
		end
		local okCreate, modelOrErr = pcall(function()
			local creator = self._Players.CreateHumanoidModelFromDescriptionAsync
			if type(creator) == "function" then
				return self._Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R6)
			end
			return self._Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)
		end)
		pcall(function() desc:Destroy() end)
		if not okCreate then
			return nil, tostring(modelOrErr)
		end
		return modelOrErr, nil
	end

	self._getWorkspace = d.getWorkspace or function()
		if self._Workspace ~= nil then
			return self._Workspace
		end
		local okW, w = pcall(function() return workspace end)
		if okW then return w end
		return nil
	end

	self._getSpawnCFrame = d.getSpawnCFrame or function(player)
		local w = self._getWorkspace()
		if player then
			local okRL, rl = pcall(function() return player.RespawnLocation end)
			if okRL and rl and isEnabledSpawnLocation(rl) then
				if not w or rl:IsDescendantOf(w) then
					return cframeAboveSpawn(rl)
				end
			end
		end
		if w then
			local okD, desc = pcall(function() return w:GetDescendants() end)
			if okD and type(desc) == "table" then
				local enabled = {}
				for _, inst in ipairs(desc) do
					if isEnabledSpawnLocation(inst) then
						enabled[#enabled + 1] = inst
					end
				end
				if #enabled > 0 then
					self._spawnIndex = (self._spawnIndex % #enabled) + 1
					return cframeAboveSpawn(enabled[self._spawnIndex])
				end
			end
		end
		return CFrame.new(0, 5, 0)
	end

	return self
end

function R6SpawnService:disableAutoLoads()
	pcall(function()
		self._Players.CharacterAutoLoads = false
	end)
end

function R6SpawnService:_disconnectDied(state)
	if state and state.diedConn then
		pcall(function() state.diedConn:Disconnect() end)
		state.diedConn = nil
	end
end

function R6SpawnService:_scheduleRetry(player, state, myGen, err)
	if state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then
		return
	end
	state.attempts += 1
	local idx = math.min(state.attempts, #self._backoff)
	local waitSec = self._backoff[idx] or 30
	state.pendingRetry = true
	self._log("warn", "create_failed", {
		userId = player.UserId,
		attempt = state.attempts,
		retryIn = waitSec,
		err = tostring(err),
	})
	self._delay(waitSec, function()
		if state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then
			return
		end
		state.pendingRetry = false
		self:_attemptSpawn(player, state, myGen)
	end)
end

function R6SpawnService:_bindDied(player, state, myGen, char, hum)
	self:_disconnectDied(state)
	if not hum or not hum.Died then return end
	state.diedConn = hum.Died:Connect(function()
		if state.removed or state.gen ~= myGen or state.pendingRespawn then
			return
		end
		if player.Character ~= char then
			return
		end
		state.pendingRespawn = true
		self:_disconnectDied(state)
		local respawnTime = self._getRespawnTime()
		self._delay(respawnTime, function()
			if state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then
				return
			end
			self:spawnPlayer(player)
		end)
	end)
end

function R6SpawnService:_attemptSpawn(player, state, myGen)
	if state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then
		return false
	end
	local okCall, model, createErr = pcall(self._createModel, player)
	if state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then
		if okCall and model then
			pcall(function() model:Destroy() end)
		end
		return false
	end
	if not okCall or not model then
		self:_scheduleRetry(player, state, myGen, okCall and createErr or model)
		return false
	end

	local hum = nil
	pcall(function()
		if model.FindFirstChildOfClass then
			hum = model:FindFirstChildOfClass("Humanoid")
		end
	end)
	if not hum or not self._isR6Humanoid(hum) then
		local reason = not hum and "missing_humanoid" or "non_r6_rig"
		pcall(function() model:Destroy() end)
		self:_scheduleRetry(player, state, myGen, reason)
		return false
	end

	state.attempts = 0
	local oldChar = player.Character

	pcall(function()
		if player.Name then
			model.Name = player.Name
		end
	end)
	applyStarterPlayerDefaults(self._StarterPlayer, hum)
	local spawnCF = self._getSpawnCFrame(player)
	if spawnCF ~= nil then
		pcall(function() model:PivotTo(spawnCF) end)
	end
	local w = self._getWorkspace()
	if w ~= nil then
		pcall(function() model.Parent = w end)
	end

	-- Assigning player.Character fires CharacterRemoving(oldChar) and CharacterAdded(model) once.
	player.Character = model

	if oldChar and oldChar ~= model then
		pcall(function() oldChar:Destroy() end)
	end

	self:_bindDied(player, state, myGen, model, hum)
	return true
end

function R6SpawnService:spawnPlayer(player)
	if not player or not self._isPlayerPresent(player) then
		return false
	end
	local state = self._states[player]
	if not state then
		state = {
			gen = 0,
			diedConn = nil,
			removed = false,
			pendingRetry = false,
			pendingRespawn = false,
			attempts = 0,
		}
		self._states[player] = state
	end
	if state.removed then
		return false
	end
	state.gen += 1
	state.pendingRetry = false
	state.pendingRespawn = false
	state.attempts = 0
	self:_disconnectDied(state)
	local myGen = state.gen
	self._spawn(function()
		self:_attemptSpawn(player, state, myGen)
	end)
	return true
end

function R6SpawnService:clearPlayer(player)
	local state = self._states[player]
	if not state then return end
	state.removed = true
	state.gen += 1
	self:_disconnectDied(state)
	self._states[player] = nil
end

function R6SpawnService:getState(player)
	return self._states[player]
end

return table.freeze(R6SpawnService)
"""


def one(s, a, b, label=""):
    count = s.count(a)
    assert count == 1, f"{label or a[:40]}: expected 1 match, got {count}"
    return s.replace(a, b, 1)


def patch_bootstrap(s):
    s = one(
        s,
        'local EquipService = require(Services:WaitForChild("EquipService"))',
        'local EquipService = require(Services:WaitForChild("EquipService"))\n'
        'local R6SpawnService = require(Services:WaitForChild("R6SpawnService"))',
        "require R6SpawnService",
    )
    s = one(
        s,
        "local playerReconcilers = {}",
        "local playerReconcilers = {}\n"
        "local okWS, workspaceSvc = pcall(function() return game:GetService(\"Workspace\") end)\n"
        "local okSP, starterPlayerSvc = pcall(function() return game:GetService(\"StarterPlayer\") end)\n"
        "local r6Spawner = R6SpawnService.new({\n"
        "\tPlayers = Players,\n"
        "\tWorkspace = (okWS and workspaceSvc) or nil,\n"
        "\tStarterPlayer = (okSP and starterPlayerSvc) or nil,\n"
        "\tspawn = task.spawn,\n"
        "\tdelay = task.delay,\n"
        "})\n"
        "r6Spawner:disableAutoLoads()",
        "init r6Spawner",
    )
    s = one(
        s,
        "\t\tlocal reconciler = createReconciler(player, uid)\n"
        "\t\tif player.Character then\n"
        "\t\t\treconciler:requestReconcile(\"initial\")\n"
        "\t\tend",
        "\t\tlocal reconciler = createReconciler(player, uid)\n"
        "\t\tlocal existingChar = player.Character\n"
        "\t\tlocal existingHum = (existingChar and existingChar.FindFirstChildOfClass) and existingChar:FindFirstChildOfClass(\"Humanoid\") or nil\n"
        "\t\tlocal existingIsR6 = false\n"
        "\t\tif existingHum then\n"
        "\t\t\tlocal okR, rType = pcall(function() return existingHum.RigType end)\n"
        "\t\t\texistingIsR6 = okR and rType == Enum.HumanoidRigType.R6\n"
        "\t\tend\n"
        "\t\tif existingChar and existingIsR6 then\n"
        "\t\t\treconciler:requestReconcile(\"initial\")\n"
        "\t\telse\n"
        "\t\t\tr6Spawner:spawnPlayer(player)\n"
        "\t\tend",
        "spawn R6 in onPlayerAdded",
    )
    s = one(
        s,
        "\tplayerJoinGen[player] = nil\n\tdestroyReconciler(player)\n",
        "\tplayerJoinGen[player] = nil\n\tr6Spawner:clearPlayer(player)\n\tdestroyReconciler(player)\n",
        "clearPlayer in onPlayerRemoving",
    )
    return s


def lint(xml_text):
    base.run_lints(xml_text)
    root_el = ET.fromstring(xml_text)
    cal = root_el.find('.//Item[@class="Players"]/Properties/bool[@name="CharacterAutoLoads"]')
    assert cal is not None and cal.text == "false", f"Players.CharacterAutoLoads must be false, got {cal.text if cal is not None else None}"
    r6_src = base.get_script_source(xml_text, "R6SpawnService")
    assert "CreateHumanoidModelFromDescriptionAsync" in r6_src
    assert "Enum.HumanoidRigType.R6" in r6_src
    assert "BACKOFF_SCHEDULE" in r6_src
    assert "hum.Died:Connect" in r6_src
    boot_src = base.get_script_source(xml_text, "Bootstrap")
    assert "R6SpawnService" in boot_src
    assert "r6Spawner:disableAutoLoads()" in boot_src
    assert "r6Spawner:spawnPlayer(player)" in boot_src
    assert "r6Spawner:clearPlayer(player)" in boot_src
    print("Lint OK: v2.1.3 R6 spawn (CharacterAutoLoads=false, R6SpawnService, Bootstrap hooks)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lint-only", action="store_true")
    args = ap.parse_args()

    if args.lint_only:
        lint(place.read_text())
        print("PASS lints")
        return

    assert base.sha256_file(backup) == expected_backup_sha, "Backup SHA mismatch"
    xml = backup.read_text()
    assert R6_SPAWN_REF not in xml, f"Referent {R6_SPAWN_REF} already exists"

    diff = []
    xml = base.insert_module_before_script(xml, "EquipService", R6_SPAWN_REF, "R6SpawnService", R6_SPAWN_SERVICE_SRC)
    diff.extend(
        difflib.unified_diff(
            [],
            R6_SPAWN_SERVICE_SRC.splitlines(True),
            "a/ServerScriptService/Services/R6SpawnService",
            "b/ServerScriptService/Services/R6SpawnService",
        )
    )

    xml, old_b, new_b = base.replace_script_cdata(xml, "Bootstrap", patch_bootstrap, "Bootstrap")
    diff.extend(
        difflib.unified_diff(
            old_b.splitlines(True),
            new_b.splitlines(True),
            "a/ServerScriptService/Services/Bootstrap",
            "b/ServerScriptService/Services/Bootstrap",
        )
    )

    old_cal = '<bool name="CharacterAutoLoads">true</bool>'
    new_cal = '<bool name="CharacterAutoLoads">false</bool>'
    xml = one(xml, old_cal, new_cal, "Players.CharacterAutoLoads")
    diff.extend(
        difflib.unified_diff(
            [old_cal + "\n"],
            [new_cal + "\n"],
            "a/Players",
            "b/Players",
        )
    )

    lint(xml)
    assert place.read_bytes() in (backup.read_bytes(), xml.encode()), "Canonical place has unexpected concurrent edits"
    tmp = place.with_suffix(".tmp")
    tmp.write_text(xml)
    tmp.replace(place)
    diff_path.write_text("".join(diff))

    n_scripts = base.extract_sources(place, base.PLACE_SOURCES_PATH)
    sha = base.sha256_file(place)
    log = Path(base.SHA_LOG_PATH)
    if sha not in log.read_text():
        with log.open("a") as f:
            f.write(f"{sha}  Studio Test Build/Case Clicker - Final.rbxlx (v2.1.3 R6 spawn enforcement)\n")
    print(f"Extracted {n_scripts} scripts -> {base.PLACE_SOURCES_PATH}")
    print(f"v2.1.3 SHA-256: {sha}")


if __name__ == "__main__":
    main()
