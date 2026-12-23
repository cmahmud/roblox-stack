#!/usr/bin/env python3
"""Holdout comparative hypotheses; no writes except caller-selected output."""
from pathlib import Path
import csv
from run_balance import CURVES,PROFILES,Profile,run,summary

OUT=Path(__file__).resolve().parent
SEEDS=range(347100,347132)
POLICIES=[PROFILES[0],PROFILES[1],PROFILES[2],PROFILES[3],
    Profile("collector_longer_click_reserve",2.5,64,12,1450,"lock_upper")]
series=[]
for c in CURVES:
    for p in POLICIES:
        q=summary(p,[run(p,seed,c) for seed in SEEDS])
        result=q["first_rebirth"]
        series.append((c.key,p.key,result["reached"],q["seedCount"],result["p50Seconds"],
              result["p90Seconds"],q["peakEligibleMedian"],q["lockedMedian"],q["opensMedian"]))
with (OUT/"candidate-holdout-comparison.csv").open("w",newline="") as f:
    w=csv.writer(f)
    w.writerow(("curve","profile","reach","seeds","p50_reached_s","p90_reached_s","median_peak_eligible","median_locked","median_opens"))
    w.writerows(series)
for c,p,n,N,med,p90,wealth,locked,opens in series:
    print(c,p,f"{n}/{N}",None if med is None else round(med/3600,2),int(wealth),int(locked),int(opens))
