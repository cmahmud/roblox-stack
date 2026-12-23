#!/usr/bin/env python3
"""Driver for Economy Balance R2b W4 (qualification fix) reproduction check and simulation runs."""
import argparse
import concurrent.futures
import csv
import json
import statistics
import sys
import time
from fractions import Fraction
from math import ceil
from pathlib import Path

HERE = Path(__file__).resolve().parent
R2 = Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Reel Artwork and Speed Final/Evidence/Economy Balance R2/R2b Mythical cap and batch length/W4 qualification fix').parent.parent
EXPECTED_ITEM_SHA = "0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc"
ARCHIVED_JSONL = R2 / "Tier-graded holdout" / "economy-tuning-r2-trials.jsonl"

sys.path.insert(0, str(HERE))
import run_balance as baseline  # noqa: E402
import tune_balance as tb  # noqa: E402

LEVERS = {lv.name: lv for lv in tb.LEVERS}
PLAYERS = {p.name: p for p in tb.PLAYERS}
REDUCED = {p.name: p for p in tb.REDUCED_TIGHTENING}
EPIC_OR_LOWER = tb.Player("desk_collect_epic_or_lower", Fraction(16, 5), 38, True, max_case=3)

COMPARE_FIELDS = ("quoteSeconds", "opens", "boostTapsUsed", "caseCounts", "clickRank")
HOLDOUT_SEEDS = list(range(784100, 784148))
SEED_SETS = [
    ("fresh_905", list(range(905000, 905048))),
    ("fresh_906", list(range(906000, 906048))),
]
VARIANTS = [
    ("Q4", "graded_earned_d18"),
    ("Q3", "graded_earned_d18_q3"),
    ("Q1", "graded_earned_d18_q1"),
    ("Q4or60", "graded_earned_d18_q4or60"),
]


def check_sources():
    sha = baseline.prove_sources(baseline.BUILD, baseline.CLIENT)
    if sha.get("tableSha256") != EXPECTED_ITEM_SHA:
        raise SystemExit(f"Item table SHA mismatch! Got: {sha}")
    return sha


def load_archived_holdout():
    rows = {}
    dups = 0
    policies = set(PLAYERS.keys()) | {"desk_collect_epic_or_lower"}
    with open(ARCHIVED_JSONL, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            r = json.loads(line)
            if r.get("lever") != "graded_earned_d18":
                continue
            if r.get("policy") not in policies:
                continue
            seed = r.get("seed")
            if not (784100 <= seed <= 784147):
                continue
            key = (r["policy"], seed)
            if key in rows:
                dups += 1
            rows[key] = r
    return rows, dups


def run_repro():
    t0 = time.monotonic()
    sources = check_sources()
    archived, dups = load_archived_holdout()
    lever = LEVERS["graded_earned_d18"]
    all_profiles = list(PLAYERS.values()) + [EPIC_OR_LOWER]

    total = 0
    matched = 0
    mismatches = []
    missing_archived = []

    for player in all_profiles:
        for seed in HOLDOUT_SEEDS:
            key = (player.name, seed)
            if key not in archived:
                missing_archived.append({"policy": player.name, "seed": seed})
                continue
            ref = archived[key]
            got = tb.play(player, lever, seed)
            total += 1
            diffs = {}
            for field in COMPARE_FIELDS:
                if got.get(field) != ref.get(field):
                    diffs[field] = {"got": got.get(field), "ref": ref.get(field)}
            if diffs:
                mismatches.append({"policy": player.name, "seed": seed, "diffs": diffs})
            else:
                matched += 1

    elapsed = time.monotonic() - t0
    passed = (matched == total) and (total > 0) and (len(missing_archived) == 0)
    result = {
        "passed": passed,
        "lever": "graded_earned_d18",
        "itemTableCheck": sources,
        "archivedDuplicatesSkipped": dups,
        "holdoutSeeds": [784100, 784147],
        "policies": [p.name for p in all_profiles],
        "fieldsCompared": list(COMPARE_FIELDS),
        "totalCompared": total,
        "matched": matched,
        "missingArchived": missing_archived,
        "mismatches": mismatches[:20],
        "mismatchCount": len(mismatches),
        "elapsedSeconds": round(elapsed, 3),
    }
    (HERE / "reproduction_check.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({
        "passed": passed,
        "totalCompared": total,
        "matched": matched,
        "mismatchCount": len(mismatches),
        "missingArchivedCount": len(missing_archived),
        "elapsedSeconds": round(elapsed, 3),
    }, indent=2))
    if not passed:
        sys.exit(2)


