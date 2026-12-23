-- Highwild • rock drake, glacial wyvern and storm kite.
-- A sidecar rig: no reparenting, replacement or edits to Deepwild's original geometry.
return function(parent)
	local V, F, A, M = Vector3.new, CFrame.new, CFrame.Angles, Enum.Material
	assert(
		workspace:GetAttribute("CCWorldHighwild") == 9 and not game:GetService("RunService"):IsRunning(),
		"Highwild edit copy only"
	)
	local root = workspace["CC08 Deepwild"].elder.Elders
	local report = { parts = 0, solid = 0, dens = 0 }
	local function group(name)
		local model = Instance.new("Model")
		model.Name = name
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		model.Parent = parent
		return model
	end
	local function shape(g, j, n, cf, sz, c, wedge, lit)
		local p = Instance.new(wedge and "WedgePart" or "Part")
		p.Name = n
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Material = lit and M.Neon or M.SmoothPlastic
		p.Color = Color3.fromHex(c)
		p.Size = sz
		if j then
			p.CFrame = j:GetAttribute("Rest") * cf
			p:SetAttribute("Joint", j.Name)
			p:SetAttribute("Offset", cf)
		else
			p.CFrame = cf
			p.Transparency = 1
		end
		p.Parent = g
		report.parts += 1
		return p
	end
	for _, name in { "Caldera", "Hoarfrost", "Cumulon" } do
		local m = root[name]
		assert(m:GetAttribute("Home") and m.LeftWing.Thumb and m.RightWing.Thumb and m.Caudal6.Fin and m.Skull.Iris)
		report.dens += 1
		local g = group(name)
		local function part(j, n, cf, sz, c, w, l)
			return shape(g, m[j], n, cf, sz, c, w, l)
		end
		local function sweep(j, n, p, q, w, h, c, l)
			return part(j, n, CFrame.lookAt((p + q) * 0.5, q), V(w, h, (q - p).Magnitude + 0.09), c, false, l)
		end
		local fire = name == "Caldera"
		local ice = name == "Hoarfrost"
		local hue = fire and "922B27" or ice and "78C6EA" or "664CB5"
		local bright = fire and "FFC061" or ice and "E4FBFE" or "FFE791"
		local dark = fire and "422134" or ice and "285484" or "302451"
		local scale = fire and "EF6A35" or ice and "A5E4F1" or "AF87E5"
		for _, s in { -1, 1 } do
			local side = s == -1 and "Left" or "Right"
			-- The lower jaw gets a hinge scale and a saddle stripe; the brow can close in sleep.
			part("Skull", "Lid", F(s * 3.09, 0.96, -3.55) * A(0.05, 0, 0), V(0.22, 0.36, 1.38), hue)
			part("Jaw", "Jaw hinge", F(s * 1.88, -0.29, -0.58) * A(0.21, 0, 0), V(0.59, 0.99, 1.98), dark)
			part(
				"Chest",
				"Collar scale",
				F(s * 2.60, 0.48, -6.83) * A(0.67, 0.13 * s, 0.23 * s),
				V(1.22, 1.58, 3.29),
				bright,
				true
			)
			if fire then
				-- Volcanic ram: a shovel nose, heavy mantle and split glowing tail hammer.
				sweep("Skull", "Cheek guard", V(s * 2.26, -0.5, -1.86), V(s * 4.37, -1.18, 1.23), 1.31, 1.63, hue)
				sweep("Skull", "Jaw tusk", V(s * 4.33, -1.17, 1.09), V(s * 4.62, -0.72, 3.23), 0.59, 0.74, bright)
				for i = 1, 3 do
					part(
						"Chest",
						"Obsidian mantle",
						F(s * (3.66 - i * 0.13), 2.59 - (i - 1) * 0.39, -5.18 + i * 2.7)
							* A(-0.32, -s * 0.27, -s * 0.51),
						V(1.69, 3.72 - i * 0.36, 4.71),
						i == 1 and dark or hue,
						true
					)
				end
				part("Caudal6", "Cinder club", F(s * 0.86, 0.13, 3.76) * A(0, s * 0.29, 0), V(1.42, 1.92, 3.61), dark)
				part(
					"Caudal6",
					"Flame blade",
					F(s * 1.54, 0.34, 4.02) * A(0, s * 0.38, -s * 0.83),
					V(0.63, 3.27, 3.59),
					scale,
					true
				)
				part(
					"Caudal6",
					"Ember seam",
					F(s * 1.72, 0.66, 4.04) * A(0, s * 0.35, -s * 0.8),
					V(0.28, 2.75, 1.97),
					bright,
					true,
					true
				)
			elseif ice then
				-- Glacial wyvern: layered cheek sails, throat ruff and two ribbon streamers.
				for i = 1, 3 do
					part(
						"Skull",
						"Frost sail",
						F(s * (2.45 + i * 0.42), 1.51 - i * 0.72, 0.84) * A(0.04 - i * 0.19, s * 0.52, 0.33 * s),
						V(0.53, 1.96, 4.89 + i * 0.78),
						i == 2 and "68AEDB" or bright,
						true
					)
				end
				sweep("Skull", "Feelers", V(s * 1.86, -0.44, -6.95), V(s * 4.44, -1.29, -3.25), 0.20, 0.22, bright)
				sweep("Skull", "Rime ribbon", V(s * 4.44, -1.29, -3.25), V(s * 5.07, -0.19, 0.91), 0.12, 0.14, scale)
				for i = 1, 3 do
					part(
						"Caudal" .. (i + 2),
						"Keel fringe",
						F(s * (1.54 - i * 0.19), 0.23, 1.84) * A(-0.24, 0.46 * s, -1.02 * s),
						V(0.41, 2.87, 3.93),
						i == 2 and hue or bright,
						true
					)
				end
				sweep("Caudal6", "Ice streamer", V(s * 2.34, 0.1, 5.92), V(s * 3.29, 1.71, 7.14), 0.38, 0.29, scale)
				part(
					"Caudal6",
					"Frost vane",
					F(s * 3.23, 1.63, 6.97) * A(-0.79, s * 0.34, -s * 0.21),
					V(0.31, 1.15, 2.10),
					bright,
					true
				)
			else
				-- Storm kite: split gold whiskers, piebald neck, forked pinions, lightning rudder.
				local cheek = V(s * 2, -0.57, -6.41)
				local kink = V(s * 5.38, -1.14, -4)
				sweep("Skull", "Thunder whisker", cheek, kink, 0.31, 0.34, bright)
				sweep("Skull", "Thunder thread", kink, V(s * 6.04, 0.14, -1.55), 0.18, 0.18, bright, true)
				for i = 1, 3 do
					part(
						"Chest",
						"Sickle plume",
						F(s * (2.44 + i * 0.32), 1.82 - (i - 1) * 0.7, -5.71 + i * 0.41) * A(-0.23, s * 0.55, s * 0.47),
						V(0.81, 2.17, 5.16),
						i == 2 and bright or hue,
						true
					)
				end
				-- Vanes follow the distal wrist joint, not the less mobile shoulder.
				local wing = side .. "Wing"
				local tip = V(s * 36, 1.29, -0.52)
				local corner = V(s * 21.6, 0.48, 9.51)
				for i = 1, 3 do
					local anchor = V(s * 12.8, 4.3, -4.45):Lerp(tip, 0.29 + i * 0.16)
					sweep(
						wing,
						"Forked pinion",
						anchor,
						anchor + V(s * (3.7 + i * 0.11), -0.42, 2.89 - i * 0.55),
						0.68,
						0.32,
						i == 1 and scale or bright
					)
				end
				sweep(wing, "Storm finger", corner, corner + V(s * 3.31, -0.36, 2.42), 0.56, 0.34, bright)
				sweep("Caudal6", "Kite barb", V(s * 2.34, 0.1, 5.92), V(s * 1.25, 0.64, 4.35), 0.48, 0.32, bright)
				sweep(
					"Caudal6",
					"Kite spark",
					V(s * 1.25, 0.64, 4.35),
					V(s * 1.41, 0.13, 8.36),
					0.34,
					0.3,
					bright,
					true
				)
			end
		end
		if fire then
			part("Skull", "Shovel beak", F(0, -0.26, -7.5) * A(0.17, math.pi, 0), V(3.71, 1.48, 2.1), dark, true)
			part("Skull", "Nasal horn", F(0, 1.02, -6.25) * A(-0.34, 0, 0), V(0.91, 2.38, 1.61), bright, true)
		elseif ice then
			part("Skull", "Glass crown", F(0, 2.45, -1.39) * A(-0.56, 0, 0), V(0.72, 3.96, 3.25), bright, true)
		else
			part("Skull", "Storm crest", F(0, 2.51, -1.36) * A(-0.62, 0, 0), V(0.89, 3.4, 4.65), scale, true)
		end
		g:SetAttribute("Species", fire and "Volcanic ram" or ice and "Glacial wyvern" or "Storm kite")
		report[name] = #g:GetChildren()
	end
	-- One reusable set of local spectacle parts. No connection to real players or fish.
	local fx = group("Reedglass")
	local pool = V(104, -4, 154)
	local function effect(n, sz, c, w, l)
		return shape(fx, nil, n, F(pool), sz, c, w, l)
	end
	effect("Fish", V(1.1, 1.27, 3.58), "F6BC52")
	effect("Belly", V(0.93, 0.61, 3.24), "FFF2BF")
	effect("Fin", V(0.3, 1.86, 1.83), "E37043", true)
	for i = 1, 2 do
		effect("Eye" .. i, V(0.17, 0.34, 0.32), "2C2950")
	end
	for i = 1, 10 do
		effect("Spray" .. i, V(0.28, 0.58, 0.41), i % 2 == 1 and "AEECF6" or "E8FFFF")
		effect("Break" .. i, V(0.69, 0.72, 3.35), "FFE3C3", true, true)
	end
	fx:SetAttribute("Pool", pool)
	parent:SetAttribute("Edition", 9)
	parent:SetAttribute("AddedParts", report.parts)
	return report
end
