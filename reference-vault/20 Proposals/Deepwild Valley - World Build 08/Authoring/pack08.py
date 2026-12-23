from pathlib import Path
import hashlib, json, re, shutil, zipfile, xml.etree.ElementTree as ET
D=Path('/tmp/cc-world08')
V=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Deepwild Valley - World Build 08'
N='Case Clicker - Deepwild Valley Build 08'
S=D/(N+'.rbxlx')
B=V.parent/'Wildlight Valley - World Build 07'/'Case Clicker - Wildlight Valley Build 07.rbxlx'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
old='30a1c58b56595628a19b0a367d131294b049751a54bf317a2c231d8d92375ea7'
assert sha(B)==old
backups=list((V/'Backups').rglob(B.name))
assert len(backups)==1 and sha(backups[0])==old
assert sha(V.parent/'Visual Contract v1.0/DESIGN.md')=='8a225e892495cb1ee3e6cfafb3484f9b9854451cadea3b448e3e06ef2c212819'
r=ET.parse(S)
name=lambda i:i.findtext('./Properties/string[@name="Name"]')
w=next(i for i in r.getroot().findall('Item') if i.get('class')=='Workspace')
f=[name(c) for c in w.findall('Item')]
branches=[i for i in w.findall('Item') if name(i)=='CC08 Deepwild']
assert len(branches)==1
scripts={name(i):i.findtext('./Properties/ProtectedString[@name="Source"]') for i in r.iter('Item') if i.get('class') in ('Script','LocalScript')}
required={'CC08SoundingCaves','CC08Seasons','CC08Lanternfold','CC08Elders','Transit08','CC08TempleServer','CC08TempleClient'}
assert required <= scripts.keys(),(required-scripts.keys(),scripts.keys())
assert not any('DataStoreService' in (scripts[n] or '') or 'HttpService:GetAsync(' in (scripts[n] or '') for n in required)
asset={'sha256':sha(S),'bytes':S.stat().st_size,'baseSha256':old,'build':8,'localOnly':True,'modules':[name(i) for i in branches[0].findall('Item')],'runtimeScripts':sorted(required)}
for dest in ['Authoring','Studio','QA']:(V/dest).mkdir(exist_ok=True)
shutil.copy2(S,V/S.name)
shutil.copy2(D/'Start here.md',V/'Start here.md')
for a in D.iterdir():
 if a.suffix in ('.py','.luau') and a.name not in ('probe.luau','heights.luau','transitSurvey.py'):shutil.copy2(a,V/'Authoring'/a.name)
 if a.name.startswith('08 - ') and a.suffix.lower() in ('.jpg','.png','.mp4'):shutil.copy2(a,V/'Studio'/a.name)
 if a.suffix in ('.log','.json') and a.stat().st_size<130000 and a.name not in ('peak-grid.json','transitHeights.json','packaging.log'):
  (V/'QA'/a.name).write_text(re.sub(r'\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b','<studio-session>',a.read_text(errors='replace'),flags=re.I))
(V/'QA'/'Build identity.json').write_text(json.dumps(asset,indent=2))
files=[i for i in sorted(V.rglob('*')) if i.is_file() and 'Backups' not in i.relative_to(V).parts and i.name!='Checksums.sha256']
m=V/'QA'/'Checksums.sha256';m.write_text(''.join(f"{sha(i)}  {i.relative_to(V)}\n" for i in files))
Z=D/(N+'.zip')
with zipfile.ZipFile(Z,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for f in files+[m]:
  if f.suffix.lower()!='.mp4':z.write(f,f.relative_to(V))
with zipfile.ZipFile(Z) as z:
 assert z.testzip() is None and hashlib.sha256(z.read(S.name)).hexdigest()==asset['sha256']
print(json.dumps({'archiveBytes':Z.stat().st_size,**asset},indent=2))

