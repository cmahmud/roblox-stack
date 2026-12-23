from pathlib import Path
import hashlib,json,zipfile,shutil,re
D=Path('/tmp/cc-world07')
V=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Wildlight Valley - World Build 07'
N='Case Clicker - Wildlight Valley Build 07'
S=D/(N+'.rbxlx')
B=V.parent/'Twilight Canopy - Polish Pass 06.1'/'Case Clicker - Twilight Canopy Polish 06.1.rbxlx'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
h='aa0ebc9b0937f1e99e233bdbcb06e8d64ecce226ff6108d67831e8b54f22f3af'
assert sha(B)==sha(Path((D/'baseline.txt').read_text().strip()))==h
assert sha(V.parent/'Visual Contract v1.0/DESIGN.md')=='8a225e892495cb1ee3e6cfafb3484f9b9854451cadea3b448e3e06ef2c212819'
a=json.loads((D/'final-audit.json').read_text())
p=json.loads((D/'play07.json').read_text())
assert a['world']==7 and a['hidden']==0 and {'aquatic','wildlife','undergrowth','dragons','ruins'}<=set(a['groups']),a
assert all(a['groups'][k]['solids']==0 for k in ('aquatic','wildlife','dragons','undergrowth'))
walks={}
for n,r in p.items():
 if isinstance(r,dict) and 'legs' in r:
  ok=[x['residual']<=2.4 and abs(x['y']-(x['goal']['2']+3))<=4.5 and x['floor']!='Air' for x in r['legs']]
  walks[n]={'attempted':len(ok),'passed':sum(ok),'distance':round(sum(x['distance'] for x in r['legs']),1)}
meta={'sha256':sha(S),'bytes':S.stat().st_size,'backupSha256':h,'world':a,'walks':walks}
for n in ['Authoring','Studio','QA']:(V/n).mkdir(exist_ok=True)
shutil.copy2(S,V/S.name)
shutil.copy2(D/'Start here.md',V/'Start here.md')
with (V/'Start here.md').open('a') as f:
 f.write('\n### Recorded outcome\n\n')
 f.write(f'Saved file digest `{meta["sha256"]}`. {a["parts"]} total native map BaseParts excluding Terrain; {a["hidden"]} fully hidden solid volumes.\n')
 for n,r in walks.items():f.write(f'- {n}: {r["passed"]}/{r["attempted"]} attempted locomotion waypoints passed; {r["distance"]:.1f} studs captured.\n')
for f in D.iterdir():
 if f.suffix in ('.py','.luau') or f.name=='ruins-route.json':shutil.copy2(f,V/'Authoring'/f.name)
 if f.suffix in ('.jpg','.mp4') and f.name.startswith('07 - '):shutil.copy2(f,V/'Studio'/f.name)
 if f.suffix in ('.json','.log','.txt') and f.name not in ('baseline.txt','packaging.log'):
  txt=re.sub(r'\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b','<ephemeral>',f.read_text(),flags=re.I)
  (V/'QA'/f.name).write_text(txt)
if (D/'Audio studies').is_dir():
 shutil.copytree(D/'Audio studies',V/'Audio studies',dirs_exist_ok=True)
(V/'QA'/'Build identity.json').write_text(json.dumps(meta,indent=2))
items=[f for f in sorted(V.rglob('*')) if f.is_file() and 'Backups' not in f.relative_to(V).parts and f.name!='Checksums.sha256']
mf=V/'QA'/'Checksums.sha256'; mf.write_text(''.join(f'{sha(f)}  {f.relative_to(V).as_posix()}\n' for f in items))
Z=D/(N+'.zip')
with zipfile.ZipFile(Z,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for f in items+[mf]:
  if f.suffix.lower() not in ('.mp4','.wav'):z.write(f,f.relative_to(V))
with zipfile.ZipFile(Z) as z:
 assert z.testzip() is None and hashlib.sha256(z.read(S.name)).hexdigest()==sha(S)
print(json.dumps({'archive':Z.stat().st_size,**meta},indent=2))

