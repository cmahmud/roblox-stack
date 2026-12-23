#!/usr/bin/env python3
"""Offline CDATA patcher: Case Clicker Final v2.1.3 -> v2.1.4 (R6 spawn review fixes).

Fixes 3 review findings:
  1. (P1) Pre-existing R6 characters present before/at profile init are adopted
     by R6SpawnService (death listener + generation, no double spawn) instead of
     bypassing the spawner and getting stranded after first death.
  2. (P2) SpawnLocation selection respects Neutral and TeamColor (neutral pads
     for everyone; non-neutral pads only for matching Team.TeamColor with
     player.Neutral=false; fallback: enabled neutral -> any enabled -> default).
  3. (P2) BindToClose calls r6Spawner:shutdown() BEFORE playerData:flushAllAsync()
     to invalidate all pending spawn/retry/respawn generations and prevent new
     character creation during shutdown.
"""
import argparse
import difflib
from pathlib import Path
import xml.etree.ElementTree as ET

import build_rc5_v21 as base

root = Path(base.ROOT)
backup = root / "Backups/Final v2.1.3 - verified before spawn fixes.rbxlx"
place = Path(base.CANONICAL_PATH)
diff_path = root / "Evidence/v2.1.3-to-v2.1.4-spawn fixes.diff"
expected_backup_sha = "e169b2d9c502fb0527f3b122d40bbd44b7fc7f1c1c78e7cde6dd9c150628155f"


def one(s, a, b, label=""):
    count = s.count(a)
    assert count == 1, f"{label or a[:40]}: expected 1 match, got {count}"
    return s.replace(a, b, 1)


