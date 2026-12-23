import sys,types,statistics as st
p=sys.argv[1];src=open(p).read()
src=src.replace("if player.hold:","if qualification is not None and lever.discovery_only:\n                return (elapsed, cash, click_rank, opens, len(discovered))\n            if player.hold:",1)
a=types.ModuleType("ra");a.__file__=p;sys.modules[a.__name__]=a;exec(compile(src,p,"exec"),a.__dict__)
def best(l,cash,level,rate,at):
 best=float("inf"); time=at; taps=0
 for n in range(level,15001):
  g=l.add_per_click(n,True)
  need=a.ceildiv(a.TARGET-cash,g)
  best=min(best,time+need/rate)
  if time>=best: return best
  price=500*(n+1)
  nclick=a.ceildiv(price-cash,g)
  time+=nclick/rate+1
  cash+=nclick*g-price
 raise ValueError
for l in a.LEVERS:
 if not l.discovery_only: continue
 for player in (a.PLAYERS[0],a.PLAYERS[2]):
  states=[a.play(player,l,k) for k in range(943580,943612)]
  vals=[best(l,b,n,float(player.rate),t) for t,b,n,*_ in states]
  print(l.name, player.name,"after_qual_click_only_hours",round(st.median(vals)/3600,3),"qualification_mins",round(st.median(x[0] for x in states)/60,2),"opens",st.median(x[3] for x in states),flush=True)
