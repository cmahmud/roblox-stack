import sys
sys.path.insert(0,'.')
from gate import *
from concurrent.futures import ProcessPoolExecutor
from statistics import median,mean
from math import ceil
b=tb.baseline
tb.prices={i:[round(v*F(g,10000)**k) for k in range(100)] for i,(v,g) in enumerate([(0,10000),(500,11416),(1000,11331),(5000,11132),(25000,10933)])}
def write(name,a):
 with open(name+'.csv','w') as f:
    z=csv.DictWriter(f,a[0]);z.writeheader();z.writerows(a)
def config(s):
 for r in b.rows:
    if s:r['unitValue']=max(1,round(F(str(s))*r['referenceRap']))
 vals=[[r['unitValue'] for r in g] for g in b.groups]
 means=[F(sum(v),len(v)) for v in vals]
 def ev(i,k=0,t=F(3,25)):return sum(x*y for x,y in zip(means,b.odds(i,'A',t,k)))
 prices=[ceil(ev(i)*10/9) for i in range(7)] if s else b.prices
 return vals,ev,prices
def init(price):
 tb.PRICES=config(.01)[2]
 assert tb.PRICES==[8,17,34,61,125,804,6489]
 tb.PRICES[5]=price
from bisect import bisect_right
from decimal import Decimal,ROUND_HALF_UP
old=[0,20,60,120,220,400,650,950,1400,2000,2800,3500,5000,7500,12000,18000,25000,35000,50000,75000,100000,250000]
profiles=['desk_collect','touch_collect']
def simulate(path):
 runs=[]
 for p in profiles:
    for _,seeds in w.SEED_SETS:
        for seed in seeds:
            r=tb.play(w.PLAYERS[p],lever,seed,(0,'never'))
            assert r['resetSeconds'] and r['trace'][-1][1]==r['lockedValue']+r['unlocked']
            runs.append(r)
 refs={(r['policy'],r['seed']):r for r in map(json.loads,open(path)) if r['policy'] in profiles and not r['curve'] and r.get('mythical',825)==825 and not r.get('scale',0)}
 assert len(refs)==len(runs)==192
 for r in runs:
    assert all(v==refs[r['policy'],r['seed']][k] for k,v in r.items() if k!='trace')
 return runs
def at(r,t):
 return r['trace'][bisect_right(r['trace'],(t,float('inf')))-1][1]
def subset(a,p):return [r for r in a if p=='all' or p==r['policy']]
def rounded(x):
 v=Decimal(str(x))
 return int(v.quantize(Decimal(1).scaleb(max(0,v.adjusted()-1)),rounding=ROUND_HALF_UP))
if __name__=='__main__':
 assert tuple(tb.PRICES)==(25,75,150,350,750,1500,3500)
 O=simulate('../trials.jsonl')
 init(825)
 N=simulate('../L3 Expensive luck/trials.jsonl')
 rows=[];limits=[]
 for i,x in enumerate(old):
    d=dict(old=x,style='Classic' if not i else 'Wool' if i<6 else 'Stone' if i<14 else 'Neon')
    for p in ['all']+profiles:
        a=subset(O,p);n=subset(N,p)
        hits=[next(t for t,v in r['trace'] if v>=x) for r in a if r['trace'][-1][1]>=x]
        t=median(hits) if hits else None
        d[p+'_old_reach']=len(hits)/len(a)
        d[p+'_seconds']=t
        if p=='all':pooled=t
        for key,stamp in [('raw',t),('at_pool',pooled)]:
            vals=[at(r,stamp) for r in n if stamp is not None and stamp<=r['quoteSeconds']]
            d[p+'_'+key]=median(vals) if vals else None
            d[p+'_'+key+'_n']=len(vals)
    raw=d['all_raw']
    d['extrapolated']=raw is None
    if raw is None:raw=x*median(r['new_raw']/r['old'] for r in rows[-3:])
    d['new_raw']=raw
    y=rounded(raw)
    if limits and y<=limits[-1]:y=limits[-1]+10**max(0,len(str(limits[-1]))-2)
    limits.append(y);d['new_rounded']=y
    for p in ['all']+profiles:
        a=subset(N,p)
        for k,t in [('1h',3600),('3h',10800),('rebirth',float('inf'))]:
            d[p+'_'+k]=mean(at(r,t)>=y for r in a)
    rows.append(d)
 assert limits[0]==0 and len(set(limits))==22
 write('replay',rows)
 jumps=[]
 for r in N:
    trace=r['trace']
    events=[(bisect_right(limits,v)-bisect_right(limits,u),v-u) for (_,u),(_,v) in zip(trace,trace[1:])]
    jumps.append(dict(first_jump=int(events[0][0]>=3),later=sum(k>=3 for k,v in events[1:]),profile=r['policy'],seed=r['seed'],opens=r['opens'],kept=len(events),jumps=sum(k>=3 for k,v in events),max_jump=max(k for k,v in events),large=sum(v>=143000 for k,v in events),large_jumps=sum(v>=143000 and k>=3 for k,v in events)))
 write('baseline_jumps',jumps)
 print(limits)
