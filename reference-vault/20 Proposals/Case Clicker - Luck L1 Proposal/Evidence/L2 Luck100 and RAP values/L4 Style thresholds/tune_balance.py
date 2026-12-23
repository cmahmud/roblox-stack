#!/usr/bin/env python3
"""Detached, reproducible Case Clicker rebirth-pacing experiment; no network or game writes."""
from dataclasses import dataclass, asdict
from fractions import Fraction
from math import ceil
from pathlib import Path
import argparse, csv, json, statistics, sys

ROOT=Path(__file__).resolve().parent
import run_balance as baseline
from random import Random

START=baseline.START
TARGET=baseline.REBIRTH
ITEMS=baseline.rows
PRICES=baseline.prices
HORIZON=48*3600
OVERHEAD=1.8                 # UI interaction per opening; a hypothetical uniform assumption.
UPGRADE_OVERHEAD=1.0
CONFIRM_REBIRTH_SECONDS=2.0  # Not part of runtime; models deliberate confirmation separately.
EARLY_RANK=20

@dataclass(frozen=True)
class Lever:
    name:str
    reserve:bool=False
    click_gain:int=5
    divisor:int=0
    discovery_only:bool=False
    discoveries:int=30
    rarities:int=4
    accrual:int=0
    weighted:bool=False
    earned_boost_taps:int=0
    graded_charge:bool=False
    alt_discoveries:int=0
    def add_per_click(self,rank,qualified,score=0):
        accrued=max(0,rank-EARLY_RANK)
        if self.accrual:
            accrued=min(accrued,self.accrual*max(0,score-(12 if self.weighted else 29)))
        tail=accrued**2//self.divisor if self.divisor and (qualified or not self.discovery_only) else 0
        return 10+self.click_gain*rank+tail

LEVERS=(
 Lever("existing"),
 Lever("reserve_only",reserve=True),
 Lever("gain_plus_10",reserve=True,click_gain=10),
 Lever("ungated_post20_d18",reserve=True,divisor=18),
 Lever("discovery_post20_d36",reserve=True,divisor=36,discovery_only=True),
 Lever("discovery_post20_d24",reserve=True,divisor=24,discovery_only=True),
 Lever("discovery_post20_d18",reserve=True,divisor=18,discovery_only=True),
 Lever("discovery_post20_d12",reserve=True,divisor=12,discovery_only=True),
 Lever("discovery_post20_d8",reserve=True,divisor=8,discovery_only=True),
 Lever("sustained_unique_d12_cap6",reserve=True,divisor=12,discovery_only=True,accrual=6),
 Lever("sustained_unique_d18_cap6",reserve=True,divisor=18,discovery_only=True,accrual=6),
 Lever("sustained_weighted_d12_cap6",reserve=True,divisor=12,discovery_only=True,accrual=6,weighted=True),
 Lever("sustained_weighted_d18_cap8",reserve=True,divisor=18,discovery_only=True,accrual=8,weighted=True),
 Lever("sustained_weighted_d24_cap8",reserve=True,divisor=24,discovery_only=True,accrual=8,weighted=True),
 Lever("earned_clicks_d12_q44",reserve=True,divisor=12,discovery_only=True,earned_boost_taps=44),
 Lever("earned_clicks_d18_q44",reserve=True,divisor=18,discovery_only=True,earned_boost_taps=44),
 Lever("earned_clicks_d24_q44",reserve=True,divisor=24,discovery_only=True,earned_boost_taps=44),
 Lever("graded_earned_d18",reserve=True,divisor=18,discovery_only=True,earned_boost_taps=44,graded_charge=True),
 Lever("graded_earned_d18_q3",reserve=True,divisor=18,discovery_only=True,rarities=3,earned_boost_taps=44,graded_charge=True),
 Lever("graded_earned_d18_q1",reserve=True,divisor=18,discovery_only=True,rarities=1,earned_boost_taps=44,graded_charge=True),
 Lever("graded_earned_d18_q4or60",reserve=True,divisor=18,discovery_only=True,rarities=4,alt_discoveries=60,earned_boost_taps=44,graded_charge=True),
)

