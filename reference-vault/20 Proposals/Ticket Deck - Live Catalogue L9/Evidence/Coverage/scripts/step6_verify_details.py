#!/usr/bin/env python3
"""L9 step 6: confirm candidates through the single-asset details route.

GET https://economy.roblox.com/v2/assets/{id}/details must return
Creator.CreatorType=="User" and CreatorTargetId==1. Each response is checkpointed to
raw/asset_details.jsonl with sha256 + UTC, then written back into coverage_candidates.csv.
"""
import csv
import sys

sys.path.insert(0, "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/scripts")
import l9_common as C

RAW = C.RAW / "asset_details.jsonl"
CAND = C.OUT / "coverage_candidates.csv"


def main():
    with open(CAND, newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    done = {}
    for rec in C.load_jsonl(RAW):
        done[str(rec["asset_id"])] = rec
    pending = [r for r in rows if r["asset_id"] not in done]
    C.log("step6 details: %d candidates, %d checkpointed, %d pending"
          % (len(rows), len(done), len(pending)))

    state = {"last_t": 0.0}
    for i, r in enumerate(pending, 1):
        C.check_stop("step6 details %d/%d" % (i, len(pending)))
        aid = r["asset_id"]
        rec = C.fetch(C.DETAILS_URL.format(aid), C.DETAILS_MIN_INTERVAL, "details", state)
        rec["asset_id"] = aid
        rec["endpoint"] = "economy.roblox.com/v2/assets/{id}/details"
        C.append_jsonl(RAW, rec)
        done[aid] = rec
        b = rec.get("body") or {}
        creator = b.get("Creator") or {}
        C.log("  [%d/%d] %s status=%s name=%r creator=%s/%s type=%s limited=%s/%s"
              % (i, len(pending), aid, rec["status"], b.get("Name"),
                 creator.get("CreatorType"), creator.get("CreatorTargetId"),
                 b.get("AssetTypeId"), b.get("IsLimited"), b.get("IsLimitedUnique")))

    kept = []
    for r in rows:
        rec = done.get(r["asset_id"])
        b = (rec or {}).get("body") or {}
        creator = b.get("Creator") or {}
        ok = (rec and rec.get("status") == 200
              and creator.get("CreatorType") == "User"
              and str(creator.get("CreatorTargetId")) == "1")
        if not ok:
            C.log("DROP %s %r: details not User/1 (status=%s)"
                  % (r["asset_id"], r["name"], (rec or {}).get("status")))
            continue
        r["asset_type_id"] = str(b.get("AssetTypeId"))
        r["off_sale"] = "true" if b.get("IsForSale") is False else (
            "" if b.get("IsForSale") is None else "false")
        cls = ""
        if b.get("IsLimitedUnique"):
            cls = "LimitedUnique"
        elif b.get("IsLimited"):
            cls = "Limited"
        r["limited_class"] = cls
        r["details_verified_utc"] = rec["retrieved_utc"]
        r["details_sha256"] = rec["response_sha256"]
        kept.append(r)

    cols = ["asset_id", "name", "asset_type_id", "limited_class", "off_sale", "creator_type",
            "creator_id", "found_by_query", "why_in_scope", "details_verified_utc",
            "details_sha256"]
    with open(CAND, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        for r in kept:
            w.writerow(r)
    C.log("step6 done: kept %d/%d; stats=%s" % (len(kept), len(rows),
                                               __import__("json").dumps(C.STATS, sort_keys=True)))


if __name__ == "__main__":
    main()
