assert(workspace:GetAttribute("CCWorldBuild")==3 and game.PlaceId==0 and not game:GetService("RunService"):IsRunning())
local g=assert(workspace:FindFirstChild("CCWorld03OldCreek"))
local count=0
local tr=assert(g:FindFirstChild("Climb to the old tower"))
assert(tr:IsA("TrussPart") and math.abs(tr.Position.Z-48.55)<.03)
for _,p in ipairs(g:GetChildren()) do
 if p.Name=="Climb to the old tower" or p.Name=="Varnished ladder stile" or p.Name=="Round ladder rung" then p.Position+=Vector3.new(-.18,0,1.55);count+=1 end
 if p.Name=="Wood waterwheel hub" then p.CFrame=CFrame.new(p.Position) end
end
assert(count==14)
return {movedLadderDetails=count,clearLowerDoor=true,axleAligned="X"}
