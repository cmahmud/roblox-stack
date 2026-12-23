-- Original Rebirth cue, composed and synthesized for this Studio-only mock.
-- Roblox AudioStreamWriter (Studio solo only); no asset IDs or uploads.
local RebirthAudio = (function()
	local out = {}
	local rate, tau = 48000, 2 * math.pi
	local cues = {
		{0.000, 0.150, 392.00, 0.13}, -- short body under the ticket press
		{0.040, 0.270, 523.25, 0.13},
		{0.105, 0.330, 659.25, 0.12},
		{0.177, 0.410, 783.99, 0.12},
		{0.236, 0.345, 1046.50, 0.07},
	}
	local len = math.floor(0.62 * rate)
	local wave
	local function sample(time)
		local val = 0
		for _, n in ipairs(cues) do
			local t = time - n[1]
			if t >= 0 and t < n[2] then
				local phase = tau * n[3] * t
				local attack = math.min(1, t / 0.010)
				local tail = math.min(1, (n[2] - t) / 0.059)
				local env = attack * tail * math.exp(-4.4 * t / n[2])
				val += env * n[4] * (math.sin(phase) + 0.24 * math.sin(phase * 2.001) + 0.11 * math.sin(phase * 3.003))
			end
		end
		return val
	end
	local writer, signal, anchor
	local disabled = false
	local function disconnect()
		if signal then signal:Disconnect(); signal = nil end
	end
	local function dispose()
		disconnect()
		if anchor then anchor:Destroy(); anchor = nil end
		writer = nil
	end
	function out.play(owner, onUnusable)
		if disabled then return false end
		local rs = game:GetService("RunService")
		if not rs:IsStudio() then return false end
		disconnect()
		local ok, failure = pcall(function()
			if not writer then
				anchor = Instance.new("Folder")
				anchor.Name = "RebirthR1LocalCue"
				anchor.Parent = game:GetService("SoundService")
				writer = Instance.new("AudioStreamWriter")
				writer.Layout = Enum.AudioChannelLayout.Mono
				writer.Parent = anchor
				local device = Instance.new("AudioDeviceOutput")
				device.Parent = anchor
				local wire = Instance.new("Wire")
				wire.SourceInstance = writer
				wire.TargetInstance = device
				wire.Parent = anchor
				assert(writer.SampleRate == rate, "Unexpected Studio sample rate")
				if owner then owner.Destroying:Once(dispose) end
			end
			if not wave then
				wave = buffer.create(len * 4)
				for i = 0, len - 1 do buffer.writef32(wave, 4 * i, sample(i / rate)) end
			end
			local cursor, started = 0, os.clock()
			local function pump()
				if not writer or cursor >= len then disconnect(); return end
				if os.clock() - started > (cursor == 0 and 0.35 or 2.0) then
					disconnect()
					if cursor == 0 and onUnusable then onUnusable() end
					return
				end
				local opened, space = pcall(function() return writer:Space() end)
				if not opened then
					if owner then owner:SetAttribute("RebirthCueUnavailable", tostring(space)) end
					local async = signal ~= nil
					dispose(); disabled = true
					if cursor == 0 and async and onUnusable then onUnusable() end
					return
				end
				local count = math.min(space, len - cursor)
				if count <= 0 then return end
				local chunk = buffer.create(count * 4)
				buffer.copy(chunk, 0, wave, cursor * 4, count * 4)
				local success, wrote = pcall(function() return writer:Write({chunk}) end)
				if not success or type(wrote) ~= "number" then
					if owner then owner:SetAttribute("RebirthCueUnavailable", tostring(wrote)) end
					local async = signal ~= nil
					dispose(); disabled = true
					if cursor == 0 and async and onUnusable then onUnusable() end
					return
				end
				cursor += math.clamp(wrote, 0, count)
				if owner and cursor > 0 then owner:SetAttribute("RebirthCueFrames", cursor) end
				if cursor >= len then disconnect() end
			end
			pump()
			if disabled then error("Rebirth cue writer rejected frames") end
			if cursor < len then signal = rs.Heartbeat:Connect(pump) end
		end)
		if not ok then
			if owner and not owner:GetAttribute("RebirthCueUnavailable") then owner:SetAttribute("RebirthCueUnavailable", tostring(failure)) end
			dispose(); disabled = true; return false
		end
		return true
	end
	return out
end)()
