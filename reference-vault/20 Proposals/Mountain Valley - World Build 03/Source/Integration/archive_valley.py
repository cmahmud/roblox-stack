from pathlib import Path
import json,hashlib,shutil,zipfile,re,sys
D=Path('/tmp/cc-valley')
vault=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Mountain Valley - World Build 03'
name='Case Clicker - Mountain Valley Build 03.rbxlx'
out=D/'Case Clicker - Mountain Valley Build 03.zip'
assert not vault.exists() and not out.exists()
for fn in (D/name,D/'01 Build 03.md',D/'scope.txt',D/'final-reopen.log'):
 assert fn.is_file() and fn.stat().st_size,fn
for p in (vault/'Source',vault/'Historical Geography',vault/'Studio',vault/'QA'):p.mkdir(parents=True,exist_ok=True)
digest=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
shutil.copy2(D/name,vault/name)
shutil.copy2(D/'01 Build 03.md',vault/'01 Build 03.md')
where=Path('/tmp/cc-valley-history/Valley 03 - Historical geography.md')
if where.is_file():shutil.copy2(where,vault/'Historical Geography'/where.name)
for fp in sorted(where.parent.glob('reference-*.png')):
 shutil.copy2(fp,vault/'Historical Geography'/fp.name)
for p in D.glob('03 - *.jpg'):
 if p.name!='03 - Whitecap overlook.jpg':shutil.copy2(p,vault/'Studio'/p.name)
for p in D.glob('Case Clicker - *.mp4'):
 if 'original' not in p.name:shutil.copy2(p,vault/'Studio'/p.name)
for gl in ('*.log','*-evidence.json','scope.txt','resource-scope.txt'):
 for p in D.glob(gl):
  data=p.read_text(errors='replace')
  # Drop random ephemeral bridge identifiers, not content hashes or gameplay coordinates.
  data=re.sub(r"\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b","<ephemeral ID>",data)
  (vault/'QA'/p.name).write_text(data)
for src in ['','-terrain','-lodge','-falls','-weather']:
 p=Path(str(D)+src)
 q=vault/'Source'/(src[1:] if src else 'Integration')
 q.mkdir()
 for f in p.iterdir() if p.exists() else []:
  if f.is_file() and f.suffix in ('.py','.luau','.md') and f.name!='01 Build 03.md':shutil.copy2(f,q/f.name)
items=sorted(p for p in vault.rglob('*') if p.is_file())
(vault/'QA'/'Checksums.sha256').write_text(''.join(f'{digest(p)}  {p.relative_to(vault).as_posix()}\n' for p in items))
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=5) as z:
 for p in items+[vault/'QA/Checksums.sha256']:
  if p.suffix!='.mp4' and (not p.name.startswith('reference-') or p.name in ['reference-102.0.png','reference-504.0.png','reference-510.0.png','reference-534.0.png']):z.write(p,p.relative_to(vault))
with zipfile.ZipFile(out) as z:assert z.testzip() is None
print('Archive verified',out.stat().st_size,'bytes; place SHA256',digest(D/name))
