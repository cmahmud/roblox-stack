"""One Studio writer only. Driver for normal running physics in the deepwild development copy.
Usage (root only): python3 transitVerify08.py [Cable:A:stand Cable:B:seat]"""
import sys
requested=sys.argv[1:] or ['Cable:A:stand','Cable:B:seat']
import json,time
from play08 import *
check=(D/'transitPlay.luau').read_text()
out={}
def save():
 (D/'transitPhysical08.json').write_text(json.dumps(out,indent=2))
def overview(d):
 return run(d,'''
local report={}
for _,g in workspace['CC08 Deepwild'].transit:GetChildren() do
 local deck=g.Vehicle.Deck
 local target=deck:FindFirstChildOfClass("AlignPosition")
 local a=deck.Position
 report[g.Name]={xyz={a.X,a.Y,a.Z},phase=g:GetAttribute("Phase"),trips=g:GetAttribute("Trips"),ready=g:GetAttribute("Ready"),speed=deck.AssemblyLinearVelocity.Magnitude,servoError=target and (target.Position-a).Magnitude or -1}
end
return report
''','Server')
def mount(d,name):
 return run(d,'''
local rs=game:GetService("RunService")
rs:UnbindFromRenderStep("WildlightQACamera")
local m=workspace['CC08 Deepwild'].transit["'''+name+'''"]
local deck=m.Vehicle.Deck
local function update()
 local cc=workspace.CurrentCamera
 cc.CameraType=Enum.CameraType.Scriptable
 local a=deck.CFrame
 cc.FieldOfView=61
 cc.CFrame=CFrame.lookAt(a*Vector3.new(-13,7,18),a*Vector3.new(0,4,0))
end
update()
rs:BindToRenderStep("WildlightQACamera",Enum.RenderPriority.Camera.Value+2,update)
return {rig=m.Name}
''','Client')
d=s.wait(N,'Edit',40)
try:
 print("PLAY",s.txt(s.call(d,"start_stop_play",is_start=True)),flush=True)
 time.sleep(3.6)
 out['initial']=overview(d)
 assert all(v.get('ready') for v in out['initial'].values()),out
 for request in requested:
  line,start,mode=request.split(':')
  assert line in ('Boat','Mine','Lift','Cable') and start in 'AB' and mode in ('stand','seat')
  pref='local LINE="'+line+'";local START="'+start+'";local WANTSEAT='+('true' if mode=='seat' else 'false')+';'
  got=run(d,pref+check,'Client')
  print("BOARD",request,got,flush=True)
  if not got.get('started'):break
  mount(d,line)
  until=time.monotonic()+85
  recorded=False
  while time.monotonic()<until:
   time.sleep(1.8)
   r=run(d,'return game:GetService("HttpService"):JSONDecode(workspace:GetAttribute("CC08RideReport"))','Client')
   out[request]=r;save()
   if r.get('finished') or r.get('error'):break
   if r.get('sampleCount',0)>=17 and not recorded:
    out[request+' transit']=overview(d);recorded=True
    snap(d,'08 - '+line+' '+mode)
  out[request+' summary']=overview(d)
  save()
  print(request,r,flush=True)
  if not r.get('arrived'):break
finally:
 save()
 stop08()

