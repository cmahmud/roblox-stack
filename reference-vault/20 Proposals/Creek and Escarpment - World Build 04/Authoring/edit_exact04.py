from pathlib import Path
import sys,json,time
sys.path.insert(0,'/tmp/cc-integrated')
from studio_unified import docs,call,txt,lu
NAME='Case Clicker - Creek & Escarpment Build 04.rbxlx'
for _ in range(20):
 l=docs(); exact=[a for a in l if a.get('file')==NAME]
 if len(exact)==1 and exact[0].get('mode')=='Edit' and not exact[0].get('persistedToCloud'): break
 time.sleep(.45)
else:raise RuntimeError('Only exact isolated Build 04 Edit may be touched')
d=exact[0]
print('Named local target verified',NAME,'other Studio documents left untouched:',len(l)-1,flush=True)
G='assert(workspace:GetAttribute("CCWorldBuild")==4 and game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"wrong local target");\n'
mode=sys.argv[1]
for f in sys.argv[2:]:
 p=Path(f);print(p.name,lu(d,G+p.read_text()),flush=True)
if mode=='editspecific':
 mark=txt(call(d,'save_place'))
 assert any('LocalFile' in x and NAME in x and ('Saved' in x or 'NotNeeded' in x) for x in mark),mark
 print(mark,flush=True)
