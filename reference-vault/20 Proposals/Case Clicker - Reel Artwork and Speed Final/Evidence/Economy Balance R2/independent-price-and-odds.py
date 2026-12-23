import sys, types, statistics as st
from dataclasses import dataclass,replace
src=open(sys.argv[1]).read()
src=src.replace("if bank>=cost*profile.reserve:index=i","if bank>=cost*profile.reserve+curve.price(level):index=i").replace("return index if index>=0 else (0 if bank>=prices[0] else -1)","return index if index>=0 else (0 if opens==0 and bank>=prices[0] else -1)")
src=src.replace("level<profile.click_cap and bank", "level<min(profile.click_cap,20+opens//OPEN_GATE if OPEN_GATE else profile.click_cap) and bank").replace("max(75,prices[max(case,0)]*profile.reserve)","75")
a=types.ModuleType("br");a.__file__=sys.argv[1];a.OPEN_GATE=0;sys.modules[a.__name__]=a;exec(compile(src,a.__file__,"exec"),a.__dict__)
a.HORIZON=24*3600
@dataclass(frozen=True)
class Progressive(a.Curve):
 k:int=20
 def per_click(self,n):
  return 10+5*n+max(0,n-20)**2//self.k
ps=[a.Profile("desktop_sell",3.2,36,4,650,"sell_all"),a.Profile("desktop_collect",3.2,36,4,650,"lock_upper"),a.Profile("mobile_sell",1.8,24,4,650,"sell_all"),a.Profile("mobile_collect",1.8,24,4,650,"lock_upper")]
from itertools import accumulate
basePrices=a.prices
basePools=a.pools
def ev(pool):
 opts,acc=pool
 ws=[acc[0]]+[b-c for c,b in zip(acc,acc[1:])]
 return sum(x["unitValue"]*w for x,w in zip(opts,ws))/acc[-1]
for label in ["stock_tables","discount_5pct","upper_tail_boost_same_price","upper_tail_boost_neutral_ev"]:
 a.pools=basePools
 if label.startswith("upper"):
  a.pools=[]
  for name,(opts,acc) in zip(a.NAMES,basePools):
   ws=[acc[0]]+[b-c for c,b in zip(acc,acc[1:])]
   a.pools.append((opts,tuple(accumulate(w*(2 if r["tier"]>=6 else 1) for w,r in zip(ws,opts)))))
 a.prices=tuple(max(1,p*95//100) for p in basePrices) if label=="discount_5pct" else (tuple(__import__("math").ceil(p*ev(new)/ev(old)) for p,new,old in zip(basePrices,a.pools,basePools)) if label=="upper_tail_boost_neutral_ev" else basePrices)
 ratios=tuple(round(ev(s)/p*100,2) for s,p in zip(a.pools,a.prices))
 print(label,a.prices,ratios,flush=True)
 if max(ratios)>=100:
  print("REJECT positive EV before reroll",flush=True)
  continue
 a.OPEN_GATE=4;c=Progressive("p8_case4",k=8)
 for p in (ps[0],ps[1],ps[3]):
  rs=[a.run(p,i,c) for i in range(909050,909066)]
  ts=[r["milestones"]["first_rebirth"]/3600 for r in rs if "first_rebirth" in r["milestones"]]
  print(p.key,len(ts),round(st.median(ts),3) if ts else None,round(st.median(r["locked"] for r in rs)),flush=True)