def build_profiles():
    """Returns list of (category, Player) for one (variant, seedSet)."""
    items = []
    # 1. Main profiles (default batches, max_case=6)
    for p in tb.PLAYERS:
        items.append(("main", p))
    # 2. Full 20-profile shortcut audit (matches archived tune_balance.py lines 353-367)
    for stop in (30, 100, 200, 500):
        for ref in (tb.PLAYERS[1], tb.PLAYERS[3]):
            items.append(("shortcut", tb.Player(f"{ref.name}_stop_{stop}", ref.rate, ref.click_batch, ref.hold, stop_after_discoveries=stop)))
    for stop in (30, 100, 200, 500):
        for ref in (tb.PLAYERS[1], tb.PLAYERS[3]):
            items.append(("shortcut", tb.Player(f"{ref.name}_close_after_{stop}", ref.rate, ref.click_batch, ref.hold, stop_after_dispositions=stop)))
    for ref in (tb.PLAYERS[1], tb.PLAYERS[3]):
        for cap, cname in ((0, "cheapest_only"), (3, "epic_or_lower")):
            items.append(("shortcut", tb.Player(f"{ref.name}_{cname}", ref.rate, ref.click_batch, ref.hold, max_case=cap)))
    # 3. Mythical cap (max_case=5) for desk_collect and touch_collect
    for ref in (tb.PLAYERS[1], tb.PLAYERS[3]):
        items.append(("mythical_cap", tb.Player(ref.name, ref.rate, ref.click_batch, ref.hold, max_case=5)))
    # 4. Batch sweep (excluding default 38 / 26 which are already in main)
    for batch in (12, 60, 88, 132, 200, 400):
        ref = tb.PLAYERS[1]  # desk_collect
        items.append(("batch_sweep", tb.Player(ref.name, ref.rate, batch, ref.hold)))
    for batch in (12, 60, 88, 132, 200):
        ref = tb.PLAYERS[3]  # touch_collect
        items.append(("batch_sweep", tb.Player(ref.name, ref.rate, batch, ref.hold)))
    # 5. Reduced motion profiles
    for p in tb.REDUCED_TIGHTENING:
        items.append(("reduced", p))
    return items


def _worker_task(args):
    variant, lever_name, seed_set, seeds, category, player_dict = args
    lever = LEVERS[lever_name]
    player = tb.Player(
        player_dict["name"],
        Fraction(player_dict["rate_num"], player_dict["rate_den"]),
        player_dict["click_batch"],
        player_dict["hold"],
        player_dict["reduced"],
        player_dict["max_case"],
        player_dict["stop_after_discoveries"],
        player_dict["stop_after_dispositions"],
    )
    t0 = time.monotonic()
    rows = []
    for seed in seeds:
        r = tb.play(player, lever, seed)
        r["variant"] = variant
        r["seedSet"] = seed_set
        r["clickBatch"] = player.click_batch
        r["maxCase"] = player.max_case
        r["category"] = category
        rows.append(r)
    dt = time.monotonic() - t0
    return (variant, seed_set, category, player.name, player.click_batch, player.max_case, len(seeds), dt, rows)


def percentile(vals, q):
    s = sorted(v for v in vals if v is not None)
    return s[ceil(len(s) * q) - 1] if s else None


