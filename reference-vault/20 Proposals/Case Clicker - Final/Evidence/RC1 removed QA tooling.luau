-- Archived QA tooling removed from Case Clicker - Final v1.5 (RC1).
-- Source: Studio Test Build/Case Clicker - Final.rbxlx (v1.4, SHA-256 666962564f0889c56f27197c40f857e65087d152809a2262c85491554b7ff4ed)
-- Do NOT include in release builds. Keep solely for building a separate future test fixture.

-- [11_TicketDeckV4.client.luau:650-655] q3ApplyJumpState
local function q3ApplyJumpState(st)
	if st.mode == "q3" then
		st.qualified = true
		st.charges = 0
	end
end


-- [11_TicketDeckV4.client.luau:727-736] q3RecordOpening baseline-mode freeze branch
	-- In baseline mode, Q3 progression is completely frozen (no discoveries, rarities, qualification, or credit).
	if st.mode ~= "q3" then
		return {
			newDiscovery = false,
			justQualified = false,
			credited = 0,
			charges = st.charges,
			qualified = st.qualified,
		}
	end

-- [11_TicketDeckV4.client.luau:865-873] q3DumpLog
local function q3DumpLog()
	local out = table.create(q3LogCount)
	local start = q3LogCount < Q3_LOG_CAP and 1 or (q3LogHead % Q3_LOG_CAP) + 1
	for i = 1, q3LogCount do
		local idx = ((start - 1 + i - 1) % Q3_LOG_CAP) + 1
		out[i] = q3LogBuf[idx]
	end
	return out
end

-- [11_TicketDeckV4.client.luau:884-897] q3PublicState
local function q3PublicState()
	local rank = q3GetClickRank()
	local bonus = q3BonusForRank(rank)
	return {
		mode = q3State.mode,
		qualified = q3State.qualified,
		discoveries = q3State.discoveryCount,
		rarities = q3State.rarityCount,
		charges = q3State.charges,
		rank = rank,
		bonus = bonus,
		cash = balance,
	}
end

-- [11_TicketDeckV4.client.luau:914-930] Q3QABar / Q3QAMode / Q3QAJump UI
local q3QaBar, q3QaModeBtn, q3QaJumpBtn
if RS:IsStudio() then
	q3QaBar = frame(root, "Q3QABar", ink, 1)
	q3QaBar.ZIndex = 8
	q3QaModeBtn = button(q3QaBar, "Q3QAMode")
	q3QaModeBtn.BackgroundColor3 = tone
	q3QaModeBtn.BackgroundTransparency = 0.22
	local ml = label(q3QaModeBtn, "Txt", "QA: Q3", "bold", 10, green)
	scale(ml, 0, 0, 1, 1)
	local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 4); mc.Parent = q3QaModeBtn
	q3QaJumpBtn = button(q3QaBar, "Q3QAJump")
	q3QaJumpBtn.BackgroundColor3 = tone
	q3QaJumpBtn.BackgroundTransparency = 0.22
	local jl = label(q3QaJumpBtn, "Txt", "QA: JUMP", "bold", 10, gold)
	scale(jl, 0, 0, 1, 1)
	local jc = Instance.new("UICorner"); jc.CornerRadius = UDim.new(0, 4); jc.Parent = q3QaJumpBtn
end

-- [11_TicketDeckV4.client.luau:941-955] q3RefreshHud (QA button portion)
local function q3RefreshHud()
	local isQ3 = q3State.mode == "q3"
	q3StatusLabel.Text = q3FormatHudText(compact)
	q3StatusLabel.TextColor3 = q3State.qualified and (q3State.charges > 0 and green or gold) or subtle
	if q3QaModeBtn then
		local t = q3QaModeBtn:FindFirstChild("Txt")
		if t then
			t.Text = isQ3 and "QA: Q3" or "QA: BASE"
			t.TextColor3 = isQ3 and green or subtle
		end
	end
	local show = wal.Visible
	q3StatusLabel.Visible = isQ3 and show
	if q3QaBar then q3QaBar.Visible = show end
end

-- [11_TicketDeckV4.client.luau:1282-1296] q3QaBar layout
		if q3QaBar then
			local bw1,bw2,bgap,bh=62,62,4,16
			local barW=bw1+bgap+bw2
			local barX=math.clamp(w-barW-8,8,math.max(8,w-barW-8))
			local barY=statusY
			-- Avoid overlapping Q3Status on narrow phone portrait: place cleanly underneath it.
			if barX<statusX+statusW+4 then
				barX=math.floor((w-barW)/2)
				barY=statusY+statusH+2
				if barY+bh>yy-4 then barY=math.max(2,wy-bh-2) end
			end
			box(q3QaBar,barX,barY,barW,bh)
			box(q3QaModeBtn,0,0,bw1,bh)
			box(q3QaJumpBtn,bw1+bgap,0,bw2,bh)
		end

-- [11_TicketDeckV4.client.luau:10985-11040] Q3QA BindableFunction, q3SetMode, q3JumpLateSnapshot, button handlers
if RS:IsStudio() then
	local function q3SetMode(nextMode)
		if nextMode ~= "baseline" and nextMode ~= "q3" then return q3PublicState() end
		local prev = q3State.mode
		if prev ~= nextMode then
			q3CloseActiveOpen("interrupted")
			q3State.mode = nextMode
			q3Log("mode_change", {from = prev, to = nextMode})
		end
		q3RefreshHud()
		return q3PublicState()
	end
	local function q3JumpLateSnapshot()
		if upgrade.model and upgrade.model.levels then
			upgrade.model.levels.click = 300
			upgrade.model.levels.speed = 50
		end
		q3ApplyJumpState(q3State)
		balance = 10000000
		sf:SetAttribute("Balance", balance)
		tween(vv, {Value = balance}, 0)
		q3CloseActiveOpen("interrupted")
		q3Log("qa_jump", {rank = 300, speed = 50, qualified = q3State.qualified, charges = q3State.charges, cash = balance})
		if upgrade.active and upgrade.refresh then upgrade.refresh() end
		q3RefreshHud()
		return q3PublicState()
	end
	if q3QaModeBtn then
		q3QaModeBtn.Activated:Connect(function()
			q3SetMode(q3State.mode == "q3" and "baseline" or "q3")
		end)
	end
	if q3QaJumpBtn then
		q3QaJumpBtn.Activated:Connect(function()
			q3JumpLateSnapshot()
		end)
	end
	local qaParent = script.Parent or pg
	local existingQa = qaParent:FindFirstChild("Q3QA")
	if existingQa then existingQa:Destroy() end
	local qaFn = Instance.new("BindableFunction")
	qaFn.Name = "Q3QA"
	qaFn.OnInvoke = function(action, arg)
		if action == "mode" then
			return q3SetMode(arg)
		elseif action == "jump" then
			return q3JumpLateSnapshot()
		elseif action == "dump" then
			return q3DumpLog()
		elseif action == "state" then
			return q3PublicState()
		end
		return nil
	end
	qaFn.Parent = qaParent
end


-- [Removed boot guards]
-- 01_CCLiveCatalogueL9.client.luau:1-2
-- local RunService=game:GetService("RunService")
-- if not RunService:IsStudio() or game.PlaceId~=0 then return end
-- 11_TicketDeckV4.client.luau:8
-- if not RS:IsStudio() or game.PlaceId~=0 then return end
-- 11_TicketDeckV4.client.luau:4980
-- if not RS:IsStudio() or game.PlaceId~=0 then return nil,"Catalogue is available only in the local Studio playtest." end
