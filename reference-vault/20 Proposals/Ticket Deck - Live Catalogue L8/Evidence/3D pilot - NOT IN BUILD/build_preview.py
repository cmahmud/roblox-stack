from pathlib import Path
import difflib
import sys

base=Path(sys.argv[1])
out=Path(sys.argv[2])
s=base.read_text()
old=s
def replace(a,b):
    global s
    assert s.count(a)==1, a
    s=s.replace(a,b,1)

replace('local remote=nil\nlocal draw','local remote=nil\nlocal mannequin=nil\nlocal mannequinCooldownUntil=0\nlocal draw')
replace('local function clearSelection()\n selected=nil;', '''local function clearMannequin()
 local p=mannequin;mannequin=nil
 if p and p.rig then p.rig:Destroy();p.rig=nil end
end
local function clearSelection()
 clearMannequin()
 selected=nil;''')
replace('local function badges(r)', '''-- Unpublished, local mannequin preview. Search results never expand this pilot.
-- To review a future rigid asset: pin its exact ID, type and HumanoidDescription slot,
-- require current exact User/1 metadata and a reviewed non-partner archived media class.
-- Gear, classic faces, bundles and layered clothing are deliberately not supported.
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
local function badges(r)''')
replace(' stamp+=1;selected=r;review=nil;armed=nil;selectedPricing=nil;status="";draw()', ' clearMannequin();stamp+=1;selected=r;review=nil;armed=nil;selectedPricing=nil;status="";draw()')
replace('local function chipStrip(p,r,x,y,w)', '''local function renderMannequin(results,r,y,width,visibleHeight)
 if not mannequinSlot(r) then return y end
 local p=mannequin
 if not p then
  button(results,"OpenMannequin",pending and "ROBLOX LOOKUP IN PROGRESS" or "PREVIEW ON R15 MANNEQUIN",
   4,y,width,40,slate,white,showMannequin).TextSize=12
  return y+46
 end
 local half=math.floor((width-6)*.5)
 local close=function() clearMannequin();draw() end
 if p.phase=="ready" then
  button(results,"RotateMannequin","TURN",4,y,half,36,slate,white,function()
   if mannequin==p then p.angle=(p.angle+1)%4;draw() end
  end)
  button(results,"CloseMannequin","CLOSE PREVIEW",10+half,y,width-6-half,36,slate,white,close).TextSize=12
  local h=math.clamp(visibleHeight-56,88,206)
  local view=pos(node("ViewportFrame",results,"LocalR15Preview"),4,y+40,width,h)
  view.BackgroundColor3=well;view.BorderSizePixel=0;view.Ambient=Color3.fromRGB(174,180,192)
  view.LightColor=Color3.fromRGB(246,239,222);view.LightDirection=Vector3.new(-.65,-.72,-.25)
  local world=node("WorldModel",view,"PreviewWorld")
  local cam=node("Camera",view,"PreviewCamera")
  local angle=-.27+p.angle*math.pi/2
  local direction=Vector3.new(math.sin(angle),.09,-math.cos(angle)).Unit
  cam.FieldOfView=33
  local vertical=math.rad(cam.FieldOfView/2)
  local horizontal=math.atan(math.tan(vertical)*width/h)
  local d=p.fit.radius/math.sin(math.min(vertical,horizontal))*1.16
  cam.CFrame=CFrame.lookAt(p.fit.target+direction*d,p.fit.target)
  view.CurrentCamera=cam
  p.rig.Parent=world
  dimLabel(results,"MannequinScope","Local preview · No change to your avatar",7,y+h+42,width-6,24,12)
  return y+h+70
 end
 local message=p.phase=="loading" and "Loading local R15 preview…"
  or (p.phase=="timeout" and "Roblox preview timed out." or "Roblox preview unavailable for this item.")
 local state=dimLabel(results,"MannequinStatus",message,7,y,width-6,28,12)
 state.TextWrapped=true
 button(results,"CloseMannequin","CLOSE PREVIEW",4,y+30,width,36,slate,white,close).TextSize=12
 return y+72
end
local function chipStrip(p,r,x,y,w)''')
replace(' scrollKey=thisKey\n panel:ClearAllChildren()', ''' scrollKey=thisKey
 if mannequin and mannequin.rig then mannequin.rig.Parent=nil end
 panel:ClearAllChildren()''')
replace('  below+=chipStrip(results,r,7,below,aw-6)\n  local quote', '''  below+=chipStrip(results,r,7,below,aw-6)
  below=renderMannequin(results,r,below,aw,g.listH)
  local quote''')
out.mkdir(parents=True,exist_ok=True)
patched=out/'TicketDeckLiveCatalogueL8Mannequin.client.luau'
patched.write_text(s)
(out/'l8-mannequin.patch').write_text(''.join(difflib.unified_diff(old.splitlines(keepends=True),s.splitlines(keepends=True),
    fromfile='a/TicketDeckLiveCatalogueL7FinalReview.client.luau',
    tofile='b/TicketDeckLiveCatalogueL7FinalReview.client.luau')))
print(patched)
