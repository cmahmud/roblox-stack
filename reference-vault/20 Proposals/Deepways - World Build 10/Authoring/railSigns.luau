-- Both faces of each nameplate need to clear the .63 stud spandrels.
assert(workspace:GetAttribute("CCWorldDeepways")==10 and game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning())
local line=workspace["CC10 Deepways"].rail.Undercroft
local edits={}
for _,key in {"A","B"} do
	for _,p in line[key].Headwall:GetChildren() do
		if p.Name=="Each way" or p.Name=="Halt" or p.Name=="Fillet" then
			assert(p:IsA("BasePart") and not p.CanCollide and not p.CanQuery)
			local thick=p.Name=="Fillet" and 0.84 or 0.78
			edits[p]=Vector3.new(p.Size.X,p.Size.Y,thick)
		end
	end
end
local n=0
for _ in edits do n+=1 end
assert(n==12)
for p,size in edits do p.Size=size end
return "thickened four station boards and eight fillets; two-sided letters clear braces"
