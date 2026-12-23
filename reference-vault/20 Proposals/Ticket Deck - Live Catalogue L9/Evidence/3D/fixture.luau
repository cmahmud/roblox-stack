local M={};local A5=M;local review,selected,mannequin;local partnerImageHold,indexById={},{};local opened=true
        function M.block(err)
            local s=tostring(err):lower()
            if s:find("429",1,true) or s:find("too many requests",1,true) or s:find("throttl",1,true) then return "throttle" end
            if s:find("401",1,true) or s:find("403",1,true) or s:find("unauthorized",1,true) or s:find("forbidden",1,true) then return "denied" end
            return "other"
        end
local slots={[8]="HatAccessory",[41]="HairAccessory",[42]="FaceAccessory",[43]="NeckAccessory",
 [44]="ShouldersAccessory",[45]="FrontAccessory",[46]="BackAccessory",[47]="WaistAccessory"}
local function mannequinSlot(r)
 if not r or review~=r or partnerImageHold[r.id] then return nil end
 local row=indexById[r.id]
 if row and row.nativeType==r.nativeType and string.format("%.0f",tonumber(r.id))==r.id then return slots[r.nativeType] end
 return nil
end
local cache,denied,busy={},{},false
local function remember(entry)
 table.insert(cache,1,entry)
 if #cache>24 then table.remove(cache).rig:Destroy() end
end
local function outcome(err,expired,attempt)
 local code=A5.block(err)
 if code=="throttle" then return "Roblox throttled — try later" end
 local msg=tostring(err):lower()
 if code=="denied" or msg:find("permission") or msg:find("denied") or msg:find("not authorized") then return "Permission denied" end
 if attempt==1 then return "retry" end
 return expired and "Preview timed out" or "Preview unavailable"
end
local function matches(applied,id)
 return applied==id
end
local function current(p)
 return opened and mannequin==p and selected==p.row
end
for t,field in pairs({[8]="Hat",[41]="Hair",[42]="Face",[43]="Neck",[44]="Shoulders",[45]="Front",[46]="Back",[47]="Waist"}) do
 review={id="123",nativeType=t};indexById["123"]=review
 assert(mannequinSlot(review)==field.."Accessory")
