from creek_qa import *
def run():
 begin();good=[]
 try:
  pos(38,4,-14);time.sleep(.45)
  Q.camera((4,6,12),(0,1,-6))
  for n,x,z in [('East visible ramp approach',38,-22),('Climb first half of slope',38,-29.5),('Climb onto east upper bank',38,-45),('Step into the covered high gallery',35,-49),('Traverse high red-roofed gallery',-34,-49),('Exit onto west hill without a trigger',-38,-45),('Descend visible west slope',-38,-29.5),('Return to west open valley',-38,-14)]:
   good.append([n,check_walk(n,x,z,16)])
  aerial('04 - Upper gallery player approach',(-21,10,-14),(-3,14,-49),64)
  aerial('04 - Under the twin arches',(-13,5,-35),(8,11,-52),64)
  aerial('04 - Inside the walkable upper gallery',(-17,21,-49),(8,20.5,-49),64)
  anim=Path('/tmp/cc-world04-motion/probe.client.luau').read_text()
  v('LIVE IN-WORLD ANIMATION',anim)
  aerial('04 - Mill wheel next to the creek',(-13,6.6,42),(2,3.4,36),60)
  (D/'high-walk-evidence.json').write_text(json.dumps({'legs':good,'distance':sum(a[1]['distance'] for a in good)},indent=2))
  print('UPPER WALK PASS',len(good),sum(a[1]['distance'] for a in good),flush=True)
 finally:stop()
run()
