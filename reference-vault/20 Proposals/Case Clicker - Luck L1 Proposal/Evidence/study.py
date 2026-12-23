import sys,time,csv,json,statistics as st
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0,str(Path(__file__).resolve().parent))
import run_w4 as w
from run_w4 import tb,baseline as b
from fractions import Fraction as F
lever=w.LEVERS['graded_earned_d18_q3']
params=[('A',1),('A',2),('A',3),('B',5),('B',10),('C',10),('C',25)]
def grid():
    means=[F(sum(r['unitValue'] for r in g),len(g)) for g in b.groups]
    configs=[('base',0,0)]
    with open('rtp_by_level.csv','w') as out:
        wr=csv.writer(out)
        wr.writerow(['formula','param','case','k','rtp',*[f'r{i}' for i in range(1,8)],'half_expected','half_min','half_max','exact_rtp_pct'])
        for f,p in params:
            peaks=[]
            for k in range(51):
                vals=[]
                for i,price in enumerate(b.prices):
                    odds=b.odds(i,f,p,k)
                    def ev(m):return sum(x*y for x,y in zip(odds,m))*100/price
                    v=ev(means)
                    vals.append(v)
                    half=['']*3
                    if f=='C':
                        half=[float(v)]
                        for rev in (False,True):
                            m=[]
                            for g in b.groups:
                                a=sorted((r['unitValue'] for r in g),reverse=rev)
                                n=len(a)-len(a)//2
                                m.append(F(100*sum(a)+p*k*sum(a[:n]),100*len(a)+p*k*n))
                            half.append(float(ev(m)))
                    wr.writerow([f,p/100,i+1,k,float(v),*[float(x*100) for x in odds],*half,str(v)])
                peaks.append(max(vals))
            cap=max(k for k,x in enumerate(peaks) if x<=96)
            print(f,p,cap,next((k for k,x in enumerate(peaks) if x>100),None),flush=True)
            configs.append((f,p,cap))
    return configs

def worker(args):
    config,cat,player,label,seeds=args
    return [dict(tb.play(player,lever,s,config),variant=config[0]+str(config[1]),category=cat,seedSet=label) for s in seeds]

if __name__=='__main__':
    start=time.time()
    if '--fail' in sys.argv:
        assert b.odds(0,'A',1,0)!=b.odds(0,'base',0,0),'deliberate wrong zero-luck odds'
    w.check_sources()
    archive=next(w.R2.glob('R2b Mythical cap and batch length/W4 qualification fix/trials.jsonl'))
    records={(r['policy'],r['seed']):r for r in map(json.loads,archive.open()) if r['variant']=='Q3' and r['category']=='main'}
    n=0
    for pl in tb.PLAYERS:
        for s in w.SEED_SETS[0][1]:
            plain=tb.play(pl,lever,s)
            zero=tb.play(pl,lever,s,('A',1,0))
            assert zero.pop('spent')==zero.pop('level')==zero['reset'].pop('luck')==0
            assert plain==zero and all(records[pl.name,s][key]==v for key,v in plain.items())
            n+=1
    print('Q3 identical',n,flush=True)
    configs=grid()
    tasks=[(config,cat,pl,label,seeds) for config in configs for label,seeds in w.SEED_SETS for cat,pl in w.build_profiles() if cat in ('main','shortcut')]
    with ProcessPoolExecutor(3) as pool,open('trials.jsonl','w') as out:
        for rows in pool.map(worker,tasks):
            for r in rows:print(json.dumps(r),file=out)
    print('elapsed',time.time()-start)
