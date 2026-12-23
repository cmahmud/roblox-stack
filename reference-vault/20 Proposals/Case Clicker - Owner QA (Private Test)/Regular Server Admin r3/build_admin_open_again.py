from pathlib import Path
import sys,hashlib,difflib
project=Path.home()/"ROBLOX/Project Knowledge/20 Proposals"
final=project/"Case Clicker - Final"
qa=project/"Case Clicker - Owner QA (Private Test)"
admin=project/"Case Clicker - Main Owner Admin Review"
out=qa/"Regular Server Admin r3"
sys.path.insert(0,str(final/"Evidence"))
import build_rc5_v21 as base
import build_v22_release_pass as release
raw=(qa/"Case Clicker - Owner QA - PRIVATE TEST r2.rbxlx").read_bytes()
canonical=(final/"Studio Test Build/Case Clicker - Final.rbxlx").read_bytes()
sha=lambda b: hashlib.sha256(b).hexdigest()
assert sha(raw)=="ea2faebc28dd8f93167045d88c92d6725acacbeae71dc5b56cfb3f5b6307ddbe"
assert sha(canonical)=="de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd"
(out/"Backups").mkdir(parents=True,exist_ok=True)
back=out/"Backups/Private Test v24 - verified before regular admin.rbxlx"
if not back.exists():
    with back.open("xb") as f: f.write(raw)
assert back.read_bytes()==raw
def one(s,a,b): return base.replace_once(s,a,b,"Private Test regular admin")
def bootstrap(s):
    a='    and game.PrivateServerId ~= ""\n'
    s=one(s,a,a+'''
-- The regular private-test server is the only hosted admin deployment.
local ADMIN_OWNER = QA_OWNER_ID
local adminStudio = RunService:IsStudio() and game.GameId == 0 and game.PlaceId == 0
local adminEnabled = adminStudio or (qaPrivatePlace and game.PrivateServerId == "")
''')
    a='local useDataStore = (Protocol.USE_DATASTORE_DEFAULT ~= false) and PlayerDataService.USE_DATASTORE'
    s=one(s,a,'local useDataStore = not adminStudio and (Protocol.USE_DATASTORE_DEFAULT ~= false) and PlayerDataService.USE_DATASTORE')
    a='local function onPlayerAdded(player)\n'
    s=one(s,a,(admin/"BootstrapAdmin.luau").read_text()+"\n"+a)
    a='\t\tif uid == QA_OWNER_ID and qaPrivatePlace then task.defer(qaReserved and mountOwnerQA or mountQAEntry,player) end\n'
    return one(s,a,a+'\t\tif uid == ADMIN_OWNER and adminEnabled then task.defer(mountMainOwnerAdmin,player) end\n')
def deck(s):
    a='        for i=1,2 do corner(closeButton,"CloseSlash"..i,i==1 and 45 or -45,15,20,17,C.ink).Size=U2(17,2) end\n'
    ui=(admin/"SettingsAdmin.luau").read_text()
    ui=one(ui,'shellWidth-132,4,77,38','shellWidth-193,4,76,38')
    ui=one(ui,'Choose a loaded player in this server.','Choose a player here. Progress edits are saved on regular servers.')
    s=one(s,a,a+ui)
    start=s.index('\t\t\t\tif sold then\n\t\t\t\t\t-- Same housing')
    end=s.index('\n\t\t\tend,keySize)',start)
    s=s[:start]+'\t\t\t\t-- The receipt presenter has already rebuilt and bound the new reward.\n\t\t\t\t-- This handler still points at the old controls; never redraw from here.'+s[end:]
    return s
xml=raw.decode()
diff=[]
for name,fn in (("Bootstrap",bootstrap),("TicketDeckV4",deck)):
    xml,a,b=base.replace_script_cdata(xml,name,fn,name)
    diff.extend(difflib.unified_diff(a.splitlines(True),b.splitlines(True),fromfile="a/"+name,tofile="b/"+name))
m1=release.manifest(raw.decode());m2=release.manifest(xml);canon=release.manifest(canonical.decode())
assert m1.keys()==m2.keys()==canon.keys() and {k for k in m1 if m1[k]!=m2[k]}=={"ServerScriptService/Services/Bootstrap","StarterPlayer/StarterPlayerScripts/TicketDeckV4"}
assert m2["ServerScriptService/Config/PassConfig"]==canon["ServerScriptService/Config/PassConfig"]
path=out/"Case Clicker - Private Test - Admin and Open Again r3.rbxlx"
with path.open("xb") as f: f.write(xml.encode())
(out/"v24-to-admin-and-open-again.diff").write_text("".join(diff))
evidence=out/"Evidence";evidence.mkdir(exist_ok=True)
assert base.extract_sources(path,evidence/"place_sources.luau")==90
for src in (final/"Evidence",qa/"Evidence",admin/"Evidence"):
    for f in src.glob("*_test.luau"):
        if not (evidence/f.name).exists():
            (evidence/f.name).write_bytes(f.read_bytes())
print(sha(path.read_bytes()),path)
print("verified v24 backup",sha(back.read_bytes()))
