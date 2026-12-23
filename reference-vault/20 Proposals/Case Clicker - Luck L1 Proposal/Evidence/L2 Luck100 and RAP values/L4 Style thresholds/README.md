# L4 • Inventory style thresholds

Detached Q3, luck off. Each economy replays 96 seeds per collector profile (905000–905047 and 906000–906047). All 192 old runs matched L2 and all 192 new runs matched L3 at Mythical 825 on every archived simulator output field. The added trace records locked plus unlocked inventory immediately after keeping each item. Wallet and sold duplicates are excluded. Values are sampled before reset.

Old prices 25/75/150/350/750/1500/3500 and original unit values. New prices 8/17/34/61/125/825/6489 and snapshot RAP divided by 100, nearest even, minimum one. The inherited 10,000 starting balance permits an immediate Ultimate opening in the old model and Mythical in the new one under the 2× reserve rule. Results do not predict a zero-balance start.

For each old minimum take the ordinary median first-hit time, then the ordinary median new inventory at that instant. CSV includes profile-specific times and values plus both profiles at pooled times. Shares in CSV are fractions. All old bands reached in every run, so no extrapolation. Round pooled values half up to two significant figures. Resolve ties upward by the smallest available two-significant-figure step. Old 20 through 2,800 all hit at median 9.8 seconds with new median 234.5. Only 230 is directly estimated there. The next nine steps through 320 enforce ordering and cannot preserve distinct pacing. Treat this as a timing match for review.

Old | Median seconds | Raw | Proposed | 1h % | 3h % | Rebirth %
---|---|---|---|---|---|---
0 | 0.0 | 0.0 | 0 | 100.0 | 100.0 | 100.0
20 | 9.8 | 234.5 | 230 | 100.0 | 100.0 | 100.0
60 | 9.8 | 234.5 | 240 | 100.0 | 100.0 | 100.0
120 | 9.8 | 234.5 | 250 | 100.0 | 100.0 | 100.0
220 | 9.8 | 234.5 | 260 | 100.0 | 100.0 | 100.0
400 | 9.8 | 234.5 | 270 | 100.0 | 100.0 | 100.0
650 | 9.8 | 234.5 | 280 | 100.0 | 100.0 | 100.0
950 | 9.8 | 234.5 | 290 | 100.0 | 100.0 | 100.0
1400 | 9.8 | 234.5 | 300 | 100.0 | 100.0 | 100.0
2000 | 9.8 | 234.5 | 310 | 100.0 | 100.0 | 100.0
2800 | 9.8 | 234.5 | 320 | 100.0 | 100.0 | 100.0
3500 | 33.38 | 373.0 | 370 | 100.0 | 100.0 | 100.0
5000 | 61.09 | 882.5 | 880 | 100.0 | 100.0 | 100.0
7500 | 717.31 | 2993.0 | 3000 | 100.0 | 100.0 | 100.0
12000 | 1198.15 | 4629.0 | 4600 | 100.0 | 100.0 | 100.0
18000 | 1732.77 | 7351.0 | 7400 | 100.0 | 100.0 | 100.0
25000 | 2431.72 | 11022.0 | 11000 | 80.2 | 100.0 | 100.0
35000 | 3074.48 | 14378.5 | 14000 | 66.1 | 100.0 | 100.0
50000 | 4041.08 | 20622.5 | 21000 | 34.9 | 100.0 | 100.0
75000 | 5285.47 | 37420.0 | 37000 | 15.1 | 100.0 | 100.0
100000 | 6334.75 | 81978.5 | 82000 | 5.2 | 81.8 | 100.0
250000 | 9456.65 | 343691.5 | 340000 | 0.0 | 52.1 | 100.0

## Single kept drops advancing at least three bands

Profile | Runs affected | First drop | Later events | Events | Kept drops | All opens | Events per open | ≥143K jumps / ≥143K drops | Largest jump
---|---|---|---|---|---|---|---|---|---
all | 192/192 | 86 | 188 | 274 | 281089 | 306165 | 0.0895% | 2/920 | 19
desk_collect | 96/96 | 43 | 92 | 135 | 127183 | 134134 | 0.1006% | 1/432 | 19
touch_collect | 96/96 | 43 | 96 | 139 | 153906 | 172031 | 0.0808% | 1/488 | 19

The large-drop group is defined by payout, independent of item name. Once at the highest band, further drops cannot advance style. These are synthetic collector paths, not player-frequency estimates.

## Reproduce from this folder

Keep parent L2 and sibling L3 archives and linked Inputs intact.

```sh
python3 -I -B driver.py
python3 -I -B notes.py > README.md
shasum -a 256 *.py *.csv README.md Inputs/candidate-*.json > SHA256SUMS
shasum -a 256 -c SHA256SUMS
```
