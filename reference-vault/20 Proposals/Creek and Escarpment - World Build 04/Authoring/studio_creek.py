from pathlib import Path
import sys,json,time,subprocess
sys.path.insert(0,'/tmp/cc-integrated')
_argv=sys.argv[:]
sys.argv[1:]=["world02-shim"]
import studio_unified as s
sys.argv[:]=_argv
D=Path('/tmp/cc-world04')
BASE="Case Clicker - Mountain Valley Build 03.rbxlx"
NAME='Case Clicker - Creek & Escarpment Build 04.rbxlx'
s.NAME=NAME
s.BASE=BASE
s.PLACE=D/NAME
BASE_G="assert(game.PlaceId==0 and game.GameId==0 and not game:GetService(\"RunService\"):IsRunning(),\"Local Edit only\");\n"
s.G=BASE_G+'assert(workspace:GetAttribute("CCWorldBuild")==4,"Wrong world milestone");\n'
def open02():
 for _ in range(8):
  if s.docs():break
  time.sleep(1.5)
 d=s.launch()
 o=s.lu(d,BASE_G+'''local mark=workspace:GetAttribute("CCWorldBuild");assert(mark==nil or mark==4,"Version mismatch");workspace:SetAttribute("CCWorldBuild",4);return workspace:GetAttribute("CCWorldBuild")''')
 print('WORLD_VERSION',o,flush=True)
 s.save(d)
 return d
def response(d,tool,**kwargs):
 return s.call(d,tool,**kwargs)
def verify(d):
 v=s.lu(d,s.G+'''local result={workspaceParts=0,meshParts=0,groups={},worldBuild=workspace:GetAttribute("CCWorldBuild")};for _,x in workspace:GetDescendants() do if x:IsA("BasePart") then result.workspaceParts+=1 end;if x:IsA("MeshPart") then result.meshParts+=1 end end;for _,x in workspace:GetChildren() do if x.Name:sub(1,9)=="CCWorld04" then result.groups[x.Name]=#x:GetDescendants() end end;return result''')
 print('VERIFIED',v,flush=True)
def snap(d,k,f):
 c=s.call(d,'screen_capture',capture_id=k)
 for b in c:
  if b.get('type')=='image':
   import base64
   f.write_bytes(base64.b64decode(b['data']))
   print('CAPTURE',f,len(f.read_bytes()),flush=True)
   return
 print('CAPTURE_RESPONSE',s.txt(c),flush=True)
job=sys.argv[1]
if job=='prepare':open02()
elif job=='spec': print(json.dumps({x['name']:x['inputSchema'] for x in s.req('tools/list',{})['tools'] if x['name'] in sys.argv[2:]},indent=2))
else:
 d=s.wait(NAME,None if job in ('console','client','server','stop','snap') else 'Edit')
 if job=='install_world':
  for f in sys.argv[2:]:s.edit(d,Path(f))
  s.save(d)
 elif job=='install_source':
  for spec in sys.argv[2:]:
   n,side,f=spec.split(':',2);s.source(d,n,Path(f),side)
  s.save(d)
 elif job in ('inspect','server','client'):
  print(s.lu(d,s.G+Path(sys.argv[2]).read_text(),{'inspect':'Edit','server':'Server','client':'Client'}[job])[0],flush=True)
 elif job=='reopen':
  s.save(d); d=s.close(d)
  print(s.txt(s.call(d,'open_place',file_path=str(D/NAME))),flush=True)
  verify(s.wait(NAME))
 elif job=='play':
  print(s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True)
 elif job=='stop':
  print(s.txt(s.call(d,'start_stop_play',is_start=False)),flush=True)
 elif job=='snap':snap(d,sys.argv[2],Path(sys.argv[3]))
 elif job=='console':print(s.txt(s.call(d,'get_console_output')),flush=True)
 elif job=='audit':verify(d)
 elif job=='save':s.save(d)
