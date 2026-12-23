#!/usr/bin/env python3
"""Detached economy candidates. Uses only archived exact-ID first-party evidence."""
import argparse
import csv
from collections import Counter
from datetime import datetime
from fractions import Fraction
import hashlib
import json
from math import lcm
from pathlib import Path
import re
from urllib.parse import urlsplit

PRICE=(25,75,150,350,750,1500,3500)
OLD_WEIGHTS=((53,23,11,6,4,2,1),(40,29,14,7,5,3,2),(28,29,21,10,6,4,2),
 (20,20,24,17,9,6,4),(14,16,20,23,12,9,6),(11,13,17,21,16,13,9),(9,11,14,17,19,17,13))
OLD_VALUES=(35,55,80,150,375,750,1250)
ODDS=((90,9,1,0,0,0,0),(25,70,5,0,0,0,0),(0,25,70,5,0,0,0),
 (0,0,25,70,5,0,0),(0,0,0,25,70,5,0),(0,0,0,0,25,70,5),(0,0,0,0,10,27,63))
CENTERS=(16,80,142,350,724,1400,4280)
CASES=("Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate")
RIGID={8,41,42,43,44,45,46,47}
DEFAULT=Path.home()/"ROBLOX"/"Project Knowledge"/"20 Proposals"
COVERAGE=DEFAULT/"Ticket Deck - Live Catalogue L9"/"Evidence"/"Case Clicker - L9 Asset Coverage.csv"
MASTER=DEFAULT/"Ticket Deck - Live Catalogue L6"/"Catalogue Audit"/"Case Clicker - Master Item Catalogue.csv"
FIELDS=("assetId","name","referenceRap","observedUtc","assetType","tier","unitValue","weight",
 "referenceSource","referenceSha256")
def index(path, column):
    out={}
    with path.open(encoding="utf-8-sig",newline="") as f:
        for row in csv.DictReader(f):
            key=row[column]
            assert key not in out, ("duplicate", path, key)
            out[key]=row
    return out
def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()
def eligible(coverage, master):
    matches=[]
    for key,c in coverage.items():
        m=master[key]
        if not(c["creator_id"]=="1" and c["metadata_verified"]=="yes"
               and c["thumbnail_available"]=="yes" and c["preview_3d_path"]=="rigid_accessory"
               and c["preview_3d_supported_in_code"]=="yes" and not c["hold_or_failure_reason"]
               and m["snapshot_rap_status"]=="verified_positive"):
            continue
        # Existing policy stays unchanged. Verify identity/quote; do not infer clearance.
        aid=c["roblox_asset_id"]
        kind=int(c["asset_type_id"])
        assert re.fullmatch(r"[1-9][0-9]*",aid) and int(aid)<2**53 and kind in RIGID
        assert key=="RBX-"+aid and aid==m["roblox_asset_id"] and kind==int(m["asset_type_id"])
        assert c["item_name"]==m["item_name"] and c["item_name"] and all(ord(ch)>=32 for ch in c["item_name"])
        assert m["creator_id"]=="1" and m["creator_type"]=="User" and m["official_roblox_origin"]=="yes"
        assert m["row_type"]=="verified_official" and c["reward_eligibility"]=="not eligible"
        rap=int(m["snapshot_rap_robux"])
        assert rap>0
        at=m["snapshot_retrieved_utc"]
        stamp=datetime.fromisoformat(at.replace("Z","+00:00"))
        assert stamp.utcoffset() is not None and stamp.utcoffset().total_seconds()==0
        uri=m["snapshot_source_url"]
        u=urlsplit(uri)
        assert u.scheme=="https" and u.netloc=="economy.roblox.com" and u.path==f"/v1/assets/{aid}/resale-data"
        digest=m["snapshot_response_sha256"]
        assert re.fullmatch("[a-f0-9]{64}",digest)
        matches.append(dict(assetId=aid,name=c["item_name"],referenceRap=rap,observedUtc=at,
            assetType=kind,referenceSource=uri,referenceSha256=digest))
    assert len(matches)==1949 and len({r["assetId"] for r in matches})==len(matches)
    return sorted(matches,key=lambda r:(r["referenceRap"],int(r["assetId"])))
