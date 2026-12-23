#!/usr/bin/env python3
"""Step 3: Desktop batch-length sweep for W2 (Economy Balance R2b)."""
import argparse
import csv
import json
import statistics
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import run_balance as baseline  # noqa: E402
import tune_balance as tb  # noqa: E402

EXPECTED_TABLE_SHA = "0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc"
EXPECTED_BUILD_SHA = "7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31"

RATE = Fraction(16, 5)
GRADED_BATCHES = [12, 26, 38, 44, 60, 88, 132, 200, 400]
EXISTING_BATCHES = [12, 38, 200]
PROFILES = [("desk_collect", True), ("desk_sell", False)]
FRESH_SEEDS = list(range(905000, 905048))
HOLDOUT_SEEDS = list(range(784100, 784148))

LEVERS_BY_NAME = {l.name: l for l in tb.LEVERS}


def run_config(job):
    seed_set, lever_name, profile_name, hold, click_batch, seeds = job
    t0 = time.monotonic()
    lever = LEVERS_BY_NAME[lever_name]
    policy_name = f"{profile_name}_b{click_batch}"
    player = tb.Player(policy_name, RATE, click_batch, hold)
    rows = []
    for seed in seeds:
        r = tb.play(player, lever, seed)
        r["seedSet"] = seed_set
        r["clickBatch"] = click_batch
        rows.append(r)
    dt = time.monotonic() - t0
    return (seed_set, lever_name, profile_name, click_batch, policy_name, dt, rows)


