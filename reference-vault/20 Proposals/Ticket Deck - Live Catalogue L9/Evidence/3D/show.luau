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