def rank_assets(rows):
    result=[]
    for t,center in enumerate(CENTERS,1):
        bounds=((t-1)*len(rows)//7,t*len(rows)//7)
        group=rows[bounds[0]:bounds[1]]
        n=len(group)-1
        # Independent, bounded Case-Bux schedule; rank uses archived RAP, no currency conversion.
        for i,r in enumerate(group):
            local_value=(center*(3*n+2*i)+2*n)//(4*n) # rounded 75% to 125% of case-band center
            result.append(dict(r,tier=t,unitValue=local_value,weight=1))
    assert all(a["unitValue"]<=b["unitValue"] for a,b in zip(result,result[1:]))
    return result
def stats(rows):
    groups=[[r for r in rows if r["tier"]==t] for t in range(1,8)]
    counts=list(map(len,groups))
    means=[Fraction(sum(r["unitValue"] for r in g),len(g)) for g in groups]
    unit_lcm=lcm(*counts)
    assert unit_lcm*100<=2**31-1
    values=[]
    cumulative=[100 for _ in range(7)]
    for i,raw in enumerate(ODDS):
        assert sum(raw)==100 and sum(p>0 for p in raw)==3
        cdf=[sum(raw[:j]) for j in range(1,8)]
        assert all(a<=b for a,b in zip(cdf,cumulative));cumulative=cdf
        exact=Fraction(sum(p*v for p,v in zip(raw,means)),100)
        old_ev=Fraction(sum(p*v for p,v in zip(OLD_WEIGHTS[i],OLD_VALUES)),100)
        low=sum(Fraction(p*sum(r["unitValue"]<PRICE[i] for r in group),100*len(group))
                for p,group in zip(raw,groups))
        high=sum(Fraction(p*sum(r["unitValue"]>PRICE[i] for r in group),100*len(group))
                for p,group in zip(raw,groups))
        assert 0<low<1 and 0<high<1 and exact<PRICE[i]
        wt=[p*unit_lcm//n for p,n in zip(raw,counts)]
        assert sum(w*n for w,n in zip(wt,counts))==100*unit_lcm
        values.append(dict(case=CASES[i],caseId=i+1,price=PRICE[i],rarityWeights=raw,oneDrawPerItemByRarity=wt,
            oneDrawTickets=100*unit_lcm,currentStockExpectedPayout=float(old_ev),
            proposedMeanPayout=float(exact),proposedMeanExact=str(exact),
            proposedRtpPercent=100*float(exact/PRICE[i]),lossPercent=100*float(low),
            profitPercent=100*float(high),
            candidateCount=sum(n for w,n in zip(wt,counts) if w>0)))
    return values,counts,means
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--coverage",type=Path,default=COVERAGE)
    p.add_argument("--master",type=Path,default=MASTER)
    p.add_argument("--out",type=Path,required=True)
    a=p.parse_args()
    coverage=index(a.coverage,"catalogue_key");master=index(a.master,"catalogue_key")
    assert set(coverage)==set(master)
    rows=rank_assets(eligible(coverage,master))
    case_defs,counts,means=stats(rows)
    preview_per_tier=[min((r for r in rows if r["tier"]==t),key=lambda r:(abs(r["unitValue"]-CENTERS[t-1]),int(r["assetId"]))) for t in range(1,8)]
    combined={"scope":"Detached provisional session-only balance proposal; not runtime authorization or a real Roblox item grant.",
        "provisionalStartingCaseBux":10000,"startingTix":0,"openingSeconds":8,
        "rebirthEligibleWealth":1000000000,"rebirthConversion":"1 Tix per 1B; retained remainder",
        "multiOpen":"one weighted asset selection; all copies of that asset; quote price × quantity; cap is current Tix multi-open level",
        "coverageSha256":sha(a.coverage),"masterSha256":sha(a.master),"count":len(rows),
        "perRarityCount":counts,"perRarityMeanValues":[float(v) for v in means],
        "assetTypes":dict(Counter(r["assetType"] for r in rows)),
        "highestConfiguredCaseBuxValue":max(r["unitValue"] for r in rows),
        "referencePolicy":"Positive dated Roblox R$ observations only. Observed date is retrieval UTC, not effective date. Internal unitValue is not Roblox RAP.",
        "selectionPolicy":"Stable sorted (snapshot RAP Robux, numeric asset ID), equal-count quantiles. No no-price inference, no authored approval, no same Robux-to-Case-Bux rate.",
        "cases":case_defs}
    a.out.mkdir(parents=True,exist_ok=True)
    with (a.out/"candidate-item-economy.csv").open("w",encoding="utf-8",newline="") as f:
        w=csv.DictWriter(f,fieldnames=FIELDS);w.writeheader();w.writerows(rows)
    (a.out/"candidate-item-economy.json").write_text(json.dumps(rows,ensure_ascii=False,separators=(",",":"))+"\n",encoding="utf-8")
    (a.out/"candidate-seven-case-calibration.json").write_text(json.dumps(combined,ensure_ascii=False,indent=2)+"\n")
    (a.out/"sample-per-rarity.json").write_text(json.dumps(preview_per_tier,ensure_ascii=False,indent=2)+"\n")
    print("candidate assets",len(rows),"tier counts",counts,"withdrawn from live rights decisions")
    for item in case_defs:
        print(item["case"],item["price"],round(item["proposedMeanPayout"],2),round(item["proposedRtpPercent"],2),round(item["lossPercent"],2),item["oneDrawTickets"])
if __name__=="__main__":
    main()
