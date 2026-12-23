from valley_qa import *
import shutil
def phase(n):return v('REVIEW CLOCK',f'game.ReplicatedStorage:WaitForChild("CCWeather02"):SetAttribute("StudioPhaseSeconds",{n});return {{fixture=true}}','Server')
def video(start,path=None):
 resp=Q.txt(Q.call(Q.d,'video_capture',datamodel_type='Client',is_start=start))
 if start:
  assert resp and any("success" in r.lower() for r in resp),resp
 else:
  a=Q.obj(resp);print('VIDEO',a.get('status'),a.get('warnings'),flush=True)
  if a.get('status')=='completed':
   shutil.copy2(a['artifacts']['video'],path);print('VIDEO',path.name,path.stat().st_size,flush=True)
def road():
 phase(0)
 pos(57.7,3.83,20.1);time.sleep(.5)
 Q.camera((4.4,6,-10),(1,2,4))
 out=[]
 for n,x,z in [
 ('Retain old Harbor paving to the new road',59.5,23),
 ('Cross through the open south shoulder',59.6,31),
 ('Follow the Lake Road along the bank',59.6,59.5),
 ('Walk across the wooden reach to Parasol',88.7,60.65),
 ('Reach paved court without a transfer',95.0,63.4),
 ('Approach open stair from west side',106,71),
 ('Walk around fountain toward the gallery',141,70),
 ('Climb to the preserved gallery',157,70),
 ('Walk through gallery center',163,70),
 ]:
  out.append([n,check_walk(n,x,z,16)])
 print('LOWER LAKE ROAD PASS',len(out),round(sum(z[1]['distance'] for z in out),1),flush=True)
 (D/'south-lake-walk-evidence.json').write_text(json.dumps(out,indent=2))
 return out
if __name__=='__main__':
 begin()
 try:road()
 finally:stop()
