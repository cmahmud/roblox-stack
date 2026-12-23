-- The server publishes one immutable epoch, not a network stream of clock or particle updates.
-- Each client renders the same phase. No weather outcome is used by gameplay.
local Rep = game:GetService("ReplicatedStorage")
local clock = Instance.new("Folder")
clock.Name = "CCWeather02"
assert(not Rep:FindFirstChild(clock.Name), "Only one CCWeatherServer may own the tide clock")
clock:SetAttribute("PeriodSeconds", 900)
clock:SetAttribute("StartHour", 14.7)
clock:SetAttribute("Epoch", workspace:GetServerTimeNow())
clock.Parent = Rep
