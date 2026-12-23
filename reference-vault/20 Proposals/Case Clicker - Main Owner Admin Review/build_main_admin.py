from pathlib import Path
import sys,hashlib,difflib
project=Path.home()/"ROBLOX/Project Knowledge/20 Proposals"
final=project/"Case Clicker - Final"
out=project/"Case Clicker - Main Owner Admin Review"
sys.path.insert(0,str(final/"Evidence"))
import build_rc5_v21 as base
import build_v22_release_pass as release
canonical=final/"Studio Test Build/Case Clicker - Final.rbxlx"
raw=canonical.read_bytes()
sha=lambda b: hashlib.sha256(b).hexdigest()
assert sha(raw)=="de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd"
(out/"Backups").mkdir(exist_ok=True,parents=True)
back=out/"Backups/Final v2.2.1 - verified base.rbxlx"
if not back.exists():
    with back.open("xb") as f: f.write(raw)
assert back.read_bytes()==raw==canonical.read_bytes()
def one(s,a,b):
    return base.replace_once(s,a,b,"Main Owner Admin Review")
def bootstrap(s):
    a='local ServerScriptService = game:GetService("ServerScriptService")\n'
    s=one(s,a,a+'''local ADMIN_OWNER=876031042
-- Deliberately no Roblox deployment ID yet. Enable only for a verified owner-controlled launch place.
local adminEnabled=RunService:IsStudio() and game.GameId==0 and game.PlaceId==0
''')
    a='local useDataStore = (Protocol.USE_DATASTORE_DEFAULT ~= false) and PlayerDataService.USE_DATASTORE'
    s=one(s,a,'local useDataStore = not adminEnabled and (Protocol.USE_DATASTORE_DEFAULT ~= false) and PlayerDataService.USE_DATASTORE')
    a='local function onPlayerAdded(player)\n'
    s=one(s,a,(out/"BootstrapAdmin.luau").read_text()+"\n"+a)
    a='\t\tlocal reconciler = createReconciler(player, uid)\n'
    return one(s,a,a+'\t\tif uid == ADMIN_OWNER and adminEnabled then task.defer(mountMainOwnerAdmin,player) end\n')
def deck(s):
    a='        for i=1,2 do corner(closeButton,"CloseSlash"..i,i==1 and 45 or -45,15,20,17,C.ink).Size=U2(17,2) end\n'
    s=one(s,a,a+(out/"SettingsAdmin.luau").read_text())
    # Stream ACK already calls applyOpenReceipt, which owns the freshly mounted reward.
    # Do not mutate the old callback's art host or move its receipt token post-ACK.
    start=s.index('\t\t\t\tif sold then\n\t\t\t\t\t-- Same housing')
    end=s.index('\n\t\t\tend,keySize)',start)
    s=s[:start]+'\t\t\t\t-- The receipt presenter has already rebuilt and bound the new reward.\n\t\t\t\t-- This handler still points at the old controls; never redraw from here.'+s[end:]
    return s
xml=raw.decode()
diff=[]
for name,fn in (("Bootstrap",bootstrap),("TicketDeckV4",deck)):
    xml,a,b=base.replace_script_cdata(xml,name,fn,name)
    diff.extend(difflib.unified_diff(a.splitlines(True),b.splitlines(True),fromfile="a/"+name,tofile="b/"+name))
m1=release.manifest(raw.decode());m2=release.manifest(xml)
assert m1.keys()==m2.keys() and {k for k in m1 if m1[k]!=m2[k]}=={"ServerScriptService/Services/Bootstrap","StarterPlayer/StarterPlayerScripts/TicketDeckV4"}
file=out/"Case Clicker - Main Owner Admin Review.rbxlx"
with file.open("xb") as f: f.write(xml.encode())
(out/"Main Owner Admin.diff").write_text("".join(diff))
evidence=out/"Evidence";evidence.mkdir(exist_ok=True)
assert base.extract_sources(file,evidence/"place_sources.luau")==90
for f in (final/"Evidence").glob("*_test.luau"):
    (evidence/f.name).write_bytes(f.read_bytes())
print(sha(file.read_bytes()),file)
print("backup",sha(back.read_bytes()))
