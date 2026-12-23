from valley_qa import *
from shore_play import phase
def run():
 begin()
 try:
  phase(0)
  time.sleep(4)
  pos(59.3,3.83,47.42)
  time.sleep(.45)
  floor=[]
  for n,x,z in [('Approach from the real Lake Road',57.2,47.35),('Walk the peach stone threshold',53.55,47.1),('Enter the lower ring',48.0,47.7)]:
   floor.append([n,check_walk(n,x,z)])
  aerial('03 - Tower rust-stone interior',(49,5.3,44.7),(46,4.7,50),70)
  aerial('03 - Tower facing the roofed creek walk',(57,9.65,49.5),(78,4.9,60.5),68)
  v('Tower physical properties','''local g=workspace.CCWorld03OldCreek;local p=g["Climb to the old tower"];return {class=p.ClassName,collidable=p.CanCollide,upper=g["Plum second-floor stone"].Material.Name}''')
  (D/'old-tower-entry-evidence.json').write_text(json.dumps(floor,indent=2))
  print('OLD RING LOWER ENTRY PASSED',len(floor),flush=True)
 finally:stop()
run()
