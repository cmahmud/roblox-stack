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
