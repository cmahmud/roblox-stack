import sys,json,csv,time
sys.path.insert(0,'.')
import run_w4 as w
from run_w4 import tb
from fractions import Fraction as F
tb.tilt=F(3,25)
lever=w.LEVERS['graded_earned_d18_q3']
if __name__=='__main__':
 start=time.time()
 w.run_repro()
 d=json.load(open('reproduction_check.json'))
 assert d['passed'] and d['matched']==240
 a=[]
 for r in map(json.loads,open(w.R2/'R2b Mythical cap and batch length/W4 qualification fix/trials.jsonl')):
    if r['variant']=='Q3' and r['category']=='main':
        x=tb.play(w.PLAYERS[r['policy']],lever,r['seed'],(0,'never'))
        for key in ['peak','spent','level','timeline','milestones']:x.pop(key)
        assert x['reset'].pop('luck')==0 and all(r[k]==v for k,v in x.items())
        a.append(x)
 assert len(a)==384
 m={}
 for r in csv.DictReader(open('../Pricing/summary.csv')):
    if r['curve']=='0' and r['buy']=='never':
        p=r['profile'];m[p]=w.percentile([x['resetSeconds'] for x in a if p in ('all',x['policy'])],.5)/3600
        assert m[p]==float(r['p50_h'])
 assert len(m)==5
 d.update(Q3=384,pricing=m,seconds=time.time()-start)
 json.dump(d,open('reproduction_check.json','w'),indent=2)
