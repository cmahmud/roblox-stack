# L6 original prices · detached study

Run in this folder with `python3 -I -B replay.py --fix && python3 -I -B sim.py build`. Replay temporarily writes the L5b outputs here and compares case prices, timing and thresholds byte for byte, rejecting Common 12 instead of 11. Run both commands in order. Optional seeded search with `python3 -I -B sim.py fit strict`. Offline, two jobs maximum. Verify from parent with `grep '  L6 Original prices/' SHA256SUMS.txt | shasum -a 256 -c -`.

## Valuation

L5b newRap is numeric source, retaining its projected-item choices. Equal-weight squared base RTP error against 0.90, scale limited by 0.95998 before rounding. Power search b≈0.9143 missed badly (Legendary ≈26.5%). Four log-log knots at source minimum 150, exp(7.944811837466592), exp(9.313671586176833), maximum 28059680. Anchor value 3955.028739091765 at first interior knot. Continuous power segments with exponents [0.7135936735482907, 2.233716398460137, 0.593826543217497], nearest-even integer, minimum one. Seeded heuristic with lower-segment slope guard, no global optimality claim. All 1853 distinct sources retain strict order over 1,949 items. All 101 luck levels checked. The 85% soft floor was missed. Tier ranges use original membership, so they can overlap.

case | price | baseRTP | maxRTP | tierMin | tierMax
--- | --- | --- | --- | --- | ---
Common | 2500 | 0.776853 | 0.802717 | 487 | 4705
Uncommon | 5000 | 0.930831 | 0.959985 | 1448 | 53826
Rare | 17500 | 0.768704 | 0.792168 | 2394 | 148702
Epic | 50000 | 0.777771 | 0.798953 | 2382 | 210804
Legendary | 125000 | 0.746559 | 0.76385 | 4075 | 460637
Mythical | 250000 | 0.926616 | 0.959961 | 3718 | 1113713
Divine | 1000000 | 0.708675 | 0.736419 | 7932 | 8830436

assetId | name | tier | source | unitValue
--- | --- | --- | --- | ---
253153907 | Beach House Fedora | 6 | 25000 | 136372
4390890198 | Viridian Domino Crown | 7 | 171966 | 428605
382881237 | Tixvalk | 7 | 1505226 | 1554307
21070012 | Dominus Empyreus | 7 | 13577229 | 5738066

## Zero start

384 trials per row, four L5b profiles, pooled nearest-rank medians. Unchanged Q3, 1B eligibility, E1 cautious buying and 0.0012 tilt. Multiply total click including earned Q3 by 1.96 then round nearest-even per tap. Charged samples assume sufficient score. Costs unchanged. The 20 base is the whole-number alternative. Base 25 is outside tolerance.

rank | nextCost | plain | charged
--- | --- | --- | ---
0 | 500 | 20 | 20
1 | 1000 | 29 | 29
2 | 1500 | 39 | 39
5 | 3000 | 69 | 69
10 | 5500 | 118 | 118
20 | 10500 | 216 | 216
25 | 13000 | 265 | 267
50 | 25500 | 510 | 608
100 | 50500 | 1000 | 1695
200 | 100500 | 1980 | 5508
500 | 250500 | 4920 | 30008
1000 | 500500 | 9820 | 114395

m | mode | n | hours | level | minLevel | maxLevel
--- | --- | --- | --- | --- | --- | ---
1.96 | E1 | 384 | 9.07214 | 98 | 98 | 98
1.96 | off | 384 | 7.31649 | 0 | 0 | 0
2 | off | 384 | 7.04727 | 0 | 0 | 0
2.5 | off | 384 | 5.6216 | 0 | 0 | 0

## Style exception

192 collectors per mode. Exact L4b timestamps and rounded E1 medians appear as anchor and unadjusted. Repeated zeros prevent a strictly increasing literal replay. For ties only, advance to the earliest observed E1 keep time with a higher two-significant-figure rounded median. This proposed variant changes measurement times, never inserts arbitrary value gaps. Shares and jumps below use that variant. First includes initial keeps.

