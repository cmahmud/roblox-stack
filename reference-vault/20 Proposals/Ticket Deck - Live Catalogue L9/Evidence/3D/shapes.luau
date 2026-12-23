local function fake(class)
 local o={ClassName=class,Destroyed=false}
 function o:IsA(what) return self.ClassName==what or (self.ClassName=="MeshPart" or self.ClassName=="Part") and what=="BasePart" end
 function o:Destroy() self.Destroyed=true end
 return o
end
local function typeof(o) return type(o)=="table" and o.ClassName and "Instance" or type(o) end
local Instance={new=function(class) return fake(class) end}
local Enum={
 HumanoidRigType={R15="R15",R6="R6"},
 HumanoidDisplayDistanceType={None="none"},
 AssetTypeVerification={Always="always"},
}
local function modelFor(id,slot,how)
 local r=fake("Model")
 local h=fake("Humanoid");h.RigType=how=="R6" and "R6" or "R15"
 local head=fake("MeshPart");head.CFrame=CFrame.new(0,4,0);head.Position=head.CFrame.Position;head.Size=Vector3.new(1,1,1)
 local a=fake("Accessory");a.Parent=r
 local handle=fake("MeshPart");handle.Position=Vector3.new(0,4.2,0);handle.Size=Vector3.new(1.1,1,1)
 local weld=fake("Weld");weld.Name="AccessoryWeld";weld.Parent=handle;weld.Part0=handle
 weld.Part1=how=="bad-weld" and a or head;weld.C0=CFrame.identity;weld.C1=CFrame.new(0,.2,0);weld.Enabled=true
 local rigid=fake("RigidConstraint")
 rigid.Attachment0={Parent=handle,CFrame=CFrame.identity}
 rigid.Attachment1={Parent=how=="bad-rigid" and a or head,CFrame=CFrame.new(0,.2,0)}
 rigid.Enabled=how~="disabled-rigid"
 head.Parent=r
 if how=="R6" then head.CFrame=head.CFrame*CFrame.Angles(0,math.pi,0) end
 if how=="R6" then handle.ClassName="Part" end
 local animate=fake("LocalScript");animate.Parent=r
 function animate:GetDescendants() return {} end
 function r:SetAttribute(k,v) self[k]=v end
 function r:FindFirstChildOfClass(k) if k=="Humanoid" then return h end end
 function r:FindFirstChild(k) if k=="Animate" then return animate elseif k=="Head" then return head end end
 function h:GetAppliedDescription() local d=fake("Description");d[slot]=how=="wrong-id" and "666" or id;return d end
 function h:GetAccessories() return how=="no-part" and {} or {a} end
 function a:FindFirstChild(k) if k=="Handle" then return handle end end
 function r:GetDescendants()
  local list={h,head,a,handle,weld}
  for i=6,(how=="R6" and 69 or 281) do list[i]=fake("Attachment") end
  if not animate.Destroyed then table.insert(list,animate) end
  if self.extra then table.insert(list,self.extra) end
  for i=1,self.pad or 0 do table.insert(list,fake("Attachment")) end
  return list
 end
 return r
end
