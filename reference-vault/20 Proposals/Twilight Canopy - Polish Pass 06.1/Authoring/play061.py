from pathlib import Path
import json,time,math,shutil
D=Path('/tmp/cc-polish061')
s0=Path('/tmp/cc-world05/play05.py').read_text().split("d=s.wait(N,'Edit',40)")[0]
exec(s0.replace('/tmp/cc-world05','/tmp/cc-polish061').replace('Case Clicker - Enchanted Escarpment Build 05.rbxlx','Case Clicker - Twilight Canopy Polish 06.1.rbxlx').replace('==5 and','==6 and workspace:GetAttribute("CCWorldPolish")==1 and'))
routes=json.loads(Path('/tmp/cc-world06/canopy-route.json').read_text())
d=s.wait(N,'Edit',65)
results={}
def store():
 (D/'play.json').write_text(json.dumps(results,indent=2))
motions=Path('/tmp/cc-world06/motion06.luau').read_text()
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True);time.sleep(3.5)
 tests={
  'West shore to Rainshadow':[(-62,1,124),(-59,3.4,146),(-83,6.3,160),(-102,9,177),(-122,11.6,202),(-155,15.3,239),(-165,16,267),(-160,16,301)],
  'Arcade and hall':[(-20,1,28),(-11,1,28),(0,1,28),(10,1,28),(20,1,28),(31,1,28),(42,1,28),(51,1,28)],
  'Bellflower climb':[(-83,2,24),(-106,2,24),(-107,12,-5),(-107,23,-39),(-125,23,-39),(-143.5,23,-39),(-143.5,36,-7),(-143.5,51,28),(-155,51,28),(-155,51,4),(-167,51,4)],
  'Hollow entry and canopy tread':routes['West'],
  'Canopy span':[routes['Span'][0],*routes['Span'][2::2]],
  'Accessible lodge and ruined arch':[(150,24.6,307),(150,24.6,319),(150,24.6,330),(169.3,24.6,330),(182,24.6,330),(182,24.6,355),(182,24.6,383),(166,24.6,384),(166,24.6,389),(157,24.6,389)],
  'Cavern threshold both ways':[(43,2,-205.5),(53,2,-205.5),(77,2,-205.5),(53,2,-205.5),(43,2,-205.5),(43,2,-189)],
  'Bluecap bridge':[(187,7.2,52),(198,6.2,52),(206,5.4,55),(218,6.38,58),(228,6.15,57),(236,6.9,55),(244,8.16,53)]
 }
 for n,route in tests.items():results[n]=walk(d,n,route);store()
 results['motion']={}
 for n,p in [('grove',(-51,15,319)),('cavern',(76,2,-205.5)),('brook',(206,5.4,55))]:
  pose(d,p)
  results['motion'][n]=run(d,motions,'Client')
  print(n,results['motion'][n],flush=True)
 results['goats']=[]
 goatSrc='''
 local h=workspace:FindFirstChild("CC06Goatherd",true);local r={}
 for _,g in h:GetChildren() do
  local w=g.Torso.Withers.Position;local m=g.Head.Muzzle.Position
  r[g.Name]={state=g:GetAttribute("State"),xz={w.X,w.Z},height=m.Y-w.Y}
 end
 return r
 '''
 for i in range(5):
  results['goats'].append(run(d,goatSrc,'Server'));time.sleep(1.6)
 print('GOATS',json.dumps(results['goats']),flush=True)
 store()
finally:
 store()
 found=[p for p in s.docs() if p.get('file')==N]
 if len(found)==1:print('STOP',s.txt(s.call(found[0],'start_stop_play',is_start=False)),flush=True)
 for i in range(28):
  f=[p for p in s.docs() if p.get('file')==N]
  if len(f)==1 and f[0].get('mode')=='Edit': print('EDIT_CONFIRMED',flush=True);break
  if len(f)==1 and f[0].get('mode')=='Play' and i in [4,11,21]:
   print('STOP_AGAIN',s.txt(s.call(f[0],'start_stop_play',is_start=False)),flush=True)
  time.sleep(.6)

