from world02_qa import *
if not Q.key:raise RuntimeError('Specify run')
INS=Path('/tmp/cc-world02-weather/inspect.client.luau').read_text()
def phase(n):
 return v('WEATHER PHASE',f"local o=game.ReplicatedStorage:WaitForChild('CCWeather02',8);assert(o);o:SetAttribute('StudioPhaseSeconds',{n});return {{set=true}}",'Server')
def snapshot(n):
 time.sleep(.75)
 return v(n,INS)
def test():
 begin()
 try:
  results={}
  sky=(-14,11,-7);lamp=(-45,13,-42)
  pos(-14,3.83,-7);time.sleep(.4)
  phase(0);cam(*sky,*lamp);results['clear']=snapshot('CLEAR');Q.audit_vis('02 - Signal Pier clear')
  phase(86);cam(*sky,*lamp);results['rain']=snapshot('RAIN');Q.audit_vis('02 - Signal Pier light rain');cam(161.5,8,67.8,125,4,65);results['roof']=snapshot('COVERED RAIN');assert results['roof']['Shelter'] and not results['roof']['rain'],results['roof']
  phase(119);cam(*sky,*lamp);results['sunset']=snapshot('SUNSET');Q.audit_vis('02 - Signal Pier sunset')
  phase(221);cam(*sky,*lamp);results['fog']=snapshot('LOST SIGNAL');Q.audit_vis('02 - Signal Pier Lost Signal')
  phase(347);cam(1,8,15,1,52,-95);results['aurora']=snapshot('AURORA');Q.audit_vis('02 - Signal Pier Aurora Night')
  try:Q.click('Reduce FX')
  except Exception as exc:print('REDUCED_CLICK_MISSING',repr(exc),flush=True)
  results['reduced']=snapshot('REDUCED AURORA')
  phase(570);cam(*sky,*lamp);results['dawn']=snapshot('DAWN')
  phase('nil')
  (D/'weather-evidence.json').write_text(json.dumps(results,indent=2))
  print('WEATHER PASS OBSERVATIONS',list(results),flush=True)
 finally:stop()
test()
