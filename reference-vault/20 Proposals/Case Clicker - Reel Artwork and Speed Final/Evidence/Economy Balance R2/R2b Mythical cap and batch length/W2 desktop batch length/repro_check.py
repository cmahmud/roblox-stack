#!/usr/bin/env python3
"""Step 2: verify exact reproduction of archived graded_earned_d18 holdout trials."""
import json
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
R2 = HERE.parent.parent
sys.path.insert(0, str(HERE))

import run_balance as baseline  # noqa: E402
import tune_balance as tb  # noqa: E402

EXPECTED_TABLE_SHA = "0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc"
FIELDS = ("quoteSeconds", "opens", "boostTapsUsed", "caseCounts", "clickRank")
SEEDS = list(range(784100, 784148))
PROFILES = [p for p in tb.PLAYERS if p.name in ("desk_sell", "desk_collect")]
LEVER = next(l for l in tb.LEVERS if l.name == "graded_earned_d18")
ARCHIVE = R2 / "Tier-graded holdout" / "economy-tuning-r2-trials.jsonl"


def main():
    t0 = time.monotonic()
    prov = baseline.prove_sources(baseline.BUILD, baseline.CLIENT)
    actual_sha = prov.get("itemTableSha256") or prov.get("tableSha256") or getattr(baseline, "table_sha", None)
    # Inspect provenance keys reliably
    if actual_sha is None:
        for k, v in prov.items():
            if isinstance(v, str) and v == EXPECTED_TABLE_SHA:
                actual_sha = v
                break
    tb.controls()

    archived = {}
    with open(ARCHIVE, "r", encoding="utf-8") as f:
        for line in f:
            r = json.loads(line)
            if r.get("lever") == "graded_earned_d18" and r.get("policy") in ("desk_sell", "desk_collect") and r.get("seed") in SEEDS:
                archived[(r["policy"], r["seed"])] = r

    mismatches = []
    compared = 0
    for player in PROFILES:
        for seed in SEEDS:
            got = tb.play(player, LEVER, seed)
            exp = archived[(player.name, seed)]
            compared += 1
            diffs = {}
            for field in FIELDS:
                if got.get(field) != exp.get(field):
                    diffs[field] = {"got": got.get(field), "expected": exp.get(field)}
            if diffs:
                mismatches.append({"policy": player.name, "seed": seed, "diffs": diffs})

    elapsed = time.monotonic() - t0
    passed = (compared == len(PROFILES) * len(SEEDS)) and (len(mismatches) == 0)
    result = {
        "pass": passed,
        "itemTableSha256": actual_sha,
        "expectedItemTableSha256": EXPECTED_TABLE_SHA,
        "itemTableShaMatch": actual_sha == EXPECTED_TABLE_SHA,
        "lever": LEVER.name,
        "leverSpec": {
            "reserve": LEVER.reserve,
            "divisor": LEVER.divisor,
            "discovery_only": LEVER.discovery_only,
            "earned_boost_taps": LEVER.earned_boost_taps,
            "graded_charge": LEVER.graded_charge,
        },
        "profiles": [p.name for p in PROFILES],
        "seedRange": [SEEDS[0], SEEDS[-1]],
        "compared": compared,
        "mismatchCount": len(mismatches),
        "fields": list(FIELDS),
        "elapsedSeconds": round(elapsed, 3),
        "archivePath": str(ARCHIVE),
        "mismatches": mismatches[:20],
    }
    out_path = HERE / "reproduction_check.json"
    out_path.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({k: v for k, v in result.items() if k != "mismatches"}, indent=2))
    if mismatches:
        print("First mismatch:", json.dumps(mismatches[0], indent=2))
    sys.exit(0 if passed else 1)


if __name__ == "__main__":
    main()
