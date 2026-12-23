from pathlib import Path
import difflib, sys
import build_rc5_v21 as base

root=Path(base.ROOT)
backup=root/'Backups/Final v2.1.1 - verified before landscape shop fix.rbxlx'
place=Path(base.CANONICAL_PATH)
expected='1e2a230bf1479712743fefc28b7ce997a5fb58b9838c15cd5835705a32420d8d'
assert base.sha256_file(backup)==expected

def one(s,a,b):
    assert s.count(a)==1,(a,s.count(a))
    return s.replace(a,b)


def client(s):
    return one(s, '        text(b,"Benefit",sub,left,h/2+1,tw,20,16,item.id=="tag" and rgb("8B3652") or muted,body,L)', """        local compact=tw<150
        local benefit=text(b,"Benefit",sub,left,h/2+1,tw,compact and 27 or 20,compact and 11 or 16,item.id=="tag" and rgb("8B3652") or muted,body,L,compact)
        benefit.TextTruncate=Enum.TextTruncate.AtEnd""")

def lint(xml):
    base.run_lints(xml)
    assert base.ET.fromstring(xml).find('.//Item[@class="SoundService"]/Properties/token[@name="DefaultListenerLocation"]').text=='2'

if '--lint-only' in sys.argv:
    lint(place.read_text())
    print('PASS lints')
    sys.exit()
xml=backup.read_text()
diff=[]
for name,fn in [('TicketDeckV4',client)]:
    xml,old,new=base.replace_script_cdata(xml,name,fn,name)
    diff.extend(difflib.unified_diff(old.splitlines(True),new.splitlines(True),'a/'+name,'b/'+name))
lint(xml)
assert place.read_bytes() in (backup.read_bytes(),xml.encode())
tmp=place.with_suffix('.tmp')
tmp.write_text(xml)
tmp.replace(place)
(root/'Evidence/v2.1.1-to-v2.1.2-landscape shop.diff').write_text(''.join(diff))
print(base.extract_sources(place,base.PLACE_SOURCES_PATH))
sha=base.sha256_file(place)
log=Path(base.SHA_LOG_PATH)
if sha not in log.read_text():
    with log.open('a') as f: f.write(f'{sha}  Studio Test Build/Case Clicker - Final.rbxlx (v2.1.2 landscape shop)\n')
print(sha)