def build_jobs(fresh_seeds):
    jobs = []
    # Fresh seed sweep: graded_earned_d18 (all 9 batches x 2 profiles)
    for click_batch in GRADED_BATCHES:
        for profile_name, hold in PROFILES:
            jobs.append(("fresh", "graded_earned_d18", profile_name, hold, click_batch, fresh_seeds))
    # Fresh seed control: existing (3 batches x 2 profiles)
    for click_batch in EXISTING_BATCHES:
        for profile_name, hold in PROFILES:
            jobs.append(("fresh", "existing", profile_name, hold, click_batch, fresh_seeds))
    # Holdout seed comparison: batch 38 only (both levers x 2 profiles)
    for lever_name in ("graded_earned_d18", "existing"):
        for profile_name, hold in PROFILES:
            jobs.append(("holdout", lever_name, profile_name, hold, 38, HOLDOUT_SEEDS))
    return jobs


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--time-one", action="store_true", help="Time one config (desk_collect_b88, fresh seeds) only.")
    parser.add_argument("--fresh-count", type=int, default=48, help="Number of fresh seeds starting at 905000.")
    parser.add_argument("--workers", type=int, default=3, help="Max worker processes (<= 3).")
    args = parser.parse_args()
    assert 1 <= args.workers <= 3

    t_start = time.monotonic()
    prov = baseline.prove_sources(baseline.BUILD, baseline.CLIENT)
    assert prov["buildSha256"] == EXPECTED_BUILD_SHA, prov["buildSha256"]
    assert prov["tableSha256"] == EXPECTED_TABLE_SHA, prov["tableSha256"]
    tb.controls()
    t_prov = time.monotonic() - t_start

    fresh_seeds = list(range(905000, 905000 + args.fresh_count))

    if args.time_one:
        job = ("fresh", "graded_earned_d18", "desk_collect", True, 88, fresh_seeds)
        _, _, _, _, policy_name, dt, rows = run_config(job)
        reached = sum(1 for r in rows if r["quoteSeconds"] is not None)
        print(json.dumps({
            "mode": "time-one",
            "policy": policy_name,
            "seeds": len(fresh_seeds),
            "reached": reached,
            "provenanceSeconds": round(t_prov, 3),
            "configSeconds": round(dt, 3),
            "projected28ConfigsSerialSeconds": round(dt * 28, 2),
            "projected28Configs3WorkersSeconds": round(dt * 28 / 3, 2),
        }, indent=2))
        return

    jobs = build_jobs(fresh_seeds)
    t_sim_start = time.monotonic()
    with ProcessPoolExecutor(max_workers=args.workers) as pool:
        results = list(pool.map(run_config, jobs))
    t_sim = time.monotonic() - t_sim_start

    # Write trials.jsonl in deterministic job order
    trials_path = HERE / "trials.jsonl"
    total_trials = 0
    with open(trials_path, "w", encoding="utf-8") as f:
        for _, _, _, _, _, _, rows in results:
            for r in rows:
                f.write(json.dumps(r) + "\n")
                total_trials += 1

    # Compute summary rows
    p50_sec_map = {}
    interim = []
    for seed_set, lever_name, profile_name, click_batch, policy_name, dt, rows in results:
        q_secs = [r["quoteSeconds"] for r in rows]
        p50_s = tb.percentile(q_secs, 0.5)
        p90_s = tb.percentile(q_secs, 0.9)
        reached = sum(1 for q in q_secs if q is not None)
        sec_per_open_vals = [r["quoteSeconds"] / r["opens"] for r in rows if r["quoteSeconds"] is not None and r["opens"] > 0]
        boost_share_vals = [r["boostTapsUsed"] / r["paidTaps"] for r in rows if r["paidTaps"] > 0]
        med_case_counts = [statistics.median(r["caseCounts"][j] for r in rows) for j in range(len(tb.PRICES))]
        p50_sec_map[(seed_set, lever_name, profile_name, click_batch)] = p50_s
        interim.append({
            "seedSet": seed_set,
            "lever": lever_name,
            "profile": profile_name,
            "policy": policy_name,
            "click_batch": click_batch,
            "reached": reached,
            "trials": len(rows),
            "p50_s": p50_s,
            "p90_s": p90_s,
            "median_opens": statistics.median(r["opens"] for r in rows),
            "median_seconds_per_open": statistics.median(sec_per_open_vals) if sec_per_open_vals else None,
            "median_boost_share": statistics.median(boost_share_vals) if boost_share_vals else None,
            "median_caseCounts": med_case_counts,
            "config_seconds": round(dt, 3),
        })

    # Write summary.csv
    summary_path = HERE / "summary.csv"
    fieldnames = [
        "seedSet",
        "lever",
        "policy",
        "click_batch",
        "reached",
        "trials",
        "p50_h",
        "p90_h",
        "median_opens",
        "median_seconds_per_open",
        "median_boost_share",
        "median_caseCounts",
        "pct_vs_b38",
    ]
    with open(summary_path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fieldnames)
        w.writeheader()
        for row in interim:
            base_s = p50_sec_map.get((row["seedSet"], row["lever"], row["profile"], 38))
            pct_vs_b38 = ((row["p50_s"] - base_s) / base_s * 100.0) if (row["p50_s"] is not None and base_s) else None
            w.writerow({
                "seedSet": row["seedSet"],
                "lever": row["lever"],
                "policy": row["policy"],
                "click_batch": row["click_batch"],
                "reached": row["reached"],
                "trials": row["trials"],
                "p50_h": f"{row['p50_s'] / 3600.0:.4f}" if row["p50_s"] is not None else "",
                "p90_h": f"{row['p90_s'] / 3600.0:.4f}" if row["p90_s"] is not None else "",
                "median_opens": row["median_opens"],
                "median_seconds_per_open": f"{row['median_seconds_per_open']:.4f}" if row["median_seconds_per_open"] is not None else "",
                "median_boost_share": f"{row['median_boost_share']:.4f}" if row["median_boost_share"] is not None else "",
                "median_caseCounts": json.dumps(row["median_caseCounts"]),
                "pct_vs_b38": f"{pct_vs_b38:+.2f}%" if pct_vs_b38 is not None else "",
            })

    total_elapsed = time.monotonic() - t_start
    meta = {
        "buildSha256": prov["buildSha256"],
        "tableSha256": prov["tableSha256"],
        "sourceSha256": prov["sourceSha256"],
        "workers": args.workers,
        "configs": len(jobs),
        "totalTrials": total_trials,
        "freshSeeds": [fresh_seeds[0], fresh_seeds[-1], len(fresh_seeds)],
        "holdoutSeeds": [HOLDOUT_SEEDS[0], HOLDOUT_SEEDS[-1], len(HOLDOUT_SEEDS)],
        "provenanceSeconds": round(t_prov, 3),
        "simulationWallSeconds": round(t_sim, 3),
        "totalElapsedSeconds": round(total_elapsed, 3),
        "perConfigSeconds": [
            {"seedSet": r[0], "lever": r[1], "policy": r[4], "seconds": round(r[5], 3)} for r in results
        ],
    }
    (HERE / "run_meta.json").write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({k: v for k, v in meta.items() if k != "perConfigSeconds"}, indent=2))


if __name__ == "__main__":
    main()
