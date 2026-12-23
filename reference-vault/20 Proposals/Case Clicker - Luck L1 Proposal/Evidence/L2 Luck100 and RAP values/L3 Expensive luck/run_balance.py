#!/usr/bin/env python3
"""Detached Case Clicker economy research. No Roblox, Studio or project writes."""
from bisect import bisect_left
from dataclasses import dataclass, asdict
from itertools import accumulate
from math import ceil
from pathlib import Path
from xml.etree import ElementTree as ET
import argparse, csv, hashlib, json, random, re, statistics

HERE=Path(__file__).resolve().parent
import os
BUILD=Path(os.environ["CC_BALANCE_PLACE"]) if "CC_BALANCE_PLACE" in os.environ else HERE.parents[2]/"Case Clicker - Complete Saved Catalogue/Studio Test Build/Case Clicker - Complete Saved Catalogue - Studio Preserved.rbxlx"
CLIENT=None
CAL=HERE/"Inputs"
NAMES=("Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate")
START=10000
REBIRTH=10**9
MAX=2**53-1
THRESHOLDS={"wool":20,"stone":650,"neon":12000,"top_neon":250000}

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

rows=json.loads((CAL/"candidate-item-economy.json").read_text())
proven=json.loads((CAL/"candidate-seven-case-calibration.json").read_text())
groups=tuple(tuple(r for r in rows if r["tier"]==t) for t in range(1,8))
prices=tuple(c["price"] for c in proven["cases"])
weights=tuple(tuple(c["oneDrawPerItemByRarity"]) for c in proven["cases"])
odds=tuple(tuple(c["rarityWeights"]) for c in proven["cases"])

def prove_sources(build,client):
    assert sha(build)=="7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31"
    s=None
    for _,e in ET.iterparse(build,events=("end",)):
        if e.tag=="Properties":
            name=e.find("./string[@name='Name']")
            src=e.find("./ProtectedString[@name='Source']")
            if name is not None and name.text=="TicketDeckV4" and src is not None:
                assert s is None
                s=src.text
        if e.tag=="Item": e.clear()
    expected="a59b73089be87b42972969d24554ec7ad5b2191a5a16278f57c781580d989e8e"
    assert s is not None and hashlib.sha256(s.encode()).hexdigest()==expected
    for text in ("local STARTING_CASE_BUX=10000","local BILLION = 1000000000",
                 "local openingSeconds,fastestSeconds = 8,3","local reducedEnd = .20",
                 "price=500, step=500, base=10, gain=5",
                 "price=1000, step=1000, base=80, gain=-1, limit=50",
                 "price=10, step=5, base=1, gain=1",
                 'reason=(id=="luck" or id=="slots") and "unavailable"'):
        assert text in s,text
    thresholds=[int(t.replace("_","")) for t in re.findall(r'{min=([0-9_]+),key=',s)]
    assert [thresholds[i] for i in (0,1,6,14,21)]==[0,20,650,12000,250000]
    contents={}
    for _,e in ET.iterparse(build,events=("end",)):
        if e.tag=="Properties":
            name=e.find("./string[@name='Name']")
            src=e.find("./ProtectedString[@name='Source']")
            if name is not None and src is not None and name.text.startswith(("CCOfficialCopyData","CCOfficialCopyCaseConfig")):
                contents[name.text]=src.text
        e.clear() if e.tag=="Item" else None
    linked=contents.pop("CCOfficialCopyCaseConfig")
    assert len(contents)==8
    got={}
    for text in contents.values():
        for aid,kind,tier,unit in re.findall(r'\{\s*"([0-9]+)",[^\n]*?,\s*(\d+),\s*(\d+),\s*(\d+)\s*\}',text):
            assert aid not in got
            got[aid]=(int(kind),int(tier),int(unit))
    assert got=={r["assetId"]:(r["assetType"],r["tier"],r["unitValue"]) for r in rows},len(got)
    cfg=re.findall(r'\{\s*(\d+),\s*\{([0-9, ]+)\},\s*\{([0-9, ]+)\},\s*(\d+)\s*\}',linked)
    parse=lambda text: tuple(map(int,text.split(",")))
    assert len(cfg)==7
    assert [(int(p),parse(o),parse(w),int(n)) for p,o,w,n in cfg]==[
        (c["price"],tuple(c["rarityWeights"]),tuple(c["oneDrawPerItemByRarity"]),c["oneDrawTickets"]) for c in proven["cases"]
    ]
    assert sha(CAL/"candidate-item-economy.csv")=="0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc"
    return dict(buildSha256=sha(build),sourceSha256=expected,tableSha256=sha(CAL/"candidate-item-economy.csv"),
                manifestRows=len(got),caseConfigurations=len(cfg),characterThresholds=thresholds)

