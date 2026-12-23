import sys
sys.path.insert(0,'.')
from gate import *
from concurrent.futures import ProcessPoolExecutor
from statistics import median,mean
from math import ceil
b=tb.baseline
tb.prices={i:[round(v*(k+1 if i<3 else F(105 if i==3 else 106,100)**k)) for k in range(100)] for i,v in enumerate([0,125,250,250,500])}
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
def worker(task):
 s,c,buy,cat,p,label,seeds=task
 tb.PRICES=setup[s]
 return [dict(tb.play(p,lever,n,(c,buy)),scale=s,curve=c,buy=buy,category=cat,block=label) for n in seeds]
setup={}
def init(s):setup[s]=config(s)[2]
if __name__=='__main__':
 assert json.load(open('reproduction_check.json'))['Q3']==384
 if '--fail' in sys.argv:assert sum(tb.prices[1])==0,'Q1 is free'
 start=time.time()
 s=float(sys.argv[1])
 vals,ev,pr=config(s)
 if not s:
    for i in range(7):assert b.odds(i,'A',F(3,25),100)==b.odds(i,'A',1,12)
    write('luck100_rtp_by_level',[dict(case=i+1,k=k,price=pr[i],EV=float(ev(i,k)),rtp=float(ev(i,k)/pr[i])) for i in range(7) for k in range(101)])
 combos=[(0,'never')]+([(int(sys.argv[2]),sys.argv[3])] if s else [(i,j) for i in range(1,5) for j in ('cautious','eager')])
 with open('trials.jsonl','a' if s else 'w') as out,ProcessPoolExecutor(3,initializer=init,initargs=(s,)) as pool:
    for rows in pool.map(worker,[(s,c,j,cat,p,label,seeds) for c,j in combos for label,seeds in w.SEED_SETS for cat,p in w.build_profiles() if cat in ('main','shortcut')]):
        for r in rows:print(json.dumps(r,separators=(',',':')),file=out)
 print(s,pr,time.time()-start)