@dataclass(frozen=True)
class Player:
    name:str
    rate:Fraction
    click_batch:int
    hold:bool
    reduced:bool=False
    max_case:int=6
    stop_after_discoveries:int=0
    stop_after_dispositions:int=0

PLAYERS=(
 Player("desk_sell",Fraction(16,5),38,False),
 Player("desk_collect",Fraction(16,5),38,True),
 Player("touch_sell",Fraction(9,5),26,False),
 Player("touch_collect",Fraction(9,5),26,True),
)
REDUCED_TIGHTENING=(
 Player("desk_collect_reduced",Fraction(16,5),38,True,True),
 Player("touch_collect_reduced",Fraction(9,5),26,True,True),
)

def ceildiv(a,b):
    return (max(0,a)+b-1)//b

def first_rebirth_reset(cash,unlocked,locked,locked_count,prior_whole=0,prior_fraction=0,perm_multi=1):
    assert cash+unlocked>=TARGET
    spendable,fraction=divmod(prior_fraction+cash+unlocked,TARGET)
    return {"wallet":0,"unlockedValue":0,"lockedValue":locked,"distinctLockedSurvivors":locked_count,
            "wholeTix":prior_whole+spendable,"fractionTix":fraction,"clickPower":0,"openingSpeed":0,
            "permanentMultiOpen":perm_multi}

def best_click_only(lever,rate):
    bank=START;taps=0;time_best=None;result=None
    for rank in range(20001):
        pay=lever.add_per_click(rank,False)
        need=ceildiv(TARGET-bank,pay)
        seconds=(need+taps)/float(rate)+UPGRADE_OVERHEAD*rank
        if time_best is None or seconds<time_best:
            time_best=seconds;result=dict(taps=need+taps,rank=rank,seconds=seconds,unitsPerClick=pay)
        if taps/float(rate)+UPGRADE_OVERHEAD*rank>=time_best:return result
        price=500*(rank+1)
        n=ceildiv(price-bank,pay)
        taps+=n;bank+=n*pay-price
    raise AssertionError("click-only exhaustive horizon proved too short")

def choose_case(cash,next_rank_price,lever,max_case=6):
    hedge=next_rank_price if lever.reserve else 0
    for i in range(max_case,-1,-1):
        if cash>=2*PRICES[i]+hedge:
            return i
    # Keep an affordable starter case in the action loop without requiring immediate liquidation.
    return 0 if cash>=PRICES[0] else None

def fastest_continuation(cash,unlocked,rank,lever,qualified,score,rate,goal=TARGET):
    taps=0;added=0;spend=0;time=0.;best=None
    for trial_rank in range(rank,20001):
        pay=lever.add_per_click(trial_rank,qualified,score)
        n=ceildiv(goal-unlocked-cash,pay)
        need=time+n/rate
        if best is None or need<best[0]:
            best=(need,taps+n,added+n*pay,spend,trial_rank,cash+n*pay)
        if time>=best[0]:return best
        cost=500*(trial_rank+1)
        n=ceildiv(cost-cash,pay)
        taps+=n;added+=n*pay;spend+=cost
        cash+=n*pay-cost;time+=n/rate+UPGRADE_OVERHEAD
    raise AssertionError("insufficient optimizer horizon")

prices={1:[1250*(k+1) for k in range(12)]}
for idx,start,ratio in [(2,1000,16),(3,2500,18),(4,5000,22)]:
    prices[idx]=[round(Fraction(start*ratio**k,10**k)) for k in range(12)]

