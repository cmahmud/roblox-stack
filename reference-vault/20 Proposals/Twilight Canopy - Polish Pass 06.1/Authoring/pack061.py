from pathlib import Path
import hashlib,json,zipfile,shutil,re
D=Path('/tmp/cc-polish061')
V=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Twilight Canopy - Polish Pass 06.1'
N='Case Clicker - Twilight Canopy Polish 06.1'
S=D/(N+'.rbxlx')
B=V.parent/'Twilight Canopy - World Build 06'/'Case Clicker - Twilight Canopy Build 06.rbxlx'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
h='ccea85405dc722662ae700656dcb6e1af4e6049a58621203dbf2d73e5914c8bb'
assert sha(B)==sha(Path((D/'baseline.txt').read_text().strip()))==h
assert sha(V.parent/'Visual Contract v1.0/DESIGN.md')=='8a225e892495cb1ee3e6cfafb3484f9b9854451cadea3b448e3e06ef2c212819'
bef=json.loads((D/'before-scan.json').read_text())
aft=json.loads((D/'final-scan.json').read_text())
a=json.loads((D/'play.json').read_text())
def compact(p):
 return {'parts':p['count'],'solid':p['solids'],'hidden':p['hidden'],
  'grid':{k:sum(d[k] for d in p['grid'].values()) for k in ('dry','water','miss')},
  'routes':{n:{k:x[k] for k in ('samples','gap','high','clearance')} for n,x in p['routes'].items()},
  'duplicates':p['exactCoplanars']}
assert bef['hidden']==aft['hidden']==0
rows={}
for k,x in a.items():
 if isinstance(x,dict) and 'legs' in x:
  ok=[q['residual']<=2.4 and abs(q['y']-q['goal']['2']-3)<=4.5 and q['floor']!='Air' for q in x['legs']]
  rows[k]={'tested':len(ok),'passed':sum(ok),'distance':round(sum(q['distance'] for q in x['legs']),1)}
identity={'sha256':sha(S),'bytes':S.stat().st_size,'backupSha256':h,'before':compact(bef),'after':compact(aft),'playRoutes':rows,'motion':a.get('motion'),'goats':a.get('goats')}
for n in ('Authoring','Studio','QA'):(V/n).mkdir(exist_ok=True)
shutil.copy2(S,V/S.name)
shutil.copy2(D/'Start here.md',V/'Start here.md')
with (V/'Start here.md').open('a') as f:
 f.write(f'\n## Exact saved verification\n\nArchive place SHA-256: `{sha(S)}`.\n')
 f.write(f"World samples: {sum(identity['after']['grid'].values()):,}. Route samples: {sum(q['samples'] for q in aft['routes'].values()):,}. Hidden collidable parts: {aft['hidden']}.\n")
 for k,v in rows.items():f.write(f'- {k}: {v["passed"]}/{v["tested"]} walking checkpoints passed, {v["distance"]:.1f} studs measured.\n')
for p in D.iterdir():
 if p.suffix in ('.luau','.py'):shutil.copy2(p,V/'Authoring'/p.name)
 if p.suffix in ('.json','.log','.txt') and p.name not in {'packaging.log','baseline.txt'}:
  txt=re.sub(r'\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b','<ephemeral>',p.read_text(),flags=re.I)
  (V/'QA'/p.name).write_text(txt)
 if p.suffix=='.jpg' and all(x not in p.name for x in ('East rim ridge','Before - Farshore cottages','Southern treeline')):
  shutil.copy2(p,V/'Studio'/p.name)
(V/'QA'/'Build identity.json').write_text(json.dumps(identity,indent=2))
items=[p for p in sorted(V.rglob('*')) if p.is_file() and 'Backups' not in p.relative_to(V).parts and p.name!='Checksums.sha256']
m=V/'QA'/'Checksums.sha256'
m.write_text(''.join(f'{sha(p)}  {p.relative_to(V).as_posix()}\n' for p in items))
Z=D/(N+'.zip')
with zipfile.ZipFile(Z,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for p in items+[m]:z.write(p,p.relative_to(V))
with zipfile.ZipFile(Z) as z:
 assert z.testzip() is None and hashlib.sha256(z.read(S.name)).hexdigest()==sha(S)
print(json.dumps({'zip':Z.stat().st_size,'stats':identity['after'],'walks':rows},indent=2))

