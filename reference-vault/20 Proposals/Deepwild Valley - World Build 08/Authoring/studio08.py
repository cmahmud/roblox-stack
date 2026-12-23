from pathlib import Path
import sys,json,time,subprocess,base64,shutil
sys.path.insert(0,'/tmp/cc-integrated')
args=sys.argv[1:]
sys.argv[1:]=['cc06']
import studio_unified as s
D=Path('/tmp/cc-world08')
NAME='Case Clicker - Deepwild Valley Build 08.rbxlx'
OLD='Case Clicker - Wildlight Valley Build 07.rbxlx'
s.NAME=NAME;s.PLACE=D/NAME
G='assert(game.PlaceId==0 and game.GameId==0 and workspace:GetAttribute("CCWorldBuild")==6 and workspace:GetAttribute("CCWorldWildlight")==7 and workspace:GetAttribute("CCWorldDeepwild")==8,"Deepwild 08 copy only");\n'
EDIT='assert(not game:GetService("RunService"):IsRunning(),"Edit only");\n'
s.G=G+EDIT
def save(d):
 s.save(d);assert (D/NAME).is_file()
def open05():
 ds=s.docs()
 for _ in range(45):
  if ds and all("mode" in a and "file" in a for a in ds): break
  time.sleep(.65);ds=s.docs()
 assert len(ds)<=1,('Won’t disturb multiple documents',ds)
 if not ds:
  rows=subprocess.check_output(['/bin/ps','-axo','comm='],text=True).splitlines()
  assert not any('/RobloxStudio.app/Contents/MacOS/RobloxStudio' in r for r in rows),'Already running without connector'
  subprocess.run(['/usr/bin/open','-a','/Applications/RobloxStudio.app',str(s.PLACE)],check=True)
  return s.wait(NAME,'Edit',60)
 d=ds[0]
 if d.get('file')==NAME:return s.wait(NAME)
 assert d.get('file') in [OLD,None] and d.get('mode')=='Edit' and not d.get('persistedToCloud'),d
 if d.get('file')==OLD:
  # Verify the same document only; don't request an unnecessary save of the frozen original.
  ch=s.lu(d,'return game.PlaceId==0 and game.GameId==0 and workspace:GetAttribute("CCWorldBuild")==6')
  assert ch==['true'],ch
  assert any('NotNeeded' in x for x in s.txt(s.call(d,'save_place'))), 'Source had new unsaved edits; retained without closing'
  d=s.close(d)
 import signal
 signal.signal(signal.SIGALRM,lambda *_: (_ for _ in ()).throw(TimeoutError("Local place UI opened without a transport receipt")))
 try:
  signal.alarm(23);print('OPEN',s.txt(s.call(d,'open_place',file_path=str(s.PLACE))),flush=True)
 except TimeoutError as e: print(str(e),flush=True);raise
 finally:signal.alarm(0)
 return s.wait(NAME,'Edit',70)
def evaluate(d,expr,side='Edit'):
 ret=s.lu(d,G+(EDIT if side=='Edit' else '')+expr,side)
 if len(ret)!=1:raise RuntimeError(ret)
 return ret[0]
mode,*argv=args
if mode=='prepare':
 if not s.PLACE.exists():
  b=Path((D/'baseline.txt').read_text().strip())
  shutil.copy2(b,s.PLACE)
 d=open05()
 ret=s.lu(d,EDIT+'local v=workspace:GetAttribute("CCWorldBuild");assert(game.PlaceId==0 and game.GameId==0 and v==6);assert(workspace:GetAttribute("CCWorldWildlight")==7);workspace:SetAttribute("CCWorldDeepwild",8);return workspace:GetAttribute("CCWorldDeepwild")')
 print(ret,flush=True);save(d)
elif mode=='geo':
 d=s.wait(NAME)
 code=(D/'geography.luau').read_text()
 for target in argv:
  init=target=='init'
  prefix='local AUTHOR_MODE='+json.dumps('init' if init else 'voxels')+';local AUTHOR_X='+('0' if init else str(int(target)))+';\n'
  print(target,evaluate(d,prefix+code+'\nreturn "terrain stage complete"'),flush=True)
 save(d)
elif mode=='mods':
 d=s.wait(NAME)
 geography='local new=workspace:FindFirstChild("CC08 Deepwild") or Instance.new("Folder",workspace);new.Name="CC08 Deepwild";local function groundAt(x,z) local r=RaycastParams.new();r.RespectCanCollide=true;r.IgnoreWater=false;local s=workspace:Raycast(Vector3.new(x,300,z),Vector3.new(0,-360,0),r);if s and s.Material~=Enum.Material.Water and s.Position.Y>=0 and s.Position.Y<75 then return s.Position.Y,s.Normal end end;'
 for n in argv:
  mod=(D/(n+'.luau')).read_text()
  expr='local AUTHOR_MODE="decorators";local AUTHOR_X=0;\n'+geography+'\n local g=Instance.new("Folder");g.Name='+json.dumps(n)+'; local install=(function()\n'+mod+'\nend)(); local value=install(g,groundAt);local old=new:FindFirstChild(g.Name);if old then old:Destroy() end;g.Parent=new;return {parts=#g:GetDescendants(),report=typeof(value)=="Instance" and value.Name or value}'
  print(n,evaluate(d,expr),flush=True)
 save(d)
elif mode=='source':
 d=s.wait(NAME)
 for spec in argv:
  n,p=spec.split(':',1);s.source(d,n,Path(p),'server' if p.endswith(".server.luau") else 'client')
 save(d)
elif mode=='reopen':
 d=s.wait(NAME);save(d);d=s.close(d)
 print('OPEN',s.txt(s.call(d,'open_place',file_path=str(s.PLACE))),flush=True)
 print('REOPEN',evaluate(s.wait(NAME),'return {build=workspace:GetAttribute("CCWorldBuild"),wildlight=workspace:GetAttribute("CCWorldWildlight"),place=game.PlaceId}'),flush=True)
elif mode=='play':
 print(s.txt(s.call(s.wait(NAME),'start_stop_play',is_start=True)),flush=True)
elif mode=='stop':
 print(s.txt(s.call(s.wait(NAME,None),'start_stop_play',is_start=False)),flush=True)
elif mode=='run':
 side,f=argv;print(evaluate(s.wait(NAME,'Edit' if side=='Edit' else None),Path(f).read_text(),side),flush=True)
elif mode=='snap':
 label,path=argv
 d=s.wait(NAME,None)
 result=s.call(d,'screen_capture',capture_id=label)
 for item in result:
  if item.get('type')=='image':
   Path(path).write_bytes(base64.b64decode(item['data'])); break
 else:raise RuntimeError(s.txt(result))
elif mode=='docs':
 print(s.docs())

