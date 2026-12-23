assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Requires a stopped local development place")
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==3,"Requires CCWorldBuild 3 branch")
assert(W:FindFirstChild("CCWorld02Signal") and W:FindFirstChild("CCWorld02Heritage") and W:FindFirstChild("CCWorld02Parasol"),"Requires existing settlement layers")
local T=W.Terrain
local V=Vector3.new
local M=Enum.Material
assert(W:GetAttribute("CC03TarnMeadow") and not W:GetAttribute("CC03TarnFirs"),"Requires meadow pass")
local group=assert(W:FindFirstChild("CCWorld03Treeline"))
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={T}
local points={{28,-206,18},{41,-211,16},{52,-193,13},{40,-200,20},{121,-207,22},{115,-195,15},{128,-204,12},{10,-177,14}}
local pool={4,35,24,18,33,31,16,10,20,29,39,9,5,46,44}
local moved=0
for _,p in ipairs(points) do
 local hit=W:Raycast(V(p[1],100,p[2]),V(0,-140,0),params)
 if hit and hit.Instance==T and hit.Material~=M.Water and hit.Position.Y>1 and hit.Normal.Y>.43 then
  local g
  while not g and #pool>0 do
   local n=table.remove(pool,1)
   g=group:FindFirstChild("Valley fir "..n)
  end
  if g then
   local stem=g:FindFirstChild("Rooted heartwood")
   local originalH=(stem.Size.Y-3)/.62
   local scale=p[3]/originalH
   g:ScaleTo(scale)
   local feet=stem.Position-V(0,stem.Size.Y/2,0)
   local pos=hit.Position-V(0,math.min(3*scale,2.55),0)
   g:PivotTo(g:GetPivot()+(pos-feet))
   g:SetAttribute("TarnCove",true)
   moved+=1
  end
 end
end
W:SetAttribute("CC03TarnFirs",moved)
return {moved=moved,added=0}

