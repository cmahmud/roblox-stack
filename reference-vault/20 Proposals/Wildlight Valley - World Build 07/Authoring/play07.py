import os,json,sys,time,base64,shutil
from pathlib import Path
D=Path('/tmp/cc-world07')
raw=Path('/tmp/cc-world05/play05.py').read_text().split("d=s.wait(N,'Edit',40)")[0]
exec(raw.replace('/tmp/cc-world05','/tmp/cc-world07').replace('Case Clicker - Enchanted Escarpment Build 05.rbxlx','Case Clicker - Wildlight Valley Build 07.rbxlx').replace('==5 and','==6 and workspace:GetAttribute("CCWorldWildlight")==7 and'))
def v(t):return 'Vector3.new('+','.join(map(str,t))+')'
def camset(d,eye,target,fov=62):
 q=f'''
 local rs=game:GetService("RunService")
 local name="WildlightQACamera"
 rs:UnbindFromRenderStep(name)
 local cf=CFrame.lookAt({v(eye)},{v(target)})
 local function update()
  local c=workspace.CurrentCamera
  if c then c.CameraType=Enum.CameraType.Scriptable;c.FieldOfView={fov};c.CFrame=cf end
 end
 update()
 rs:BindToRenderStep(name,Enum.RenderPriority.Camera.Value+2,update)
 return {{eye=tostring(workspace.CurrentCamera.CFrame.Position)}}
 '''
 return run(d,q,'Client')
def snap(d,n):
 result=s.call(d,'screen_capture',capture_id=n)
 for b in result:
  if b.get('type')=='image':
   (D/(n+'.jpg')).write_bytes(base64.b64decode(b['data']));print('CAPTURE',n,flush=True);break
 else:print('no image',s.txt(result),flush=True)
def observe(d,mode,span=.5):
 a=(D/'probe07.luau').read_text()
 return run(d,'local MODE='+json.dumps(mode)+';local SPAN='+str(span)+';local SAMPLES=2;\n'+a,'Client')
def weather(d,clock=None,condition=None):
 p= 'nil' if clock is None else str(clock)
 q= 'nil' if condition is None else json.dumps(condition)
 return run(d,f'workspace:SetAttribute("CC07PreviewClock",{p});workspace:SetAttribute("CC07PreviewWeather",{q});return {{true}}','Server')
def emit(n,p):
 out[n]=p;(D/'play07.json').write_text(json.dumps(out,indent=2));print(n,json.dumps(p)[:5300],flush=True)
def follow(d,name,t=1.0,c=(7,4,11)):
 q=f'''
 local rs=game:GetService("RunService")
 rs:UnbindFromRenderStep("WildlightQACamera")
 local p=workspace["CC07 Wildlight"].dragons.CC07Dragons[{json.dumps(name)}]:FindFirstChild("Keeled chest",true)
 assert(p)
 local off={v(c)}
 local function update()
  local cc=workspace.CurrentCamera
  cc.CameraType=Enum.CameraType.Scriptable;cc.FieldOfView=60
  local pos=p.Position
  cc.CFrame=CFrame.lookAt(pos+off,pos)
 end
 update();rs:BindToRenderStep("WildlightQACamera",Enum.RenderPriority.Camera.Value+2,update)
 return {{x=p.Position.X,y=p.Position.Y,z=p.Position.Z}}
 '''
 run(d,q,'Client');time.sleep(t)
d=s.wait(N,'Edit',60)
for row in [
 ('07 - Wildlight in twilight',(102,147,225),(0,23,-82),66),
 ('07 - Rainshadow bracken and wildflowers',(-183,20,361),(-196,18,369),65),
 ('07 - Forest floor in Bluecap',(236,11,32),(246,7,24),63),
 ('07 - Lantern the owl',(-14,37,318),(-6,36.8,326),60),
 ('07 - Rainshadow deer',(-117,32,241),(-114,28.1,255),65)
]:cam(d,*row)
out={};record=False
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True);time.sleep(3.6)
 camset(d,(10,82,56),(0,40,11))
 emit('Natural time progression',observe(d,'weather',.8))
 # Dragon sample cameras remain nearby for sightline culling while timing stays natural.
 for n in ('Rime','Tempest','Ember'):
  follow(d,n,.45,(20,10,24))
  emit(n+' dragon flight',observe(d,'dragon',.9))
  snap(d,'07 - '+n+' in Play')
 weather(d,17.5,'clear')
 camset(d,(36,6,132),(46,-3,144),62);time.sleep(.55)
 snaps=[]
 for _ in range(6):
  p=observe(d,'aquatic',.62);snaps.append(p)
  if p['last'].get('event')=='Breach':snap(d,'07 - Reedglass fish breach');break
 snap(d,'07 - Living Reedglass')
 emit('Reedglass sequence',snaps)
 camset(d,(-117,32,241),(-114,28.1,255),65)
 emit('Deer butterflies owl and swifts',observe(d,'wild',1.4))
 snap(d,'07 - Wildlife on the meadow')
 camset(d,(-20,8,44),(6,9,0),62)
 for label,hour,cond in [('Day',13,'clear'),('Readable twilight',17.5,'clear'),('Readable midnight',0,'clear'),('Light rain',17.2,'rain')]:
  weather(d,hour,cond);time.sleep(.68)
  emit(label,observe(d,'weather',.38))
  if label!='Day':snap(d,'07 - '+label)
 camset(d,(149,30,334),(150,28,346),69)
 time.sleep(.65);emit('Under lodge roof in rain',observe(d,'weather',.35))
 emit('Fireplace ambience',observe(d,'audio',.55))
 weather(d,17.5,'clear')
 for label,pos,target in [
  ('North falls ambience',(16,12,-144),(0,34,-198)),
  ('Rainshadow birds',(-172,23,353),(-185,19,359)),
  ('Sky ridge wind',(-147,55,-23),(-172,52,-21)),
 ]:
  camset(d,pos,target);time.sleep(.65);emit(label,observe(d,'audio',.55))
 camset(d,(-17,54,335),(3,49,359))
 emit('Canopy bridge crossing',walk(d,'Canopy bridge crossing',[(-25.105,50,349.724),(-14,48,352.5),(0,46.5,356),(14,48,359.5),(25.105,50,362.276)]))
 emit('Bridge voice',observe(d,'audio',.55))
 if (D/'ruins-route.json').is_file():
  rr=json.loads((D/'ruins-route.json').read_text())
  for k,r in rr.items():
   if isinstance(r,list) and len(r)>1 and all(isinstance(x,list) and len(x)==3 for x in r):emit('Keep '+k,walk(d,'Keep '+k,r))
 weather(d,None,None)
finally:
 (D/'play07.json').write_text(json.dumps(out,indent=2))
 ds=s.docs();same=[x for x in ds if x.get('file')==N]
 if len(same)==1 and same[0].get('mode')=='Play':print('STOP',s.txt(s.call(same[0],'start_stop_play',is_start=False)),flush=True)
 for i in range(30):
  f=[x for x in s.docs() if x.get('file')==N]
  if len(f)==1 and f[0].get('mode')=='Edit':print('EDIT_CONFIRMED',flush=True);break
  if len(f)==1 and f[0].get('mode')=='Play' and i in (5,13,24):s.call(f[0],'start_stop_play',is_start=False)
  time.sleep(.55)

