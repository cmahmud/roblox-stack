import csv
rows=list(csv.DictReader(open('thresholds.csv')))
j=list(csv.DictReader(open('jumps.csv')))
print("""# L4 • Inventory style thresholds

Detached Q3, luck off. Each economy replays 96 seeds per collector profile (905000–905047 and 906000–906047). All 192 old runs matched L2 and all 192 new runs matched L3 at Mythical 825 on every archived simulator output field. The added trace records locked plus unlocked inventory immediately after keeping each item. Wallet and sold duplicates are excluded. Values are sampled before reset.

Old prices 25/75/150/350/750/1500/3500 and original unit values. New prices 8/17/34/61/125/825/6489 and snapshot RAP divided by 100, nearest even, minimum one. The inherited 10,000 starting balance permits an immediate Ultimate opening in the old model and Mythical in the new one under the 2× reserve rule. Results do not predict a zero-balance start.

For each old minimum take the ordinary median first-hit time, then the ordinary median new inventory at that instant. CSV includes profile-specific times and values plus both profiles at pooled times. Shares in CSV are fractions. All old bands reached in every run, so no extrapolation. Round pooled values half up to two significant figures. Resolve ties upward by the smallest available two-significant-figure step. Old 20 through 2,800 all hit at median 9.8 seconds with new median 234.5. Only 230 is directly estimated there. The next nine steps through 320 enforce ordering and cannot preserve distinct pacing. Treat this as a timing match for review.

Old | Median seconds | Raw | Proposed | 1h % | 3h % | Rebirth %
---|---|---|---|---|---|---""")
for r in rows:print(' | '.join([r['old'],str(round(float(r['all_seconds']),2)),r['new_raw'],r['new_rounded']]+[f"{100*float(r['all_'+k]):.1f}" for k in ['1h','3h','rebirth']]))
print("""
## Single kept drops advancing at least three bands

Profile | Runs affected | First drop | Later events | Events | Kept drops | All opens | Events per open | ≥143K jumps / ≥143K drops | Largest jump
---|---|---|---|---|---|---|---|---|---""")
for p in ['all','desk_collect','touch_collect']:
 a=[r for r in j if p in ('all',r['profile'])]
 def total(k):return sum(int(r[k]) for r in a)
 print(f"{p} | {sum(int(r['jumps'])>0 for r in a)}/{len(a)} | {total('first_jump')} | {total('later')} | {total('jumps')} | {total('kept')} | {total('opens')} | {100*total('jumps')/total('opens'):.4f}% | {total('large_jumps')}/{total('large')} | {max(int(r['max_jump']) for r in a)}")
print("""
The large-drop group is defined by payout, independent of item name. Once at the highest band, further drops cannot advance style. These are synthetic collector paths, not player-frequency estimates.

## Reproduce from this folder

Keep parent L2 and sibling L3 archives and linked Inputs intact.

```sh
python3 -I -B driver.py
python3 -I -B notes.py > README.md
shasum -a 256 *.py *.csv README.md Inputs/candidate-*.json > SHA256SUMS
shasum -a 256 -c SHA256SUMS
```""")
