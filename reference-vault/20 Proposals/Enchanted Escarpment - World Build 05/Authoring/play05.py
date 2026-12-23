import sys
from pathlib import Path
import time,json,base64
sys.path.insert(0,'/tmp/cc-integrated')
sys.argv[1:]=['proof05']
import studio_unified as s
from math import sqrt
D=Path('/tmp/cc-world05')
N='Case Clicker - Enchanted Escarpment Build 05.rbxlx'
s.NAME=N
G='assert(workspace:GetAttribute("CCWorldBuild")==5 and game.PlaceId==0 and game.GameId==0);\n'
def obj(r):
 assert len(r)==1,r
 return json.loads(r[0])
def run(d,src,side):
 return obj(s.lu(d,G+src,side))
def cam(d,n,a,b,f=65,side='Edit'):
 def vec(p):return 'Vector3.new('+','.join(map(str,p))+')'
 run(d,f'local c=workspace.CurrentCamera;c.CameraType=Enum.CameraType.Scriptable;c.FieldOfView={f};c.CFrame=CFrame.lookAt({vec(a)},{vec(b)});task.wait(.25);return {{true}}',side)
 time.sleep(.4)
 clips=s.call(d,'screen_capture',capture_id=n)
 for r in clips:
  if r.get('type')=='image':
   p=D/(n+'.jpg');p.write_bytes(base64.b64decode(r['data']));print('CAPTURE',n,flush=True);return
 print('CAPTURE FAILED',s.txt(clips),flush=True)
def pose(d,a):
 x,y,z=a
 return run(d,f'local c=game.Players.LocalPlayer.Character; c:PivotTo(CFrame.new({x},{y+3.1},{z}));task.wait(.55);return {{c.Humanoid.FloorMaterial.Name,c.HumanoidRootPart.Position.Y}}','Client')
def move(d,p):
 x,y,z=p
 aa=f'''
local c=game.Players.LocalPlayer.Character;local h=c.Humanoid;local q=c.HumanoidRootPart
local a=q.Position
h:MoveTo(Vector3.new({x},{y},{z}));local clock=os.clock()
repeat task.wait(.085) until (Vector2.new(q.Position.X,q.Position.Z)-Vector2.new({x},{z})).Magnitude<1.7 or os.clock()-clock>7.8 or c~=game.Players.LocalPlayer.Character
local b=q.Position
return {{x=b.X,y=b.Y,z=b.Z,was={{{{a.X,a.Y,a.Z}}}},distance=(b-a).Magnitude,residual=(Vector2.new(b.X,b.Z)-Vector2.new({x},{z})).Magnitude,floor=h.FloorMaterial.Name,state=h:GetState().Name,goal={{{x},{y},{z}}}}}
'''
 return run(d,aa,'Client')
def walk(d,name,route):
 summary={'route':name,'start':route[0], 'startFloor':pose(d,route[0]),'legs':[]}
 for p in route[1:]:
  r=move(d,p);summary['legs'].append(r)
  print(name,r,flush=True)
  if r['residual']>2.4 or abs(r['y']-(p[1]+3))>4.5 or r['floor']=='Air':break
 return summary
d=s.wait(N,'Edit',40)
aerial=[('05 - Enchanted Escarpment', (264,175,276),(0,26,-30),65),('05 - Bellflower Steps',(-208,75,87),(-125,24,-19),65),('05 - Lake from the old bank',(54,12,90),(36,1,178),62),('05 - North waterfall and ravine',(16,17,-117),(0,39,-198),68)]
for row in aerial:cam(d,*row)
out={}
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True);time.sleep(3.5)
 for label,pts in {
 'Bellflower climb':[(-83,2,24),(-106,2,24),(-107,12,-5),(-107,23,-39),(-125,23,-39),(-143.5,23,-39),(-143.5,36,-7),(-143.5,51,28),(-155,51,28),(-155,51,4),(-167,51,4)],
 'Headwater walk':[ (56,17,-78),(57,16,-87),(58,11,-105),(56,5.3,-124),(46,2,-143),(46,2,-161)],
 'Falls round trip':[(46,2,-163),(43,2,-188),(43,2,-205),(26,2,-205),(9,2,-205),(0,2,-205),(0,2,-216),(0,2,-205),(9,2,-205),(26,2,-205),(43,2,-205),(43,2,-188),(46,2,-163)],
 'East lake shore':[(82,1,63),(111,1,66),(145,2,82),(161,4,113),(168,7,155),(157,12,194),(134,17,232)]}.items():
  out[label]=walk(d,label,pts)
 for row in [('05 - Behind the waterfall',(0,6,-203.4),(0,7,-224),65),('05 - Grove from player height',(130,6,49),(153,8,31),68),('05 - Lakeshore stones',(41,6,108),(39,1,132),65)]:
  cam(d,*row,side='Client')
 p=D/'motion_audit.luau'
 for n,a,b in [('northern', (24,12,-166),(0,27,-200)),('lake',(52,8,104),(40,2,129)),('cliff',(-149,35,3),(-163,52,0))]:
  def vec(p):return 'Vector3.new('+','.join(map(str,p))+')'
  out[n+' animation']=run(d,f'workspace.CurrentCamera.CFrame=CFrame.lookAt({vec(a)},{vec(b)});'+p.read_text(),'Client')
  print(n+' animation',out[n+' animation'],flush=True)
finally:
 (D/'play-evidence.json').write_text(json.dumps(out,indent=2))
 ds=s.docs();exact=[a for a in ds if a.get('file')==N and not a.get('persistedToCloud')]
 if len(exact)==1:print('STOP',s.txt(s.call(exact[0],'start_stop_play',is_start=False)),flush=True)

