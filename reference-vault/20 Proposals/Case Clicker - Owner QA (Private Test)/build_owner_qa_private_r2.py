from pathlib import Path
import sys, hashlib, difflib, shutil, json
from xml.etree import ElementTree as ET
root=Path.home()/"ROBLOX/Project Knowledge/20 Proposals"
final=root/"Case Clicker - Final"
local=root/"Case Clicker - Owner QA (Local Only)"
sys.path.insert(0,str(final/"Evidence"))
import build_rc5_v21 as base
import build_v22_release_pass as release
out=root/"Case Clicker - Owner QA (Private Test)"
ref=final/"Studio Test Build/Case Clicker - Final.rbxlx"
raw=ref.read_bytes()
sha=lambda b:hashlib.sha256(b).hexdigest()
assert sha(raw)=="de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd"
(out/"Backups").mkdir(parents=True,exist_ok=True)
backup=out/"Backups/Final v2.2.1 - byte-verified before hosted QA.rbxlx"
if not backup.exists():
    with backup.open("xb") as f: f.write(raw)
assert backup.read_bytes()==raw==ref.read_bytes()
out.mkdir(exist_ok=True)
def one(s,a,b):
    return base.replace_once(s,a,b,"owner QA private build")
gate="""local QA_OWNER_ID = 876031042
local QA_HOST_PLACE = 133744165255328
local qaPrivatePlace = not RunService:IsStudio()
    and game.GameId == 10791243107 and game.PlaceId == QA_HOST_PLACE
    and game.CreatorType == Enum.CreatorType.User and game.CreatorId == QA_OWNER_ID
local qaReserved = qaPrivatePlace and game.PrivateServerOwnerId == 0
    and game.PrivateServerId ~= ""
"""
entry="""local function mountQAEntry(player)
    if not qaPrivatePlace or qaReserved or player.UserId ~= QA_OWNER_ID then return end
    local gui=player:WaitForChild("PlayerGui",10)
    if not gui or player.Parent~=Players then return end
    local bridge=Instance.new("RemoteFunction")
    bridge.Name="CCPrivateOwnerQAEntry"
    local last=-math.huge
    bridge.OnServerInvoke=function(caller)
        if caller~=player or caller.Parent~=Players or caller.UserId~=QA_OWNER_ID or not qaPrivatePlace or qaReserved then return false end
        local now=os.clock()
        if now-last<12 then return false,"Wait a moment before trying again." end
        last=now
        local p=playerData:get(caller.UserId)
        if not p or not p.loaded or p.readOnly or not isActive() then return false,"Profile not ready." end
        local opts=Instance.new("TeleportOptions")
        opts.ReservedServerId=HttpService:GenerateGUID(false)
        local ok=pcall(function()
            game:GetService("TeleportService"):TeleportAsync(QA_HOST_PLACE,{caller},opts)
        end)
        if not ok then return false,"Could not start the private test server. Try again shortly." end
        return true,"Joining a fresh test server..."
    end
    bridge.Parent=gui
end

"""
server=(local/"Evidence/BootstrapQA.luau").read_text()
server=one(server,"local QA_OWNER_ID = 876031042 -- p1lr; never authorize by displayed or typed name.\n","")
server=one(server,'function entitlements:_rawOwned(uid,key)\n\tif uid==QA_OWNER_ID and qaPasses[key]~=nil then return qaPasses[key] end\n\treturn qaOriginalOwned(self,uid,key)\nend','if qaReserved then\nfunction entitlements:_rawOwned(uid,key)\n\tif uid==QA_OWNER_ID and qaPasses[key]~=nil then return qaPasses[key] end\n\treturn qaOriginalOwned(self,uid,key)\nend\nend')
server=one(server,'if player.UserId~=QA_OWNER_ID then return end','if not qaReserved or player.UserId~=QA_OWNER_ID then return end')
server=one(server,'not RunService:IsStudio() or game.PlaceId~=0 or game.GameId~=0','not qaReserved')
server=server.replace("Local owner only.","Owner test server only.").replace("local QA reset","owner QA reset").replace("Applied to this local session.","Applied to this temporary test session.")
client=(local/"Evidence/SettingsQA.luau").read_text()
client=one(client,'            local qRemote=game:GetService("RunService"):IsStudio() and game.PlaceId==0 and game.GameId==0 and lp.UserId==876031042 and pg:FindFirstChild("CCPrivateOwnerQA")','''            local qaClient = not game:GetService("RunService"):IsStudio()
                and game.GameId==10791243107 and game.PlaceId==133744165255328 and lp.UserId==876031042
            local qRemote=qaClient and pg:FindFirstChild("CCPrivateOwnerQA")
            local qaEntry=qaClient and pg:FindFirstChild("CCPrivateOwnerQAEntry")
            if qaEntry and qaEntry:IsA("RemoteFunction") then
                ctrl(stock,"OwnerQAJoin","QA",C.yellow,shellWidth-109,4,54,38,function()
                    if stock:FindFirstChild("OwnerQAEntryPanel") then return end
                    local shade=frame(stock,"OwnerQAEntryPanel",C.stock,0,0,shellWidth,ph-3)
                    shade.ZIndex=20;shade.Active=true
                    local title=text(shade,"Title","Owner QA server",17,C.ink,12,8,shellWidth-24,30,Left,titleFace)
                    title.ZIndex=22
                    local msg=text(shade,"Status","Starts a fresh test profile. Nothing here edits your real save.",13,C.ink,12,44,shellWidth-24,55,Left,smallFace)
                    msg.ZIndex=22;msg.TextWrapped=true
                    local pending=false
                    local go=ctrl(shade,"Join","Join QA server",C.mint,12,111,145,35,function()
                        if pending then return end
                        pending=true
                        msg.Text="Starting your QA server..."
                        local ok,accepted,detail=pcall(qaEntry.InvokeServer,qaEntry)
                        if shade.Parent then
                            msg.Text=(ok and type(detail)=="string" and detail) or "Could not join the QA server."
                            if accepted then msg.Text=msg.Text.." If you stay here, retry in a moment." end
                        end
                        task.delay(accepted and 12 or 2,function() pending=false end)
                    end,12);go.ZIndex=22
                    local back=ctrl(shade,"Back","Back",C.lilac,shellWidth-76,8,64,30,function() shade:Destroy() end,12);back.ZIndex=22
                end,12)
            end''')
