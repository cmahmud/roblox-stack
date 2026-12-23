--!strict
-- Original, independent interaction sample. No game dependencies or services beyond local UI.
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Signal = {}
local motion = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local restColor, activeColor = Color3.fromRGB(40, 83, 74), Color3.fromRGB(149, 80, 42)

-- Some isolated test runtimes omit this read-only Roblox client preference.
local function reducedMotion(): boolean
	local ok, value = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return ok and value == true
end
function Signal.bind(screen: ScreenGui)
	local canvas = screen:WaitForChild("Canvas") :: Frame
	local card = canvas:WaitForChild("Card") :: Frame
	local content = card:WaitForChild("Content")
	local button = content:WaitForChild("Button") :: TextButton
	local caption = button:WaitForChild("Caption") :: TextLabel
	local message = content:WaitForChild("Message") :: TextLabel
	local current: Tween? = nil
	local active = false

	local function draw(instant: boolean)
		if current then
			current:Cancel()
			current = nil
		end
		local target = if active then activeColor else restColor
		caption.Text = if active then "Reset signal" else "Test signal"
		message.Text = if active then "Signal active." else "Waiting for a signal."
		if instant or screen:GetAttribute("ReduceMotion") == true or reducedMotion() then
			button.BackgroundColor3 = target
		else
			local tween = TweenService:Create(button, motion, { BackgroundColor3 = target })
			current = tween
			tween:Play()
		end
	end
	local function toggle()
		active = not active
		draw(false)
	end
	draw(true)
	local click = button.Activated:Connect(toggle)
	local reduced = GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
		if reducedMotion() then
			draw(true)
		end
	end)
	local override = screen:GetAttributeChangedSignal("ReduceMotion"):Connect(function()
		if screen:GetAttribute("ReduceMotion") then
			draw(true)
		end
	end)
	screen.Destroying:Once(function()
		click:Disconnect()
		reduced:Disconnect()
		override:Disconnect()
		if current then
			current:Cancel()
		end
	end)
	return toggle
end
return Signal
