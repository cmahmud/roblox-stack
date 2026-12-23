# L5 detached RAP refresh

From this directory run `python3 -I -B refresh.py` then `shasum -a 256 -c SHA256SUMS.txt`. Requires the archived sibling L2 and L4b inputs and Python modules. Two processes, offline. Saved Rolimons itemdetails snapshot 2026-12-19T22:55:23Z, SHA-256 902b902ef5ccb0adcb163ae760c08d7f6921d77691329b9d60253e658f45cda7. Only field 2 used. Names and tiers retained from L2. Value is nearest-even RAP/100 with minimum one. Ratio is new unit value divided by old. Nearest-rank percentiles (p0.01 is the minimum for these groups).

tier | n | down | same | up | p0.01 | p10 | p50 | p90 | p100
--- | --- | --- | --- | --- | --- | --- | --- | --- | ---
1 | 278 | 33 | 38 | 207 | 0.333333 | 0.875 | 1.5 | 3 | 9.5
2 | 278 | 68 | 23 | 187 | 0.333333 | 0.8 | 1.25 | 2.40909 | 6.53333
3 | 279 | 65 | 10 | 204 | 0.466667 | 0.806452 | 1.25806 | 2.28571 | 10.8485
4 | 278 | 91 | 5 | 182 | 0.269231 | 0.672727 | 1.29091 | 2.69841 | 9.3
5 | 279 | 55 | 1 | 223 | 0.290323 | 0.752 | 1.53226 | 2.89167 | 19.0392
6 | 278 | 46 | 15 | 217 | 0.0493359 | 0.869403 | 1.50549 | 3.31964 | 131.267
7 | 279 | 19 | 59 | 201 | 0.0383858 | 1 | 1.33391 | 2.4037 | 7.84535

## Pricing
Maximum of ceiling(base EV / 0.90) and ceiling(level 100 EV / 0.96). Same tier weights, uniform draws within tiers, 0.0012 tilt per level. RTP expressed as fractions.

case | old | EV | basePrice | price | baseRTP | maxRTP
--- | --- | --- | --- | --- | --- | ---
Common | 8 | 10.0107 | 12 | 12 | 0.834226 | 0.856893
Uncommon | 17 | 22.7622 | 26 | 26 | 0.87547 | 0.897478
Rare | 34 | 46.1585 | 52 | 52 | 0.887664 | 0.903612
Epic | 61 | 87.0501 | 97 | 97 | 0.897424 | 0.915198
Legendary | 125 | 203.675 | 227 | 227 | 0.897249 | 0.925946
Mythical | 825 | 1171.8 | 1302 | 1316 | 0.890423 | 0.959416
Ultimate | 6489 | 7577.24 | 8420 | 8420 | 0.89991 | 0.943195

## First Rebirth
Archived prices replayed exactly and the price check rejected 826 in place of 825. L3 replay uses 10,000 cash. Prior and refresh start empty. Q3, E1 cautious or off, 96 seeds per profile across desktop and touch sell and collect. Nearest-rank pooled p50 of reset time and pre-reset level. Simulated behavior only.

mode | scenario | start | n | hours | level | minLevel | maxLevel
--- | --- | --- | --- | --- | --- | --- | ---
E1 | replay | 10000 | 384 | 9.5579 | 98 | 98 | 98
E1 | prior | 0 | 384 | 9.59435 | 98 | 98 | 98
E1 | refresh | 0 | 384 | 9.64285 | 98 | 98 | 98
off | replay | 10000 | 384 | 7.27937 | 0 | 0 | 0
off | prior | 0 | 384 | 7.32626 | 0 | 0 | 0
off | refresh | 0 | 384 | 7.37242 | 0 | 0 | 0

## Style
192 collectors per mode. Sample inventory at original L4b pooled median first-hit times, round E1 median half up to two significant figures without spacing changes. Both modes use E1 targets. Shares include first keeps and measure reach before reset.

rev9 | seconds | E1raw | offRaw | target | E1_1h | E1_3h | E1_rebirth | off_1h | off_3h | off_rebirth
--- | --- | --- | --- | --- | --- | --- | --- | --- | --- | ---
0 | 0 | 0 | 0 | 0 | 1 | 1 | 1 | 1 | 1 | 1
35 | 43.35 | 27.5 | 27.5 | 28 | 1 | 1 | 1 | 1 | 1 | 1
110 | 72.7333 | 84 | 84 | 84 | 1 | 1 | 1 | 1 | 1 | 1
160 | 87.7 | 130 | 130 | 130 | 1 | 1 | 1 | 1 | 1 | 1
260 | 146.467 | 207.5 | 207.5 | 210 | 1 | 1 | 1 | 1 | 1 | 1
340 | 220.2 | 354 | 354 | 350 | 1 | 1 | 1 | 1 | 1 | 1
510 | 313.314 | 549.5 | 551 | 550 | 1 | 1 | 1 | 1 | 1 | 1
680 | 394.531 | 790 | 815 | 790 | 1 | 1 | 1 | 1 | 1 | 1
860 | 529.2 | 986.5 | 1250 | 990 | 1 | 1 | 1 | 1 | 1 | 1
1100 | 673.138 | 1218 | 1539 | 1200 | 1 | 1 | 1 | 1 | 1 | 1
1300 | 814.64 | 1570 | 1786.5 | 1600 | 1 | 1 | 1 | 1 | 1 | 1
1400 | 931.089 | 1862 | 2114.5 | 1900 | 1 | 1 | 1 | 1 | 1 | 1
1900 | 1149.33 | 2525.5 | 2745.5 | 2500 | 1 | 1 | 1 | 1 | 1 | 1
2400 | 1431.3 | 3305 | 3802.5 | 3300 | 1 | 1 | 1 | 1 | 1 | 1
4400 | 1862.52 | 5284 | 5882 | 5300 | 0.994792 | 1 | 1 | 1 | 1 | 1
6500 | 2323.86 | 7158 | 8069.5 | 7200 | 0.854167 | 1 | 1 | 1 | 1 | 1
9300 | 2940.86 | 11516 | 14881.5 | 12000 | 0.546875 | 1 | 1 | 0.713542 | 1 | 1
11000 | 3346.23 | 14639 | 18539 | 15000 | 0.536458 | 1 | 1 | 0.619792 | 1 | 1
18000 | 4446.22 | 27106.5 | 32028 | 27000 | 0.239583 | 1 | 1 | 0.348958 | 1 | 1
30000 | 5666.85 | 44194 | 52091 | 44000 | 0.114583 | 0.973958 | 1 | 0.1875 | 1 | 1
72000 | 6624.01 | 85662 | 109334 | 86000 | 0.0364583 | 0.692708 | 1 | 0.0364583 | 0.765625 | 1
350000 | 9712.59 | 302832 | 409291 | 300000 | 0.00520833 | 0.5 | 1 | 0.00520833 | 0.510417 | 1

## Single keeps crossing at least three bands
First counts the subset on first keep. Runs affected out of 192.

mode | keeps | events | runsAffected | first | largest
--- | --- | --- | --- | --- | ---
E1 | 374383 | 129 | 102 | 0 | 6
off | 281794 | 120 | 100 | 0 | 8
