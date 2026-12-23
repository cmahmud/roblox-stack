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
for c,g in [(a.Curve("stock"),0),(Progressive("p20"),0),(Progressive("p8",k=8),0),(Progressive("p20_case3"),3),(Progressive("p8_case4",k=8),4),(Progressive("p8_case6",k=8),6)]:
 a.OPEN_GATE=g
 print(c.key,"gate",g,flush=True)
 for p in ps:
  rs=[a.run(p,i,c) for i in range(909020,909040)]
  ts=[r["milestones"]["first_rebirth"]/3600 for r in rs if "first_rebirth" in r["milestones"]]
  print(p.key,len(ts),round(st.median(ts),2) if ts else None,round(st.median(r["peakEligible"] for r in rs)),int(st.median(r["opens"] for r in rs)),int(st.median(r["locked"] for r in rs)),int(st.median(r["clickRank"] for r in rs)),round(st.median(r["taps"]/(p.rate*3600) for r in rs),2),flush=True)
