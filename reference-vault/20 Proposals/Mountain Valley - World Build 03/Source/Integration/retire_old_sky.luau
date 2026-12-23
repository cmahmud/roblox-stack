assert(workspace:GetAttribute("CCWorldBuild")==3 and game.PlaceId==0 and not game:GetService("RunService"):IsRunning())
local w=assert(workspace:FindFirstChild("Signal Pier | Separate Environment Art Test"))
local r={}
for _,x in ipairs(w:GetDescendants()) do
 if x:IsA("BasePart") and x.Name=="Classic abstract sky block" then table.insert(r,x) end
end
assert(#r==10,"Check exact legacy sky blocks")
for _,p in ipairs(r) do
 p.Transparency=1;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
 p:SetAttribute("CCWorld03RetiredLegacySky",true)
end
return {retiredInCopy=#r}
