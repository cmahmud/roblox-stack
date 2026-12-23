-- Evidence/v193_boot_test.luau
-- Offline rbx-headless verification for v1.9.3 TicketDeckV4 boot fix.
-- Extracts TicketDeckV4's actual remote boot section from Evidence/place_sources.luau
-- and runs it against a fake `game` where Shared and Remotes exist ONLY in ReplicatedStorage.
-- Also runs a known failing control reproducing the v1.9.2 bug (`RS:WaitForChild`).
-- Run: ~/.local/bin/rbx-headless --empty --jobs 2 Evidence/v193_boot_test.luau

local SOURCES = require("./place_sources")

local function makeFakeGame()
	local protocol = {
		REMOTES_FOLDER = "Remotes",
		ClientEvents = { "Click", "OpenCase", "Sell", "SetLock", "BuyUpgrade", "RebirthQuote", "RebirthCommit", "SetSetting", "RequestSnapshot" },
		ServerEvents = { "StateDelta" },
	}
	local caseDisplay = { Cases = {} }

	local remotes = {}
	for _, n in ipairs(protocol.ClientEvents) do remotes[n] = { Name = n } end
	for _, n in ipairs(protocol.ServerEvents) do remotes[n] = { Name = n } end

	local remotesFolder = {
		WaitForChild = function(_, name)
			local r = remotes[name]
			assert(r, "Missing remote in Remotes: " .. tostring(name))
			return r
		end,
	}
	local sharedModules = {
		Protocol = protocol,
		CaseDisplayCatalog = caseDisplay,
	}
	local sharedFolder = {
		WaitForChild = function(_, name)
			local m = sharedModules[name]
			assert(m, "Missing module in Shared: " .. tostring(name))
			return m
		end,
	}
	local repChildren = {
		Shared = sharedFolder,
		Remotes = remotesFolder,
	}
	local services = {
		RunService = {
			WaitForChild = function(_, name)
				error("INFINITE_YIELD_RUNSERVICE_WAITFORCHILD:" .. tostring(name))
			end,
			FindFirstChild = function(_, name)
				error("BAD_RUNSERVICE_FINDFIRSTCHILD:" .. tostring(name))
			end,
			IsStudio = function() return true end,
		},
		ReplicatedStorage = {
			WaitForChild = function(_, name)
				local c = repChildren[name]
				assert(c, "Missing child in ReplicatedStorage: " .. tostring(name))
				return c
			end,
		},
	}
	local fakeGame = {
		GetService = function(_, svcName)
			local svc = services[svcName]
			assert(svc, "Unexpected service requested: " .. tostring(svcName))
			return svc
		end,
	}
	local fakeRequire = function(mod)
		return mod
	end
	return fakeGame, fakeRequire, protocol
end

local function extractBootSnippet(src)
	local lines = {}
	for line in (src .. "\n"):gmatch("([^\n]*)\n") do
		table.insert(lines, line)
	end
	local startIdx, endIdx
	for i, line in ipairs(lines) do
		if line:find("-- RC2b: classic server-authoritative remote client presenter bridge", 1, true) then
			startIdx = i
		elseif startIdx and i > startIdx and line:find("local serverInvVersion", 1, true) then
			endIdx = i - 1
			break
		end
	end
	assert(startIdx and endIdx, "Could not locate TicketDeckV4 boot bridge section")
	local body = {
		'local RS = game:GetService("RunService")',
	}
	for i = startIdx, endIdx do
		table.insert(body, lines[i])
	end
	table.insert(body, "return { NetProtocol = NetProtocol, NetRE = NetRE, CaseDisplayCatalog = CaseDisplayCatalog }")
	return table.concat(body, "\n")
end

local tdSrc = assert(SOURCES["StarterPlayer/StarterPlayerScripts/TicketDeckV4"], "Missing TicketDeckV4 source")
local bootSnippet = extractBootSnippet(tdSrc)

local function makeEnv(fakeGame, fakeRequire)
	return {
		game = fakeGame,
		require = fakeRequire,
		ipairs = ipairs,
		pairs = pairs,
		tostring = tostring,
		tonumber = tonumber,
		type = type,
		assert = assert,
		error = error,
		pcall = pcall,
	}
end

-- 1) Positive test: actual v1.9.3 TicketDeckV4 boot snippet succeeds against fake game
local fakeGame, fakeRequire, protocol = makeFakeGame()
local fn, err = loadstring(bootSnippet, "@TicketDeckV4_boot_v193")
assert(fn, "Compile error in v1.9.3 boot snippet: " .. tostring(err))
setfenv(fn, makeEnv(fakeGame, fakeRequire))
local okPos, resPos = pcall(fn)
assert(okPos, "Expected v1.9.3 boot snippet to PASS, got error: " .. tostring(resPos))
assert(resPos.NetProtocol == protocol, "NetProtocol mismatch")
for _, n in ipairs(protocol.ClientEvents) do
	assert(resPos.NetRE[n] and resPos.NetRE[n].Name == n, "Missing client event binding: " .. n)
end
for _, n in ipairs(protocol.ServerEvents) do
	assert(resPos.NetRE[n] and resPos.NetRE[n].Name == n, "Missing server event binding: " .. n)
end

-- 2) Known failing control: simulate v1.9.2 bug by reverting RepS -> RS in the snippet
local oldBugSnippet = bootSnippet
	:gsub('local RepS = game:GetService%("ReplicatedStorage"%)\n', "")
	:gsub("RepS:WaitForChild", "RS:WaitForChild")
local fnOld, errOld = loadstring(oldBugSnippet, "@TicketDeckV4_boot_v192_control")
assert(fnOld, "Compile error in v1.9.2 control snippet: " .. tostring(errOld))
setfenv(fnOld, makeEnv(fakeGame, fakeRequire))
local okOld, errOldRun = pcall(fnOld)
assert(not okOld, "FAIL CONTROL FAILED: v1.9.2 snippet unexpectedly succeeded!")
assert(tostring(errOldRun):find("INFINITE_YIELD_RUNSERVICE_WAITFORCHILD:Shared", 1, true),
	"Unexpected failure message in v1.9.2 control: " .. tostring(errOldRun))

print("PASS v193_boot_test: positive boot bound all remotes; v1.9.2 control caught RunService:WaitForChild('Shared')")