def patch_r6_spawn_service(s):
    # Add helper functions for Neutral/TeamColor pad matching after isEnabledSpawnLocation.
    s = one(
        s,
        "local function cframeAboveSpawn(sp)\n",
        "local function isNeutralPad(sp)\n"
        "\tlocal okN, n = pcall(function() return sp.Neutral end)\n"
        "\treturn (not okN) or (n ~= false)\n"
        "end\n\n"
        "local function getPlayerTeamColor(player)\n"
        "\tif not player then return nil end\n"
        "\tlocal okN, pNeutral = pcall(function() return player.Neutral end)\n"
        "\tif okN and pNeutral == true then return nil end\n"
        "\tlocal okT, team = pcall(function() return player.Team end)\n"
        "\tif not okT or not team then return nil end\n"
        "\tlocal okC, tc = pcall(function() return team.TeamColor end)\n"
        "\tif okC and tc ~= nil then return tc end\n"
        "\treturn nil\n"
        "end\n\n"
        "local function padMatchesPlayerTeam(sp, teamColor)\n"
        "\tif not teamColor then return false end\n"
        "\tif isNeutralPad(sp) then return false end\n"
        "\tlocal okC, spColor = pcall(function() return sp.TeamColor end)\n"
        "\treturn okC and spColor == teamColor\n"
        "end\n\n"
        "local function cframeAboveSpawn(sp)\n",
        "team/neutral helpers",
    )

    # Track shuttingDown flag on self.
    s = one(
        s,
        "\t\t_states = {},\n\t\t_spawnIndex = 0,\n",
        "\t\t_states = {},\n\t\t_spawnIndex = 0,\n\t\t_shuttingDown = false,\n",
        "_shuttingDown field",
    )

    # Update _getSpawnCFrame to respect Neutral and TeamColor.
    old_spawn_cf = (
        "\tself._getSpawnCFrame = d.getSpawnCFrame or function(player)\n"
        "\t\tlocal w = self._getWorkspace()\n"
        "\t\tif player then\n"
        "\t\t\tlocal okRL, rl = pcall(function() return player.RespawnLocation end)\n"
        "\t\t\tif okRL and rl and isEnabledSpawnLocation(rl) then\n"
        "\t\t\t\tif not w or rl:IsDescendantOf(w) then\n"
        "\t\t\t\t\treturn cframeAboveSpawn(rl)\n"
        "\t\t\t\tend\n"
        "\t\t\tend\n"
        "\t\tend\n"
        "\t\tif w then\n"
        "\t\t\tlocal okD, desc = pcall(function() return w:GetDescendants() end)\n"
        "\t\t\tif okD and type(desc) == \"table\" then\n"
        "\t\t\t\tlocal enabled = {}\n"
        "\t\t\t\tfor _, inst in ipairs(desc) do\n"
        "\t\t\t\t\tif isEnabledSpawnLocation(inst) then\n"
        "\t\t\t\t\t\tenabled[#enabled + 1] = inst\n"
        "\t\t\t\t\tend\n"
        "\t\t\t\tend\n"
        "\t\t\t\tif #enabled > 0 then\n"
        "\t\t\t\t\tself._spawnIndex = (self._spawnIndex % #enabled) + 1\n"
        "\t\t\t\t\treturn cframeAboveSpawn(enabled[self._spawnIndex])\n"
        "\t\t\t\tend\n"
        "\t\t\tend\n"
        "\t\tend\n"
        "\t\treturn CFrame.new(0, 5, 0)\n"
        "\tend"
    )
    new_spawn_cf = (
        "\tself._getSpawnCFrame = d.getSpawnCFrame or function(player)\n"
        "\t\tlocal w = self._getWorkspace()\n"
        "\t\tlocal teamColor = getPlayerTeamColor(player)\n"
        "\t\tif player then\n"
        "\t\t\tlocal okRL, rl = pcall(function() return player.RespawnLocation end)\n"
        "\t\t\tif okRL and rl and isEnabledSpawnLocation(rl) then\n"
        "\t\t\t\tif (not w or rl:IsDescendantOf(w)) and (isNeutralPad(rl) or padMatchesPlayerTeam(rl, teamColor)) then\n"
        "\t\t\t\t\treturn cframeAboveSpawn(rl)\n"
        "\t\t\t\tend\n"
        "\t\t\tend\n"
        "\t\tend\n"
        "\t\tif w then\n"
        "\t\t\tlocal okD, desc = pcall(function() return w:GetDescendants() end)\n"
        "\t\t\tif okD and type(desc) == \"table\" then\n"
        "\t\t\t\tlocal teamPads = {}\n"
        "\t\t\t\tlocal neutralPads = {}\n"
        "\t\t\t\tlocal anyPads = {}\n"
        "\t\t\t\tfor _, inst in ipairs(desc) do\n"
        "\t\t\t\t\tif isEnabledSpawnLocation(inst) then\n"
        "\t\t\t\t\t\tanyPads[#anyPads + 1] = inst\n"
        "\t\t\t\t\t\tif padMatchesPlayerTeam(inst, teamColor) then\n"
        "\t\t\t\t\t\t\tteamPads[#teamPads + 1] = inst\n"
        "\t\t\t\t\t\telseif isNeutralPad(inst) then\n"
        "\t\t\t\t\t\t\tneutralPads[#neutralPads + 1] = inst\n"
        "\t\t\t\t\t\tend\n"
        "\t\t\t\t\tend\n"
        "\t\t\t\tend\n"
        "\t\t\t\tlocal pool = (#teamPads > 0 and teamPads) or (#neutralPads > 0 and neutralPads) or anyPads\n"
        "\t\t\t\tif #pool > 0 then\n"
        "\t\t\t\t\tself._spawnIndex = (self._spawnIndex % #pool) + 1\n"
        "\t\t\t\t\treturn cframeAboveSpawn(pool[self._spawnIndex])\n"
        "\t\t\t\tend\n"
        "\t\t\tend\n"
        "\t\tend\n"
        "\t\treturn CFrame.new(0, 5, 0)\n"
        "\tend"
    )
    s = one(s, old_spawn_cf, new_spawn_cf, "_getSpawnCFrame team/neutral")

    # Guard _scheduleRetry, _bindDied, _attemptSpawn, spawnPlayer against _shuttingDown.
    s = one(
        s,
        "function R6SpawnService:_scheduleRetry(player, state, myGen, err)\n"
        "\tif state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n",
        "function R6SpawnService:_scheduleRetry(player, state, myGen, err)\n"
        "\tif self._shuttingDown or state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n",
        "_scheduleRetry shutdown guard",
    )
    s = one(
        s,
        "\tself._delay(waitSec, function()\n"
        "\t\tif state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n",
        "\tself._delay(waitSec, function()\n"
        "\t\tif self._shuttingDown or state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n",
        "_scheduleRetry timer shutdown guard",
    )
    s = one(
        s,
        "\tstate.diedConn = hum.Died:Connect(function()\n"
        "\t\tif state.removed or state.gen ~= myGen or state.pendingRespawn then\n",
        "\tstate.diedConn = hum.Died:Connect(function()\n"
        "\t\tif self._shuttingDown or state.removed or state.gen ~= myGen or state.pendingRespawn then\n",
        "_bindDied shutdown guard",
    )
    s = one(
        s,
        "\t\tself._delay(respawnTime, function()\n"
        "\t\t\tif state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n",
        "\t\tself._delay(respawnTime, function()\n"
        "\t\t\tif self._shuttingDown or state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n",
        "_bindDied timer shutdown guard",
    )
    s = one(
        s,
        "function R6SpawnService:_attemptSpawn(player, state, myGen)\n"
        "\tif state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n"
        "\t\treturn false\n"
        "\tend\n"
        "\tlocal okCall, model, createErr = pcall(self._createModel, player)\n"
        "\tif state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n",
        "function R6SpawnService:_attemptSpawn(player, state, myGen)\n"
        "\tif self._shuttingDown or state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n"
        "\t\treturn false\n"
        "\tend\n"
        "\tlocal okCall, model, createErr = pcall(self._createModel, player)\n"
        "\tif self._shuttingDown or state.removed or state.gen ~= myGen or not self._isPlayerPresent(player) then\n",
        "_attemptSpawn shutdown guards",
    )
    s = one(
        s,
        "function R6SpawnService:spawnPlayer(player)\n"
        "\tif not player or not self._isPlayerPresent(player) then\n",
        "function R6SpawnService:spawnPlayer(player)\n"
        "\tif self._shuttingDown or not player or not self._isPlayerPresent(player) then\n",
        "spawnPlayer shutdown guard",
    )

    # Add adoptCharacter(player, char) and shutdown().
    s = one(
        s,
        "function R6SpawnService:clearPlayer(player)\n",
        "function R6SpawnService:adoptCharacter(player, char)\n"
        "\tif self._shuttingDown or not player or not char or not self._isPlayerPresent(player) then\n"
        "\t\treturn false\n"
        "\tend\n"
        "\tif player.Character ~= char then\n"
        "\t\treturn false\n"
        "\tend\n"
        "\tlocal hum = nil\n"
        "\tpcall(function()\n"
        "\t\tif char.FindFirstChildOfClass then\n"
        "\t\t\thum = char:FindFirstChildOfClass(\"Humanoid\")\n"
        "\t\tend\n"
        "\tend)\n"
        "\tif not hum or not self._isR6Humanoid(hum) then\n"
        "\t\treturn self:spawnPlayer(player)\n"
        "\tend\n"
        "\tlocal okH, hp = pcall(function() return hum.Health end)\n"
        "\tif okH and type(hp) == \"number\" and hp <= 0 then\n"
        "\t\treturn self:spawnPlayer(player)\n"
        "\tend\n"
        "\tlocal state = self._states[player]\n"
        "\tif not state then\n"
        "\t\tstate = {\n"
        "\t\t\tgen = 0,\n"
        "\t\t\tdiedConn = nil,\n"
        "\t\t\tremoved = false,\n"
        "\t\t\tpendingRetry = false,\n"
        "\t\t\tpendingRespawn = false,\n"
        "\t\t\tattempts = 0,\n"
        "\t\t}\n"
        "\t\tself._states[player] = state\n"
        "\tend\n"
        "\tif state.removed then\n"
        "\t\treturn false\n"
        "\tend\n"
        "\tstate.gen += 1\n"
        "\tstate.pendingRetry = false\n"
        "\tstate.pendingRespawn = false\n"
        "\tstate.attempts = 0\n"
        "\tlocal myGen = state.gen\n"
        "\tself:_bindDied(player, state, myGen, char, hum)\n"
        "\treturn true\n"
        "end\n\n"
        "function R6SpawnService:shutdown()\n"
        "\tself._shuttingDown = true\n"
        "\tfor player, state in pairs(self._states) do\n"
        "\t\tstate.removed = true\n"
        "\t\tstate.gen += 1\n"
        "\t\tstate.pendingRetry = false\n"
        "\t\tstate.pendingRespawn = false\n"
        "\t\tself:_disconnectDied(state)\n"
        "\t\tself._states[player] = nil\n"
        "\tend\n"
        "end\n\n"
        "function R6SpawnService:isShuttingDown()\n"
        "\treturn self._shuttingDown == true\n"
        "end\n\n"
        "function R6SpawnService:clearPlayer(player)\n",
        "adoptCharacter and shutdown",
    )
    return s