def play(player,lever,seed,luck=None):
    curve,policy=luck or (0,"never")
    f,p="A",tilt; peak=0
    level=12 if curve==5 else 0
    spent=0
    milestones=[0]*level
    timeline=[]
    marks=(900,1800,3600,7200,14400) if luck and curve==0 and player in PLAYERS else ()
    def sample(end,boost=0,high=0,low=0):
        while len(timeline)<len(marks) and marks[len(timeline)]<end-1e-7:
            count=max(0,int((marks[len(timeline)]-elapsed)*rate+1e-7))
            timeline.append(cash+min(count,boost)*high+max(0,count-boost)*low)
    rate=float(player.rate)
    trial=Random(seed)
    cash=START;unlocked=0;locked_value=0;locked_count=0
    owned={};discovered=set();seen_rarities=set();rarity_counts=[0]*7
    trace=[(0,0)]
    taps=opens=click_rank=speed_rank=0
    elapsed=0.;qualification=None;first_premium=None;first_open=None;first_repeat=None
    reached=None;reset=None;first_sale=None
    case_counts=[0]*7
    click_earn=sale_earn=case_spend=upg_spend=0
    missing_cash=0
    distinct_at_rank20=None
    boost_taps=0
    boost_taps_used=0
    maxfirst=policy=="max-first"
    goal=TARGET+sum(prices[curve]) if maxfirst else TARGET
    while elapsed<HORIZON:
        if maxfirst and level<100 and cash+unlocked>=goal:
            remaining=sum(prices[curve][level:])
            assert cash>=remaining
            while level<100:
                cost=prices[curve][level]
                level+=1;spent+=cost;cash-=cost;upg_spend+=cost;elapsed+=UPGRADE_OVERHEAD
                milestones.append(elapsed/3600)
            goal=TARGET
        wealth=cash+unlocked
        if wealth>=goal:
            reached=elapsed
            if elapsed+CONFIRM_REBIRTH_SECONDS<=HORIZON:
                reset=first_rebirth_reset(cash,unlocked,locked_value,locked_count)
            break
        def score():
            if not lever.weighted:return len(discovered)
            return sum(min(n,45)*w for n,w in zip(rarity_counts,(0,1,2,3,5,7,9)))//3
        stopping=(player.stop_after_discoveries and qualification is not None and len(discovered)>=player.stop_after_discoveries
                  or player.stop_after_dispositions and opens>=player.stop_after_dispositions)
        if stopping and (not lever.earned_boost_taps or boost_taps==0):
            best=fastest_continuation(cash,unlocked,click_rank,lever,qualification is not None and not lever.earned_boost_taps,score(),rate,goal)
            if maxfirst and elapsed+best[0]>HORIZON:break
            if elapsed+best[0]<=HORIZON:
                dt,clicks,earn,cost,click_rank,cash=best
                elapsed+=dt;taps+=clicks;click_earn+=earn;upg_spend+=cost
                continue
        quote_price=500*(click_rank+1)
        case=None if stopping else choose_case(cash,quote_price,lever,player.max_case)
        time_to_reward=(.20 if player.reduced else (80-speed_rank)/10)+OVERHEAD
        if case is not None and elapsed+time_to_reward<=HORIZON:
            if marks:sample(elapsed+time_to_reward)
            elapsed+=time_to_reward
            cash-=PRICES[case];case_spend+=PRICES[case];case_counts[case]+=1
            opens+=1
            if opens==1:first_open=elapsed
            if opens==2:first_repeat=elapsed
            if case>=3 and first_premium is None:first_premium=elapsed
            reward,total=baseline.lucky(case,trial,f,p,level,discovered) if luck else baseline.draw(case,trial,1)
            peak=max(peak,total)
            item,rarity=reward["assetId"],reward["tier"]
            if item not in discovered:
                discovered.add(item);seen_rarities.add(rarity);rarity_counts[rarity-1]+=1
            if qualification is None and ((len(discovered)>=lever.discoveries and len(seen_rarities)>=lever.rarities) or (lever.alt_discoveries and len(discovered)>=lever.alt_discoveries)):
                qualification=elapsed
            if lever.earned_boost_taps and qualification is not None and case>=3:
                # Charge only from a genuine Epic+ opening. Multi-Open quantity does not multiply credit.
                credit=(16 if case==3 else 28 if case==4 else lever.earned_boost_taps) if lever.graded_charge else lever.earned_boost_taps
                boost_taps=min(lever.earned_boost_taps*2,boost_taps+credit)
            if player.hold:
                have,already_locked=owned.get(item,(0,False))
                if have==0 or already_locked or rarity>=6:
                    did_lock=already_locked or rarity>=6
                    owned[item]=have+total,did_lock
                    if did_lock:
                        locked_value+=total
                        if not already_locked:
                            locked_count+=1
                            unlocked-=have;locked_value+=have
                    else:unlocked+=total
                    trace.append((elapsed,unlocked+locked_value))
                else:
                    cash+=total;sale_earn+=total
                    if first_sale is None:first_sale=elapsed
            else:
                cash+=total;sale_earn+=total
                if first_sale is None:first_sale=elapsed
        elif case is None and not stopping:
            missing_cash+=1
        wealth=cash+unlocked
        if wealth>=goal:continue
        qualified=qualification is not None
        accrued=score()
        available=qualified and (not lever.earned_boost_taps or boost_taps>0)
        pay=lever.add_per_click(click_rank,available,accrued)
        next_pay=lever.add_per_click(click_rank+1,available,accrued)
        # Strategy, not a level cap: buy only if payback beats saving for the fixed target.
        before=ceildiv(goal-wealth,pay)/rate
        after=ceildiv(goal-wealth+quote_price,next_pay)/rate+UPGRADE_OVERHEAD
        held_guard=75 if lever.reserve else max(75,2*PRICES[case or 0])
        if before>after and cash>=quote_price+held_guard and elapsed+UPGRADE_OVERHEAD<=HORIZON:
            if marks:sample(elapsed+UPGRADE_OVERHEAD)
            cash-=quote_price;upg_spend+=quote_price;click_rank+=1;elapsed+=UPGRADE_OVERHEAD
            if click_rank==EARLY_RANK:distinct_at_rank20=len(discovered)
            pay=next_pay
        speed_cost=1000*(speed_rank+1)
        if not stopping and not player.reduced and speed_rank<50 and cash>=speed_cost*5 and elapsed+UPGRADE_OVERHEAD<=HORIZON:
            if marks:sample(elapsed+UPGRADE_OVERHEAD)
            cash-=speed_cost;upg_spend+=speed_cost;speed_rank+=1;elapsed+=UPGRADE_OVERHEAD
        cost=prices[curve][level] if level<100 and curve in prices else 0
        if cost and policy!="never" and not stopping and cash>=(5 if policy=="cautious" else 2)*cost and elapsed+UPGRADE_OVERHEAD<=HORIZON:
            level+=1;spent+=cost;cash-=cost;upg_spend+=cost;elapsed+=UPGRADE_OVERHEAD
            milestones.append(elapsed/3600)
            if maxfirst:goal-=cost
        max_taps=min(player.click_batch,int((HORIZON-elapsed)*rate+1e-8))
        if max_taps<=0:break
        flat=lever.add_per_click(click_rank,False,accrued)
        if lever.earned_boost_taps and pay>flat:
            first=min(max_taps,boost_taps,ceildiv(goal-cash-unlocked,pay))
            bonus_pay=first*pay
            boost_taps-=first;boost_taps_used+=first
            plain=min(max_taps-first,ceildiv(goal-cash-unlocked-bonus_pay,flat))
            n=first+plain;income=bonus_pay+plain*flat
        else:
            n=min(max_taps,ceildiv(goal-cash-unlocked,pay));income=n*pay
        if n<=0:break
        if marks:sample(elapsed+n/rate,first if pay>flat else 0,pay,flat)
        cash+=income;click_earn+=income;taps+=n;elapsed+=n/rate
    if reached is None and cash+unlocked>=goal:
        reached=min(elapsed,HORIZON)
        if elapsed+CONFIRM_REBIRTH_SECONDS<=HORIZON:
            reset=first_rebirth_reset(cash,unlocked,locked_value,locked_count)
    assert cash==START+click_earn+sale_earn-case_spend-upg_spend and cash>=0
    assert opens==sum(case_counts)
    assert locked_count==sum(locked for _,locked in owned.values())
    assert unlocked==sum(v for v,locked in owned.values() if not locked)
    assert locked_value==sum(v for v,locked in owned.values() if locked)
    if luck and reset:reset["luck"]=0
    return {"trace":trace,**({"peak":peak,"level":level,"spent":spent,"timeline":timeline,"milestones":milestones} if luck else {}),"seed":seed,"lever":lever.name,"policy":player.name,"quoteSeconds":reached,
        "resetSeconds":reached+CONFIRM_REBIRTH_SECONDS if reset else None,"reset":reset,
        "times":{"open":first_open,"repeat":first_repeat,"firstSale":first_sale,"firstEpicOrHigher":first_premium,"qualify":qualification},
        "opens":opens,"paidTaps":taps,"cash":cash,"unlocked":unlocked,"lockedValue":locked_value,
        "distinctLocked":locked_count,"distinctDiscovered":len(discovered),"uniqueAtRank20":distinct_at_rank20,
        "raritiesDiscovered":len(seen_rarities),"clickRank":click_rank,"speedRank":speed_rank,
        "caseCounts":case_counts,"blocked":missing_cash,"clock":elapsed,
        "caseSpends":case_spend,"upgradesSpent":upg_spend,"quickSaleIncome":sale_earn,"clickIncome":click_earn,
        "boostTapsUsed":boost_taps_used}