def ref_policy_name(policy_name):
    if policy_name.startswith("desk_sell"):
        return "desk_sell"
    if policy_name.startswith("touch_sell"):
        return "touch_sell"
    if policy_name.startswith("desk_collect"):
        return "desk_collect"
    if policy_name.startswith("touch_collect"):
        return "touch_collect"
    return policy_name


def run_batch():
    t_start = time.monotonic()
    sources = check_sources()
    profiles = build_profiles()
    tasks = []
    for variant, lever_name in VARIANTS:
        for seed_set, seeds in SEED_SETS:
            for category, p in profiles:
                pdict = {
                    "name": p.name,
                    "rate_num": p.rate.numerator,
                    "rate_den": p.rate.denominator,
                    "click_batch": p.click_batch,
                    "hold": p.hold,
                    "reduced": p.reduced,
                    "max_case": p.max_case,
                    "stop_after_discoveries": p.stop_after_discoveries,
                    "stop_after_dispositions": p.stop_after_dispositions,
                }
                tasks.append((variant, lever_name, seed_set, seeds, category, pdict))

    print(f"Running {len(tasks)} tasks ({len(profiles)} configs x {len(VARIANTS)} variants x {len(SEED_SETS)} seed sets, 48 seeds each) with max_workers=3...", flush=True)
    all_rows = []
    completed = 0
    with concurrent.futures.ProcessPoolExecutor(max_workers=3) as ex:
        for res in ex.map(_worker_task, tasks):
            variant, seed_set, category, pname, cb, mc, n_seeds, dt, rows = res
            all_rows.extend(rows)
            completed += 1
            if completed % 39 == 0 or completed == len(tasks):
                print(f"  progress {completed}/{len(tasks)} (last: {variant} {seed_set} {category} {pname} cb={cb} mc={mc} {dt:.2f}s)", flush=True)

    # Write trials.jsonl
    with open(HERE / "trials.jsonl", "w", encoding="utf-8") as f:
        for r in all_rows:
            f.write(json.dumps(r) + "\n")

    # Group by (variant, seedSet, policy, clickBatch, maxCase)
    groups = {}
    for r in all_rows:
        k = (r["variant"], r["seedSet"], r["policy"], r["clickBatch"], r["maxCase"])
        groups.setdefault(k, []).append(r)

    # Reference p50s: same variant, same seedSet, default batch (38 desk / 26 touch), maxCase 6
    ref_p50 = {}
    for (variant, seed_set, pname, cb, mc), rows in groups.items():
        if mc != 6:
            continue
        if pname == "desk_sell" and cb == 38:
            ref_p50[(variant, seed_set, "desk_sell")] = percentile([r["quoteSeconds"] for r in rows], 0.5)
        elif pname == "desk_collect" and cb == 38:
            ref_p50[(variant, seed_set, "desk_collect")] = percentile([r["quoteSeconds"] for r in rows], 0.5)
        elif pname == "touch_sell" and cb == 26:
            ref_p50[(variant, seed_set, "touch_sell")] = percentile([r["quoteSeconds"] for r in rows], 0.5)
        elif pname == "touch_collect" and cb == 26:
            ref_p50[(variant, seed_set, "touch_collect")] = percentile([r["quoteSeconds"] for r in rows], 0.5)

    v_order = {v: i for i, (v, _) in enumerate(VARIANTS)}
    s_order = {"fresh_905": 0, "fresh_906": 1}

    summary_rows = []
    shortcut_rows = []
    for k in sorted(groups.keys(), key=lambda x: (v_order[x[0]], s_order[x[1]], x[2], x[3], x[4])):
        variant, seed_set, pname, cb, mc = k
        rows = groups[k]
        qs = [r["quoteSeconds"] for r in rows]
        reached = sum(1 for q in qs if q is not None)
        p50 = percentile(qs, 0.5)
        p90 = percentile(qs, 0.9)
        p50_h = round(p50 / 3600.0, 4) if p50 is not None else ""
        p90_h = round(p90 / 3600.0, 4) if p90 is not None else ""

        qtimes = [r["times"]["qualify"] for r in rows if r["times"]["qualify"] is not None]
        qualified_count = len(qtimes)
        med_q_h = round(statistics.median(qtimes) / 3600.0, 4) if qtimes else ""
        med_rarities = statistics.median(r["raritiesDiscovered"] for r in rows)
        med_opens = statistics.median(r["opens"] for r in rows)
        shares = [r["boostTapsUsed"] / r["paidTaps"] if r["paidTaps"] else 0.0 for r in rows]
        med_share = round(statistics.median(shares), 4)
        med_locked = statistics.median(r["distinctLocked"] for r in rows)

        rp = ref_p50.get((variant, seed_set, ref_policy_name(pname)))
        if p50 is not None and rp:
            pct = (p50 - rp) / rp * 100.0
            pct_str = f"{pct:+.3f}"
        else:
            pct_str = ""

        summary_rows.append({
            "variant": variant,
            "seedSet": seed_set,
            "policy": pname,
            "click_batch": cb,
            "max_case": mc,
            "reached": reached,
            "trials": len(rows),
            "p50_h": p50_h,
            "p90_h": p90_h,
            "qualified_count": qualified_count,
            "median_qualify_h": med_q_h,
            "median_rarities": med_rarities,
            "median_opens": med_opens,
            "median_boost_share": med_share,
            "median_distinctLocked": med_locked,
            "pct_vs_reference": pct_str,
        })

        # Shortcut audit rows
        if rows[0].get("category") == "shortcut":
            base_col = "desk_collect" if pname.startswith("desk_collect") else "touch_collect"
            norm_p50 = ref_p50.get((variant, seed_set, base_col))
            norm_h = round(norm_p50 / 3600.0, 4) if norm_p50 is not None else ""
            if p50 is not None and norm_p50:
                rel = p50 / norm_p50
                rel_str = f"{rel:.5f}"
                fails = "true" if p50 < norm_p50 * 0.99 else "false"
            else:
                rel_str = ""
                fails = "false"
            shortcut_rows.append({
                "variant": variant,
                "seedSet": seed_set,
                "profile": pname,
                "p50_h": p50_h,
                "matched_normal_p50_h": norm_h,
                "relative_time": rel_str,
                "fails_1pct": fails,
            })

    sum_fields = [
        "variant", "seedSet", "policy", "click_batch", "max_case", "reached", "trials",
        "p50_h", "p90_h", "qualified_count", "median_qualify_h", "median_rarities",
        "median_opens", "median_boost_share", "median_distinctLocked", "pct_vs_reference",
    ]
    with open(HERE / "summary.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=sum_fields)
        w.writeheader()
        w.writerows(summary_rows)

    sc_fields = [
        "variant", "seedSet", "profile", "p50_h", "matched_normal_p50_h", "relative_time", "fails_1pct",
    ]
    with open(HERE / "shortcut_audit.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=sc_fields)
        w.writeheader()
        w.writerows(shortcut_rows)

    wall = time.monotonic() - t_start
    meta = {
        "wallSeconds": round(wall, 2),
        "variants": VARIANTS,
        "seedSets": {name: [seeds[0], seeds[-1]] for name, seeds in SEED_SETS},
        "tasks": len(tasks),
        "totalTrials": len(all_rows),
        "summaryRows": len(summary_rows),
        "shortcutRows": len(shortcut_rows),
        "itemTableCheck": sources,
    }
    (HERE / "run_meta.json").write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    print(f"Finished {len(all_rows)} trials ({len(summary_rows)} summary rows, {len(shortcut_rows)} shortcut rows) in {wall:.2f}s ({wall/60:.2f} min).", flush=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repro", action="store_true")
    ap.add_argument("--run", action="store_true")
    args = ap.parse_args()
    if args.repro:
        run_repro()
    elif args.run:
        run_batch()
    else:
        ap.error("Specify --repro or --run")


if __name__ == "__main__":
    main()
