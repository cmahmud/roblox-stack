-- Local Signal 02, optional accessible garden adjustment. Only the three
-- Blue Heron lane trees and their registered canopy parts may translate.
local Q=assert(workspace:FindFirstChild("CCWorld02Signal"))
assert(Q:GetAttribute("SignalAuthor")=="LanternSteps02" and game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Build 02 local Edit branch only")
if Q:GetAttribute("LoftPathClearance")=="B" then return "already widened" end
local bank=assert(Q:FindFirstChild("Light plaque",true)).Parent
local staged={}
for _,a in ipairs({{-76.4,-61.5,2.77,1.45},{-68.3,-61.1,2.77,.90},{-57,-83.1,1.13,1.39}}) do
 for _,b in ipairs({{"Greenheart trunk",0,0},{"Clipped crown",0,0},{"Offset leaf mass",-1.22,.64},{"Back branch",1.49,-.76}}) do
  local x,z=a[1]+b[2]*a[4],a[2]+b[3]*a[4]
  local found=0
  for _,part in ipairs(bank:GetChildren()) do
   if part.Name==b[1] and part:IsA("Part") and math.abs(part.Position.X-x)<.01 and math.abs(part.Position.Z-z)<.01 then
    assert(part.Anchored);found+=1;table.insert(staged,{part,Vector3.new(0,0,a[3])})
   end
  end
  assert(found==1,"Tree registration mismatch")
 end
end
assert(#staged==12)
for _,q in ipairs(staged) do q[1].CFrame=q[1].CFrame+q[2] end
Q:SetAttribute("LoftPathClearance","B")
return {treeGroups=3,partsMoved=#staged}

