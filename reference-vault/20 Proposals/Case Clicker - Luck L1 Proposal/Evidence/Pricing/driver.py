import sys,json,time,csv,statistics as st
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0,str(Path(__file__).resolve().parent))
import run_w4 as w
from run_w4 import tb
lever=w.LEVERS['graded_earned_d18_q3']
policies=['cautious','eager','never']
def worker(task):
    c,b,cat,p,label,seeds=task
    return [dict(tb.play(p,lever,s,(c,b)),curve=c,buy=b,category=cat,seedSet=label) for s in seeds]
if __name__=='__main__':
    if '--fail' in sys.argv:
        assert sum(tb.prices[1])==0,'deliberately treating P1 as free'
    start=time.time()
    w.check_sources()
    assert json.load(open('reproduction_check.json'))['passed']
    archive=next(w.R2.glob('R2b Mythical cap and batch length/W4 qualification fix/trials.jsonl'))
    n=0
    for r in map(json.loads,archive.open()):
        if r['variant']=='Q3' and r['category']=='main':
            a=tb.play(w.PLAYERS[r['policy']],lever,r['seed'],(0,'never'))
            for key in ['spent','level','timeline','milestones']:a.pop(key)
            assert a['reset'].pop('luck')==0 and all(r[k]==v for k,v in a.items())
            n+=1
    assert n==384
    print('Q3 archive',n,'costs',[(c,sum(x)) for c,x in tb.prices.items()],flush=True)
    tasks=[(c,b,cat,p,label,seeds) for c in range(6) for b in policies for label,seeds in w.SEED_SETS for cat,p in w.build_profiles() if cat in ('main','shortcut')]
    with open('trials.jsonl','w') as out,ProcessPoolExecutor(3) as pool:
        for rows in pool.map(worker,tasks):
            for r in rows:print(json.dumps(r),file=out)
    print('seconds',time.time()-start)
