from valley_qa import *
from shore_play import phase,video
def run():
 begin();rec=False
 a=[]
 try:
  phase(0);time.sleep(3)
  aerial('03 - Whitecap Falls player-scale view',(-84,24,-31),(-119,32,-111),69)
  pos(-83.37,13.14,-91.04);time.sleep(.7)
  Q.camera((11,5.5,6),(-6,2,-1));video(True);rec=True
  for n,x,z in [
   ('Cross the old Signal Pier cliff gate',-99,-91.04),
   ('Walk the face of the waterfall',-117.6,-91.04),
   ('Reach the sheltered west shoulder',-136.5,-91.04),
   ('Climb to switchback turn',-136.5,-69.2),
   ('Turn toward the second incline',-128,-69.2),
   ('Reach the fall side lookout',-128,-102)
  ]:a.append([n,check_walk(n,x,z)])
  video(False,D/'Case Clicker - Whitecap walkway original.mp4');rec=False
  aerial('03 - Whitecap overlook',(-127,31,-100),(-116,33,-125),67)
  for n,x,z in [
   ('Descend the high overlook ramp',-128,-69.2),
   ('Round the turn',-136.5,-69.2),
   ('Return to cavern trailhead',-136.5,-91.04),
   ('Walk behind the waterfall',-136.5,-116.8),
   ('Cave chamber under rock cover',-118.1,-116.8),
   ('Cave chamber exit route',-99,-116.8),
   ('Loop closes dry at the original connecting path',-99,-91.04),
  ]:a.append([n,check_walk(n,x,z)])
  aerial('03 - Cavern under Whitecap Falls',(-110,14,-115.7),(-118.1,14.6,-119.93),68)
  (D/'falls-walk-evidence.json').write_text(json.dumps(a,indent=2))
  print('WATERFALL ROUTE PASS',len(a),round(sum(z[1]['distance'] for z in a),1),flush=True)
 finally:
  try:
   if rec:video(False,D/'Case Clicker - Whitecap incomplete original.mp4')
  finally:stop()
if __name__=='__main__':run()
