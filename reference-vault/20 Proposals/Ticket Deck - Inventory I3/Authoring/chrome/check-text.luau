-- Optional read-only Play-mode check. Run on the client after layout settles.
local player=game:GetService("Players").LocalPlayer
if not player then return "Run on client" end
local inv=player.PlayerGui:FindFirstChild("InventoryStudio",true)
if not inv or not inv.Visible then return "Open Inventory" end
local checked,failures,samples=0,{},{}
for _,l in ipairs(inv:GetDescendants()) do
 if not l:IsA("TextLabel") or l.Text=="" then continue end
 local p=l
 local active=true
 while p and p~=inv do
    if p:IsA("GuiObject") and not p.Visible then active=false;break end
    p=p.Parent
 end
 if not active then continue end
 checked+=1
 local bounds=l.TextBounds
 local size=l.AbsoluteSize
 local row=l.Name..": "..l.Text.." "..tostring(bounds).."/"..tostring(size)
 if not l.TextFits or bounds.X>size.X+1 or bounds.Y>size.Y+1 then failures[#failures+1]=row end
 if l.Name=="ItemName" and (#samples<3 or l.Text:find("Eclipse")) then samples[#samples+1]=row end
end
return {count=checked,failures=failures,samples=samples}
