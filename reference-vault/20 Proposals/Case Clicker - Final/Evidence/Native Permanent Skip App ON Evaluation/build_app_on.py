import difflib,hashlib,json,zlib
from pathlib import Path
D=Path('/private/tmp/cc-skip-native-on')
O=Path('/private/tmp/cc-skip-native-off')
P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
A='local SKIP_NATIVE_OFFER_APPROVED = false'
B='local SKIP_NATIVE_OFFER_APPROVED = true'
official='bf4d0704b7d829598009bb66f8634fee5ba6d636976b2a4deb9c18ff85ee9295'
raw=(P/'Backups/Native Permanent Skip OFF - verified before app-on evaluation.rbxlx').read_bytes()
assert hashlib.sha256(raw).hexdigest()==official and raw.count(A.encode())==1 and B.encode() not in raw
release=raw.replace(A.encode(),B.encode(),1);assert release.replace(B.encode(),A.encode(),1)==raw
rb=D/'Classic Case RNG - Native Permanent Skip App ON Evaluation.rbxlx'
rb.write_bytes(release)
sha=hashlib.sha256(rb.read_bytes()).hexdigest()
print(rb,sha,flush=True)
src=(O/'place_sources.luau').read_text();assert src.count(A)==1 and B not in src
(D/'place_sources.luau').write_text(src.replace(A,B,1))
b=(O/'lsp-new/Bootstrap.luau').read_text();assert b.count(A)==1 and B not in b
n=b.replace(A,B)
(D/'changes.diff').write_text(''.join(difflib.unified_diff(b.splitlines(True),n.splitlines(True),'a/ServerScriptService/Services/Bootstrap','b/ServerScriptService/Services/Bootstrap')))
m=json.loads((O/'manifest.json').read_text())
m['base']=official;m['sha256']=sha;m['nativePermanentOfferEnabled']=True;m['changed']=['ServerScriptService/Services/Bootstrap']
m['sources']['ServerScriptService/Services/Bootstrap']={'length':len(n.encode()),'crc32':'%08x'%(zlib.crc32(n.encode())&0xffffffff)}
(D/'manifest.json').write_text(json.dumps(m,indent=2)+'\n')
for side,source in (('base',b),('new',n)):
 (D/('lsp-'+side)).mkdir(exist_ok=True)
 (D/('lsp-'+side)/'Bootstrap.luau').write_text(source)
