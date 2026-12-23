local t=assert(workspace:FindFirstChild("CCWorld02Heritage"))
assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning())
t:FindFirstChild("03 / Dyers' Common"):SetAttribute("EvidenceScope","Original social court and joinery. Maple stands reinterpret CT17 colour masses.")
t:FindFirstChild("04 / Cinder viaduct"):SetAttribute("EvidenceScope","Original upper lookout and lower apron. CT18/19 footage is not ID-verified.")
t:SetAttribute("ObservedHistoricalFeatures","Broad dark square-post crossing over blue water; red and gold masses (2017 linked footage)")
t:SetAttribute("OriginalAdditions","Viaduct, pale lower apron, maple stands, Dye House, return loop, headrace, benches and shoreline")
return t:GetAttribute("ObservedHistoricalFeatures")

