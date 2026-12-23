return function(parent)
 local W=workspace
 local t=W.Terrain
 local trails=assert(W["CC06 Twilight"]:FindFirstChild("Grounded passages"))
 local R=RaycastParams.new()
 R.FilterType=Enum.RaycastFilterType.Include;R.FilterDescendantsInstances={t,W["CC05 Expansion"]["Land routes"]};R.RespectCanCollide=true;R.IgnoreWater=true
 local V=Vector3.new
 local stats={set=0,already=0,steepOrOdd=0,min=0,max=0}
 for _,q in ipairs(W["CC05 Expansion"]["Land routes"]:GetChildren()) do
  if q:IsA("Part") and q.Shape==Enum.PartType.Cylinder and (q.Name=="Lake shore clay stepping disc" or q.Name=="Old peach path marker") and not q.CanCollide then
   local c=q.Position
   local found=W:Raycast(c+V(0,3,0),V(0,-6.2,0),R)
   if found and found.Normal.Y>.87 then
    local lo,hi=found.Position.Y,found.Position.Y;local m=math.min(q.Size.Y,q.Size.Z)*.4
    for _,p in {V(m,0,0),V(-m,0,0),V(0,0,m),V(0,0,-m)} do
     local h=W:Raycast(c+p+V(0,3,0),V(0,-6.2,0),R)
     if h then lo=math.min(lo,h.Position.Y);hi=math.max(hi,h.Position.Y) else lo=-math.huge end
    end
    local delta=found.Position.Y+.036-c.Y
    if hi-lo<.42 and delta>=-.6 and delta<=1.6 then
     stats.min=math.min(stats.min,delta);stats.max=math.max(stats.max,delta)
     if math.abs(delta)>.016 then
      local nx=found.Normal
      local ny=(q.CFrame.UpVector-nx*q.CFrame.UpVector:Dot(nx)).Unit
      q.CFrame=CFrame.fromMatrix(V(c.X,found.Position.Y+.034,c.Z),nx,ny);stats.set+=1
     else stats.already+=1 end
    else stats.steepOrOdd+=1 end
   else stats.steepOrOdd+=1 end
  end
 end
 return stats
end
