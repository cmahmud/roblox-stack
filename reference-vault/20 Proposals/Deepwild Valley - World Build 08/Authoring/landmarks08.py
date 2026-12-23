from play08 import *
d=s.wait(N,'Edit',40)
out={}
def emit(key,value):
 out[key]=value
 (D/'landmarks08.json').write_text(json.dumps(out,indent=2))
 print(key,value,flush=True)
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True);time.sleep(4)
 settings(d,'Summer','None',17.5)
 for name,offset in [('Hoarfrost',(49,21,43)),('Caldera',(-49,23,34)),('Cumulon',(49,23,34))]:
  v=','.join(map(str,offset))
  run(d,'''
local w=workspace["CC08 Deepwild"].elder.Elders
local p=w["NAME"]:FindFirstChild("Charged breast",true)
assert(p)
local rs=game:GetService("RunService")
local cam=workspace.CurrentCamera
local function draw()
 local q=p.Position
 cam.CameraType=Enum.CameraType.Scriptable
 cam.FieldOfView=53
 cam.CFrame=CFrame.lookAt(q+Vector3.new(VV),q)
end
rs:UnbindFromRenderStep("WildlightQACamera")
rs:BindToRenderStep("WildlightQACamera",Enum.RenderPriority.Camera.Value+2,draw)
draw()
return {true}
'''.replace('NAME',name).replace('VV',v),'Client')
  time.sleep(.68)
  snap(d,'08 - '+name+' elder')
  emit(name,run(d,(D/'elder-check.luau').read_text(),'Client'))
 settings(d,'Summer','None',15.5)
 camset(d,(91,27.5,293),(99,29,325),63);time.sleep(.5);snap(d,'08 - Rainbell approach')
 camset(d,(99,32.1,304),(99,25,322),69);time.sleep(.5);snap(d,'08 - Rainbell puzzle')
 emit('Temple puzzle and wisp chase',run(d,(D/'temple_play.luau').read_text(),'Client'))
 camset(d,(99,27,331),(99,24,345),78);time.sleep(.65);snap(d,'08 - Rainbell chamber')
finally:stop08()

