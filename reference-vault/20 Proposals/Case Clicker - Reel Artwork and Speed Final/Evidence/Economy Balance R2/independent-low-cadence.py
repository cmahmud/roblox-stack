import sys,importlib.util,statistics as st
from dataclasses import replace
from fractions import Fraction
sp=importlib.util.spec_from_file_location("new",sys.argv[1]);a=importlib.util.module_from_spec(sp);sys.modules[sp.name]=a;sp.loader.exec_module(a)
for c in [l for l in a.LEVERS if l.earned_boost_taps]:
 for rate,batch in [(1,18),(0.75,12),(1.8,12),(3.2,12)]:
  p=replace(a.PLAYERS[3], rate=Fraction(str(rate)),click_batch=batch)
  rs=[a.play(p,c,i) for i in range(864401,864409)]
  ts=[r["quoteSeconds"]/3600 for r in rs if r["quoteSeconds"] is not None]
  print(c.name,rate,batch,len(ts),round(st.median(ts),2) if ts else None,round(st.median(r["paidTaps"] for r in rs)),round(st.median(r["opens"] for r in rs)),flush=True)