client=client.replace("OWNER QA  •  LOCAL ONLY","OWNER QA  •  NO SAVING").replace("Changes reset when Play stops.","Leave and rejoin normally to return to your real save.").replace("Local test session only.","Temporary test session only.").replace("local test inventory","test inventory").replace("local inventory","test inventory")
def bootstrap(s):
    a='local ServerScriptService = game:GetService("ServerScriptService")\n'
    s=one(s,a,a+"\n"+gate)
    a='if useDataStore then\n\tlocal okDSS'
    s=one(s,a,'if qaReserved then\n\tstoreAdapter = DataStoreAdapter.newMemory({storeName="CC_Reserved_Owner_QA",budget=math.huge})\n\tsavingOffNotice = "Owner QA: Nothing is saved"\nelseif useDataStore then\n\tlocal okDSS')
    a='\tif kind == "snapshot" then\n\t\tpendingSnapshotQueued[uid] = nil\n'
    s=one(s,a,'\tif kind == "snapshot" then\n\t\tif qaReserved then out.notice = "Owner QA: Nothing is saved" end\n\t\tpendingSnapshotQueued[uid] = nil\n')
    a='local function onPlayerAdded(player)\n\tlocal uid = player.UserId\n'
    s=one(s,a,server+"\n"+entry+a+'\tif qaReserved and uid ~= QA_OWNER_ID then\n\t\tplayer:Kick("This reserved test server is for the owner only.")\n\t\treturn\n\tend\n')
    a='\t\tlocal reconciler = createReconciler(player, uid)\n'
    s=one(s,a,a+'\t\tif uid == QA_OWNER_ID and qaPrivatePlace then task.defer(qaReserved and mountOwnerQA or mountQAEntry,player) end\n')
    return s
def deck(s):
    a='        for i=1,2 do corner(closeButton,"CloseSlash"..i,i==1 and 45 or -45,15,20,17,C.ink).Size=U2(17,2) end\n'
    return one(s,a,a+client)
def data(s):
    a='\tif self._isStudio then\n\t\tsnap.notice'
    return one(s,a,'\tif self._isStudio or self._savingOffNotice then\n\t\tsnap.notice')
xml=raw.decode()
diff=[]
for name,fn in (("Bootstrap",bootstrap),("TicketDeckV4",deck)):
    xml,a,b=base.replace_script_cdata(xml,name,fn,name)
    diff.extend(difflib.unified_diff(a.splitlines(True),b.splitlines(True),fromfile="a/"+name,tofile="b/"+name))
prior=release.manifest(raw.decode())
after=release.manifest(xml)
assert prior.keys()==after.keys() and {k.rsplit("/",1)[-1] for k in prior if prior[k]!=after[k]}=={"Bootstrap","TicketDeckV4"}
path=out/"Case Clicker - Owner QA - PRIVATE TEST r2.rbxlx"
with path.open("xb") as f: f.write(xml.encode())
(out/"Owner QA - Private Test r2.diff").write_text("".join(diff))
print(sha(path.read_bytes()),path)
print("backup",sha(backup.read_bytes()))
