from pathlib import Path
import hashlib,sys,difflib,re,shutil
r=Path("Case Clicker - Private Test - Admin and Open Again r3.rbxlx")
p=Path("Case Clicker - Private Test - Admin and Open Again r4.rbxlx")
root=Path.home()/"ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
sys.path.insert(0,str(root/"Evidence"))
import build_rc5_v21 as base
import build_v22_release_pass as release
raw=r.read_bytes()
sha=lambda b:hashlib.sha256(b).hexdigest()
assert sha(raw)=="098b774246faaed87ce0d4b25095e7aed7e3d02ce7098e29eebe067262606815"
prior=(Path("Backups")/"Private Test v24 - verified before regular admin.rbxlx").read_bytes()
assert sha(prior)=="ea2faebc28dd8f93167045d88c92d6725acacbeae71dc5b56cfb3f5b6307ddbe"
r3backup=Path("Backups/Admin r3 - verified before price revision.rbxlx")
with r3backup.open("xb") as f:f.write(raw)
assert r3backup.read_bytes()==raw
old='id = 2132254734,\n\t\t\tonSale = false,\n\t\t\tprice = 650,'
new=old.replace("650","999")
key="ServerScriptService/Config/PassConfig"
xml,a,b=base.replace_script_cdata(raw.decode(),"PassConfig",lambda s:base.replace_once(s,old,new,"owner-approved Skip price"),key)
data=xml.encode()
assert data.count(new.encode())==1 and data.replace(new.encode(),old.encode())==raw
assert b.count("onSale = false")==4 and "onSale = true" not in b
assert re.findall(r"\[(\d+)\]\s*=\s*table.freeze",b)==["10791243107"]
with p.open("xb") as f:f.write(data)
(Path("Evidence")/"admin-r3-to-r4-skip-price.diff").write_text("".join(difflib.unified_diff(a.splitlines(True),b.splitlines(True),fromfile="a/"+key,tofile="b/"+key)))
assert base.extract_sources(p,Path("Evidence/place_sources.luau"))==90
print("private candidate",sha(data),p)