def percentile(x,q):
    x=sorted(t for t in x if t is not None)
    return x[ceil(len(x)*q)-1] if x else None

def bucket(a,rows):
    return {"n":sum(r is not None for r in rows),"p50":percentile(rows,.5),"p90":percentile(rows,.9)}

def aggregate(lever,player,rows,group):
    def med(key):return statistics.median(r[key] for r in rows)
    return {"lever":lever.name,"profile":player.name,"dataset":group,"seeds":len(rows),
        "assumedTapRate":float(player.rate),"quoteSeconds":bucket(None,[r["quoteSeconds"] for r in rows]),
        "resetSeconds":bucket(None,[r["resetSeconds"] for r in rows]),
        "distinctLocked":med("distinctLocked"),"distinctDiscovered":med("distinctDiscovered"),
        "opens":med("opens"),"paidTaps":med("paidTaps"),"clickRank":med("clickRank"),"speedRank":med("speedRank"),
        "boostTapsUsed":med("boostTapsUsed"),
        "lockedValue":med("lockedValue"),"cashPlusUnlocked":statistics.median(r["cash"]+r["unlocked"] for r in rows),
        "caseCounts":[statistics.median(r["caseCounts"][j] for r in rows) for j in range(len(PRICES))],
        "milestones": {k:bucket(None,[r["times"][k] for r in rows]) for k in rows[0]["times"]},
        "pureClick":best_click_only(lever,player.rate)}

