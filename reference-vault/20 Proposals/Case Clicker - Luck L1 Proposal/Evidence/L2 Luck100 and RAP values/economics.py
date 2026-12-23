import sys
sys.path.insert(0,'.')
from driver import *
I=[];T=[];C=[]
for s in (.001,.01,.05):
 vals,ev,pr=config(s)
 for r in b.rows:I.append(dict(scale=s,**{k:r[k] for k in ('assetId','name','tier','referenceRap','unitValue')}))
 for i,v in enumerate(vals):
    n=ceil(len(v)/100)
    T.append(dict(scale=s,tier=i+1,count=len(v),minimum=min(v),median=median(v),maximum=max(v),mean=mean(v),top_n=n,top_share=sum(sorted(v)[-n:])/sum(v)))
 assert all(mean(x)<mean(y) for x,y in zip(vals,vals[1:]))
 def safe(t):return all(ev(i,100,t*100)<=F(96,100)*pr[i] for i in range(7))
 lo=F(0);hi=F(12,10000)
 if safe(hi):lo=hi
 else:
    for _ in range(55):
        mid=(lo+hi)/2
        if safe(mid):lo=mid
        else:hi=mid
 print(s,pr,float(lo))
 for i in range(7):
    def prob(k,m):return float(sum(w*F(sum(x>=m*pr[i] for x in v),len(v)) for w,v in zip(b.odds(i,'A',F(3,25),k),vals)))
    C.append(dict(scale=s,case=i+1,price=pr[i],EV=float(ev(i)),rtp=float(ev(i)/pr[i]),old_price=b.prices[i],old_price_rtp=float(ev(i)/b.prices[i]),max_rtp=float(ev(i,100)/pr[i]),safe_t=float(lo),safe_rtp=float(ev(i,100,lo*100)/pr[i]),break_even=prob(0,1),tenfold=prob(0,10),break_even100=prob(100,1),tenfold100=prob(100,10),exact_rtp=str(ev(i)/pr[i])))
write('rap_values_by_item',I);write('rap_tiers',T);write('rap_case_summary',C)
