from world02_qa import *
def run():
 begin()
 try:
  v('CONTROLLED CLEAR',"""local c=game.ReplicatedStorage:WaitForChild('CCWeather02',8);c:SetAttribute('StudioPhaseSeconds',0);return {fixture=true}""",'Server')
  pos(125,3.84,-52.5);time.sleep(.55)
  out=[]
  for name,x,z in [('From home landing into old north shore',125,-56),('Approach south bridge bank',125,-72),('Cross south stair',125,-78),('Go all the way over the water',125,-121),('Reach northern collector bank',125,-134),('Follow retained low route toward switchback',166,-134),('Climb the new lookout route',205,-134),('Join elevated viaduct',217,-134),('Walk south to viewing turn',217,-100.5),('Cross elevated viaduct west',121,-100.5)]:
   out.append([name,check_walk(name,x,z,19)])
   if name=='Approach south bridge bank':aerial('02 - Crossing Timbers historical bridge player scale',(125,9.1,-63.3),(125,5.7,-110),62)
   if name=='Join elevated viaduct':aerial('02 - Crossing Timbers upper walk',(205,19,-100.5),(126,16,-100.5),65)
  aerial('02 - World archipelago aerial',(90,151,179),(82,0,-57),73)
  aerial('02 - Crossing Timbers expansion aerial',(245,75,-35),(168,7,-100),70)
  v('CLEAR OVERRIDE REMOVED','game.ReplicatedStorage.CCWeather02:SetAttribute("StudioPhaseSeconds",nil);return {clear=true}','Server')
  (D/'crossing-walk-evidence.json').write_text(json.dumps(out,indent=2))
  print('PASS CROSSING',len(out),'separate legs',round(sum(a[1]['distance'] for a in out),1),'studs',flush=True)
 finally:stop()
run()
