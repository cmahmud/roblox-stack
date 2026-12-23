#!/usr/bin/env python3
"""Driver for Economy Balance R2b W1 (tier cap) reproduction check and simulation runs."""
import argparse
import concurrent.futures
import csv
import json
import os
import statistics
import sys
import time
from fractions import Fraction
from math import ceil
from pathlib import Path

HERE = Path(__file__).resolve().parent
R2 = HERE.parent.parent
EXPECTED_ITEM_SHA = "0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc"
ARCHIVED_JSONL = R2 / "Tier-graded holdout" / "economy-tuning-r2-trials.jsonl"

sys.path.insert(0, str(HERE))
import run_balance as baseline  # noqa: E402
import tune_balance as tb  # noqa: E402

LEVERS = {lv.name: lv for lv in tb.LEVERS}
PLAYERS = {p.name: p for p in tb.PLAYERS}
EPIC_OR_LOWER = tb.Player("desk_collect_epic_or_lower", Fraction(16, 5), 38, True, max_case=3)

COMPARE_FIELDS = ("quoteSeconds", "opens", "boostTapsUsed", "caseCounts", "clickRank")
HOLDOUT_SEEDS = list(range(784100, 784148))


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
            # Keep last occurrence (holdout comes after training if duplicated)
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
        "chargeRule": "graded_charge: case==3 -> 16, case==4 -> 28, case>=5 -> 44, cap=88",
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
    out_path = HERE / "reproduction_check.json"
    out_path.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({
        "passed": passed,
        "totalCompared": total,
        "matched": matched,
        "mismatchCount": len(mismatches),
        "missingArchivedCount": len(missing_archived),
        "archivedDuplicatesSkipped": dups,
        "elapsedSeconds": round(elapsed, 3),
    }, indent=2))
    if not passed:
        sys.exit(2)


def _worker_task(args):
    seed_set, lever_name, base_policy_name, max_case, seeds = args
    lever = LEVERS[lever_name]
    base = PLAYERS[base_policy_name]
    player = tb.Player(base.name, base.rate, base.click_batch, base.hold, base.reduced, max_case=max_case)
    t0 = time.monotonic()
    rows = []
    for seed in seeds:
        r = tb.play(player, lever, seed)
        r["seedSet"] = seed_set
        r["maxCase"] = max_case
        rows.append(r)
    dt = time.monotonic() - t0
    return (seed_set, lever_name, base_policy_name, max_case, len(seeds), dt, rows)


def run_time_one(policy_name="desk_collect", max_case=6, lever_name="graded_earned_d18"):
    check_sources()
    t0 = time.monotonic()
    _worker_task(("holdout", lever_name, policy_name, max_case, HOLDOUT_SEEDS))
    dt = time.monotonic() - t0
    print(f"Timed {lever_name} {policy_name} max_case={max_case} (48 seeds): {dt:.2f}s")
    # 12 graded configs + 4 existing controls = 16 configs per seedSet -> 32 configs total (with 48 fresh)
    # 3 workers
    proj_48 = (dt * 32) / 3.0
    proj_24 = (dt * 24) / 3.0
    print(f"Projected wall time (3 workers, rough): 48 fresh={proj_48/60:.1f}m, 24 fresh={proj_24/60:.1f}m")


def percentile(vals, q):
    s = sorted(v for v in vals if v is not None)
    return s[ceil(len(s) * q) - 1] if s else None


