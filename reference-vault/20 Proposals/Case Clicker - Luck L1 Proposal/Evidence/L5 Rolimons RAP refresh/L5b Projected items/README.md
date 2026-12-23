# L5b projected items

Run here with `python3 -I -B run.py && python3 -I -B run.py --fix && shasum -a 256 -c SHA256SUMS.txt`. The first pass temporarily writes baseline outputs and checks byte equality for prices and thresholds, rejecting Common 13 instead of 12. The second replaces them with L5b. Both use parent L5 scripts and archived inputs offline with two workers. Snapshot SHA-256 902b902ef5ccb0adcb163ae760c08d7f6921d77691329b9d60253e658f45cda7.

Of 1,949 items, 1,855 retain RAP, 4 projected use positive value and 90 projected use the lower RAP. newRap records the chosen source price. Unit values use nearest-even division by 100 with minimum 1. Old columns and ratios refer to official baseline. Beach House Fedora 253153907 uses 25,000 → 250.

## Prices
Higher of base EV / 0.90 and level 100 EV / 0.96, rounded up. RTP in fractions.

case | old | EV | basePrice | price | baseRTP | maxRTP | L5
--- | --- | --- | --- | --- | --- | --- | ---
Common | 8 | 9.48777 | 11 | 11 | 0.862524 | 0.88503 | 12
Uncommon | 17 | 21.1879 | 24 | 24 | 0.882831 | 0.90441 | 26
Rare | 34 | 41.8215 | 47 | 47 | 0.88982 | 0.905443 | 52
Epic | 61 | 78.8998 | 88 | 88 | 0.896589 | 0.914317 | 97
Legendary | 125 | 181.623 | 202 | 202 | 0.899125 | 0.926876 | 227
Mythical | 825 | 1089.72 | 1211 | 1229 | 0.886669 | 0.959553 | 1316
Ultimate | 6489 | 7541.07 | 8379 | 8379 | 0.899997 | 0.94372 | 8420

## Simulated first Rebirth
Refresh is L5b. Pooled nearest-rank median hours over four profiles with 96 seeds each, desktop and touch, sell and collect. Prior and refresh start empty.

mode | scenario | start | n | hours | level | minLevel | maxLevel
--- | --- | --- | --- | --- | --- | --- | ---
E1 | replay | 10000 | 384 | 9.5579 | 98 | 98 | 98
E1 | prior | 0 | 384 | 9.59435 | 98 | 98 | 98
E1 | refresh | 0 | 384 | 9.63935 | 98 | 98 | 98
off | replay | 10000 | 384 | 7.27937 | 0 | 0 | 0
off | prior | 0 | 384 | 7.32626 | 0 | 0 | 0
off | refresh | 0 | 384 | 7.36146 | 0 | 0 | 0

## Style
192 collectors per mode. E1 median at L4b first-hit times rounded half up to two significant figures without spacing adjustments. Shares include first keeps.