anchor | unadjusted | rev9 | seconds | E1raw | offRaw | target | E1_1h | E1_3h | E1_rebirth | off_1h | off_3h | off_rebirth
--- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | ---
0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 1 | 1 | 1 | 1 | 1
43.35 | 0 | 35 | 85.05 | 243.5 | 243.5 | 240 | 1 | 1 | 1 | 1 | 1 | 1
72.7333 | 0 | 110 | 106.725 | 643 | 643 | 640 | 1 | 1 | 1 | 1 | 1 | 1
87.7 | 240 | 160 | 128.4 | 1090 | 1090 | 1100 | 1 | 1 | 1 | 1 | 1 | 1
146.467 | 2800 | 260 | 146.467 | 2780 | 2780 | 2800 | 1 | 1 | 1 | 1 | 1 | 1
220.2 | 8200 | 340 | 220.2 | 8224.5 | 8224.5 | 8200 | 1 | 1 | 1 | 1 | 1 | 1
313.314 | 14000 | 510 | 313.314 | 13521.5 | 13521.5 | 14000 | 1 | 1 | 1 | 1 | 1 | 1
394.531 | 20000 | 680 | 394.531 | 19556.5 | 19556.5 | 20000 | 1 | 1 | 1 | 1 | 1 | 1
529.2 | 28000 | 860 | 529.2 | 27966 | 27966 | 28000 | 1 | 1 | 1 | 1 | 1 | 1
673.138 | 39000 | 1100 | 673.138 | 38644.5 | 38667 | 39000 | 1 | 1 | 1 | 1 | 1 | 1
814.64 | 48000 | 1300 | 814.64 | 48143.5 | 48586.5 | 48000 | 1 | 1 | 1 | 1 | 1 | 1
931.089 | 56000 | 1400 | 931.089 | 55572.5 | 55199 | 56000 | 1 | 1 | 1 | 1 | 1 | 1
1149.33 | 70000 | 1900 | 1149.33 | 70209 | 69225.5 | 70000 | 1 | 1 | 1 | 1 | 1 | 1
1431.3 | 90000 | 2400 | 1431.3 | 89530 | 89288 | 90000 | 1 | 1 | 1 | 1 | 1 | 1
1862.52 | 120000 | 4400 | 1862.52 | 116740 | 116317 | 120000 | 1 | 1 | 1 | 1 | 1 | 1
2323.86 | 150000 | 6500 | 2323.86 | 147291 | 147366 | 150000 | 0.994792 | 1 | 1 | 1 | 1 | 1
2940.86 | 200000 | 9300 | 2940.86 | 195419 | 199612 | 200000 | 0.708333 | 1 | 1 | 0.729167 | 1 | 1
3346.23 | 230000 | 11000 | 3346.23 | 229652 | 236235 | 230000 | 0.609375 | 1 | 1 | 0.604167 | 1 | 1
4446.22 | 330000 | 18000 | 4446.22 | 332296 | 334029 | 330000 | 0.109375 | 1 | 1 | 0.1875 | 1 | 1
5666.85 | 440000 | 30000 | 5666.85 | 436894 | 465620 | 440000 | 0.0104167 | 1 | 1 | 0.015625 | 1 | 1
6624.01 | 540000 | 72000 | 6624.01 | 538758 | 606294 | 540000 | 0 | 0.901042 | 1 | 0 | 0.963542 | 1
9712.59 | 940000 | 350000 | 9712.59 | 941056 | 1.04822e+06 | 940000 | 0 | 0.5 | 1 | 0 | 0.5 | 1

mode | keeps | events | runsAffected | first | largest
--- | --- | --- | --- | --- | ---
E1 | 276703 | 135 | 120 | 106 | 8
off | 223281 | 132 | 118 | 106 | 8