pools=[]
for case,ws in enumerate(weights):
    opts=tuple(r for g,w in zip(groups,ws) if w for r in g)
    cumulative=tuple(accumulate(w for g,w in zip(groups,ws) if w for _ in g))
    assert cumulative[-1]==proven["cases"][case]["oneDrawTickets"]
    pools.append((opts,cumulative))

def draw(case,rng,count):
    assert type(count) is int and count>=1
    opts,cumulative=pools[case]
    item=opts[bisect_left(cumulative,rng.randint(1,cumulative[-1]))]
    return item,item["unitValue"]*count

def clip_payout(value,count):
    assert value>0 and count>=1 and value*count<=MAX
    return value*count

def ceil_div(a,b):
    return 0 if a<=0 else (a+b-1)//b

@dataclass(frozen=True)
class Curve:
    key:str
    base:int=10
    increment:int=5
    square_divisor:int=0
    def per_click(self,n):
        return self.base+self.increment*n+(n*n//self.square_divisor if self.square_divisor else 0)
    def price(self,n):
        return 500*(n+1)

CURVES=(Curve("verified"),Curve("hypothetical_double_increment",increment=10),
        Curve("hypothetical_acceleration",square_divisor=100))

def click_optimum(curve):
    # For fixed final rank each purchase as soon as affordable is optimal for click-only pacing.
    wallet=START;taps=0;best=None
    for level in range(10001):
        required=taps+ceil_div(REBIRTH-wallet,curve.per_click(level))
        if best is None or required<best["taps"]:
            best=dict(level=level,taps=required,caseBuxPerClick=curve.per_click(level),upgradeCostTotal=500*level*(level+1)//2)
        if taps>=best["taps"]: # All higher levels already cost more taps before final earning.
            return dict(curve=asdict(curve),**best,hoursAt2=best["taps"]/7200,hoursAt3_5=best["taps"]/12600,
                        hoursAt5=best["taps"]/18000,proofStopLevel=level)
        price=curve.price(level)
        needs=ceil_div(price-wallet,curve.per_click(level))
        taps+=needs;wallet+=needs*curve.per_click(level)-price
    raise AssertionError("increase analytical proof bound")

@dataclass(frozen=True)
class Profile:
    key:str
    rate:float
    batch:int
    reserve:float
    click_cap:int
    keep:str
    reduced:bool=False

PROFILES=(Profile("liquidator",3.5,32,2,1450,"sell_all"),
          Profile("mixed",3.2,26,2.5,650,"keep_one"),
          Profile("collector",2.5,18,4,360,"lock_upper"),
          Profile("mobile",1.8,14,3,220,"keep_one"),
          Profile("mixed_reduced_motion",3.2,26,2.5,650,"keep_one",True))
HOUR=3600
HORIZON=48*HOUR
OVERHEAD=1.8 # Hypothetical per-open UI handling seconds, not a measured or guaranteed interaction.
CLICK_TRANSITION=1.0 # Hypothetical overhead per upgrade, not benchmarked.
MILESTONES=("first_open","first_repeat","wool","stone","neon","top_neon","speed_1","speed_50","first_rebirth")

def run(profile,seed,curve):
    rng=random.Random(seed)
    bank=START
    inventory={}
    held=unlocked=0
    level=speed=0
    taps=opens=0
    time=0.
    stalls=0
    peak_eligible=bank
    milestones={}
    earned=spent_cases=spent_upgrades=quicksell=locked=0
    histogram=[0]*7
    drawn=0
    upper_restained=0
    def milestone(k,at):
        if k not in milestones:milestones[k]=round(at,4)
    def inventory_milestones(at):
        for k,v in THRESHOLDS.items():
            if held>=v: milestone(k,at)
    def collect(case, t):
        nonlocal bank, held, unlocked, opens, spent_cases, quicksell, locked, drawn, upper_restained
        opens+=1;histogram[case]+=1
        if opens==1:milestone("first_open",t)
        if opens==2:milestone("first_repeat",t)
        bank-=prices[case];spent_cases+=prices[case]
        row,total=draw(case,rng,1);drawn+=1
        aid=row["assetId"];rarity=row["tier"]
        old,old_locked=inventory.get(aid,(0,False))
        want_lock=profile.keep=="lock_upper" and rarity>=6
        want_keep=(profile.keep!="sell_all" and not old) or old_locked or want_lock
        if want_keep:
            # Lock state is per distinct-ID stack, so existing locked copies remain locked.
            just_locked=old_locked or want_lock
            inventory[aid]=(old+total,just_locked)
            held+=total
            if just_locked:
                locked+=total
                if not old_locked:locked+=old;unlocked-=old
            else:unlocked+=total
            if rarity>=6:upper_restained+=1
            inventory_milestones(t)
        else:
            bank+=total;quicksell+=total
    def pick_case():
        index=-1
        for i,cost in enumerate(prices):
            if bank>=cost*profile.reserve:index=i
        return index if index>=0 else (0 if bank>=prices[0] else -1)
    while time<HORIZON:
        # Stop and quote immediately rather than spend after first eligibility.
        wealth=bank+unlocked
        peak_eligible=max(peak_eligible,wealth)
        if wealth>=REBIRTH:
            milestone("first_rebirth",time)
            break
        case=pick_case()
        duration=(.20 if profile.reduced else (80-speed)/10)+OVERHEAD
        if case>=0 and time+duration<=HORIZON:
            time+=duration
            collect(case,time)
        elif case<0:
            stalls+=1
        if bank+unlocked>=REBIRTH:continue
        cost=curve.price(level)
        if level<profile.click_cap and bank>=cost+max(75,prices[max(case,0)]*profile.reserve) and time+CLICK_TRANSITION<=HORIZON:
            bank-=cost;spent_upgrades+=cost;level+=1;time+=CLICK_TRANSITION
        scost=1000*(speed+1)
        if not profile.reduced and speed<50 and bank>=scost*5 and time+CLICK_TRANSITION<=HORIZON:
            bank-=scost;spent_upgrades+=scost;speed+=1;time+=CLICK_TRANSITION
            if speed in {1,50}:milestone("speed_"+str(speed),time)
        active=curve.per_click(level)
        can=int((HORIZON-time)*profile.rate+1e-8)
        amount=min(profile.batch,can,ceil_div(REBIRTH-bank-unlocked,active))
        if amount<=0:break
        taps+=amount;bank+=amount*active;earned+=amount*active
        time+=amount/profile.rate
    peak_eligible=max(peak_eligible,bank+unlocked)
    if bank+unlocked>=REBIRTH:milestones.setdefault("first_rebirth",round(time,4))
    assert drawn==opens==sum(histogram)
    assert bank==START+earned+quicksell-spent_cases-spent_upgrades and bank>=0 and held==locked+unlocked
    whole,rem=divmod(bank+unlocked,REBIRTH) if bank+unlocked>=REBIRTH else (0,0)
    return dict(seed=seed,profile=profile.key,curve=curve.key,milestones=milestones,peakEligible=peak_eligible,
                caseMix=histogram,opens=opens,cash=bank,held=held,unlocked=unlocked,locked=locked,time=time,taps=taps,
                stalls=stalls,clickRank=level,speedRank=speed,firstRebirthWhole=whole,firstRebirthRemainder=rem,
                earnedByClick=earned,quicksell=quicksell,spentCases=spent_cases,spentUpgrades=spent_upgrades,
                retainedUpper=upper_restained)

def percentile(values,q):
    values=sorted(x for x in values if x is not None)
    return values[ceil(q*len(values))-1] if values else None

def summary(profile,results):
    out=dict(profile=profile.key,inputs=asdict(profile),seedCount=len(results))
    for m in MILESTONES:
        vals=[r["milestones"].get(m) for r in results]
        out[m]={"reached":sum(x is not None for x in vals),"p10Seconds":percentile(vals,.1),
                "p50Seconds":percentile(vals,.5),"p90Seconds":percentile(vals,.9)}
    for name in ("peakEligible","opens","stalls","cash","held","locked","clickRank","speedRank","earnedByClick","quicksell","spentCases","spentUpgrades"):
        out[name+"Median"]=statistics.median(r[name] for r in results)
    return out

def exact_cosmetics():
    report=[]
    for i,name in enumerate(NAMES):
        opts,cum=pools[i]
        ticket_weights=[cum[0]]+[b-a for a,b in zip(cum,cum[1:])]
        tiers={k:round(100*sum(w for r,w in zip(opts,ticket_weights) if r["unitValue"]>=v)/cum[-1],4)
               for k,v in THRESHOLDS.items()}
        report.append(dict(case=name,conditionalOnKeepingFirstStack=tiers,
                minFirstValue=min(i["unitValue"] for i in opts),maxFirstValue=max(i["unitValue"] for i in opts)))
    return report

def controls():
    class Fixture:
        calls=0
        def randint(self,a,b):
            self.calls+=1
            return b
    rng=Fixture()
    item,total=draw(6,rng,100)
    assert total==item["unitValue"]*100 and rng.calls==1
    assert clip_payout(5350,100)==535000
    wealth=1_000_000_000
    assert divmod(wealth-1,REBIRTH)[0]==0 and divmod(wealth,REBIRTH)==(1,0)
    w1,r1=divmod(1_500_000_000,REBIRTH)
    w2,r2=divmod(1_500_000_000+r1,REBIRTH)
    assert w1+w2==3 and r2==0
    cash=660_000_000;unlocked=340_000_000;locked=900_000_000
    assert divmod(cash+unlocked,REBIRTH)==(1,0) and cash+unlocked+locked==1_900_000_000

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--seeds",type=int,default=80)
    p.add_argument("--seed",type=int,default=246800)
    p.add_argument("--out",type=Path,default=HERE)
    a=p.parse_args()
    controls()
    linked=prove_sources(BUILD,CLIENT)
    report={"verifiedSource":linked,"rules":{"wallet":START,"rebirth":REBIRTH,"studiedSpeed":[8,3],
        "smallerDurationActualReducedMotion":.20,"oneDrawPerStack":True,"untilHours":HORIZON/HOUR,
        "clickAndAnimationTimesAreSequential":True,"inputOverheadAssumedSeconds":OVERHEAD,
        "upgradeInputOverheadAssumedSeconds":CLICK_TRANSITION},
        "analyticClickOnly":[click_optimum(c) for c in CURVES],
        "firstKeptOutcomeCosmetics":exact_cosmetics(),"profiles":[]}
    all_runs=[]
    for profile in PROFILES:
        results=[run(profile,seed,CURVES[0]) for seed in range(a.seed,a.seed+a.seeds)]
        all_runs.extend(results)
        report["profiles"].append(summary(profile,results))
    a.out.mkdir(parents=True,exist_ok=True)
    (a.out/"economy-r1-report.json").write_text(json.dumps(report,indent=2)+"\n")
    (a.out/"economy-r1-individual-trials.jsonl").write_text("".join(json.dumps(r,separators=(",",":"))+"\n" for r in all_runs))
    with (a.out/"economy-r1-milestones.csv").open("w",newline="") as f:
        w=csv.writer(f);w.writerow(("profile","milestone","reached","runs","p10_s","p50_s","p90_s"))
        for r in report["profiles"]:
            for m in MILESTONES:
                q=r[m];w.writerow((r["profile"],m,q["reached"],r["seedCount"],q["p10Seconds"],q["p50Seconds"],q["p90Seconds"]))
    print("confirmed actual table",linked["manifestRows"],"items",linked["caseConfigurations"],"cases")
    print("Click-only",[(r["curve"]["key"],r["taps"],round(r["hoursAt3_5"],2)) for r in report["analyticClickOnly"]])
    print("Trials",len(all_runs),"seed range",a.seed,a.seed+a.seeds-1)
    for r in report["profiles"]:
        print(r["profile"],r["first_rebirth"],"median eligible",r["peakEligibleMedian"],"median open",r["opensMedian"],
              "neon",r["neon"]["reached"],r["neon"]["p50Seconds"],"speed rank",r["speedRankMedian"])

from functools import lru_cache
from fractions import Fraction as F

@lru_cache(None)
def odds(case,f,p,k):
    w=list(map(F,proven['cases'][case]['rarityWeights']))
    lo,hi=[i for i,x in enumerate(w) if x][::len([x for x in w if x])-1]
    if f=='A':
        w=[x*(1+F(p*k,100))**(i-lo) if x else x for i,x in enumerate(w)]
    if f=='B':
        shift=min(w[lo],w[hi]*F(p*k,100))
        w[lo]-=shift
        w[hi]+=shift
    return tuple(x/sum(w) for x in w)

@lru_cache(None)
def cumulative_odds(case,f,p,k):
    return tuple(map(float,accumulate(odds(case,f,p,k))))

def lucky(case,rng,f,p,k,seen):
    if not k:return draw(case,rng,1)
    from bisect import bisect_right
    g=groups[bisect_right(cumulative_odds(case,f,p,k),rng.random())]
    item=rng.choice(g)
    if f=='C':
        while item['assetId'] in seen and rng.randrange(100+p*k)>=100:
            item=rng.choice(g)
    return item,item['unitValue']