end
partnerImageHold["123"]=true;assert(not mannequinSlot(review));partnerImageHold["123"]=nil
review.nativeType=19;assert(not mannequinSlot(review))
assert(matches("123","123") and not matches("124","123"))
selected=review;mannequin={row=review};local first=mannequin
assert(current(first));opened=false;assert(not current(first));opened=true;mannequin={row=review};assert(not current(first) and current(mannequin))
local destroyed={}
for i=1,25 do remember({key=i,rig={Destroy=function() table.insert(destroyed,i) end}}) end
assert(#cache==24 and #destroyed==1 and destroyed[1]==1)
assert(outcome("",true,1)=="retry" and outcome("",true,2)=="Preview timed out")
assert(outcome("429",false,1)=="Roblox throttled — try later")
assert(outcome("403",false,1)=="Permission denied" and outcome("permission denied",true,1)=="Permission denied")
local pending,denyLive=false,false
local blockedUntil,mannequinCooldownUntil=0,0
local calls,waits=0,0
local task={spawn=function(f) f() end,delay=function() end,wait=function(n) assert(n==2);waits+=1 end}
local draw=function() end
local err="temporary"
local Players={CreateHumanoidModelFromDescriptionAsync=function() calls+=1;error(err) end}
local function tintPreview(desc)
 local gray=Color3.fromRGB(163,162,165)
 desc.HeadColor=gray;desc.TorsoColor=gray
 desc.LeftArmColor=gray;desc.RightArmColor=gray
 desc.LeftLegColor=gray;desc.RightLegColor=gray
end
local function previewDirection(front,turn)
 return (CFrame.Angles(0,turn*math.pi/2,0):VectorToWorldSpace(front)+Vector3.new(0,.09,0)).Unit
end
local function bindDetail(image,status,uri)
 local function sync()
  if not image.Parent or not status.Parent then return end
  status.Visible=not image.IsLoaded
 end
 image:GetPropertyChangedSignal("IsLoaded"):Connect(sync)
 image.Image=uri
 sync()
 if status.Visible then
  task.spawn(function()
   for _=1,48 do
    task.wait(.25)
    if not image.Parent or not status.Parent then return end
    sync()
    if not status.Visible then return end
   end
  end)
 end
end
local function showMannequin(kind)
 local r=selected
 local slot=mannequinSlot(r)
 if not opened or not slot or mannequin or pending then return end
 local p={row=r,phase="loading",angle=0,kind=kind}
 mannequin=p
 local function update(message)
  if current(p) then p.phase=message;draw() end
 end
 if denied[r.id] or denyLive then return update("Permission denied") end
 local key=r.id..kind.Name
 for i,e in ipairs(cache) do
  if e.key==key then
   remember(table.remove(cache,i))
   p.rig=e.rig:Clone();p.fit=e.fit
   return update("ready")
  end
 end
 if os.clock()<math.max(blockedUntil,mannequinCooldownUntil) then return update("Roblox throttled — try later") end
 draw()
 task.spawn(function()
  local limit=os.clock()+15
  while busy and current(p) and os.clock()<limit do task.wait(.1) end
  if not current(p) then return end
  if busy then return update("Previous request still running") end
  for attempt=1,2 do
   if not current(p) then return end
   if denied[r.id] or denyLive then return update("Permission denied") end
   if os.clock()<math.max(blockedUntil,mannequinCooldownUntil) then return update("Roblox throttled — try later") end
   busy=true
   local desc=Instance.new("HumanoidDescription")
   local deadline=os.clock()+12
   local active=true
   task.delay(12,function()
    if active then update("Timed out · awaiting Roblox") end
   end)
   local ok,rig=pcall(function()
    desc.UseAvatarSettings=false
    tintPreview(desc)
    desc[slot]=r.id
    return Players:CreateHumanoidModelFromDescriptionAsync(desc,kind,Enum.AssetTypeVerification.Always)
   end)
   active=false;busy=false;desc:Destroy()
   local expired=os.clock()>=deadline
   local result=outcome(ok and "" or rig,expired,attempt)
   if result=="Permission denied" then denied[r.id]=true end
   if result=="Roblox throttled — try later" then mannequinCooldownUntil=os.clock()+60 end
   if ok and not expired and current(p) then
    local valid,fit,reason=pcall(prepareMannequin,rig,r.id,slot,kind)
    if valid and fit then
     remember({key=key,rig=rig:Clone(),fit=fit})
     p.rig=rig;p.fit=fit
     return update("ready")
    end
    result="Preview check failed: "..(valid and reason or "engine validation error")
   end
   if ok and typeof(rig)=="Instance" then rig:Destroy() end
   if not current(p) or result~="retry" then return update(result) end
   update("Retrying preview…");task.wait(2)
  end
 end)
end
review.nativeType=8
local function run() mannequin=nil;showMannequin(Enum.HumanoidRigType.R15) end
run();assert(calls==2 and waits==1)
err="429";run();run();assert(calls==3 and mannequinCooldownUntil>0)
mannequinCooldownUntil=0;err="403";run();run();assert(calls==4 and denied["123"])
local colors=Instance.new("HumanoidDescription")
tintPreview(colors)
for _,part in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do
 assert(colors[part.."Color"]==Color3.fromRGB(163,162,165))
end
colors:Destroy()
local retry
task.spawn=function(cb) retry=cb end
task.wait=function() end
for _,mode in ipairs({"cached","signal","missed"}) do
 local image={Parent=true,IsLoaded=mode=="cached"}
 local status={Parent=true,Visible=true}
 local listener
 function image:GetPropertyChangedSignal(prop)
  assert(prop=="IsLoaded")
  return {Connect=function(_,fn) listener=fn end}
 end
 bindDetail(image,status,"mock")
 assert(status.Visible==(mode~="cached"))
 image.IsLoaded=true
 if mode=="signal" then listener() elseif mode=="missed" then retry() end
 assert(not status.Visible)
end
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
for kind,count in pairs({R15=282,R6=70}) do
 local function check(extra,pad)
  local r=modelFor("10476359","HatAccessory",kind)
  assert(#r:GetDescendants()==count)
  r.extra=extra;r.pad=pad
  local fit,why=prepareMannequin(r,"10476359","HatAccessory",kind)
  assert(r.PreviewRemovedAnimate and r:FindFirstChild("Animate").Destroyed)
  return fit,why
 end
 local fitted=assert(check())
 local front=kind=="R6" and Vector3.new(0,0,1) or Vector3.new(0,0,-1)
 assert(previewDirection(fitted.front,0):Dot(front)>.98)
 assert(previewDirection(fitted.front,2):Dot(front)<-.98)
 for _,class in ipairs({"LuaSourceContainer","Tool","WrapLayer"}) do
  local fit,why=check(fake(class));assert(not fit and why=="unexpected "..class)
 end
 local fit,why=check(nil,kind=="R15" and 232 or 60)
 assert(not fit and why=="descendant limit")
end
