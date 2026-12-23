import sys,time,json
from pathlib import Path
sys.path.insert(0,'/tmp/cc-integrated')
sys.argv[1:]=['wild-audio07']
import studio_unified as s
D=Path('/tmp/cc-world07')
N='Case Clicker - Wildlight Valley Build 07.rbxlx'
G='assert(workspace:GetAttribute("CCWorldWildlight")==7 and game.PlaceId==0 and game.GameId==0);\n'
s.NAME=N
d=s.wait(N,'Edit',55)
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True);time.sleep(3.4)
 out=s.lu(d,G+(D/'audition.luau').read_text(),'Client')
 print('AUDIO',out,flush=True)
 (D/'audition.json').write_text(out[0])
 ww=s.lu(d,G+'local f=workspace:FindFirstChild("CC07 local light drizzle");return {hour=game.Lighting.ClockTime,folder=f~=nil,epoch=workspace:GetAttribute("CC07WorldEpoch"),water=workspace.Terrain.WaterReflectance}', 'Client')
 print('WEATHER_BASIC',ww,flush=True)
 print('PLAY_MESSAGES',s.txt(s.call(d,'get_console_output'))[:1],flush=True)
finally:
 ds=s.docs();aa=[x for x in ds if x.get('file')==N and x.get('mode')=='Play']
 if len(aa)==1:print('STOP',s.txt(s.call(aa[0],'start_stop_play',is_start=False)),flush=True)
 for j in range(25):
  ds=s.docs();aa=[x for x in ds if x.get('file')==N]
  if len(aa)==1 and aa[0].get('mode')=='Edit':print('EDIT_CONFIRMED',flush=True);break
  if len(aa)==1 and aa[0].get('mode')=='Play' and j in (4,13,21):s.call(aa[0],'start_stop_play',is_start=False)
  time.sleep(.55)

