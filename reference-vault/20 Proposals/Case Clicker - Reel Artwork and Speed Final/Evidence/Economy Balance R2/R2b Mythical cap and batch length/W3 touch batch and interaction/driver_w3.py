#!/usr/bin/env python3
"""W3 driver: reproduction check, timing probe, and R2b batch/interaction runs."""
from concurrent.futures import ProcessPoolExecutor, as_completed
from fractions import Fraction
from math import ceil
from pathlib import Path
import argparse
import csv
import json
import os
import statistics
import sys
import time

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import run_balance as rb
import tune_balance as tb

EXPECTED_PLACE_SHA = "7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31"
EXPECTED_TABLE_SHA = "0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc"
ARCHIVED_DIR = HERE.parents[1] / "Tier-graded holdout"
ARCHIVED_TRIALS = ARCHIVED_DIR / "economy-tuning-r2-trials.jsonl"

HOLDOUT_SEEDS = list(range(784100, 784148))
FRESH_SEEDS_48 = list(range(905000, 905048))


def get_lever(name: str) -> tb.Lever:
    for l in tb.LEVERS:
        if l.name == name:
            return l
    raise KeyError(f"Unknown lever: {name}")


def verify_inputs():
    place_sha = rb.sha(rb.BUILD)
    table_sha = rb.sha(rb.CAL / "candidate-item-economy.csv")
    assert place_sha == EXPECTED_PLACE_SHA, f"Place SHA mismatch: {place_sha}"
    assert table_sha == EXPECTED_TABLE_SHA, f"Table SHA mismatch: {table_sha}"
    return {"placeSha256": place_sha, "tableSha256": table_sha, "placePath": str(rb.BUILD)}


def run_job(job):
    """Worker entrypoint for ProcessPoolExecutor."""
    seed_set, lever_name, policy_name, rate_num, rate_den, click_batch, hold, max_case, seeds = job
    lever = get_lever(lever_name)
    player = tb.Player(policy_name, Fraction(rate_num, rate_den), click_batch, hold, max_case=max_case)
    t0 = time.perf_counter()
    rows = []
    for seed in seeds:
        r = tb.play(player, lever, seed)
        r["seedSet"] = seed_set
        r["clickBatch"] = click_batch
        r["maxCase"] = max_case
        rows.append(r)
    dt = time.perf_counter() - t0
    return {
        "seedSet": seed_set,
        "lever": lever_name,
        "policy": policy_name,
        "clickBatch": click_batch,
        "maxCase": max_case,
        "hold": hold,
        "rate": f"{rate_num}/{rate_den}",
        "elapsed": dt,
        "rows": rows,
    }


def do_repro():
    inputs = verify_inputs()
    lever = get_lever("graded_earned_d18")
    players_by_name = {p.name: p for p in tb.PLAYERS}
    repro_players = [
        players_by_name["touch_sell"],
        players_by_name["touch_collect"],
        tb.Player("touch_collect_epic_or_lower", Fraction(9, 5), 26, True, max_case=3),
    ]

    archived = {}
    with ARCHIVED_TRIALS.open() as f:
        for line in f:
            row = json.loads(line)
            if row.get("lever") == "graded_earned_d18" and row.get("policy") in {p.name for p in repro_players} and row.get("seed") in HOLDOUT_SEEDS:
                archived[(row["policy"], row["seed"])] = row

    fields = ("quoteSeconds", "opens", "boostTapsUsed", "caseCounts", "clickRank")
    t0 = time.perf_counter()
    checked = 0
    mismatches = []
    missing = []
    per_policy = {}
    for p in repro_players:
        pol_checked = 0
        pol_mismatch = 0
        for s in HOLDOUT_SEEDS:
            key = (p.name, s)
            if key not in archived:
                missing.append({"policy": p.name, "seed": s})
                continue
            got = tb.play(p, lever, s)
            exp = archived[key]
            diffs = {}
            for fld in fields:
                if got.get(fld) != exp.get(fld):
                    diffs[fld] = {"got": got.get(fld), "expected": exp.get(fld)}
            checked += 1
            pol_checked += 1
            if diffs:
                pol_mismatch += 1
                mismatches.append({"policy": p.name, "seed": s, "diffs": diffs})
        per_policy[p.name] = {"checked": pol_checked, "mismatches": pol_mismatch}

    elapsed = time.perf_counter() - t0
    passed = (len(missing) == 0 and len(mismatches) == 0 and checked == len(repro_players) * len(HOLDOUT_SEEDS))
    result = {
        "passed": passed,
        "inputs": inputs,
        "archivedTrialsPath": str(ARCHIVED_TRIALS),
        "lever": lever.name,
        "seeds": [HOLDOUT_SEEDS[0], HOLDOUT_SEEDS[-1]],
        "seedCount": len(HOLDOUT_SEEDS),
        "fieldsCompared": list(fields),
        "checked": checked,
        "missingCount": len(missing),
        "mismatchCount": len(mismatches),
        "perPolicy": per_policy,
        "missing": missing[:20],
        "mismatches": mismatches[:20],
        "elapsedSeconds": round(elapsed, 3),
    }
    out_path = HERE / "reproduction_check.json"
    out_path.write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps(result, indent=2))
    return 0 if passed else 1


