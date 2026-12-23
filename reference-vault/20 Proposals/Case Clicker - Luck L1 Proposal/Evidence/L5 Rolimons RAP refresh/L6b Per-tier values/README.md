# L6b detached tier study

Run sequentially here with `python3 -I -B replay.py && python3 -I -B study.py build`. L6 timing and case CSVs replay byte for byte in scratch. Common 2501 fails. Offline, no game changes.

L5b newRap, 1,949 rows. Solve the seven base equations for tier means, then bound each possible improvement by the absolute inverse matrix times the nearest rounded solution's worst error. Enumerate rounding intervals and boundaries inside those bounds and bisect the feasible maximum error, pruning completed equations. Positive scales, nearest even, minimum one. Exact 90% infeasible with integer values. Numerical minimax error 0.0000382698 percentage points (floating point search). All 101 levels checked, highest at 100. Strict inversions across unordered item pairs excluding ties = 91,122.

tier | scale | minimum | maximum
--- | --- | --- | ---
Common | 2.440127916294329 | 366 | 7440
Uncommon | 1.858899723544428 | 1283 | 16875
Rare | 3.858123292881098 | 5386 | 111588
Epic | 5.83396390958389 | 8086 | 303693
Legendary | 7.147191279657353 | 20434 | 1387677
Mythical | 2.7289541798344343 | 7060 | 2343241
Divine | 1.1414833803130682 | 4397 | 32029658

case | price | baseRTP | maxRTP | tierMin | tierMax
--- | --- | --- | --- | --- | ---
Common | 2500 | 0.9 | 0.924908 | 366 | 7440
Uncommon | 5000 | 0.9 | 0.930285 | 1283 | 16875
Rare | 17500 | 0.9 | 0.929104 | 5386 | 111588
Epic | 50000 | 0.9 | 0.925571 | 8086 | 303693
Legendary | 125000 | 0.9 | 0.917248 | 20434 | 1387677
Mythical | 250000 | 0.9 | 0.937447 | 7060 | 2343241
Divine | 1000000 | 0.9 | 0.938328 | 4397 | 32029658

assetId | name | tier | source | unitValue
--- | --- | --- | --- | ---
253153907 | Beach House Fedora | 6 | 25000 | 68224
4390890198 | Viridian Domino Crown | 7 | 171966 | 196296
382881237 | Tixvalk | 7 | 1505226 | 1718190
21070012 | Dominus Empyreus | 7 | 13577229 | 15498181

Zero start, 1B eligibility, unchanged L6 Q3 and E1 cautious policy. Round total per tap after multiplying by 1.93. Base 19, whole multiplier-of-base option 1.90 also gives 19. Charged assumes sufficient score. Pooled nearest-rank median across four profiles.

rank | nextCost | plain | charged
--- | --- | --- | ---
0 | 500 | 19 | 19
1 | 1000 | 29 | 29
2 | 1500 | 39 | 39
5 | 3000 | 68 | 68
10 | 5500 | 116 | 116
20 | 10500 | 212 | 212
25 | 13000 | 261 | 262
50 | 25500 | 502 | 598
100 | 50500 | 984 | 1669
200 | 100500 | 1949 | 5423
500 | 250500 | 4844 | 29548
1000 | 500500 | 9669 | 112644

m | mode | n | hours | level | minLevel | maxLevel
--- | --- | --- | --- | --- | --- | ---
1.93 | E1 | 384 | 9.03457 | 98 | 98 | 98
1.93 | off | 384 | 7.34856 | 0 | 0 | 0
1.9 | off | 384 | 7.48378 | 0 | 0 | 0

192 collectors per mode. L4b timestamps, E1 median rounded to two significant figures. 3 collisions moved to earliest later observed E1 keep with higher rounded median. Reach shares are fractions. Jumps count single keeps crossing at least three bands, including first keeps.

anchor | unadjusted | rev9 | seconds | E1raw | offRaw | target | E1_1h | E1_3h | E1_rebirth | off_1h | off_3h | off_rebirth
--- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | ---
0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 1 | 1 | 1 | 1 | 1
43.35 | 0 | 35 | 85.05 | 183 | 183 | 180 | 1 | 1 | 1 | 1 | 1 | 1
72.7333 | 0 | 110 | 106.725 | 549 | 549 | 550 | 1 | 1 | 1 | 1 | 1 | 1
87.7 | 180 | 160 | 113.911 | 2350 | 2350 | 2400 | 1 | 1 | 1 | 1 | 1 | 1
146.467 | 3400 | 260 | 146.467 | 3380 | 3380 | 3400 | 1 | 1 | 1 | 1 | 1 | 1
220.2 | 9800 | 340 | 220.2 | 9806 | 9806 | 9800 | 1 | 1 | 1 | 1 | 1 | 1
313.314 | 16000 | 510 | 313.314 | 16197.5 | 16197.5 | 16000 | 1 | 1 | 1 | 1 | 1 | 1
394.531 | 23000 | 680 | 394.531 | 23371 | 23371 | 23000 | 1 | 1 | 1 | 1 | 1 | 1
529.2 | 33000 | 860 | 529.2 | 32588 | 32588 | 33000 | 1 | 1 | 1 | 1 | 1 | 1
673.138 | 44000 | 1100 | 673.138 | 43532 | 43532 | 44000 | 1 | 1 | 1 | 1 | 1 | 1
814.64 | 55000 | 1300 | 814.64 | 55395 | 55077.5 | 55000 | 1 | 1 | 1 | 1 | 1 | 1
931.089 | 63000 | 1400 | 931.089 | 63165.5 | 63300.5 | 63000 | 1 | 1 | 1 | 1 | 1 | 1
1149.33 | 80000 | 1900 | 1149.33 | 80498.5 | 77315 | 80000 | 1 | 1 | 1 | 1 | 1 | 1
1431.3 | 100000 | 2400 | 1431.3 | 102332 | 99851 | 100000 | 1 | 1 | 1 | 1 | 1 | 1
1862.52 | 130000 | 4400 | 1862.52 | 132952 | 132432 | 130000 | 1 | 1 | 1 | 1 | 1 | 1
2323.86 | 170000 | 6500 | 2323.86 | 170737 | 170000 | 170000 | 0.989583 | 1 | 1 | 0.989583 | 1 | 1
2940.86 | 220000 | 9300 | 2940.86 | 221280 | 216496 | 220000 | 0.770833 | 1 | 1 | 0.739583 | 1 | 1
3346.23 | 260000 | 11000 | 3346.23 | 263302 | 255320 | 260000 | 0.578125 | 1 | 1 | 0.557292 | 1 | 1
4446.22 | 360000 | 18000 | 4446.22 | 361478 | 355234 | 360000 | 0.104167 | 1 | 1 | 0.140625 | 1 | 1
5666.85 | 460000 | 30000 | 5666.85 | 458313 | 481351 | 460000 | 0 | 1 | 1 | 0.00520833 | 1 | 1
6624.01 | 610000 | 72000 | 6624.01 | 608293 | 597722 | 610000 | 0 | 0.916667 | 1 | 0 | 0.973958 | 1
9712.59 | 1100000 | 350000 | 9712.59 | 1.10705e+06 | 1.14189e+06 | 1100000 | 0 | 0.5 | 1 | 0 | 0.5 | 1

mode | keeps | events | runsAffected | first | largest
--- | --- | --- | --- | --- | ---
E1 | 283239 | 61 | 57 | 50 | 5
off | 225971 | 62 | 58 | 50 | 5
