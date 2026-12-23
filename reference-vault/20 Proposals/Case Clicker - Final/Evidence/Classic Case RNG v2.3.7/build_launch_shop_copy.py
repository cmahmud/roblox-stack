"""Revision 2: retain all native ownership; allow sale prompts only for VIP, Radio, Custom Tag."""
import difflib, json, zlib
from build_launch_admin import D,C,HUD,one,v22,rc5,patch_scripts,SHA256
BASE="0aaebbadbf92a4cc890e3061140882627128bbc5d314d7da7a7186fd173acf6b"
backup=D/'Backups/Final owner admin r1 - verified before shop copy.rbxlx'
base=backup.read_bytes()
assert SHA256(base)==BASE
out=D/'Release'
out.mkdir(exist_ok=True)
before=v22.manifest(base.decode())
old={k:v[0] for k,v in before.items()}
s=old.copy()
s[C]=one(s[C],'skip = table.freeze({ id = 2129963654, onSale = true','skip = table.freeze({ id = 2129963654, onSale = false')
s[HUD]=one(s[HUD],'local note=pass and "Passes are not available yet"','local note=pass and "Roblox gamepasses"')
s[HUD]=one(s[HUD],'say("Skip Animation pass is not available yet.",true)','say("Requires the Skip Animation pass.",true)')
s[HUD]=one(s[HUD],'"Requires the Skip Animation pass (not available yet).",true,true','"Requires the Skip Animation pass.",true,true')
s[HUD]=one(s[HUD],'-- No connected source for pass ownership; acquisition and Skip remain unavailable.','-- Start closed; the initial server snapshot supplies the real Skip entitlement.')
keys=[k for k in s if s[k]!=old[k]]
assert set(keys)=={C,HUD}
xml=patch_scripts(base.decode(),before,s)
after=v22.manifest(xml)
assert len(after)==92 and {k:v[0] for k,v in after.items()}==s
assert patch_scripts(xml,after,old).encode()==base
legacy=(D/'Backups/Final v2.3.6 - verified before launch admin.rbxlx').read_text()
baseline=v22.manifest(legacy)
lint_scripts=s.copy();lint_scripts[C]=baseline[C][0]
lint_xml=patch_scripts(xml,after,lint_scripts)
v22.lint(lint_xml,v22.manifest(lint_xml),baseline)
assert s[C].count("onSale = true")==3 and s[C].count("onSale = false")==5
assert 'Passes are not available yet' not in s[HUD] and s[HUD].count('Requires the Skip Animation pass.')==2
p=out/'Classic Case RNG - final owner admin.rbxlx';p.write_bytes(xml.encode());sha=SHA256(p.read_bytes())
assert rc5.extract_sources(p,out/'place_sources.luau')==92
(out/'changes.diff').write_text(''.join(x for k in sorted(keys) for x in difflib.unified_diff(old[k].splitlines(True),s[k].splitlines(True),'a/'+k,'b/'+k)))
all_old={k:v[0] for k,v in baseline.items()}
all_keys=sorted(k for k in s if s[k]!=all_old[k])
(out/'cumulative.diff').write_text(''.join(x for k in all_keys for x in difflib.unified_diff(all_old[k].splitlines(True),s[k].splitlines(True),'a/'+k,'b/'+k)))
for side,source in [('base',all_old),('new',s)]:
    dst=out/('lsp-'+side);dst.mkdir(exist_ok=True)
    for k in all_keys:(dst/(k.split('/')[-1]+'.luau')).write_text(source[k])
manifest=json.loads((D/'Final/manifest.json').read_text())
manifest.update(base=BASE,sha256=sha,offerPasses=['vip','radio','tag'],sources={k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(s.items())})
(out/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
(out/'SHA256SUMS.txt').write_text(sha+'  '+p.name+'\n'+BASE+'  '+str(backup)+'\n')
print(p,sha,keys,flush=True)
