# Case Luck L1 • detached Q3 research

Run from this folder with the specified baseline copy (SHA-256 7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31). Inputs links to W4's calibration. run_w4.py points back to archived R2 for read-only comparisons.

```bash
export CC_BALANCE_PLACE=/private/tmp/luck_l1/place.rbxlx
python3 -I -B run_w4.py --repro
python3 -I -B study.py --fail  # expected exit 1
python3 -I -B study.py | tee run.log
python3 -I -B summarize.py
```

W4 holdout graded_earned_d18 matched 240/240 (initial 2.854 s). Q3 graded_earned_d18_q3 matched all original trial fields across 192 main trials at zero luck against both direct draws and archived 905000–905047. The intentional wrong zero-level odds assertion failed separately (control.log). Three workers took 24.60 s including Q3 checks, grid and 18,432 trials. Both seed blocks start at 905000 and 906000 with 48 seeds each. Synthetic W4 assumptions include 10,000 starting cash, default batches and zero-based case ceiling 6.

|Variant (suffix in percent)|Last ≤96%|First >100%|
|---|---|---|
|A1|12|27|
|A2|6|14|
|A3|4|9|
|B5|1|4|
|B10|0|2|
|C10 and C25|50 tested|None through 50|

A tilts by rarity distance from lowest. B transfers at most the available lowest mass to highest. C uses rejection sampling within rarity. Exact rational grid calculations precede decimal serialization. RTP and r1–r7 are percentages. C half_expected averages uniformly random discovered subsets of floor(n/2) per tier, so symmetry preserves fresh expected RTP. Half_min and half_max bound specific compositions. The cap applies to expectations, not every discovery state. Capped runs buy one level after speed when cash covers five times 1,250 × next level and stopping is false. Level and spending are pre-reset. Discovery is trial-local. No second cycle modeled.

Pooled nearest-rank median confirmed rebirth hours (relative time change, median qualification change). W4 shortcut comparisons use quote times within each block and fail below 99% of matched collector p50. Summary includes p10/p90, medians, pooled open shares and relative changes (blank for zero denominators). Same seeds diverge after altered draws. Small differences are descriptive only.

|Variant|Failures /40|Desk sell|Desk collect|Touch sell|Touch collect|
|---|---|---|---|---|---|
| base0 | 0 | 7.1546 (+0.000%, +0.00%) | 7.3108 (+0.000%, +0.00%) | 10.5898 (+0.000%, +0.00%) | 10.8289 (+0.000%, +0.00%) |
| A1 | 0 | 7.1910 (+0.509%, +0.12%) | 7.3539 (+0.590%, +0.15%) | 10.6607 (+0.669%, +0.14%) | 10.8761 (+0.436%, +0.00%) |
| A2 | 0 | 7.1733 (+0.261%, +0.12%) | 7.3243 (+0.184%, +0.15%) | 10.6306 (+0.385%, +0.14%) | 10.8574 (+0.263%, +0.00%) |
| A3 | 0 | 7.1667 (+0.169%, +0.12%) | 7.3177 (+0.094%, +0.15%) | 10.6094 (+0.185%, +0.14%) | 10.8413 (+0.115%, +0.00%) |
| B5 | 0 | 7.1587 (+0.057%, +0.15%) | 7.3117 (+0.012%, +0.15%) | 10.5973 (+0.070%, +0.14%) | 10.8298 (+0.008%, +0.00%) |
| B10 | 0 | 7.1546 (+0.000%, +0.00%) | 7.3108 (+0.000%, +0.00%) | 10.5898 (+0.000%, +0.00%) | 10.8289 (+0.000%, +0.00%) |
| C10 | 0 | 7.2198 (+0.911%, +0.05%) | 7.3778 (+0.917%, +0.15%) | 10.6938 (+0.982%, +0.14%) | 10.9115 (+0.763%, +0.00%) |
| C25 | 0 | 7.2151 (+0.845%, +0.00%) | 7.3796 (+0.942%, +0.15%) | 10.6906 (+0.952%, +0.00%) | 10.9125 (+0.772%, +0.00%) |