rev9 | seconds | E1raw | offRaw | target | E1_1h | E1_3h | E1_rebirth | off_1h | off_3h | off_rebirth | L5
--- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | ---
0 | 0 | 0 | 0 | 0 | 1 | 1 | 1 | 1 | 1 | 1 | 0
35 | 43.35 | 26.5 | 26.5 | 27 | 1 | 1 | 1 | 1 | 1 | 1 | 28
110 | 72.7333 | 80 | 80 | 80 | 1 | 1 | 1 | 1 | 1 | 1 | 84
160 | 87.7 | 122 | 122 | 120 | 1 | 1 | 1 | 1 | 1 | 1 | 130
260 | 146.467 | 202.5 | 202.5 | 200 | 1 | 1 | 1 | 1 | 1 | 1 | 210
340 | 220.2 | 343 | 343 | 340 | 1 | 1 | 1 | 1 | 1 | 1 | 350
510 | 313.314 | 488 | 512 | 490 | 1 | 1 | 1 | 1 | 1 | 1 | 550
680 | 394.531 | 748.5 | 741 | 750 | 1 | 1 | 1 | 1 | 1 | 1 | 790
860 | 529.2 | 927 | 1121.5 | 930 | 1 | 1 | 1 | 1 | 1 | 1 | 990
1100 | 673.138 | 1142 | 1453 | 1100 | 1 | 1 | 1 | 1 | 1 | 1 | 1200
1300 | 814.64 | 1486 | 1778 | 1500 | 1 | 1 | 1 | 1 | 1 | 1 | 1600
1400 | 931.089 | 1832 | 2101.5 | 1800 | 1 | 1 | 1 | 1 | 1 | 1 | 1900
1900 | 1149.33 | 2374.5 | 2660.5 | 2400 | 1 | 1 | 1 | 1 | 1 | 1 | 2500
2400 | 1431.3 | 3095 | 3917 | 3100 | 1 | 1 | 1 | 1 | 1 | 1 | 3300
4400 | 1862.52 | 4855.5 | 6142.5 | 4900 | 1 | 1 | 1 | 1 | 1 | 1 | 5300
6500 | 2323.86 | 6512 | 9020.5 | 6500 | 0.953125 | 1 | 1 | 1 | 1 | 1 | 7200
9300 | 2940.86 | 10684 | 13774.5 | 11000 | 0.572917 | 1 | 1 | 0.84375 | 1 | 1 | 12000
11000 | 3346.23 | 15805.5 | 17602.5 | 16000 | 0.515625 | 1 | 1 | 0.609375 | 1 | 1 | 15000
18000 | 4446.22 | 24969.5 | 29023.5 | 25000 | 0.223958 | 1 | 1 | 0.348958 | 1 | 1 | 27000
30000 | 5666.85 | 43700 | 52243 | 44000 | 0.0833333 | 0.973958 | 1 | 0.130208 | 1 | 1 | 44000
72000 | 6624.01 | 86153 | 95705 | 86000 | 0.0260417 | 0.651042 | 1 | 0.046875 | 0.71875 | 1 | 86000
350000 | 9712.59 | 338621 | 386036 | 340000 | 0 | 0.5 | 1 | 0 | 0.505208 | 1 | 300000

## Keeps crossing at least three bands
First counts first-keep events.

mode | keeps | events | runsAffected | first | largest
--- | --- | --- | --- | --- | ---
E1 | 374363 | 100 | 84 | 0 | 6
off | 281679 | 111 | 84 | 0 | 7

## Largest absolute unit changes from L5
Ties ordered by asset ID. 90 units changed across distinct records.

item | id | L5 | L5b | delta
--- | --- | --- | --- | ---
Beach House Fedora | 253153907 | 23103 | 250 | -22853
Mr. Hatbot | 18015836 | 3040 | 486 | -2554
Night Vision Goggles | 1279018 | 5225 | 3200 | -2025
Crimson Destiny Turban | 20641998 | 2227 | 600 | -1627
Sparkle Time Wizard | 2226807244 | 1672 | 342 | -1330
Picklace | 33615415 | 1076 | 159 | -917
Visage of Mordo | 16954081 | 1034 | 267 | -767
Caveman Cloak | 707981077 | 645 | 94 | -551
Korblox King | 52492417 | 934 | 440 | -494
Scorpion Pendant | 35685368 | 649 | 173 | -476
Orange Goggles | 19399000 | 599 | 165 | -434
When Animals Attack: Tiger Tussle | 258183582 | 561 | 128 | -433
Crazy Spiked Hood | 105340931 | 465 | 50 | -415
Sophisticated Seagull | 29716461 | 515 | 189 | -326
Skeleton Lord Wizard | 131311508 | 437 | 111 | -326
Fortune Teller | 51243261 | 358 | 33 | -325
Hat-Eating Hat | 172307617 | 405 | 89 | -316
Happy 100K Day | 1213029 | 495 | 201 | -294
Pinky The Cyclops | 25555262 | 364 | 70 | -294
Brighteyes' Summer Vacation Leftovers | 62139501 | 394 | 106 | -288
