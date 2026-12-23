local function prepareMannequin(rig,id,slot,kind)
 if typeof(rig)~="Instance" or not rig:IsA("Model") or rig.Parent~=nil then return nil,"invalid model" end
 local animate=rig:FindFirstChild("Animate")
 if animate and animate:IsA("LocalScript") and animate.Parent==rig then
  for _,child in ipairs(animate:GetDescendants()) do
   if child:IsA("LuaSourceContainer") or child:IsA("Tool") or child:IsA("WrapLayer") then return nil,"unsafe Animate child" end
  end
  animate:Destroy()
  rig:SetAttribute("PreviewRemovedAnimate",true)
 end
 local hum=rig:FindFirstChildOfClass("Humanoid")
 local head=rig:FindFirstChild("Head")
 if not hum or hum.RigType~=kind or not head or not head:IsA("BasePart") then return nil,"rig or head" end
 local face=head
 local applied=hum:GetAppliedDescription()
 local idApplied=applied[slot];applied:Destroy()
 if not matches(idApplied,id) then return nil,"applied ID" end
 local accessories=hum:GetAccessories()
 if #accessories~=1 then return nil,"accessory count" end
 local a=accessories[1]
 if a.Parent~=rig or not a:IsA("Accessory") then return nil,"accessory parent" end
 local handle=a:FindFirstChild("Handle")
 if not handle or not handle:IsA("BasePart") then return nil,"handle" end
 local content=rig:GetDescendants()
 if #content>(kind==Enum.HumanoidRigType.R15 and 512 or 128) then return nil,"descendant limit" end
 -- Native attachment can be an older AccessoryWeld or a newer R15 RigidConstraint.
 -- Accept exactly one rigid handle-to-body binding, never an unbound model.
 local joint
 local function body(part)
  return part and part.Parent==rig and part:IsA("BasePart") and (not (slot=="HatAccessory" or slot=="FaceAccessory" or slot=="HairAccessory") or part==head)
 end
 for _,item in ipairs(content) do
  if item:IsA("LuaSourceContainer") or item:IsA("Tool") or item:IsA("WrapLayer") then return nil,"unexpected "..item.ClassName end
  local cHandle,cHead
  if item:IsA("Weld") and item.Name=="AccessoryWeld" and (item.Part0==handle or item.Part1==handle) then
   if not item.Enabled or item.Parent~=handle then return nil,"disabled or misplaced weld" end
   if item.Part0==handle and body(item.Part1) then head=item.Part1; cHandle,cHead=item.C0,item.C1
   elseif item.Part1==handle and body(item.Part0) then head=item.Part0; cHandle,cHead=item.C1,item.C0
   else return nil,"weld target" end
  elseif item:IsA("RigidConstraint") then
   local at0,at1=item.Attachment0,item.Attachment1
   local p0,p1=at0 and at0.Parent,at1 and at1.Parent
   if p0==handle or p1==handle then
    if not item.Enabled then return nil,"disabled constraint" end
    if p0==handle and body(p1) then head=p1; cHandle,cHead=at0.CFrame,at1.CFrame
    elseif p1==handle and body(p0) then head=p0; cHandle,cHead=at1.CFrame,at0.CFrame
    else return nil,"constraint target" end
   end
  end
  if cHandle then
   if joint then return nil,"multiple joints" end
   joint=head.CFrame*cHead*cHandle:Inverse()
  end
 end
 if not joint then return nil,"missing joint" end
 local offset=(joint.Position-head.Position).Magnitude
 if offset~=offset or offset>20 then return nil,"joint offset" end
 -- WorldModel does not simulate BaseParts; align from the verified native joint.
 handle.CFrame=joint
 for _,item in ipairs(content) do
  if item:IsA("Sound") or item:IsA("ParticleEmitter")
   or item:IsA("ProximityPrompt") or item:IsA("ClickDetector") then
   item:Destroy()
  elseif item:IsA("BasePart") then
   item.Anchored=true;item.CanCollide=false;item.CanTouch=false;item.CanQuery=false
  end
 end
 hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
 rig.Name="ReferenceRig"
 local target=(face.Position+handle.Position)*.5
 local radius=math.max((face.Position-target).Magnitude+face.Size.Magnitude*.5,
  (handle.Position-target).Magnitude+handle.Size.Magnitude*.5)
 if radius~=radius or radius<=0 or radius>20 then return nil,"camera bounds" end
 return {front=face.CFrame.LookVector,target=target,radius=radius}
end
