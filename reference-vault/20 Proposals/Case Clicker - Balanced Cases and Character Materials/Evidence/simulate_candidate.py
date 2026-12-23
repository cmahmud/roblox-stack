#!/usr/bin/env python3
"""Seeded local hypothetical Case-Bux study; no Roblox access or game writes."""
import csv
import json
from bisect import bisect_left
from collections import Counter
from itertools import accumulate
from math import ceil
from pathlib import Path
import random
import statistics

ROOT=Path(__file__).parent
R=json.loads((ROOT/"candidate-item-economy.json").read_text())
M=json.loads((ROOT/"candidate-seven-case-calibration.json").read_text())
GROUPS=[[i for i in R if i["tier"]==t] for t in range(1,8)]
START=M["provisionalStartingCaseBux"]
TARGET=M["rebirthEligibleWealth"]
SECONDS=M["openingSeconds"]
SEEDS=range(82001,82513)
MAX_OPENS=200
PUSH=10

def percentile(values, p):
    ordered=sorted(values)
    return ordered[ceil(len(ordered)*p)-1] if ordered else None

def pool(case):
    if len(case["oneDrawPerItemByRarity"])!=len(GROUPS):
        raise ValueError("missing rarity")
    rows=[row for g,w in zip(GROUPS,case["oneDrawPerItemByRarity"]) if w for row in g]
    tickets=list(accumulate(w for g,w in zip(GROUPS,case["oneDrawPerItemByRarity"]) if w for _ in g))
    assert tickets[-1]==case["oneDrawTickets"] and len(tickets)==len(rows)
    return rows,tickets

def trial(case,seed,keep_trophies):
    rows,tickets=pool(case)
    price=case["price"];cash=START;inventory=0
    rng=random.Random(seed)
    slots=0
    for opens in range(MAX_OPENS):
        if cash<price:
            return opens,True,cash,inventory,slots
        old=cash
        cash-=price
        # One call for the selected quantity. Stacks at level 1 are exactly one.
        one=rng.randint(1,tickets[-1])
        row=rows[bisect_left(tickets,one)]
        if keep_trophies and row["tier"]>=6:
            inventory+=row["unitValue"];slots+=1
            assert cash==old-price
        else:
            cash+=row["unitValue"]
            assert cash==old-price+row["unitValue"]
    return MAX_OPENS,cash<price,cash,inventory,slots

def summarize(case,keep_trophies):
    runs=[trial(case,seed,keep_trophies) for seed in SEEDS]
    censored=sum(not r[1] for r in runs)
    count=[r[0] for r in runs]
    stall=sum(r[1] for r in runs)
    return dict(case=case["case"],strategy="retain tier 6–7 as locked trophies" if keep_trophies else "sell every stack",
        starts=len(runs),limitOpens=MAX_OPENS,stallsByLimit=stall,censored=censored,
        p10OpensBeforeStopOrCap=percentile(count,.10),medianOpensBeforeStopOrCap=statistics.median(count),
        p90OpensBeforeStopOrCap=percentile(count,.90),
        medianSecondsBeforeStopOrCap=SECONDS*statistics.median(count),
        medianCashAtStop=statistics.median(r[2] for r in runs),
        medianLockedValueAtStop=statistics.median(r[3] for r in runs))

def slices():
    out=[]
    for case in M["cases"]:
        rows,_=pool(case)
        price=case["price"]
        optimistic=max(row["unitValue"] for row in rows)-price
        assert optimistic>0
        required=ceil((TARGET-START)/optimistic)
        out.append(dict(case=case["case"],bestNetPerAction=optimistic,optimisticOpens=required,
                   continuousDays=required*SECONDS/86400))
    return out

if __name__=="__main__":
    studies=[summarize(case,keep) for case in M["cases"] for keep in (False,True)]
    with (ROOT/"fixed-case-seeded-stalls.csv").open("w",encoding="utf-8",newline="") as f:
        w=csv.DictWriter(f,fieldnames=list(studies[0]));w.writeheader();w.writerows(studies)
    best=min(slices(),key=lambda s:s["optimisticOpens"])
    report={"status":"Synthetic what-if; independent seeded hypothetical play, not users, telemetry or odds recovered from footage.",
        "strategy":"Choose one case tier; no clicks after spawn, no boosts, rebirth, upgrades, or purchases; either sell all immediately, or lock rarity 6/7 and never spend it.",
        "simulations":len(studies)*len(SEEDS),"seeds":[SEEDS.start,SEEDS.stop-1],
        "caseStats":studies,"openingOnlyBestPossibleFirstRebirth":best,"openingOnlyBoundsAllTiers":slices()}
    (ROOT/"seeded-calibration-report.json").write_text(json.dumps(report,indent=2,ensure_ascii=False)+"\n")
    print("runs",report["simulations"],"seed range",report["seeds"],"ideal opening-only bound",best)
    for row in studies:
        print(row["case"],row["strategy"],row["stallsByLimit"],row["medianOpensBeforeStopOrCap"],row["medianCashAtStop"])