def run_batch(fresh_count):
    t_start = time.monotonic()
    sources = check_sources()
    fresh_seeds = list(range(905000, 905000 + fresh_count))

    tasks = []
    for seed_set, seeds in [("holdout", HOLDOUT_SEEDS), ("fresh", fresh_seeds)]:
        for p_name in ("desk_sell", "desk_collect", "touch_sell", "touch_collect"):
            for max_case in (4, 5, 6):
                tasks.append((seed_set, "graded_earned_d18", p_name, max_case, seeds))
            # Control: lever "existing" for max_case=5 only
            tasks.append((seed_set, "existing", p_name, 5, seeds))

    print(f"Running {len(tasks)} tasks ({len(HOLDOUT_SEEDS)} holdout, {len(fresh_seeds)} fresh) with max_workers=3...")
    all_rows = []
    timings = []
    with concurrent.futures.ProcessPoolExecutor(max_workers=3) as ex:
        for res in ex.map(_worker_task, tasks):
            seed_set, lever_name, p_name, max_case, n_seeds, dt, rows = res
            timings.append({
                "seedSet": seed_set,
                "lever": lever_name,
                "policy": p_name,
                "max_case": max_case,
                "seeds": n_seeds,
                "seconds": round(dt, 2),
            })
            print(f"  done {seed_set:7s} {lever_name:18s} {p_name:13s} max_case={max_case} n={n_seeds} {dt:.2f}s", flush=True)
            all_rows.extend(rows)

    trials_path = HERE / "trials.jsonl"
    with open(trials_path, "w", encoding="utf-8") as f:
        for r in all_rows:
            f.write(json.dumps(r) + "\n")

    # Build summary grouped by (seedSet, lever, policy, maxCase)
    groups = {}
    for r in all_rows:
        k = (r["seedSet"], r["lever"], r["policy"], r["maxCase"])
        groups.setdefault(k, []).append(r)

    # Normal baselines: graded_earned_d18 at maxCase == 6
    normal_p50 = {}
    for (seed_set, lever_name, p_name, max_case), rows in groups.items():
        if lever_name == "graded_earned_d18" and max_case == 6:
            p50 = percentile([r["quoteSeconds"] for r in rows], 0.5)
            normal_p50[(seed_set, p_name)] = p50

    summary_rows = []
    ordered_keys = sorted(
        groups.keys(),
        key=lambda k: (0 if k[0] == "holdout" else 1, 0 if k[1] == "graded_earned_d18" else 1, k[2], k[3]),
    )
    for k in ordered_keys:
        seed_set, lever_name, p_name, max_case = k
        rows = groups[k]
        qs = [r["quoteSeconds"] for r in rows]
        reached = sum(1 for q in qs if q is not None)
        p50 = percentile(qs, 0.5)
        p90 = percentile(qs, 0.9)
        p50_h = round(p50 / 3600.0, 4) if p50 is not None else ""
        p90_h = round(p90 / 3600.0, 4) if p90 is not None else ""
        med_opens = statistics.median(r["opens"] for r in rows)
        med_cases = [statistics.median(r["caseCounts"][i] for r in rows) for i in range(7)]
        med_boost = statistics.median(r["boostTapsUsed"] for r in rows)
        med_paid = statistics.median(r["paidTaps"] for r in rows)
        base_p50 = normal_p50.get((seed_set, p_name))
        if p50 is not None and base_p50:
            pct = (p50 - base_p50) / base_p50 * 100.0
            pct_str = f"{pct:+.3f}"
            beats = "true" if pct < -1.0 else "false"
        else:
            pct_str = ""
            beats = ""

        summary_rows.append({
            "seedSet": seed_set,
            "lever": lever_name,
            "policy": p_name,
            "max_case": max_case,
            "reached": reached,
            "trials": len(rows),
            "p50_h": p50_h,
            "p90_h": p90_h,
            "median_opens": med_opens,
            "median_case_0": med_cases[0],
            "median_case_1": med_cases[1],
            "median_case_2": med_cases[2],
            "median_case_3": med_cases[3],
            "median_case_4": med_cases[4],
            "median_case_5": med_cases[5],
            "median_case_6": med_cases[6],
            "median_boost_over_paid": f"{med_boost}/{med_paid}",
            "pct_vs_normal": pct_str,
            "beats_1pct_tolerance": beats,
        })

    csv_path = HERE / "summary.csv"
    fieldnames = [
        "seedSet", "lever", "policy", "max_case", "reached", "trials",
        "p50_h", "p90_h", "median_opens",
        "median_case_0", "median_case_1", "median_case_2", "median_case_3",
        "median_case_4", "median_case_5", "median_case_6",
        "median_boost_over_paid", "pct_vs_normal", "beats_1pct_tolerance",
    ]
    with open(csv_path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fieldnames)
        w.writeheader()
        w.writerows(summary_rows)

    wall = time.monotonic() - t_start
    meta = {
        "wallSeconds": round(wall, 2),
        "freshCount": fresh_count,
        "holdoutCount": len(HOLDOUT_SEEDS),
        "totalTrials": len(all_rows),
        "itemTableCheck": sources,
        "timings": timings,
    }
    (HERE / "run_meta.json").write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    print(f"Finished {len(all_rows)} trials in {wall:.2f}s ({wall/60:.2f} min).")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repro", action="store_true")
    ap.add_argument("--time-one", action="store_true")
    ap.add_argument("--run", action="store_true")
    ap.add_argument("--fresh-count", type=int, default=48)
    args = ap.parse_args()
    if args.repro:
        run_repro()
    elif args.time_one:
        run_time_one()
    elif args.run:
        run_batch(args.fresh_count)
    else:
        ap.error("Specify --repro, --time-one, or --run")


if __name__ == "__main__":
    main()
