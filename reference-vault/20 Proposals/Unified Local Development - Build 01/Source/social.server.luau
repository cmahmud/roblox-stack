-- Disposable local social seating; no lobby traversal, data access, or monetization.
local RS=game:GetService("RunService")
if not RS:IsStudio() or game.PlaceId~=0 then return end
local World=workspace:WaitForChild("CC Expansion")
local group=Instance.new("Folder");group.Name="Local Social Seats";group.Parent=World
local seats={
 {"Chart yard • west",57.5,2.15,9.4,20},{"Chart yard • east",63.1,2.15,9.2,155},
 {"Quay outlook",67.1,2.15,1,90},{"Parasol south seat",99,2.15,64.7,0},{"Parasol north seat",99,2.15,59.3,180},
 {"Golden canopy north",122.8,2.15,71.4,0},{"Golden canopy south",122.8,2.15,65.8,180},
}
for _,x in ipairs(seats) do
 local seat=Instance.new("Seat");seat.Name=x[1];seat.Size=Vector3.new(2.03,.14,.64)
 seat.CFrame=CFrame.new(x[2],x[3],x[4])*CFrame.Angles(0,math.rad(x[5]),0)
 seat.Anchored=true;seat.Transparency=1;seat.CanCollide=false;seat.CanTouch=false;seat.CanQuery=false;seat.Parent=group
 local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Sit";prompt.ObjectText=x[1]
 prompt.MaxActivationDistance=6.5;prompt.RequiresLineOfSight=false;prompt.Parent=seat
 prompt.Triggered:Connect(function(player)
  local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
  if not c or not h or h.Health<=0 or h.SeatPart or not r or (r.Position-seat.Position).Magnitude>7.5 or seat.Occupant then return end
  seat:Sit(h)
 end)
 seat:GetPropertyChangedSignal("Occupant"):Connect(function() prompt.Enabled=seat.Occupant==nil end)
end
