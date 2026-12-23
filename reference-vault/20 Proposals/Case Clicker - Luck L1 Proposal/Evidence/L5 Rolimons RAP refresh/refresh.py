from pathlib import Path
import sys,hashlib
P=Path('../L2 Luck100 and RAP values')
B=P/'L4b Style thresholds zero start'
sys.path.insert(0,str(B.resolve()))
from driver import *
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
src='rolimons-itemdetails.json'
assert sha(src)==Path('SHA256SUMS.txt').read_text().split()[0]
items=json.load(open(src))['items']
prior={r['assetId']:r for r in csv.DictReader(open(P/'rap_values_by_item.csv')) if r['scale']=='0.01'}
assert len(prior)==len(b.rows)==1949
refs=[8,17,34,61,125,825,6489]
def check(pr):
 assert pr==refs
def setup(new):
 values=[]
 for r in b.rows:
    i=r['assetId'];o=prior[i];rap=items[i][2]
    assert rap>0 and int(o['tier'])==r['tier'] and int(o['referenceRap'])==r['referenceRap']
    v=max(1,round(F(rap,100)));u=int(o['unitValue'])
    values.append(dict(assetId=i,name=o['name'],tier=r['tier'],oldRap=r['referenceRap'],newRap=rap,oldValue=u,newValue=v,ratio=v/u))
    if new:r['referenceRap']=rap
 _,ev,base=config(.01)
 assert all(r['unitValue']==v['newValue' if new else 'oldValue'] for r,v in zip(b.rows,values))
 tb.PRICES=[max(x,ceil(ev(i,100)*25/24)) for i,x in enumerate(base)]
 assert sorted(set(tb.PRICES))==tb.PRICES
 cases=[dict(case=b.NAMES[i],old=refs[i],EV=float(ev(i)),basePrice=base[i],price=x,baseRTP=float(ev(i)/x),maxRTP=float(ev(i,100)/x)) for i,x in enumerate(tb.PRICES)]
 assert max(c['maxRTP'] for c in cases)<=.96
 if not new:
    check(tb.PRICES)
    try:check(tb.PRICES[:5]+[826,6489])
    except AssertionError:pass
    else:raise AssertionError
 return values,cases
def run(k):
 timing=[]
 for label,start in [('replay',10000),('prior',0),('refresh',0)]:
    setup(label=='refresh')
    tb.START=start
    runs=[tb.play(p,lever,s,(k,'cautious' if k else 'never')) for cat,p in w.build_profiles() if cat=='main' for _,seeds in w.SEED_SETS for s in seeds]
    assert len(runs)==384 and all(r['resetSeconds'] for r in runs)
    q=lambda key:w.percentile([r[key] for r in runs],.5)
    h=q('resetSeconds')/3600
    print(k,label,h,q('level'),flush=True)
    if label=='replay':assert round(h,3)==[7.279,9.558][k]
    timing.append(dict(mode=['off','E1'][k],scenario=label,start=start,n=len(runs),hours=h,level=q('level'),minLevel=min(r['level'] for r in runs),maxLevel=max(r['level'] for r in runs)))
 return timing,[{x:r[x] for x in ('trace','quoteSeconds')} for r in runs if r['policy'] in profiles]
if __name__=='__main__':
 setup(False)
 with ProcessPoolExecutor(2) as pool:
    (t,A),(u,C)=pool.map(run,[1,0])
 write('timing',t+u)
 values,cases=setup(True)
 write('values_by_item',values);write('case_prices',cases)
 exec(Path('report.py').read_text())
