from pathlib import Path
import hashlib,re,xml.etree.ElementTree as E,os
root=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
base=root/'Deepways Polish - World Build 11'/'Case Clicker - Deepways Polish World Build 11.rbxlx'
project=root/'Ticket Deck v3 - Build 11 Prototype'
backup=project/'Backups'/'Build 11 - pre-Ticket Deck v3.rbxlx'
out=project/'Case Clicker - Ticket Deck v3 Playtest.rbxlx'
source=Path(__file__).with_name('TicketDeckV3.client.luau')
expected='403609ba4f88b240feaad3ff42c3c1a6d73ffa20046e459e8cca6d6db120b173'
b=base.read_bytes(); c=backup.read_bytes()
assert hashlib.sha256(b).hexdigest()==expected and b==c,'Backup/source mismatch'
script=source.read_bytes()
assert b']]>' not in script
needle=b'<string name="Name">StarterPlayerScripts</string>'
assert b.count(needle)==1
j=b.index(b'</Properties>',b.index(needle))+len(b'</Properties>')
tag=b'''
            <Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">
                <Properties>
                    <string name="Name">TicketDeckV3</string>
                    <bool name="Disabled">false</bool>
                    <ProtectedString name="Source"><![CDATA['''+script+b''']]></ProtectedString>
                </Properties>
            </Item>'''
new=b[:j]+tag+b[j:]
assert new.replace(tag,b'',1)==b
tree=E.fromstring(new)
data=tree.findall('./Item[@class="StarterPlayer"]/Item[@class="StarterPlayerScripts"]/Item[@referent="RBXTD31160AEB3714594B8B95419981104F0"]')
assert len(data)==1 and data[0].findtext('Properties/ProtectedString')==script.decode('utf-8')
tmp=out.with_suffix('.td3-staged')
tmp.write_bytes(new);os.replace(tmp,out)
print('Verified sole injected script. Prototype:',out)
print('SHA-256:',hashlib.sha256(out.read_bytes()).hexdigest(),'bytes:',out.stat().st_size)
