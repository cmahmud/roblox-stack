
local now=0
local os={clock=function() return now end}
local selected,review,mannequin,pending
local opened=true
local denyLive=false
local stamp=1
local status=""
local blockedUntil=0
local mannequinCooldownUntil=0
local lastOps={}
local draws=0
local function draw() draws+=1 end
local A5={block=function(error) return string.find(tostring(error),"429",1,true) and "throttle" or "failure" end}
local function mediaAllowed(r) return not r.blocked end
local tasks,timers={},{}
local task={
 spawn=function(cb) tasks[#tasks+1]=cb end,
 delay=function(_,cb) timers[#timers+1]=cb end,
}
local function nextWork() table.remove(tasks,1)() end
local function nextTimer() table.remove(timers,1)() end
local function fake(class)
 local o={ClassName=class,Destroyed=false}
 function o:IsA(what) return self.ClassName==what or self.ClassName=="MeshPart" and what=="BasePart" end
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
 local scrub=fake("LuaSourceContainer")
 function r:FindFirstChildOfClass(k) if k=="Humanoid" then return h end end
 function r:FindFirstChild(k) if k=="Head" then return head end end
 function h:GetAppliedDescription() local d=fake("Description");d[slot]=how=="wrong-id" and "666" or id;return d end
 function h:GetAccessories() return how=="no-part" and {} or {a} end
 function a:FindFirstChild(k) if k=="Handle" then return handle end end
 function r:GetDescendants()
  local content={h,head,a,handle,scrub}
  if not string.find(how or "","rigid",1,true) or how=="two-rigid" then content[#content+1]=weld end
  if string.find(how or "","rigid",1,true) then content[#content+1]=rigid end
  if how=="tool" then content[#content+1]=fake("Tool") end
  return content
 end
 return r,scrub,head,handle
end
local calls,kind,lastRig,lastDesc=0,nil,nil,nil
local Players={}
function Players:CreateHumanoidModelFromDescriptionAsync(desc,rig,asset)
 assert(rig=="R15" and asset=="always" and desc.UseAvatarSettings==false)
 calls+=1;lastDesc=desc
 assert(desc.HatAccessory or desc.FaceAccessory)
 if kind=="throttle" then error("HTTP 429") end
 lastRig=modelFor(desc.HatAccessory or desc.FaceAccessory,desc.HatAccessory and "HatAccessory" or "FaceAccessory",kind)
 return lastRig
end
local mannequinSlots=table.freeze({
 [10476359]={8,"HatAccessory"},[11884330]={42,"FaceAccessory"},
 [1365767]={8,"HatAccessory"},[628771505]={8,"HatAccessory"},
 [172309919]={8,"HatAccessory"},[1029025]={8,"HatAccessory"},
})
local function mannequinSlot(r)
 if not r or review~=r or not mediaAllowed(r) then return nil end
 local id=tonumber(r.id)
 if not id or string.format("%.0f",id)~=r.id then return nil end
 local approved=mannequinSlots[id]
 if approved and approved[1]==r.nativeType then return approved[2] end
 return nil
end
local function prepareMannequin(rig,id,slot)
 if typeof(rig)~="Instance" or not rig:IsA("Model") or rig.Parent~=nil then return nil end
 local hum=rig:FindFirstChildOfClass("Humanoid")
 local head=rig:FindFirstChild("Head")
 if not hum or hum.RigType~=Enum.HumanoidRigType.R15 or not head or not head:IsA("BasePart") then return nil end
 local applied=hum:GetAppliedDescription()
 local idApplied=applied[slot];applied:Destroy()
 if idApplied~=id then return nil end
 local accessories=hum:GetAccessories()
 if #accessories~=1 then return nil end
 local a=accessories[1]
 if a.Parent~=rig or not a:IsA("Accessory") then return nil end
 local handle=a:FindFirstChild("Handle")
 if not handle or not handle:IsA("BasePart") then return nil end
 local content=rig:GetDescendants()
 if #content>256 then return nil end
 -- Native attachment can be an older AccessoryWeld or a newer R15 RigidConstraint.
 -- Accept exactly one rigid handle-to-this-head binding, never an unbound model.
 local joint
 for _,item in ipairs(content) do
  if item:IsA("Tool") or item:IsA("WrapLayer") then return nil end
  local cHandle,cHead
  if item:IsA("Weld") and item.Name=="AccessoryWeld" and (item.Part0==handle or item.Part1==handle) then
   if not item.Enabled or item.Parent~=handle then return nil end
   if item.Part0==handle and item.Part1==head then cHandle,cHead=item.C0,item.C1
   elseif item.Part1==handle and item.Part0==head then cHandle,cHead=item.C1,item.C0
   else return nil end
  elseif item:IsA("RigidConstraint") then
   local at0,at1=item.Attachment0,item.Attachment1
   local p0,p1=at0 and at0.Parent,at1 and at1.Parent
   if p0==handle or p1==handle then
    if not item.Enabled then return nil end
    if p0==handle and p1==head then cHandle,cHead=at0.CFrame,at1.CFrame
    elseif p1==handle and p0==head then cHandle,cHead=at1.CFrame,at0.CFrame
    else return nil end
   end
  end
  if cHandle then
   if joint then return nil end
   joint=head.CFrame*cHead*cHandle:Inverse()
  end
 end
 if not joint then return nil end
 local offset=(joint.Position-head.Position).Magnitude
 if offset~=offset or offset>20 then return nil end
 -- WorldModel does not simulate BaseParts; align from the verified native joint.
 handle.CFrame=joint
 for _,item in ipairs(content) do
  if item:IsA("LuaSourceContainer") or item:IsA("Sound") or item:IsA("ParticleEmitter")
   or item:IsA("ProximityPrompt") or item:IsA("ClickDetector") then
   item:Destroy()
  elseif item:IsA("BasePart") then
   item.Anchored=true;item.CanCollide=false;item.CanTouch=false;item.CanQuery=false
  end
 end
 hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
 rig.Name="ReferenceRig"
 local target=(head.Position+handle.Position)*.5
 local radius=math.max((head.Position-target).Magnitude+head.Size.Magnitude*.5,
  (handle.Position-target).Magnitude+handle.Size.Magnitude*.5)
 if radius~=radius or radius<=0 or radius>20 then return nil end
 return {target=target,radius=radius}
end
local function showMannequin()
 local r=selected
 local slot=mannequinSlot(r)
 if not opened or not slot or mannequin or pending then return end
 local now=os.clock()
 if denyLive then status="Roblox declined lookups in this session.";draw();return end
 if now<math.max(blockedUntil,mannequinCooldownUntil) then
  status="Roblox preview is on cooldown. Try again shortly.";draw();return
 end
 while lastOps[1] and now-lastOps[1]>=60 do table.remove(lastOps,1) end
 if #lastOps>=8 then status="Roblox lookup limit reached. Try later.";draw();return end
 table.insert(lastOps,now)
 mannequinCooldownUntil=now+4
 local p={row=r,generation=stamp,phase="loading",angle=0}
 local token={expired=false}
 local deadline=now+12
 mannequin=p;pending=token;status=""
 local function current()
  return opened and selected==r and review==r and stamp==p.generation and mannequin==p
 end
 task.delay(12,function()
  if pending~=token then return end
  token.expired=true
  if current() then p.phase="timeout";draw() end
 end)
 task.spawn(function()
  local desc
  local ok,rig=pcall(function()
   desc=Instance.new("HumanoidDescription")
   desc.UseAvatarSettings=false
   desc[slot]=r.id
   return Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15,Enum.AssetTypeVerification.Always)
  end)
  if desc then desc:Destroy() end
  if pending==token then pending=nil end
  if not current() or token.expired or os.clock()>=deadline then
   if ok and typeof(rig)=="Instance" then rig:Destroy() end
   if current() then p.phase="timeout";draw() end
   return
  end
  local valid,fit=false,nil
  if ok then valid,fit=pcall(prepareMannequin,rig,r.id,slot) end
  if valid and fit then
   p.rig=rig;p.fit=fit;p.phase="ready"
  else
   if ok and typeof(rig)=="Instance" then rig:Destroy() end
   if not ok and A5.block(rig)=="throttle" then mannequinCooldownUntil=os.clock()+60 end
   p.phase="unavailable"
  end
  draw()
 end)
 draw()
end

local function check(value,m) assert(value,m) end
local function row(id,nativeType,blocked) return {id=id,nativeType=nativeType,blocked=blocked} end
local hat=row("10476359",8)
local glasses=row("11884330",42)
check(not mannequinSlot(hat),"must be reviewed")
for _,bad in ipairs({row("10476359",42),row("11884330",18),row("10468797",19),row("10855907451",46),row("010476359",8),row("10476359",8,true),row("48545806",8)}) do
 review=bad;selected=bad;showMannequin()
 check(not mannequinSlot(bad) and not pending and #tasks==0,"must reject ineligible or held ID")
end
local allowed={{"10476359",8,"HatAccessory"},{"11884330",42,"FaceAccessory"},{"1365767",8,"HatAccessory"},{"628771505",8,"HatAccessory"},{"172309919",8,"HatAccessory"},{"1029025",8,"HatAccessory"}}
for _,q in ipairs(allowed) do review=row(q[1],q[2]);check(mannequinSlot(review)==q[3],"pilot scope") end
selected=hat;review=hat;showMannequin();showMannequin()
check(pending and #tasks==1 and calls==0 and mannequin.phase=="loading","one operation")
nextWork();check(calls==1 and not pending and mannequin.phase=="ready" and mannequin.fit.radius>0 and lastDesc.Destroyed,"ready single exact R15 rig")
nextTimer();check(mannequin.phase=="ready","timer can't retire ready")
mannequin.rig:Destroy();mannequin=nil
selected=glasses;review=glasses;showMannequin()
check(#tasks==0,"pace prevents adjacent requests")
now=5;showMannequin();nextWork();nextTimer()
check(calls==2 and mannequin.phase=="ready" and lastDesc.FaceAccessory==glasses.id,"face accessory slot")
mannequin.rig:Destroy();mannequin=nil
now=10;showMannequin()
local stale=mannequin
selected=hat;review=hat;mannequin=nil;stamp+=1
showMannequin()
check(#tasks==1,"old in-flight cannot be replaced")
nextWork();nextTimer();check(not pending and lastRig.Destroyed and stale.phase=="loading" and not mannequin,"late stale disposed")
now=20;showMannequin();now=32;nextTimer()
check(mannequin.phase=="timeout" and pending,"timeout is visible but queue remains bounded")
nextWork();check(not pending and mannequin.phase=="timeout" and lastRig.Destroyed,"timed-out result disposed")
mannequin=nil;now=40;kind="throttle";showMannequin();nextWork();nextTimer()
check(mannequin.phase=="unavailable" and mannequinCooldownUntil==100,"throttle cooldown")
mannequin=nil;now=60;showMannequin();check(#tasks==0,"throttle not bypassed")
for _,invalid in ipairs({"R6","wrong-id","no-part","bad-weld","bad-rigid","disabled-rigid","two-rigid","tool"}) do
 local model=modelFor(hat.id,"HatAccessory",invalid)
 check(not prepareMannequin(model,hat.id,"HatAccessory"),"rig guard "..invalid)
end
local inert,scrub,head,handle=modelFor(hat.id,"HatAccessory")
check(prepareMannequin(inert,hat.id,"HatAccessory") and scrub.Destroyed and head.Anchored and handle.Anchored
 and not handle.CanCollide and not handle.CanTouch and not handle.CanQuery,"inert mannequin and local camera fit")
local rigidRig,_,_,rigidHandle=modelFor(glasses.id,"FaceAccessory","rigid")
check(prepareMannequin(rigidRig,glasses.id,"FaceAccessory") and (rigidHandle.CFrame.Position-Vector3.new(0,4.2,0)).Magnitude<.0001,"native rigid attachment frames")
print("L8 detached mannequin logic assertions passed")
