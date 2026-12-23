return function(parent)
 local W=workspace;local T=W.Terrain
 local tree=W["CC05 Expansion"].woods:FindFirstChild("Kettle fir 4",true)
 if not tree then return {held="tree not found"} end
 local p=tree:FindFirstChild("Golden bole")
 if not p or not p:IsA("BasePart") or (p.Position-Vector3.new(200,18.89,17)).Magnitude>.3 then return {held="unexpected tree identity"} end
 local R=RaycastParams.new();R.FilterType=Enum.RaycastFilterType.Include;R.FilterDescendantsInstances={T};R.IgnoreWater=false
 local bottom=p.Position-p.CFrame.UpVector*p.Size.Y*.5
 local hit=W:Raycast(bottom+Vector3.new(0,1.5,0),Vector3.new(0,-16,0),R)
 if not hit or hit.Material==Enum.Material.Water then return {held="no dry native footing"} end
 local len=(bottom.Y-hit.Position.Y+.48)/p.CFrame.UpVector.Y
 if len<.7 or len>9 then return {held="extension outside safe range",studs=len} end
 p.CFrame=p.CFrame*CFrame.new(0,-len*.5,0);p.Size+=Vector3.new(0,len,0)
 return {rooted=1,extension=len,ground=hit.Position.Y}
end
