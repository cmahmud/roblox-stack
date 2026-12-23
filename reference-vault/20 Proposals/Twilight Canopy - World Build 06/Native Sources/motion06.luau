local CS=game:GetService("CollectionService")
local states,results={},{other={clouds=0,leafCount=0,sporeCount=0,cloudMove=0,leafMove=0,sporePulse=0}}
task.wait(.45)
for _,tag in {"CC05Sway","CC05Fall","CC05Glow","CC06Rustle","CC06Spore","CC06Brook"} do
 local r={total=0,changed=0,bad=0};results[tag]=r
 for _,p in CS:GetTagged(tag) do
  if p:IsA("BasePart") and p:IsDescendantOf(workspace) then
   r.total+=1;if p.CanCollide then r.bad+=1 end
   states[p]={r,p.CFrame,p.Size,p.Transparency}
  end
 end
end
local pool=workspace:FindFirstChild("CC06 Wind and pollen")
local see={}
if pool then
 for _,p in pool:GetDescendants() do if p:IsA("BasePart") then see[p]={p.CFrame,p.Transparency,p.Size} end end
end
task.wait(.8)
for p,s in pairs(states) do if p.CFrame~=s[2] or p.Size~=s[3] or p.Transparency~=s[4] then s[1].changed+=1 end end
for p,s in pairs(see) do
 local r=results.other;local k=string.lower(p.Name)
 if k=="stratus" or string.find(k,"cloud") then r.clouds+=1;if p.CFrame~=s[1] then r.cloudMove+=1 end
 elseif string.find(k,"leaf") then r.leafCount+=1;if p.CFrame~=s[1] and p.Transparency<1 then r.leafMove+=1 end
 elseif string.find(k,"spore") then r.sporeCount+=1;if (p.Transparency~=s[2] or p.Size~=s[3]) and p.Transparency<1 then r.sporePulse+=1 end end
end
return results
