from pathlib import Path
D=Path('/tmp/cc-world07')
p=(D/'play07.py').read_text()
exec(p[:p.index("d=s.wait(N,'Edit',60)")])
d=s.wait(N,'Edit',55)
out={}
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True);time.sleep(2.8)
 camset(d,(36,6,132),(46,-3,144),62)
 q='''
 local a=assert(workspace["CC07 Wildlight"]:FindFirstChild("CC07Reedglass",true))
 local fish=assert(a:FindFirstChild("Saffron 1",true))
 local turtle=assert(a:FindFirstChild("Fernback",true))
 local r={states={},minFish=10,maxFish=-40,minTurtle=20,maxTurtle=-45}
 local begin=os.clock()
 repeat
  local str=a:GetAttribute("SurfaceEvent") or "unknown"
  r.states[str]=(r.states[str] or 0)+1
  local y=fish:GetPivot().Position.Y;local ty=turtle:GetPivot().Position.Y
  r.minFish=math.min(r.minFish,y);r.maxFish=math.max(r.maxFish,y)
  r.minTurtle=math.min(r.minTurtle,ty);r.maxTurtle=math.max(r.maxTurtle,ty)
  if r.states.Breach and r.states.Dive then break end
  task.wait(.084)
 until os.clock()-begin>18.9
 return r
 '''
 out=run(d,q,'Client');print('AQUATIC_PLAY',json.dumps(out),flush=True)
 camset(d,(46,-5.7,150),(56,-5.8,153),64)
 snap(d,'07 - Underwater fish school')
finally:
 (D/'aquatic-recheck.json').write_text(json.dumps(out,indent=2))
 for i in range(28):
  ds=s.docs();aa=[x for x in ds if x.get('file')==N]
  if len(aa)==1 and aa[0].get('mode')=='Edit':print('EDIT_CONFIRMED',flush=True);break
  if len(aa)==1 and aa[0].get('mode')=='Play' and i in (0,4,13,21):print('STOP',s.txt(s.call(aa[0],'start_stop_play',is_start=False)),flush=True)
  time.sleep(.55)

