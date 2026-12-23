local g=assert(workspace.CCWorld02Parasol:FindFirstChild("New east garden • original extension"):FindFirstChild("Sandstone garden colonnade"))
assert(not g:GetAttribute("CCHeadroomReview"),"Already repaired")
for _, p in ipairs(g:GetChildren()) do
 if p.Name=="Chiseled basin edge" then error("Wrong art scope") end
 if p.Name=="Deep slate cornice" or p.Name=="Carved capital" or p.Name=="Visible cedar shade joist" then p.Position+=Vector3.new(0,3.3,0)
 elseif p.Name=="Masonry column" then p.Position+=Vector3.new(0,1.65,0);p.Size+=Vector3.new(0,3.3,0) end
end
g:SetAttribute("CCHeadroomReview",true)
return {minimumHeadroom=7.87}
