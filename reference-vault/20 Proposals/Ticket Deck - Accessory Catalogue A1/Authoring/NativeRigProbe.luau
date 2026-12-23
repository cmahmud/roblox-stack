-- Studio-only optional validation. Run in a detached test place/Play client.
-- Uses default empty HumanoidDescription, not a player's avatar or catalogue asset.
local P=game:GetService("Players")
local H=Instance.new("HumanoidDescription")
local profiles={
 Mask={"Head","FaceFrontAttachment"}, Crown={"Head","HatAttachment"},
 Headphones={"Head","HairAttachment"}, Horns={"Head","HatAttachment"},
 Wings={"torso","BodyBackAttachment"}, Tablet={"grip","RightGripAttachment"},
}
local output={}
for _,rig in ipairs({Enum.HumanoidRigType.R6,Enum.HumanoidRigType.R15}) do
 local ok,model=pcall(function() return P:CreateHumanoidModelFromDescriptionAsync(H,rig) end)
 if not ok then output[rig.Name]={error=tostring(model)};continue end
 local rows={}
 output[rig.Name]=rows
 local humanoid=model:FindFirstChildOfClass("Humanoid")
 local rigName=rig.Name
 local world=Instance.new("WorldModel");world.Name="DetachedA1EquipProbe";world.Parent=workspace
 model.Parent=world
 for _,o in ipairs(model:GetDescendants()) do if o:IsA("BasePart") then o.Anchored=true; o.CanCollide=false end end
 for style,fields in pairs(profiles) do
  local partName=fields[1]=="torso" and (rigName=="R6" and "Torso" or "UpperTorso")
    or fields[1]=="grip" and (rigName=="R6" and "Right Arm" or "RightHand") or fields[1]
  local body=model:FindFirstChild(partName)
  local target=body and body:FindFirstChild(fields[2])
  local row={body=partName,attachment=fields[2],present=target~=nil}
  rows[style]=row
  if target and humanoid then
   local acc=Instance.new("Accessory")
   acc.Name="A1_"..style
   local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(.2,.2,.2)
   handle.CanCollide=false;handle.Massless=true;handle.Parent=acc
   local attachment=Instance.new("Attachment");attachment.Name=fields[2];attachment.Parent=handle
   local attached,why=pcall(function() humanoid:AddAccessory(acc) end)
   local weld=handle:FindFirstChild("AccessoryWeld")
   row.nativeWeld=attached and weld~=nil and ((weld.Part0==handle and weld.Part1==body) or (weld.Part1==handle and weld.Part0==body))
   if not attached then row.reason=tostring(why) end
   acc:Destroy()
  end
 end
 world:Destroy()
end
H:Destroy()
print("A1_NATIVE_RIG_PROBE",game:GetService("HttpService"):JSONEncode(output))
return output