def do_time():
    verify_inputs()
    job = ("fresh", "graded_earned_d18", "touch_collect_b26", 9, 5, 26, True, 6, FRESH_SEEDS_48)
    res = run_job(job)
    # Count total configs:
    # Part A: 16 (graded_earned_d18: 8 batches x 2 profiles) + 6 (existing: 3 batches x 2 profiles) = 22
    # Part B: 2 (touch_collect max_case=5 x {26,88}) + 4 (desk_collect max_case={5,6} x {38,132}) = 6
    # Holdout: 4 (touch_collect/touch_sell b26 for graded_earned_d18 & existing)
    # Wait: Part B touch_collect max_case=6 x {26,88} already covered by Part A.
    total_configs = 22 + 6 + 4
    single_s = res["elapsed"]
    proj_3w_s = single_s * total_configs / 3.0
    print(json.dumps({
        "config": "touch_collect_b26 (graded_earned_d18, 48 seeds)",
        "elapsedSeconds": round(single_s, 3),
        "totalConfigs": total_configs,
        "projected3WorkersSeconds": round(proj_3w_s, 1),
        "projected3WorkersMinutes": round(proj_3w_s / 60.0, 2),
        "exceeds25Min": proj_3w_s > 25 * 60,
    }, indent=2))
    return 0


def percentile(vals, q):
    xs = sorted(v for v in vals if v is not None)
    return xs[ceil(len(xs) * q) - 1] if xs else None


def base_profile_key(policy_name):
    if policy_name.startswith("touch_collect"):
        return ("touch_collect", 26)
    if policy_name.startswith("touch_sell"):
        return ("touch_sell", 26)
    if policy_name.startswith("desk_collect"):
        return ("desk_collect", 38)
    raise ValueError(f"Unknown policy prefix: {policy_name}")


