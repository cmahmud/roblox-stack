from pathlib import Path
import hashlib,json,zipfile,shutil,re,xml.etree.ElementTree as ET
D=Path('/tmp/cc-world06')
V=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Twilight Canopy - World Build 06'
N='Case Clicker - Twilight Canopy Build 06'
src=D/(N+'.rbxlx')
B=V.parent/'Enchanted Escarpment - World Build 05'/'Case Clicker - Enchanted Escarpment Build 05.rbxlx'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
guard='95d1debdaa7a7446014221ed565b99b8fd86d19cd7ba01c14ba2e572bf963363'
assert sha(B)==sha(Path((D/'baseline.txt').read_text().strip()))==guard
assert sha(V.parent/'Visual Contract v1.0/DESIGN.md')=='8a225e892495cb1ee3e6cfafb3484f9b9854451cadea3b448e3e06ef2c212819'
audit=json.loads((D/'final-audit.log').read_text().strip().splitlines()[-1])
assert audit['build']==6 and audit['hidden']==0 and {'canopy','forest','caverns','brook','lodge','goats'}<=set(audit['groups']), audit
live=json.loads((D/'play06.json').read_text())
tests={}
for n,r in live.items():
 if isinstance(r,dict) and 'legs' in r:
  passed=sum(x['residual']<=2.4 and abs(x['y']-(x['goal']['2']+3))<=4.5 and x['floor']!='Air' for x in r['legs'])
  tests[n]={'legs':len(r['legs']),'passed':passed,'distance':round(sum(x['distance'] for x in r['legs']),1)}
anim={n:v for n,v in live.items() if n.startswith('motion ')}
meta={'sha256':sha(src),'bytes':src.stat().st_size,'backupSha256':guard,'studioAudit':audit,'liveTests':tests,'motion':anim,'sessionLighting':live.get('dusk')}
for d in ['Native Sources','Studio','QA']:(V/d).mkdir(exist_ok=True)
shutil.copy2(src,V/src.name)
shutil.copy2(D/'Start here.md',V/'Start here.md')
for f in sorted(D.glob('*.luau')):shutil.copy2(f,V/'Native Sources'/f.name)
for f in sorted(D.glob('*.py')):shutil.copy2(f,V/'Native Sources'/f.name)
if (D/'canopy-route.json').exists():shutil.copy2(D/'canopy-route.json',V/'Native Sources'/'canopy-route.json')
for f in list(D.glob('06 - *.jpg'))+list(D.glob('06 - *.mp4')):
 if f.name not in {'06 - Block terrain review.jpg','06 - Classic shoulders.jpg'}:shutil.copy2(f,V/'Studio'/f.name)
for n in ['final-reopen.log','final-audit.log','native-play06.log','play06.json','resources.txt','canopy-qa.txt']:
 f=D/n
 if f.exists():
  txt=re.sub(r'\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b','<ephemeral>',f.read_text())
  (V/'QA'/n).write_text(txt)
(V/'QA'/'Build identity.json').write_text(json.dumps(meta,indent=2))
with (V/'Start here.md').open('a') as fo:
 fo.write('\n## Live evidence\n\n')
 for n,r in tests.items():fo.write(f'- {n}: {r["passed"]}/{r["legs"]} attempted legs reached the expected XZ and height, grounded; {r["distance"]:.1f} studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.\n')
 fo.write(f'\n{audit["parts"]} native Workspace BaseParts (Terrain counted separately); {audit["hidden"]} hidden collidable BaseParts. See QA for exact motion/goat snapshots and activity by location. File SHA-256: `{meta["sha256"]}`.\n')
files=[f for f in sorted(V.rglob('*')) if f.is_file() and 'Backups' not in f.relative_to(V).parts and f.name!='Checksums.sha256']
mf=V/'QA/Checksums.sha256'
mf.write_text(''.join(f'{sha(x)}  {x.relative_to(V).as_posix()}\n' for x in files))
z=D/(N+'.zip')
with zipfile.ZipFile(z,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as zz:
 for f in files+[mf]:
  if f.suffix!='.mp4':zz.write(f,f.relative_to(V))
with zipfile.ZipFile(z) as zz:
 assert zz.testzip() is None and hashlib.sha256(zz.read(src.name)).hexdigest()==meta['sha256']
print(json.dumps({'zip':z.stat().st_size,'place':meta['bytes'],'tests':tests,'motion':anim,'sha256':meta['sha256']},indent=2))

