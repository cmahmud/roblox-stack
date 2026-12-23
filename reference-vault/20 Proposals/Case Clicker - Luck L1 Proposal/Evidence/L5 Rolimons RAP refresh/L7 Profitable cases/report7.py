import csv
from pathlib import Path
def read(n):return list(csv.DictReader(open(n+'.csv')))
s=read('scenarios')
a=['''# L7 profitable cases • detached research
Run python3 -I -B replay.py then python3 -I -B sim.py then python3 -I -B report7.py here, serially. S0 replays both complete L6b tables byte-for-byte and rejects Common 2501. No live observations. Values rounded nearest even after multiplying L6b by target/90. Fixed pools, original prices, 1B unlocked goal from zero, one draw, Q3 ×1.93, normal 8s down to 3s plus inherited 1.8s interaction. Luck resets. Targets approximate because one tilt affects seven different pools.

Prefer S4 for further testing only. 123% base at t=.003 was still 15.43h in a 16-seed pilot. S4 needs a large edge, creates a strong Divine farming incentive and could inflate future multi-open runs. No claim of optimality or safety beyond sampled first runs. At equal speed compare (RTP−1) × price. Even uninterrupted 103% Divine averages only 22.5M per hour at full speed. Increasing click pay barely affects a player who stops clicking at 2500.

a uses desktop rate, buys speed at five times cost, chooses highest case with another price in reserve (Common fallback), sells to fund play and keeps first copies only with 2M liquid after debit, no locks or click upgrades. Click only below 2500. c adds the inherited five-cost E1 policy. b/bE1 pool original desktop/touch collectors including auto-lock and regular click batches. First 8 seeds per L4b set for a/c S0–3, all 48 per set otherwise. Nearest-rank times with unfinished runs beyond 48h. Ruin means any post-opening shortfall requiring clicks, including after upgrades.

Aggregate through reset or cutoff. caseShare + clickShare − costShare = 1 against eligible wealth. Case profit includes sales and unlocked keeps minus prices. Locked drops excluded. caseGross divides by combined net case and click income before upgrades. Negative income or tiny residual balances distort ratios. Opening includes interaction, remaining time covers upgrades. Luck net per spent compares expected payout uplift against identical cases at zero luck less spend, divided by spend. First/last cumulative break-even track pooled uplift through each reached level against purchases through that level. This includes time spent at the level and can reverse. No guarantee of faster progression. Thresholds use original E1 collector traces and L6b next distinct rounded median collision rule, not the liquidity-first strategy.

Scenario | Case | Base | Level 100
---|---|---:|---:''']
for r in s:a.append(f"{r['scenario']} | {r['case']} | {float(r['base']):.2%} | {float(r['max']):.2%}")
a+=['','Scenario | Profile | p10 / median / p90 h | finishes | luck level | net per spent | ruin','---|---|---|---|---|---|---']
for r,m,l in zip(read('timing'),read('income_mix'),read('luck_payback')):
 a.append(f"{r['scenario']} | {r['profile']} | {r['p10']} / {r['median']} / {r['p90']} | {r['finished']}/{r['n']} | {r['level']} | {l['netPerSpent'][:6] or '—'} | {float(m['ruin']):.1%}")
a+=['','Style thresholds in order','',', '.join(r['target'] for r in read('thresholds'))]
Path('README.md').write_text('\n'.join(a)+'\n')