def patch_bootstrap(s):
    s = one(
        s,
        "\t\tif existingChar and existingIsR6 then\n"
        "\t\t\treconciler:requestReconcile(\"initial\")\n"
        "\t\telse\n",
        "\t\tif existingChar and existingIsR6 then\n"
        "\t\t\tr6Spawner:adoptCharacter(player, existingChar)\n"
        "\t\t\treconciler:requestReconcile(\"initial\")\n"
        "\t\telse\n",
        "adopt pre-existing R6 character",
    )
    s = one(
        s,
        "\tgame:BindToClose(function()\n"
        "\t\tplayerData:flushAllAsync({\n",
        "\tgame:BindToClose(function()\n"
        "\t\tr6Spawner:shutdown()\n"
        "\t\tplayerData:flushAllAsync({\n",
        "shutdown r6Spawner in BindToClose",
    )
    return s


def lint(xml_text):
    base.run_lints(xml_text)
    root_el = ET.fromstring(xml_text)
    cal = root_el.find('.//Item[@class="Players"]/Properties/bool[@name="CharacterAutoLoads"]')
    assert cal is not None and cal.text == "false"
    r6_src = base.get_script_source(xml_text, "R6SpawnService")
    for token in ["adoptCharacter", "shutdown", "isNeutralPad", "padMatchesPlayerTeam", "_shuttingDown"]:
        assert token in r6_src, f"Missing {token} in R6SpawnService"
    boot_src = base.get_script_source(xml_text, "Bootstrap")
    assert "r6Spawner:adoptCharacter(player, existingChar)" in boot_src
    assert "r6Spawner:shutdown()\n\t\tplayerData:flushAllAsync" in boot_src
    print("Lint OK: v2.1.4 R6 spawn fixes (adoptCharacter, TeamColor/Neutral, BindToClose shutdown)")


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
    diff = []
    for name, fn in [("R6SpawnService", patch_r6_spawn_service), ("Bootstrap", patch_bootstrap)]:
        xml, old, new = base.replace_script_cdata(xml, name, fn, name)
        diff.extend(
            difflib.unified_diff(
                old.splitlines(True),
                new.splitlines(True),
                f"a/ServerScriptService/Services/{name}",
                f"b/ServerScriptService/Services/{name}",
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
            f.write(f"{sha}  Studio Test Build/Case Clicker - Final.rbxlx (v2.1.4 R6 spawn fixes)\n")
    print(f"Extracted {n_scripts} scripts -> {base.PLACE_SOURCES_PATH}")
    print(f"v2.1.4 SHA-256: {sha}")


if __name__ == "__main__":
    main()
