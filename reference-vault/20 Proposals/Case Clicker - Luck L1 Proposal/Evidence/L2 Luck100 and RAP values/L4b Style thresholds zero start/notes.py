import sys
sys.path.insert(0,'.')
from driver import *
def read(k):
 a=json.load(open(k+'.json'))
 for r in a:r['trace']=list(map(tuple,r['trace']))
 return a
O,A,B=map(read,['old','on','off'])
times=[median(next(t for t,v in r['trace'] if v>=x) for r in O) for x in old]
def raw(a,t):return median(at(r,t) for r in a if t<=r['quoteSeconds'])
Y=[rounded(raw(A,t)) for t in times]
assert len(set(times))==22 and sorted(set(Y))==Y
assert min(at(r,float('inf')) for r in O)>=old[-1]
m=min(r['trace'][-1][1] for r in A)
step=10**(len(str(m))-2)
Z=Y[:-1]+[m//step*step]
assert Z[-1]>Y[-2]
rows=[];jumps=[]
print("""# L4b • Zero-start character styles

Detached Q3 to first Rebirth. Both economies start empty with zero cash and Tix. Each uses desk_collect and touch_collect with both 905000–905047 and 906000–906047 per profile (192 runs). Original values and 25/75/150/350/750/1500/3500 versus L4 snapshot RAP / 100 (nearest even, minimum one) and 8/17/34/61/125/825/6489. E1 cautious buys at five times cost, round(500 × 1.1416^k) for purchases k=0…99, cap 100, tilt 0.0012 per level. Luck starts at zero each life. Off uses the same new thresholds.

All 22 old pooled median first hits are distinct. Sample locked plus unlocked inventory after keeps through that instant, before reset. Round the E1 pooled median half up to two significant figures. No spacing corrections. Reach columns count runs out of 192 at 1h / 3h / Rebirth. CSV shares are fractions.

Old | Seconds | E1 target | Old reach | E1 reach | Off reach
---|---|---|---|---|---""")
for i,(x,t,y) in enumerate(zip(old,times,Y)):
 d=dict(old=x,seconds=t,on_raw=raw(A,t),off_raw=raw(B,t),target=y,adjusted=Z[i])
 cells=[]
 for k,a,h in [('old',O,x),('on',A,y),('off',B,y),('adjusted_on',A,Z[i]),('adjusted_off',B,Z[i])]:
    counts=[]
    for label,s in [('1h',3600),('3h',10800),('rebirth',float('inf'))]:
        c=sum(at(r,s)>=h for r in a)
        d[k+'_'+label]=c/len(a);counts.append(str(c))
    cells.append('/'.join(counts))
 print(x,round(t,2),y,*cells[:3],sep=' | ')
 rows.append(d)
print(f'\nOptional adjustment only. Old and E1 top reach are already 100%. Highest two-significant-figure top retaining that E1 sample share is {Z[-1]:,} (minimum final {m:,}). Previous band unchanged. This extreme depends on one sample and does not establish rarity. Adjusted E1 and off counts respectively',*cells[3:])
print('\nSingle keeps crossing ≥3 bands, including first keeps\n\nScenario | Events | Keeps | Runs affected | First | Later | Largest jump\n---|---|---|---|---|---|---')
for name,a,limits in [('old',O,old),('on',A,Y),('off',B,Y),('adjusted_on',A,Z),('adjusted_off',B,Z)]:
 group=[]
 for r in a:
    tr=r['trace']
    e=[(bisect_right(limits,v)-bisect_right(limits,u),v-u) for (_,u),(_,v) in zip(tr,tr[1:])]
    group.append(dict(scenario=name,profile=r['policy'],seed=r['seed'],opens=r['opens'],kept=len(e),first_jump=int(e[0][0]>=3),later=sum(k>=3 for k,v in e[1:]),jumps=sum(k>=3 for k,v in e),max_jump=max(k for k,v in e),large=sum(v>=143000 for k,v in e),large_jumps=sum(v>=143000 and k>=3 for k,v in e)))
 jumps.extend(group)
 def total(k):return sum(r[k] for r in group)
 print(name,total('jumps'),total('kept'),sum(r['jumps']>0 for r in group),total('first_jump'),total('later'),max(r['max_jump'] for r in group),sep=' | ')
write('thresholds',rows);write('jumps',jumps)
print("""
Reproduce from this directory with linked Inputs and sibling archives intact. The baseline compares archived fields then exact L4 CSV bytes. The 826 control must fail the field comparison.

```sh
set -e
python3 -I -B driver.py
python3 -I -B check.py
python3 -I -B zero.py
python3 -I -B notes.py > README.md
shasum -a 256 -c SHA256SUMS
```""")