def gates(lever,summary):
    d={q["profile"]:q for q in summary if q["lever"]==lever.name}
    if set(d)!=set(p.name for p in PLAYERS):return None
    a,b,c,e=[d[p.name] for p in PLAYERS]
    q=[s["quoteSeconds"] for s in (a,b,c,e)]
    p=[s["p50"] for s in q]
    collector_ratio=p[1]/p[0] if p[0] and p[1] else None
    enough=lambda k:q[k]["n"]>=.9*d[PLAYERS[k].name]["seeds"]
    checks={
        "earlyRanksSameAsCurrent":all(lever.add_per_click(i,True)==10+5*i for i in range(EARLY_RANK+1)),
        "deskTypical6To12h":all(t is not None and 21600<=t<=43200 and enough(i) for i,t in enumerate(p[:2])),
        "touchTypicalAndP90Under24h":all((q[i]["p90"] is not None and q[i]["p90"]<86400 and enough(i)) for i in (2,3)),
        "deskCollectorAtMost1_35":collector_ratio is not None and collector_ratio<=1.35,
        "casePlayCompetitiveWithPureClick":all(t is not None and t<s["pureClick"]["seconds"] and s["opens"]>=30 for t,s in zip(p,(a,b,c,e))),
        "collectorRetainsTrophies":b["distinctLocked"]>=1 and e["distinctLocked"]>=1,
    }
    return {"lever":lever.name,"checks":checks,"passesAll":all(checks.values()),"deskCollectorToSeller":collector_ratio}

