assert(workspace:GetAttribute("CCWorldBuild")==4 and game.PlaceId==0)
local bad,n,c,named=0,0,0,{}
local examples={}
for _,p in ipairs(workspace:GetDescendants()) do
 if p:IsA("BasePart") and p~=workspace.Terrain then
  n+=1
  if p.CanCollide then
   c+=1
   if p.Transparency>=.95 then 
    bad+=1
    if #examples<12 then table.insert(examples,p:GetFullName()) end
   end
  end
 end
end
for _,p in ipairs(workspace:GetChildren()) do if p.Name:sub(1,9)=="CCWorld04" then named[p.Name]=#p:GetDescendants() end end
return {authoredNativeParts=n,visibleSolidParts=c,invisibleSolidParts=bad,examples=examples,groups=named}
