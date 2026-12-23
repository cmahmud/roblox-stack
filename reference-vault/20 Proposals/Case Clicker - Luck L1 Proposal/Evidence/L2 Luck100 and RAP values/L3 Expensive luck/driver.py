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
def worker(task):
 price,c,j,cat,p,l,seeds=task
 init(price)
 return [dict(tb.play(p,lever,n,(c,j)),mythical=price,curve=c,buy=j,category=cat,block=l) for n in seeds]
def run(pool,out,price,c,j):
 tasks=[(price,c,j,cat,p,l,seeds) for l,seeds in w.SEED_SETS for cat,p in w.build_profiles() if cat in ('main','shortcut')]
 rows=[]
 for a in pool.map(worker,tasks):
    for r in a:
        assert (r['category']=='shortcut' or r['resetSeconds']) and (not r['reset'] or r['reset']['luck']==0) and r['spent']==sum(tb.prices[c][:r['level']])
        if j=='max-first' and r['reset']:assert r['level']==100
        print(json.dumps(r,separators=(',',':')),file=out)
        rows.append(r)
 return rows
if __name__=='__main__':
 if '--fail' in sys.argv:assert sum(tb.prices[1])<10**9,'E1 costs less than one rebirth'
 start=time.time()
 with ProcessPoolExecutor(3) as pool,open('trials.jsonl','w') as out:
    old=run(pool,out,804,0,'never')
    ref=[r for r in map(json.loads,open('../trials.jsonl')) if r['scale']==.01 and not r['curve']]
    assert len(old)==len(ref)==2304 and all(all(x[k]==v for k,v in y.items() if k!='scale') for x,y in zip(old,ref))
    new=run(pool,out,825,0,'never')
    init(825)
    assert all(tb.play(w.PLAYERS[r['policy']],lever,r['seed'])['resetSeconds']==r['resetSeconds'] for r in new if r['category']=='main')
    json.dump(dict(matched804=len(old),replayed825=384,seconds=time.time()-start,medians={a[0]['mythical']:{p:w.percentile([r['resetSeconds'] for r in a if r['category']=='main' and p in ('all',r['policy'])],.5)/3600 for p in [*w.PLAYERS,'all']} for a in [old,new]}),open('reproduction_check.json','w'),indent=2)
    for c in range(1,5):
        for j in ('cautious','eager','max-first'):run(pool,out,825,c,j)
 print(time.time()-start)
