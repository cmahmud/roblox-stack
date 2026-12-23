import csv
print("""# Detached Luck 100 and RAP study

Run from this directory. Inputs links to the read-only parent snapshot. The temporary place stays inside OUT to respect write scope.

```sh
set -e
export CC_BALANCE_PLACE="$PWD/place.rbxlx"
cp "../../../Case Clicker - Economy Q3 Prototype/Backups/Complete Saved Catalogue - source baseline.rbxlx" "$CC_BALANCE_PLACE"
python3 -I -B gate.py
if python3 -I -B driver.py --fail >control.log 2>&1; then exit 1; fi
grep 'AssertionError: Q1 is free' control.log
python3 -I -B driver.py 0 > timing.log
for s in .001 .01 .05; do python3 -I -B driver.py "$s" 4 cautious >> timing.log; done
python3 -I -B economics.py
python3 -I -B report.py
python3 -I -B notes.py > README.md
rm "$CC_BALANCE_PLACE"
shasum -a 256 *.py *.csv *.json *.jsonl *.log README.md Inputs/candidate-*.json > SHA256SUMS.txt
```

Archived d18 holdout 240/240, W4 Q3 main 384/384 and five Pricing medians matched in 4.06 s. Q1 free control failed as intended. Three processes, 21.96 s current, 4.44/4.71/4.74 s RAP. 34,560 trials. Pricing assumptions retained including 10,000 starting cash, sequential actions and 1B target. Each pooled row combines four equal profiles × 96 seeds (905000–47 and 906000–47). Pooled medians sit between device groups. Audit counts 20 shortcut profiles × two seed blocks, each comparing 48-run median quote time to 99% of matching collector. All 600 checks passed.

Q1/Q2 cost 125/250 times next level. Q3/Q4 start 250/500 and compound 5%/6% with exact nearest-even rounding. Cautious/eager require 5×/2× cash. Q4 cautious minimizes absolute median delay among buyers but misses ±1%. Milestones are median hours among hits. Spend uses gross click and sale income. Qualification in seconds. All changes and width ratios use current luck-off by profile.

Rarity weights multiply by (1 + 0.0012k)^(tier − lowest supported tier), then normalize. Exact rational endpoint equality to old 12 asserted across seven cases. Current peak 95.7041%. RAP values use exact nearest-even scaling, floor 1. Price rounds EV/0.90 upward. Tier top shares use ceiling of 1% by count. Case probabilities assume uniform draws within tier. RTP and probabilities are ratios. Increasing tier means imply monotone EV, so 55 bisections on the level-100 constraint bound safe tilt. Round down for implementation. All three scales breach 96% on Mythical. Simulated Q4 uses the requested full tilt, not reduced caps.

Gross item share uses sales plus unlocked inventory divided by that sum plus clicks. Net subtracts case costs from item proceeds and divides by eligible wealth. Remaining net wealth includes starting cash and upgrade costs. Peak is the largest single draw in main trials. No item dominance. Width exceeds double current for .01 desk sellers and .05 desk and touch sellers, also .05 touch collectors with Q4. No pooled width doubles. .001 avoids those flags but both starter prices are 2 and first RTP is only 54.2%. No compliant combination. Synthetic behavior and historical RAP only. No player telemetry, rights inference or live changes.
""")
for f,cols in [('luck100_pricing_summary','curve buy total h10 h50 h90 delta_pct50 L25 L50 L75 L100 level spend_pct qualify_s fails'),('rap_sim_summary','scale curve h10 h50 h90 gross_item_pct gross_click_pct net_item_pct peak spread_ratio fails'),('rap_case_summary','scale case price EV rtp old_price_rtp max_rtp safe_t break_even tenfold'),('rap_tiers','scale tier count minimum median maximum mean top_share')]:
 keys=cols.split()
 print('\n##',f.replace('_',' '),'\n')
 print('|'.join(keys));print('|'.join(['---']*len(keys)))
 for r in csv.DictReader(open(f+'.csv')):
    if r.get('profile','all')=='all':print('|'.join(format(float(r[k]),'.9g') if r[k] and k!='buy' else r[k] or '—' for k in keys))