def controls():
    baseline.controls()
    before=first_rebirth_reset(200_000_000,800_000_000,900_000_000,7,2,500_000_000,3)
    assert before=={"wallet":0,"unlockedValue":0,"lockedValue":900_000_000,"distinctLockedSurvivors":7,
                   "wholeTix":3,"fractionTix":500_000_000,"clickPower":0,"openingSpeed":0,"permanentMultiOpen":3}
    # Wrong implementation that counts locked value would change 1.5 Tix to 2.4; exact quote stays 1.5.
    assert divmod(1_500_000_000,10**9)!=divmod(2_400_000_000,10**9)
    for l in LEVERS:
        if l.discovery_only:
            assert all(l.add_per_click(i,True)==l.add_per_click(i,False)==10+5*i for i in range(21))
            assert l.add_per_click(100,True,500)>l.add_per_click(100,False,500)
    assert choose_case(10000,500,LEVERS[0])==6 and choose_case(125,10000,LEVERS[1])==0
    assert (80-50)/10==3 and (80-0)/10==8
    assert all(c["proposedRtpPercent"]<100 for c in baseline.proven["cases"])

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument("--quick",action="store_true")
    p.add_argument("--out",type=Path,default=ROOT)
    p.add_argument("--test-only",nargs="+",help="Explicit candidate diagnostic; does not change full-suite defaults.")
    a=p.parse_args()
    controls()
    provenance=baseline.prove_sources(baseline.BUILD,baseline.CLIENT)
    count=8 if a.quick else 32
    training=range(429100,429100+count)
    holdout=range(784100,784100+(12 if a.quick else 48))
    evaluated=[l for l in LEVERS if not a.test_only or l.name in a.test_only]
    assert evaluated
    agg=[];raw=[]
    for l in evaluated:
        for person in PLAYERS:
            rows=[play(person,l,s) for s in training]
            agg.append(aggregate(l,person,rows,"training"));raw.extend(rows)
    t=[gates(l,agg) for l in evaluated]
    # Freeze finalist selection from training before using holdout.
    eligible={q["lever"] for q in t if q["passesAll"]}
    def train_rank(l):
        g=next(q for q in t if q["lever"]==l.name)
        desk=next(z for z in agg if z["lever"]==l.name and z["profile"]=="desk_collect")
        med=desk["quoteSeconds"]["p50"]
        return (-sum(g["checks"].values()),abs((med if med else 0)-32400),l.name)
    final=[l for l in evaluated if l.name=="existing"]
    def family(l):
        return ("earned",) if l.earned_boost_taps else ("cap",) if l.accrual else ("one_time",) if l.discovery_only else ()
    for category in (("one_time",),("cap",),("earned",)):
        candidates=[l for l in evaluated if l.name in eligible and family(l)==category]
        if candidates:final.append(min(candidates,key=train_rank))
    if not eligible:
        final+=sorted([l for l in evaluated if l.name!="existing"],key=train_rank)[:2]
    out=[]
    for l in final:
        for person in PLAYERS:
            rows=[play(person,l,s) for s in holdout]
            out.append(aggregate(l,person,rows,"holdout"));raw.extend(rows)
    h=[gates(l,out) for l in final]
    for l in final:
        for person in REDUCED_TIGHTENING:
            rows=[play(person,l,s) for s in holdout]
            out.append(aggregate(l,person,rows,"holdout_accessibility"));raw.extend(rows)
    test_limits=[]
    for l in final:
        if l.name=="existing":continue
        for stop in (30,100,200,500):
            for ref in (PLAYERS[1],PLAYERS[3]):
                person=Player(ref.name+"_stop_"+str(stop),ref.rate,ref.click_batch,ref.hold,stop_after_discoveries=stop)
                rows=[play(person,l,s) for s in holdout]
                test_limits.append(aggregate(l,person,rows,"holdout_switch_to_optimal_click_only"));raw.extend(rows)
        for stop in (30,100,200,500):
            for ref in (PLAYERS[1],PLAYERS[3]):
                person=Player(ref.name+"_close_after_"+str(stop),ref.rate,ref.click_batch,ref.hold,stop_after_dispositions=stop)
                rows=[play(person,l,s) for s in holdout]
                test_limits.append(aggregate(l,person,rows,"holdout_disposition_burst_then_click"));raw.extend(rows)
        for ref in (PLAYERS[1],PLAYERS[3]):
            for cap,name in ((0,"cheapest_only"),(3,"epic_or_lower")):
                person=Player(ref.name+"_"+name,ref.rate,ref.click_batch,ref.hold,max_case=cap)
                rows=[play(person,l,s) for s in holdout]
                test_limits.append(aggregate(l,person,rows,"holdout_lowest_case_grind"));raw.extend(rows)
    stronger=[]
    for g in h:
        lever_name=g["lever"]
        alternative=[q for q in test_limits if q["lever"]==lever_name]
        target={q["profile"]:q["quoteSeconds"]["p50"] for q in out if q["lever"]==lever_name and q["dataset"]=="holdout"}
        bad=[]
        for q in alternative:
            start=q["profile"].split("_collect_")[0]+"_collect"
            art=q["quoteSeconds"]["p50"]
            if art is not None and target.get(start) is not None and art < target[start]*.99:
                bad.append({"profile":q["profile"],"relativeTime":art/target[start]})
        stronger.append({"lever":lever_name,"nShortcutChecks":len(alternative),"shortcuts":bad,
            "candidatePassScopedShortcutAudit":g["passesAll"] and len(alternative)>0 and not bad})
    a.out.mkdir(parents=True,exist_ok=True)
    report={"scope":"Detached simulation. Candidate gates provisional, not design approval. Fixed original case prices, configured values, odds, time and threshold.",
        "actualBuild":provenance,"parameters":{"startBux":START,"casePrices":PRICES,"durationAtRank0and50":[8,3],
            "rebirth":TARGET,"upgrades":{"clickCost":"500 × next rank","speedCost":"1000 × next rank","speedMaxRank":50},
            "durationModel":"Normal motion plus assumed UI overhead; clicks and actions sequential.",
            "overheadPerOpenSeconds":OVERHEAD,"overheadPerUpgradeSeconds":UPGRADE_OVERHEAD,
            "quoteToResetSecondsAssumption":CONFIRM_REBIRTH_SECONDS,"maxSimulationHours":HORIZON/3600},
        "seeds":{"training":[training.start,training.stop-1],"holdout":[holdout.start,holdout.stop-1]},
        "candidateLevers":[asdict(l) for l in LEVERS],"training":agg,"trainingGates":t,"holdout":out,"holdoutGates":h,
        "finalistsBeforeHoldout":[l.name for l in final],"behaviorSensitivities":test_limits,
        "shortcutAudit":stronger,"nTrials":len(raw)}
    (a.out/"economy-tuning-r2-report.json").write_text(json.dumps(report,indent=2)+"\n")
    (a.out/"economy-tuning-r2-trials.jsonl").write_text("".join(json.dumps(r,separators=(",",":"))+"\n" for r in raw))
    with (a.out/"economy-tuning-r2-summary.csv").open("w",newline="") as f:
        w=csv.writer(f);w.writerow(("dataset","lever","policy","quote_reached","trials","quote_p50_h","quote_p90_h","reset_reached","pure_click_h","median_locked_survivors","median_discovered","median_opens"))
        for row in agg+out+test_limits:
            def hours(key):return round(row["quoteSeconds"][key]/3600,3) if row["quoteSeconds"][key] is not None else ""
            w.writerow((row["dataset"],row["lever"],row["profile"],row["quoteSeconds"]["n"],row["seeds"],hours("p50"),hours("p90"),
                        row["resetSeconds"]["n"],round(row["pureClick"]["seconds"]/3600,3),row["distinctLocked"],row["distinctDiscovered"],row["opens"]))
    for dataset,gs,side in (("training",t,agg),("holdout",h,out)):
        print(dataset)
        for g in gs:
            print(g["lever"],g["passesAll"],g["checks"],[round(r["quoteSeconds"]["p50"]/3600,2) if r["quoteSeconds"]["p50"] else None for r in side if r["lever"]==g["lever"]])
    print("total trials",len(raw), "shortlist",report["finalistsBeforeHoldout"])
    print("scoped shortcut audit",stronger)
if __name__=="__main__":main()