def do_run(fresh_count: int):
    inputs = verify_inputs()
    fresh_seeds = list(range(905000, 905000 + fresh_count))

    part_a_jobs = []
    # Part A: graded_earned_d18, touch batches {12, 18, 26, 44, 60, 88, 132, 200}
    for b in (12, 18, 26, 44, 60, 88, 132, 200):
        part_a_jobs.append(("fresh", "graded_earned_d18", f"touch_collect_b{b}", 9, 5, b, True, 6, fresh_seeds))
        part_a_jobs.append(("fresh", "graded_earned_d18", f"touch_sell_b{b}", 9, 5, b, False, 6, fresh_seeds))
    # Part A control: existing, touch batches {12, 26, 200}
    for b in (12, 26, 200):
        part_a_jobs.append(("fresh", "existing", f"touch_collect_b{b}", 9, 5, b, True, 6, fresh_seeds))
        part_a_jobs.append(("fresh", "existing", f"touch_sell_b{b}", 9, 5, b, False, 6, fresh_seeds))

    # Part B: Mythical cap x batch interaction (touch max_case=6 at b26/b88 already run in Part A)
    part_b_jobs = []
    for b in (26, 88):
        part_b_jobs.append(("fresh", "graded_earned_d18", f"touch_collect_b{b}_c5", 9, 5, b, True, 5, fresh_seeds))
    for max_c in (6, 5):
        for b in (38, 132):
            suffix = "" if max_c == 6 else f"_c{max_c}"
            part_b_jobs.append(("fresh", "graded_earned_d18", f"desk_collect_b{b}{suffix}", 16, 5, b, True, max_c, fresh_seeds))

    # Holdout comparability: touch batch 26 on holdout seeds 784100..784147
    holdout_jobs = [
        ("holdout", "graded_earned_d18", "touch_collect_b26", 9, 5, 26, True, 6, HOLDOUT_SEEDS),
        ("holdout", "graded_earned_d18", "touch_sell_b26", 9, 5, 26, False, 6, HOLDOUT_SEEDS),
        ("holdout", "existing", "touch_collect_b26", 9, 5, 26, True, 6, HOLDOUT_SEEDS),
        ("holdout", "existing", "touch_sell_b26", 9, 5, 26, False, 6, HOLDOUT_SEEDS),
    ]

    all_results = []
    timings = {}
    t_total_start = time.perf_counter()

    for stage_name, jobs in (("part_a", part_a_jobs), ("part_b", part_b_jobs), ("holdout", holdout_jobs)):
        t_stage = time.perf_counter()
        print(f"[STAGE START] {stage_name}: {len(jobs)} configs", flush=True)
        stage_res = []
        with ProcessPoolExecutor(max_workers=3) as ex:
            futs = [ex.submit(run_job, j) for j in jobs]
            for fut in as_completed(futs):
                r = fut.result()
                stage_res.append(r)
                print(f"  done {r['seedSet']} | {r['lever']} | {r['policy']} (c={r['maxCase']}, b={r['clickBatch']}) in {r['elapsed']:.2f}s", flush=True)
        stage_res.sort(key=lambda x: (x["seedSet"], x["lever"], x["maxCase"], x["clickBatch"], x["policy"]))
        all_results.extend(stage_res)
        timings[stage_name] = round(time.perf_counter() - t_stage, 3)
        print(f"[STAGE DONE] {stage_name} in {timings[stage_name]:.2f}s", flush=True)

    total_elapsed = round(time.perf_counter() - t_total_start, 3)
    timings["total"] = total_elapsed

    # Write trials.jsonl
    trials_path = HERE / "trials.jsonl"
    with trials_path.open("w") as f:
        for res in all_results:
            for row in res["rows"]:
                f.write(json.dumps(row, separators=(",", ":")) + "\n")

    # Build summary rows
    ref_p50 = {}
    pre_rows = []
    for res in all_results:
        rows = res["rows"]
        q_secs = [r["quoteSeconds"] for r in rows]
        p50_s = percentile(q_secs, 0.5)
        p90_s = percentile(q_secs, 0.9)
        reached = sum(1 for v in q_secs if v is not None)
        med_opens = statistics.median(r["opens"] for r in rows)
        med_sec_per_open = statistics.median((r["quoteSeconds"] if r["quoteSeconds"] is not None else r["clock"]) / r["opens"] for r in rows)
        med_boost_share = statistics.median((r["boostTapsUsed"] / r["paidTaps"]) if r["paidTaps"] else 0.0 for r in rows)
        med_case_counts = [statistics.median(r["caseCounts"][i] for r in rows) for i in range(7)]
        base_name, def_batch = base_profile_key(res["policy"])
        if res["clickBatch"] == def_batch and res["maxCase"] == 6:
            ref_p50[(res["seedSet"], res["lever"], base_name)] = p50_s
        pre_rows.append({
            "seedSet": res["seedSet"],
            "lever": res["lever"],
            "policy": res["policy"],
            "baseName": base_name,
            "max_case": res["maxCase"],
            "click_batch": res["clickBatch"],
            "reached": reached,
            "trials": len(rows),
            "p50_h": (p50_s / 3600.0) if p50_s is not None else None,
            "p90_h": (p90_s / 3600.0) if p90_s is not None else None,
            "p50_s": p50_s,
            "median_opens": med_opens,
            "median_seconds_per_open": med_sec_per_open,
            "median_boost_share": med_boost_share,
            "median_caseCounts": med_case_counts,
        })

    csv_path = HERE / "summary.csv"
    fieldnames = [
        "seedSet", "lever", "policy", "max_case", "click_batch",
        "reached", "trials", "p50_h", "p90_h",
        "median_opens", "median_seconds_per_open", "median boost share",
        "median caseCounts", "pct_vs_reference",
    ]
    with csv_path.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fieldnames)
        w.writeheader()
        for pr in pre_rows:
            ref = ref_p50.get((pr["seedSet"], pr["lever"], pr["baseName"]))
            if pr["p50_s"] is not None and ref:
                pct = 100.0 * (pr["p50_s"] - ref) / ref
                pct_str = f"{pct:+.2f}%"
            else:
                pct_str = ""
            w.writerow({
                "seedSet": pr["seedSet"],
                "lever": pr["lever"],
                "policy": pr["policy"],
                "max_case": pr["max_case"],
                "click_batch": pr["click_batch"],
                "reached": pr["reached"],
                "trials": pr["trials"],
                "p50_h": f"{pr['p50_h']:.4f}" if pr["p50_h"] is not None else "",
                "p90_h": f"{pr['p90_h']:.4f}" if pr["p90_h"] is not None else "",
                "median_opens": f"{pr['median_opens']:.1f}",
                "median_seconds_per_open": f"{pr['median_seconds_per_open']:.3f}",
                "median boost share": f"{pr['median_boost_share']:.4f}",
                "median caseCounts": json.dumps(pr["median_caseCounts"]),
                "pct_vs_reference": pct_str,
            })

    meta = {
        "inputs": inputs,
        "freshCount": fresh_count,
        "freshSeeds": [fresh_seeds[0], fresh_seeds[-1]],
        "holdoutSeeds": [HOLDOUT_SEEDS[0], HOLDOUT_SEEDS[-1]],
        "configs": len(all_results),
        "totalTrials": sum(len(r["rows"]) for r in all_results),
        "timingsSeconds": timings,
    }
    (HERE / "run_meta.json").write_text(json.dumps(meta, indent=2) + "\n")
    print(json.dumps(meta, indent=2), flush=True)
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--mode", choices=("repro", "time", "run"), required=True)
    ap.add_argument("--fresh-count", type=int, default=48)
    args = ap.parse_args()
    if args.mode == "repro":
        return do_repro()
    if args.mode == "time":
        return do_time()
    return do_run(args.fresh_count)


if __name__ == "__main__":
    raise SystemExit(main())
