# L4b • Zero-start character styles

Detached Q3 to first Rebirth. Both economies start empty with zero cash and Tix. Each uses desk_collect and touch_collect with both 905000–905047 and 906000–906047 per profile (192 runs). Original values and 25/75/150/350/750/1500/3500 versus L4 snapshot RAP / 100 (nearest even, minimum one) and 8/17/34/61/125/825/6489. E1 cautious buys at five times cost, round(500 × 1.1416^k) for purchases k=0…99, cap 100, tilt 0.0012 per level. Luck starts at zero each life. Off uses the same new thresholds.

All 22 old pooled median first hits are distinct. Sample locked plus unlocked inventory after keeps through that instant, before reset. Round the E1 pooled median half up to two significant figures. No spacing corrections. Reach columns count runs out of 192 at 1h / 3h / Rebirth. CSV shares are fractions.

Old | Seconds | E1 target | Old reach | E1 reach | Off reach
---|---|---|---|---|---
0 | 0.0 | 0 | 192/192/192 | 192/192/192 | 192/192/192
20 | 43.35 | 35 | 192/192/192 | 192/192/192 | 192/192/192
60 | 72.73 | 110 | 192/192/192 | 192/192/192 | 192/192/192
120 | 87.7 | 160 | 192/192/192 | 192/192/192 | 192/192/192
220 | 146.47 | 260 | 192/192/192 | 192/192/192 | 192/192/192
400 | 220.2 | 340 | 192/192/192 | 192/192/192 | 192/192/192
650 | 313.31 | 510 | 192/192/192 | 192/192/192 | 192/192/192
950 | 394.53 | 680 | 192/192/192 | 192/192/192 | 192/192/192
1400 | 529.2 | 860 | 192/192/192 | 192/192/192 | 192/192/192
2000 | 673.14 | 1100 | 192/192/192 | 192/192/192 | 192/192/192
2800 | 814.64 | 1300 | 192/192/192 | 192/192/192 | 192/192/192
3500 | 931.09 | 1400 | 192/192/192 | 192/192/192 | 192/192/192
5000 | 1149.33 | 1900 | 192/192/192 | 192/192/192 | 192/192/192
7500 | 1431.3 | 2400 | 192/192/192 | 192/192/192 | 192/192/192
12000 | 1862.52 | 4400 | 192/192/192 | 192/192/192 | 192/192/192
18000 | 2323.86 | 6500 | 191/192/192 | 164/192/192 | 192/192/192
25000 | 2940.86 | 9300 | 125/192/192 | 119/192/192 | 137/192/192
35000 | 3346.23 | 11000 | 96/192/192 | 111/192/192 | 126/192/192
50000 | 4446.22 | 18000 | 90/192/192 | 45/192/192 | 58/192/192
75000 | 5666.85 | 30000 | 0/192/192 | 27/191/192 | 31/192/192
100000 | 6624.01 | 72000 | 0/192/192 | 9/144/192 | 9/146/192
250000 | 9712.59 | 350000 | 0/96/192 | 0/96/192 | 0/97/192

Optional adjustment only. Old and E1 top reach are already 100%. Highest two-significant-figure top retaining that E1 sample share is 7,400,000 (minimum final 7,400,690). Previous band unchanged. This extreme depends on one sample and does not establish rarity. Adjusted E1 and off counts respectively 0/0/192 0/0/50

Single keeps crossing ≥3 bands, including first keeps

Scenario | Events | Keeps | Runs affected | First | Later | Largest jump
---|---|---|---|---|---|---
old | 5 | 282590 | 5 | 0 | 5 | 3
on | 90 | 374431 | 71 | 0 | 90 | 8
off | 109 | 282020 | 89 | 0 | 109 | 8
adjusted_on | 90 | 374431 | 71 | 0 | 90 | 8
adjusted_off | 109 | 282020 | 89 | 0 | 109 | 8

Reproduce from this directory with linked Inputs and sibling archives intact. The baseline compares archived fields then exact L4 CSV bytes. The 826 control must fail the field comparison.

```sh
set -e
python3 -I -B driver.py
python3 -I -B check.py
python3 -I -B zero.py
python3 -I -B notes.py > README.md
shasum -a 256 -c SHA256SUMS
```
