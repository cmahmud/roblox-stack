from world02_qa import *
import shutil
def video(start):
 resp=Q.txt(Q.call(Q.d,'video_capture',datamodel_type='Client',is_start=start))
 if start:
  assert resp and any('success' in t.lower() for t in resp),resp
  print('TOUR VIDEO start',resp,flush=True);return
 o=Q.obj(resp)
 print('TOUR VIDEO',o.get('status'),o.get('warnings'),flush=True)
 if not start and o.get('status')=='completed':
  dst=D/'Case Clicker - Signal Pier walk original.mp4';shutil.copy2(o['artifacts']['video'],dst);print('TOUR VIDEO BYTES',dst.stat().st_size,flush=True)
def run():
 begin();rec=False
 try:
  v('CONTROLLED CLEAR',"""local c=game.ReplicatedStorage:WaitForChild("CCWeather02",8);c:SetAttribute("StudioPhaseSeconds",0);return {fixture=true}""",'Server')
  pos(39.2,3.83,12.5);time.sleep(.35)
  points=[
   ('Old east walkway',46,12.5),('North promenade approach',46,-27),
   ('Walk through real north portal',46,-32.4),('Lobby ramp to high plaza',46,-61),
   ('Collector square entrance',44.15,-73),('Three Arches exhibition interior',44.15,-86.6),
   ('Back out of Three Arches',44.15,-73),('Collector square west walk',26,-73),
   ('Crossing approach',6,-73),('East timber abutment',-6.7,-73),('Crest above inlet',-18,-73),
   ('West timber abutment',-30,-73),('Lighthouse ward',-46,-73),('Blue Heron sail loft interior',-65,-73)]
  out=[]
  Q.camera((6.5,6,12),(-1,2,-5));video(True);rec=True
  for label,x,z in points:
   out.append([label,check_walk(label,x,z,16)])
   if label=='Lobby ramp to high plaza':Q.camera((5,5,10),(-1,2,-3));Q.audit_vis('02 - Signal Pier climb to collector square')
   if label=='Three Arches exhibition interior':
    Q.camera((-3,4,7),(-1,2,-2));Q.audit_vis('02 - Signal Pier Three Arches gallery')
   if label=='Back out of Three Arches':Q.camera((12,6,6),(-7,1,-1))
   if label=='Crest above inlet':Q.audit_vis('02 - Signal Pier collector bridge')
   if label=='Blue Heron sail loft interior':Q.camera((6,4,-3),(-4,1,-1));Q.audit_vis('02 - Signal Pier Blue Heron interior')
  video(False);rec=False
  aerial('02 - Signal Pier expanded district aerial',(-56,88,5),(-18,5,-79))
  aerial('02 - Signal Pier Three Arches entrance',(43,8.8,-61),(31,9,-85))
  aerial('02 - Signal Pier cascade and bluff',(-69,14,-89),(-44,7,-83))
  v('CLEAR OVERRIDE REMOVED','game.ReplicatedStorage.CCWeather02:SetAttribute("StudioPhaseSeconds",nil);return {clear=true}','Server')
  (D/'signal-walk-evidence.json').write_text(json.dumps(out,indent=2))
  print('PASS SIGNAL',len(out),'separate walk legs',round(sum(a[1]['distance'] for a in out),1),'studs',flush=True)
 finally:
  try:
   if rec:video(False)
  finally:stop()
run()
