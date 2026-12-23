from pathlib import Path
import sys,json,re,base64,os
D=Path('/tmp/cc-world06')
base=Path('/tmp/cc-world05/play05.py').read_text().split("d=s.wait(N,'Edit',40)")[0]
exec(base.replace('/tmp/cc-world05','/tmp/cc-world06').replace('Case Clicker - Enchanted Escarpment Build 05.rbxlx','Case Clicker - Twilight Canopy Build 06.rbxlx').replace('==5 and','==6 and'))
import shutil,time
routes=json.loads((D/'canopy-route.json').read_text())
def extra(name,r):
 print('EXTRA',name,r,flush=True)
def camera_set():
 for row in [
 ('06 - Twilight Canopy overview',(102,147,225),(0,23,-82),66),
 ('06 - Ancient Oaks and suspended bridge',(32,69,266),(5,38,351),66),
 ('06 - Walkable canopy branches',(-79,43,305),(-35,46,347),63),
 ('06 - Red Hart fireplace',(149,30,324),(151,28.8,347),70),
 ('06 - Mosswell ruins',(171,32,354),(183,28,385),65),
 ('06 - Sundial Hollow',(106,2.3,-204),(107,2,-230),70),
 ('06 - Twilight lakeside',(73,14,113),(3,6,17),62),
 ]:cam(d,*row)
def snapshot(d):
 q='''
local h=workspace:FindFirstChild("CC06Goatherd",true)
local out={}
if not h then return out end
for _,g in h:GetChildren() do
 local w=g.Torso.Withers.Position;local m=g.Head.Muzzle.Position
 out[g.Name]={state=g:GetAttribute("State"),y=w.Y,x=w.X,z=w.Z,muzzle=m.Y,deltaY=m.Y-w.Y}
end
return out
'''
 return run(d,q,'Server')
def animals(d):
 pose(d,(-129,16,236))
 batch=[]
 for i in range(6):
  batch.append(snapshot(d));time.sleep(1.4)
 return batch
def measure(d,p):
 pose(d,p)
 a=(D/'motion06.luau').read_text()
 return run(d,a,'Client')
d=s.wait(N,'Edit',65)
camera_set()
out={};record=False
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True);time.sleep(3.2)
 out['dusk']=run(d,'return {time=game:GetService("Lighting").ClockTime}','Client')
 paths={
 'Old shore to canopy':[(64,15.75,252.4),(48,15.1,274),(23,15,283),(-8,15,289),(-26,15,304),(-52,15,316),(-54,15,324.5)],
 'West hollow trunk':routes['West'],
 'Suspended bridge': [routes['Span'][0],*routes['Span'][1::2],routes['Span'][-1]],
 'East treehouse to trunk': [routes['Span'][-1],*routes['East'][-4::-1]],
 'Lodge interior and ruins':[(127,17,250),(139,18.4,261),(127,20.5,275),(136,22.4,291),(150,24.6,307),(150,24.6,319),(150,24.6,330),(150,24.6,337),(150,24.6,330),(169.3,24.6,330),(182,24.6,330),(182,24.6,354),(182,24.6,383),(166,24.6,384),(166,24.6,389),(157,24.6,389)],
 'Behind falls full cavern loop':[(43,2,-205.5),(53,2,-205.5),(77,2,-205.5),(83,2,-205.5),(96,-2,-205.5),(113,-2,-205.5),(133,-2,-205.5),(133,-2,-212),(133,2,-224),(133,6,-236),(133,6,-242),(104,6,-242),(77,6,-242),(77,6,-236),(77,4,-224),(77,2,-212),(77,2,-205.5)],
 'Bluecap Saddle':[(122,4.58,56),(137,5,57),(150,5.23,55),(168,4.8,52),(187,7.2,52),(198,6.2,52),(206,5.4,55),(218,6.38,58),(228,6.15,57),(236,6.9,55),(244,8.16,53)],
 }
 for label,route in paths.items():
  out[label]=walk(d,label,route)
  (D/'play06.json').write_text(json.dumps(out,indent=2))
 out['animals']=animals(d)
 print('GOATS',json.dumps(out['animals']),flush=True)
 for n,p in [('grove',(-51,15,319)),('canopy',(-27,50,349)),('cavern',(76,2,-205.5)),('lodge',(151,24.6,335)),('brook',(206,5.4,55))]:
  out['motion '+n]=measure(d,p);print('ANIMATION',n,out['motion '+n],flush=True)
 try:
  pose(d,(-25.105,50,349.724));print('RECORD',s.txt(s.call(d,'video_capture',datamodel_type='Client',is_start=True)),flush=True);record=True
  out['Recorded bridge']=walk(d,'Recorded bridge',[routes['Span'][0],*routes['Span'][2::2]])
  raw=obj(s.txt(s.call(d,'video_capture',datamodel_type='Client',is_start=False)));record=False
  if raw.get('status')=='completed':
   shutil.copy2(raw['artifacts']['video'],D/'06 - Walking between ancient oaks.mp4')
   print('RECORDED',(D/'06 - Walking between ancient oaks.mp4').stat().st_size,flush=True)
 except Exception as e:print('recording exception',str(e),flush=True)
finally:
 (D/'play06.json').write_text(json.dumps(out,indent=2))
 ds=s.docs();matches=[x for x in ds if x.get('file')==N and not x.get('persistedToCloud')]
 if len(matches)==1:
  if record:
   try:s.call(matches[0],'video_capture',datamodel_type='Client',is_start=False)
   except Exception:pass
  print('STOP',s.txt(s.call(matches[0],'start_stop_play',is_start=False)),flush=True)
  for i in range(21):
   current=s.docs(); found=[x for x in current if x.get('file')==N]
   if len(found)==1 and found[0].get('mode')=='Edit': print('EDIT_CONFIRMED',flush=True);break
   if i in {4,10,16} and len(found)==1 and found[0].get('mode')=='Play':
    print('STOP AGAIN',s.txt(s.call(found[0],'start_stop_play',is_start=False)),flush=True)
   time.sleep(.5)

