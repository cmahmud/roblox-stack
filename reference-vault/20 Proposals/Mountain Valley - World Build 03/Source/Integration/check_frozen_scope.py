from pathlib import Path
import hashlib,xml.etree.ElementTree as X,json
D=Path('/tmp/cc-valley');sav=D/'Case Clicker - Mountain Valley Build 03.rbxlx'
base=Path('/tmp/cc-world02/Case Clicker - Signal Pier & Heritage Build 02.rbxlx')
prior=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Unified Local Development - World Build 02'/base.name
control=prior.parent.parent/'Visual Contract v1.0'/'DESIGN.md'
def h(p):return hashlib.sha256(p.read_bytes()).hexdigest()
want='e9f44cad91106dcadd3345fbe6c392ada0efccc6572a31e5dfe00bd31db05065'
assert h(base)==h(prior)==want
assert h(control)=='8a225e892495cb1ee3e6cfafb3484f9b9854451cadea3b448e3e06ef2c212819'
a,b=X.parse(base),X.parse(sav)
def n(d):return d.findtext('./Properties/string[@name="Name"]')
def items(t,key):return [q for q in t.findall('.//Item') if n(q)==key]
def unique(t,key):
 obj=items(t,key);assert len(obj)==1,(key,len(obj));return obj[0]
def src(t,key):return unique(t,key).findtext('./Properties/ProtectedString[@name="Source"]')
names=['CCGame','CCSocialServer','CCInterface','CCWeatherServer']
for k in names:assert src(a,k)==src(b,k),k
roots = {k:len(unique(b,k).findall('.//Item')) for k in ['CCWorld03LowerShore','Greenfinch','CCCaseModels']}
case=lambda f:{n(x):len(x.findall('.//Item')) for x in unique(f,'CCCaseModels').findall('./Item')}
assert case(a)==case(b) and len(case(b))==7
assert not b.findall('.//Item[@class="MeshPart"]')
ship_a,ship_b=unique(a,'Greenfinch'),unique(b,'Greenfinch')
assert [n(z) for z in ship_a.findall('.//Item')]==[n(z) for z in ship_b.findall('.//Item')]
print(json.dumps({'sha256':h(sav),'untouchedBuild02':want,'unchangedRuntimeSource':names,'referencedRoots':roots,'preservedCaseModels':case(b),'capturedExternalMeshParts':0},indent=2))
