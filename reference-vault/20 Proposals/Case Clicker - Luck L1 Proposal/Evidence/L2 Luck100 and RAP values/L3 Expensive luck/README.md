# Expensive luck • detached Q3 study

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

Wall seconds 41.47237300872803 including gate 6.01

price|curve|buy|total|h10|h50|h90|delta50|level|spend|share|peak|fails|empty|timeouts
---|---|---|---|---|---|---|---|---|---|---|---|---|---|---
804|0|never|0|7.14224|7.28526|10.70479|0.0808|0|0.0|0.0|0.89994|0|2|96
825|0|never|0|7.13345|7.27937|10.71192|0.0|0|0.0|0.0|0.89994|0|2|96
825|1|cautious|1992058058|9.42024|9.5579|13.70625|31.30105|98|1528529546.0|51.16382|0.95736|0|4|192
825|1|eager|1992058058|9.90472|10.03909|14.39246|37.91138|100|1992058058.0|56.05673|0.95899|0|4|192
825|1|max-first|1992058058|9.81153|9.94059|14.24227|36.55834|100|1992058058.0|54.17307|0.95899|0|20|960
825|2|cautious|2007447861|9.45889|9.58402|13.74618|31.65994|98|1563534015.0|51.64356|0.95736|0|4|192
825|2|eager|2007447861|9.91242|10.05373|14.38603|38.11258|100|2007447861.0|56.18801|0.95899|0|4|192
825|2|max-first|2007447861|9.82358|9.96235|14.24161|36.85723|100|2007447861.0|54.33823|0.95899|0|20|960
825|3|cautious|2006475137|9.70598|9.83229|14.06404|35.0705|99|1802434546.0|54.95023|0.95817|0|4|192
825|3|eager|2006475137|9.83314|9.97599|14.29613|37.04464|100|2006475137.0|55.97714|0.95899|0|4|192
825|3|max-first|2006475137|9.76112|9.90565|14.1741|36.07834|100|2006475137.0|54.3314|0.95899|0|20|960
825|4|cautious|2004172576|9.88283|10.01482|14.29507|37.57796|100|2004172576.0|57.32215|0.95899|0|4|192
825|4|eager|2004172576|9.72321|9.86706|14.11252|35.54821|100|2004172576.0|55.7385|0.95899|0|4|192
825|4|max-first|2004172576|9.66869|9.81032|14.01617|34.76871|100|2004172576.0|54.3038|0.95899|0|20|960

price|curve|buy|L10|L25|L50|L75|L100|after100|miss10|miss25|miss50|miss75|miss100
---|---|---|---|---|---|---|---|---|---|---|---|---|---
804|0|never|—|—|—|—|—|—|100.0|100.0|100.0|100.0|100.0
825|0|never|—|—|—|—|—|—|100.0|100.0|100.0|100.0|100.0
825|1|cautious|0.28721|1.87795|3.0314|4.6291|—|—|0.0|0.0|0.0|0.0|100.0
825|1|eager|0.13441|0.97417|3.09482|4.53049|9.21672|—|0.0|0.0|0.0|0.0|0.0
825|1|max-first|0.13441|0.97417|3.09482|4.53049|9.25356|0.69124|0.0|0.0|0.0|0.0|0.0
825|2|cautious|0.56667|2.50293|3.1086|4.77503|—|—|0.0|0.0|0.0|0.0|100.0
825|2|eager|0.23169|1.57706|3.1812|4.68561|9.22694|—|0.0|0.0|0.0|0.0|0.0
825|2|max-first|0.23169|1.57706|3.1812|4.68561|9.2674|0.69821|0.0|0.0|0.0|0.0|0.0
825|3|cautious|1.95466|2.77419|3.35202|5.13628|—|—|0.0|0.0|0.0|0.0|100.0
825|3|eager|1.01229|2.71007|3.372|5.00897|9.14047|—|0.0|0.0|0.0|0.0|0.0
825|3|max-first|1.01229|2.71007|3.372|5.00897|9.18437|0.73003|0.0|0.0|0.0|0.0|0.0
825|4|cautious|2.72863|2.91937|3.70696|5.55733|9.62231|—|0.0|0.0|0.0|0.0|0.0
825|4|eager|2.55439|2.91761|3.64628|5.36672|9.0079|—|0.0|0.0|0.0|0.0|0.0
825|4|max-first|2.55439|2.91761|3.64628|5.36672|9.058|0.76045|0.0|0.0|0.0|0.0|0.0

## Recommendation

E1 is the closest fit for early access and the smallest cautious delay. E2 also reaches ten levels within the first hour but delays level 25. Every active buying profile reaches 98–100 before reset. None ends near the middle. Spending precedes the 1B check on subsequent cycles and keeps cash below the threshold. Max-first can finish sooner than eager because planning for outstanding costs changes click-upgrade payback. Highest full-luck RTP is Mythical at 95.8991%. No change to a game or approved configuration.

