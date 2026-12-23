assert len(A)==len(C)==192
rows=[];limits=[]
O=json.load(open(B/'old.json'))
for x,ref in zip(old,csv.DictReader(open(B/'thresholds.csv'))):
 stamp=median(next(s for s,v in r['trace'] if v>=x) for r in O)
 assert stamp==float(ref['seconds'])
 raw=lambda a:median(at(r,stamp) for r in a if stamp<=r['quoteSeconds'])
 y=rounded(raw(A));limits.append(y)
 d=dict(rev9=int(ref['target']),seconds=stamp,E1raw=raw(A),offRaw=raw(C),target=y)
 for k,a in [('E1',A),('off',C)]:
    for label,s in [('1h',3600),('3h',10800),('rebirth',float('inf'))]:
        d[k+'_'+label]=mean(at(r,s)>=y for r in a)
 rows.append(d)
print(limits)
assert len(limits)==22 and sorted(set(limits))==limits
write('thresholds',rows)
jumps=[]
for k,a in [('E1',A),('off',C)]:
 events=[[bisect_right(limits,v)-bisect_right(limits,u) for (_,u),(_,v) in zip(r['trace'],r['trace'][1:])] for r in a]
 jumps.append(dict(mode=k,keeps=sum(map(len,events)),events=sum(v>=3 for e in events for v in e),runsAffected=sum(max(e)>=3 for e in events),first=sum(e[0]>=3 for e in events),largest=max(map(max,events))))
write('jumps',jumps)
drift=[]
for i in range(1,8):
 ratios=[v['ratio'] for v in values if v['tier']==i]
 drift.append(dict(tier=i,n=len(ratios),down=sum(x<1 for x in ratios),same=ratios.count(1),up=sum(x>1 for x in ratios),**{f'p{q}':w.percentile(ratios,q/100) for q in [0.01,10,50,90,100]}))
def table(a):
 def line(r):return ' | '.join(format(x,'.6g') if isinstance(x,float) else str(x) for x in r)
 return '\n'.join([line(a[0]),line(['---']*len(a[0]))]+[line(r.values()) for r in a])
Path('README.md').write_text(f"""# L5 detached RAP refresh

From this directory run `python3 -I -B refresh.py` then `shasum -a 256 -c SHA256SUMS.txt`. Requires the archived sibling L2 and L4b inputs and Python modules. Two processes, offline. Saved Rolimons itemdetails snapshot {Path('fetched_utc.txt').read_text().strip()}, SHA-256 {sha(src)}. Only field 2 used. Names and tiers retained from L2. Value is nearest-even RAP/100 with minimum one. Ratio is new unit value divided by old. Nearest-rank percentiles (p0.01 is the minimum for these groups).

{table(drift)}

## Pricing
Maximum of ceiling(base EV / 0.90) and ceiling(level 100 EV / 0.96). Same tier weights, uniform draws within tiers, 0.0012 tilt per level. RTP expressed as fractions.

{table(cases)}

## First Rebirth
Archived prices replayed exactly and the price check rejected 826 in place of 825. L3 replay uses 10,000 cash. Prior and refresh start empty. Q3, E1 cautious or off, 96 seeds per profile across desktop and touch sell and collect. Nearest-rank pooled p50 of reset time and pre-reset level. Simulated behavior only.

{table(t+u)}

## Style
192 collectors per mode. Sample inventory at original L4b pooled median first-hit times, round E1 median half up to two significant figures without spacing changes. Both modes use E1 targets. Shares include first keeps and measure reach before reset.

{table(rows)}

## Single keeps crossing at least three bands
First counts the subset on first keep. Runs affected out of 192.

{table(jumps)}
""")
with open('SHA256SUMS.txt','a') as f:
 for name in ['refresh.py','report.py','values_by_item.csv','case_prices.csv','timing.csv','thresholds.csv','jumps.csv','README.md']:
    line=sha(name)+'  '+name
    if line not in Path('SHA256SUMS.txt').read_text().splitlines():print(line,file=f)
