from creek_qa import *
import shutil
def run():
 begin()
 video=False
 steps=[]
 try:
  time.sleep(4)
  Q.camera((7,5.6,10),(-2.5,1.4,-7))
  a=Q.audit_vis('04 - Arrival in the land-first valley')
  stopsp=list([('Unfenced spawn lawn',-19,49),('Cut across open west meadow',-30,43),('Well across the open turf',-28.3,36),('Approach ground path without a gate',-20,28)])
  for n,x,z in stopsp:
   steps.append([n,check_walk(n,x,z)])
  Q.camera((-8.3,3.5,1.3),(3.0,1.2,-1.0))
  print('VIDEO',Q.txt(Q.call(Q.d,'video_capture',datamodel_type='Client',is_start=True)),flush=True);video=True
  for n,x,z in [('Cross four open arcade bays',18.5,28),('Step off walkway onto the right bank',23.7,28),('Cross open lane past visible rail end',24.7,20)]:
   steps.append([n,check_walk(n,x,z)])
  raw=Q.obj(Q.txt(Q.call(Q.d,'video_capture',datamodel_type='Client',is_start=False)));video=False
  if raw.get('status')=='completed':
   shutil.copy2(raw['artifacts']['video'],D/'Case Clicker - open arcade walking proof.mp4')
  for n,x,z in [('Take different right-bank longitudinal route',19,7),('Walk to stepping stones',19,3),('Reach east ford',8.5,3),('Cross the shallow ford',-8.5,3),('Return to west grass',-19.0,3)]:
   steps.append([n,check_walk(n,x,z,13)])
  # Jump off a natural side-route lip as a separate real avatar behavior test.
  jp=v('Jump does not encounter invisible height walls','''local c=game.Players.LocalPlayer.Character;local h=c.Humanoid;local q=c.HumanoidRootPart;local y=q.Position.Y;h.Jump=true;local hi=y;for j=1,18 do task.wait(.046);hi=math.max(hi,q.Position.Y) end;return {rise=hi-y,floor=h.FloorMaterial.Name}''')
  assert jp['rise']>1.9,jp
  aerial('04 - Low covered bridge from the bank',(-18,7.1,37.1),(0,4.55,26.3),64)
  aerial('04 - Roofed well and upper gallery',(-34.4,6.9,44.0),(-24,8,-23),67)
  aerial('04 - Creek & Escarpment actual Studio overview',(52,81,115),(0,11,-22),67)
  aerial('04 - Walking route between both creek crossings',(35,14,16),(-7,4.6,-12),66)
  out={'walks':steps,'totalStuds':sum(v[1]['distance'] for v in steps),'jump':jp}
  print('CLEAR WALK',len(steps),out['totalStuds'],flush=True)
  (D/'explore-evidence.json').write_text(json.dumps(out,indent=2))
 finally:
  try:
   if video:Q.call(Q.d,'video_capture',datamodel_type='Client',is_start=False)
  finally:stop()
if __name__=='__main__':run()
