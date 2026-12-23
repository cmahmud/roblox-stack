#!/opt/homebrew/bin/python3.12
from pathlib import Path
import sys,time,json,subprocess
sys.path.insert(0,'/tmp/cc-integrated')
import native_qa as Q
import studio_unified as S
D=Path('/tmp/cc-world02')
Q.NAME=S.NAME='Case Clicker - Signal Pier & Heritage Build 02.rbxlx'
Q.P=D
Q.G=S.G=S.G+'assert(workspace:GetAttribute("CCWorldBuild")==2, "Wrong branch");\n'
def v(label, code, side='Client'):
 x=Q.obj(Q.lu(Q.d,code,side));print(label,json.dumps(x,ensure_ascii=False),flush=True);return x
def pos(x,y,z):
 return v('FIXTURE ENTRY ONLY',f'''local p=game.Players:GetPlayers()[1];local c=p.Character;local r=c.HumanoidRootPart;c:PivotTo(CFrame.new({x},{y},{z}));r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero;return {{x=r.Position.X,y=r.Position.Y,z=r.Position.Z}}''','Server')
def cam(x,y,z,tx,ty,tz,f=66):
 return Q.client(f'''local rt=game:GetService("RunService");rt:UnbindFromRenderStep("CCQA");local cf=CFrame.lookAt(Vector3.new({x},{y},{z}),Vector3.new({tx},{ty},{tz}));local function hold() local cam=workspace.CurrentCamera;cam.CameraType=Enum.CameraType.Scriptable;cam.FieldOfView={f};cam.CFrame=cf end;rt:BindToRenderStep("CCQA",Enum.RenderPriority.Last.Value+1,hold);hold();return true''')
def wait_ready():
 last=None
 for _ in range(22):
  try:
   return v('PLAY READY','local p=game.Players.LocalPlayer;assert(p and p.Character and p.Character:FindFirstChild("HumanoidRootPart"));return {x=p.Character.HumanoidRootPart.Position.X}')
  except Exception as e:last=e;time.sleep(.35)
 raise last
def begin():
 d=Q.wait(Q.NAME)
 print('PLAY START',Q.txt(Q.call(d,'start_stop_play',is_start=True)),flush=True)
 Q.d=Q.wait(Q.NAME,'Play',48)
 wait_ready()
def stop():
 print('PLAY STOP',Q.txt(Q.call(Q.d,'start_stop_play',is_start=False)),flush=True)
def check_walk(label,x,z,speed=16):
 m=Q.walk(label,x,z,speed)
 assert m['error']<1.2 and m['minY']>=2.55 and m['floor']!='Air',(label,m)
 return m
def aerial(label, a, b, f=62):
 cam(*a,*b,f);time.sleep(.65);v('CAMERA '+label,'local p=workspace.CurrentCamera.CFrame.Position;return {x=p.X,y=p.Y,z=p.Z}');Q.audit_vis(label)
def parasol():
 pos(106.5,3.83,50.15);time.sleep(.6)
 aerial('02 - Parasol historical court and fountain',(107,10,44),(111,2.3,63))
 Q.camera((0,4.9,-9),(0,1.4,7))
 walk=[check_walk('Arrival to west arc of fountain',106,62),check_walk('Clear north rim, original court',106,71),check_walk('Cross gallery gate',142,70),check_walk('Walk seven steps up to arcade',157,70),check_walk('Pass beneath gallery center',163,70),check_walk('Return from center to dry gallery entrance',157,70)]
 aerial('02 - Parasol fountain and garden from gallery',(162,8.0,69.4),(109,3,63))
 aerial('02 - Parasol Court and garden aerial',(117,51,101),(132,1.5,65))
 print('PASS PARASOL',json.dumps(walk),flush=True)
def waters():
 v('WATER AUDIT', '''local t=workspace.Terrain;local points={{74,-15},{106,-30},{185,-130},{260,-145},{177,66},{62,-110}};local r={};for _,q in points do local c=Vector3.new(q[1],.05,q[2]);local reg=Region3.new(c-Vector3.new(1,1,1),c+Vector3.new(1,1,1)):ExpandToGrid(4);local m,o=t:ReadVoxels(reg,4);local water=0;for i,l in ipairs(m) do for j,n in ipairs(l) do for k,kd in ipairs(n) do if kd==Enum.Material.Water and o[i][j][k]>.05 then water+=1 end end end end;local hit=workspace:Raycast(Vector3.new(q[1],8,q[2]),Vector3.new(0,-14,0));table.insert(r,{x=q[1],z=q[2],water=water,ray=hit and hit.Instance.Name or "none",y=hit and hit.Position.Y or -99}) end;return r''','Edit')
if __name__=='__main__':
 mode=sys.argv[1]
 if mode=='water':
  Q.d=Q.wait(Q.NAME);waters()
 else:
  begin()
  try:
   if mode=='parasol':parasol()
  finally:
   stop()
