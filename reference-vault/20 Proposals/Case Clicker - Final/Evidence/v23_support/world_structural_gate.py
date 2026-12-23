import sys,json,hashlib,xml.etree.ElementTree as E
from pathlib import Path
from v23_world import apply,HOME,BOOT,HALL
from before_manifest import CANON,EXPECTED
def D(x):return hashlib.sha256(x.encode()).hexdigest()
xml=CANON.read_bytes().decode();m=json.loads((HOME/'before-removal-manifest.json').read_text());assert D(xml)==EXPECTED
new=apply(xml,before_screenshot='/private/tmp/cc-v23-root/v2.3-plaza-before.jpg')
# Verify every original, unmodified instance's entire property tree; terrain, paths and vegetation cannot change.
def maps(xml):
 r=E.fromstring(xml);nodes={}; scripts={}
 def walk(e,path):
  for i in e.findall('Item'):
   rf=i.get('referent'); assert not rf in nodes
   pr=i.find('Properties');name=i.get('class') if pr is None else pr.findtext('string[@name="Name"]',i.get('class'))
   pt=path+'/'+name
   nodes[rf]=(pt,D(E.tostring(pr,encoding='unicode')) if pr is not None else None)
   s=pr.find('ProtectedString[@name="Source"]') if pr is not None else None
   if s is not None:scripts[pt.strip('/')]=s.text or ''
   walk(i,pt)
 walk(r,'');return nodes,scripts
old,orig=maps(xml);now,src=maps(new)
rm=set(old)-set(now)
assert rm=={i['referent'] for i in m['remove']}
changed={k for k in set(now)&set(old) if now[k]!=old[k]};assert changed=={BOOT,'RBXRC2Acf2ed3a3f7f545e4a8548ea9'},changed
added={k:now[k][0] for k in set(now)-set(old)};print('removed',len(rm),'added',len(added),'changed',len(changed),'scripts',len(src))
assert len(added)==57 and len(src)==len(orig)+2,(len(added),added)
for k,v in src.items():
 if k.endswith('GlobalRankService') or k.endswith('GlobalRankFaces'):
  assert v==(HOME/('GlobalRankService.luau' if k.endswith('GlobalRankService') else 'GlobalRankFaces.client.luau')).read_text()
assert sum('/CCWorld04EastHall/CC23RankFaces/' in v for v in added.values())==4
(HOME/'world-partial.rbxlx').write_bytes(new.encode())
(HOME/'place_sources.luau').write_text('return {\n'+''.join('[%s]=[==[\n%s]==],\n'%(json.dumps(k),v) for k,v in sorted(src.items()))+'}\n')
print('sha256 of world-only scratch',D(new))

