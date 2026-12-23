import csv,json
print("""# Expensive luck • detached Q3 study

Run here with the parent L2 trials and linked Inputs intact.

```sh
set -e
if python3 -I -B driver.py --fail >control.log 2>&1; then exit 1; fi
grep 'AssertionError: E1 costs less' control.log
python3 -I -B driver.py > timing.log
python3 -I -B report.py
python3 -I -B notes.py > README.md
shasum -a 256 *.py *.csv *.json *.jsonl *.log README.md Inputs/candidate-*.json > SHA256SUMS.txt
```

All 2,304 archived 804 never runs matched field by field. The 825 baseline checked 384 reset times against the no-luck code path. The deliberately false E1 cost assertion failed separately. No place access. Seeds 905000–905047 and 906000–906047 across desk/touch and sell/collect, 384 main and 1,920 shortcut trials per scenario. Never is shared by all four curves. Times in hours. Changes in percent against 825 never. Nearest-rank percentiles match L2. Pooled median lies at a device boundary. See summary.csv for device splits, milestone miss percentages and individual case RTP ratios at median level.

Inherited synthetic 10,000 start, 1B eligible wealth threshold, Q3 earned boosts, one-copy draws, nearest-even snapshot × 0.01 (minimum one), 8/17/34/61/125/825/6489 prices, 0.0012 tilt per level. E1–E4 use exact rational growth from 500/1000/5000/25000 at 14.16/13.31/11.32/9.33%. One purchase per active cycle after other upgrades. Cautious requires 5× cost and eager 2×. Max-first uses eager buying and plans click upgrades toward 1B plus remaining luck cost. Stopped shortcut players save remaining cost before buying outstanding levels together with action overhead. All completed runs reset luck. No retained Multi-Open advantage modeled.

Spend and gross income share are medians. Gross income includes clicks and quick sales. Milestone hours are conditional medians. After100 measures paired hours from max to reset. Peak is highest case RTP ratio at median level. Shortcut failure means a completed-run median quote more than 1% faster than corresponding collector in one of 40 profile/block comparisons. Empty counts blocks with no quote. Timeouts count individual runs without reset by 48h. For stopped max-first paths the simulator exits early when even optimal click continuation exceeds the horizon. Missing quotes cannot demonstrate a shortcut. These profiles are assumptions, not population estimates.
""")
print('Wall seconds',open('timing.log').read().strip(),'including gate',round(json.load(open('reproduction_check.json'))['seconds'],2))
rows=[r for r in csv.DictReader(open('summary.csv')) if r['profile']=='all']
for cols in ['price curve buy total h10 h50 h90 delta50 level spend share peak fails empty timeouts','price curve buy L10 L25 L50 L75 L100 after100 miss10 miss25 miss50 miss75 miss100']:
 keys=cols.split()
 print('\n'+'|'.join(keys));print('|'.join(['---']*len(keys)))
 for r in rows:print('|'.join(r[k] if k=='buy' or r[k].isdigit() else str(round(float(r[k]),5)) if r[k] else '—' for k in keys))
print("""
## Recommendation

E1 is the closest fit for early access and the smallest cautious delay. E2 also reaches ten levels within the first hour but delays level 25. Every active buying profile reaches 98–100 before reset. None ends near the middle. Spending precedes the 1B check on subsequent cycles and keeps cash below the threshold. Max-first can finish sooner than eager because planning for outstanding costs changes click-upgrade payback. Highest full-luck RTP is Mythical at 95.8991%. No change to a game or approved configuration.
""")
