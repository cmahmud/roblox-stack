assert(workspace:GetAttribute("CCWorldBuild")==3 and game.PlaceId==0 and not game:GetService("RunService"):IsRunning())
local g=assert(workspace:FindFirstChild("CCWorld03OldCreek"))
local n=0
for _,p in ipairs(g:GetChildren()) do if p:IsA("BasePart") and p.Name=="Red barrel roof course" then assert(not p.CanCollide);p.CanQuery=true;n+=1 end end
assert(n==8)
return {roofQueries=n,solidChanges=0}
