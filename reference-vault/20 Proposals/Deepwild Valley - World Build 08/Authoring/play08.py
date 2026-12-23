import json,time,sys,base64
from pathlib import Path
D=Path('/tmp/cc-world08')
N='Case Clicker - Deepwild Valley Build 08.rbxlx'
raw=Path('/tmp/cc-world07/play07.py').read_text().split("d=s.wait(N,'Edit',60)")[0]
raw=raw.replace('cc-world07','cc-world08').replace("Path('/tmp/cc-world05/play05.py')","Path('/tmp/cc-world05/play05.py')").replace('Case Clicker - Wildlight Valley Build 07.rbxlx',N).replace('==7 and','==7 and workspace:GetAttribute(\\"CCWorldDeepwild\\")==8 and')
exec(raw)
def settings(d, s8, e, hr, w='clear',low=False):
 return run(d,';'.join(f'workspace:SetAttribute({json.dumps(k)},{json.dumps(v)})' for k,v in {'CC08PreviewSeason':s8,'CC08PreviewEvent':e,'CC07PreviewClock':hr,'CC07PreviewWeather':w,'CCReducedMotion':low}.items()).replace(',false)',',false)').replace(',true)',',true)')+';return {true}','Server')
def sample(d):
 return run(d,'''
local f=workspace:FindFirstChild("CC08 Local Atmosphere")
assert(f,"weather overlay not initialized")
local r=workspace["CC07 local light drizzle"]
local counts={}
for _,v in f:GetDescendants() do
 if v:IsA("Beam") and v.Enabled then counts.beams=(counts.beams or 0)+1 end
 if v:IsA("BasePart") and v.Transparency<.98 then counts[v.Name]=(counts[v.Name] or 0)+1 end
end
return {attributes=f:GetAttributes(),visible=counts,rain=r:GetAttributes(),hour=game.Lighting.ClockTime,reflectance=workspace.Terrain.WaterReflectance}
''','Client')
def stop08():
 for i in range(32):
  ds=s.docs()
  if len(ds)==1 and ds[0].get('file')==N and ds[0].get('mode')=='Edit':
   print('EDIT_CONFIRMED',flush=True);return
  if len(ds)==1 and ds[0].get('file')==N and ds[0].get('mode')=='Play' and i in (0,7,16,25):
   print('STOP',s.txt(s.call(ds[0],'start_stop_play',is_start=False)),flush=True)
  time.sleep(.55)
 raise RuntimeError('Studio did not return to Edit')
if __name__=='__main__':
 d=s.wait(N,'Edit',40)
 out={}
 try:
  print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True)
  time.sleep(4.6)
  lake=((54,9,103),(77,-3,167),64)
  sky=((0,36,140),(44,200,-250),70)
  for key, season, event, hour, cam in [
   ('Autumn shore','Autumn','None',17.2,lake),
   ('Winter shoreline','Winter','None',13,lake),
   ('Spring thaw','Spring','None',15,((-115,25,246),(-117,24,260),63)),
   ('Glowing tides','Summer','Glowing tide',19,lake),
   ('Aurora over the valley','Summer','Aurora',1,sky),
   ('Meteor sky','Summer','Meteor shower',0,sky),
   ('Magical storm','Summer','Magical storm',17.5,lake),
   ('Storm indoors','Summer','Magical storm',17.5,((149,29.4,334),(150,28,346),69))]:
   camset(d,*cam)
   settings(d,season,event,hour)
   time.sleep(.8)
   out[key]=sample(d)
   print(key,out[key],flush=True)
   if key not in ('Meteor sky','Storm indoors'):snap(d,'08 - '+key)
  camset(d,*lake)
  settings(d,'Summer','Magical storm',17.5,low=True)
  time.sleep(.75)
  out['Reduced motion']=sample(d)
  assert out['Magical storm']['attributes']['Droplets']>0 and out['Storm indoors']['attributes']['Droplets']==0 and out['Reduced motion']['attributes']['Droplets']==0
  assert out['Aurora over the valley']['visible']['beams']>=20
  assert out['Winter shoreline']['visible']['Shelf ice · visual']>0
  assert out['Glowing tides']['visible']['Reedglass living tide']>=20
  assert out['Spring thaw']['visible']['Spring blossom']>10
 finally:
  (D/'seasonplay.json').write_text(json.dumps(out,indent=2))
  stop08()

