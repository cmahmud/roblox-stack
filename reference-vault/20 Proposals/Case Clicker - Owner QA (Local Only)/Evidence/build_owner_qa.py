#!/usr/bin/env python3
from pathlib import Path
import argparse, hashlib, json, difflib, sys
import build_rc5_v21 as base
import build_v22_release_pass as release

SHA="de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd"
def one(s,a,b): return base.replace_once(s,a,b,"Owner QA local build")
def build(raw,server,client):
    assert hashlib.sha256(raw).hexdigest()==SHA
    def bootstrap(s):
        ln='local RunService = game:GetService("RunService")\n'
        s=one(s,ln,ln+"-- DO NOT PUBLISH: this entire bootstrap is disabled outside detached local Studio.\nif not RunService:IsStudio() or game.PlaceId ~= 0 or game.GameId ~= 0 then return end\n")
        s=one(s,"local useDataStore = (Protocol.USE_DATASTORE_DEFAULT ~= false) and PlayerDataService.USE_DATASTORE","local useDataStore = false -- DO NOT PUBLISH: in-memory only")
        a='local function onPlayerAdded(player)\n'
        s=one(s,a,server+"\n"+a)
        a='\t\tlocal reconciler = createReconciler(player, uid)\n'
        s=one(s,a,a+"\t\tif uid==QA_OWNER_ID then task.defer(mountOwnerQA,player) end\n")
        return s
    def deck(s):
        a='        for i=1,2 do corner(closeButton,"CloseSlash"..i,i==1 and 45 or -45,15,20,17,C.ink).Size=U2(17,2) end\n'
        return one(s,a,a+client)
    xml=raw.decode()
    diffs=[]
    for name,fn in [("Bootstrap",bootstrap),("TicketDeckV4",deck)]:
        xml,a,b=base.replace_script_cdata(xml,name,fn,name)
        diffs.extend(difflib.unified_diff(a.splitlines(True),b.splitlines(True),fromfile="a/"+name,tofile="b/"+name))
    prior=release.manifest(raw.decode());after=release.manifest(xml)
    expected={"ServerScriptService/Services/Bootstrap","StarterPlayer/StarterPlayerScripts/TicketDeckV4"}
    assert prior.keys()==after.keys() and {k for k in prior if prior[k]!=after[k]}==expected
    assert after["ServerScriptService/Config/PassConfig"]==prior["ServerScriptService/Config/PassConfig"]
    assert "CCPrivateOwnerQA" not in raw.decode()
    return xml.encode(),"".join(diffs)
if __name__=="__main__":
    ap=argparse.ArgumentParser()
    for k in ("backup","server","client","out"): ap.add_argument("--"+k,required=True,type=Path)
    a=ap.parse_args()
    result,diff=build(a.backup.read_bytes(),a.server.read_text(),a.client.read_text())
    output=a.out/"Case Clicker - Owner QA - LOCAL ONLY.rbxlx"
    with output.open("xb") as f: f.write(result)
    (a.out/"Owner QA - Source diff.diff").write_text(diff)
    print(hashlib.sha256(result).hexdigest(),output)
