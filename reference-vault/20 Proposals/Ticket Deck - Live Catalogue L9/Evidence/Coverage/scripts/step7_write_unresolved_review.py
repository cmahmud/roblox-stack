#!/usr/bin/env python3
"""L9 step 7: write unresolved_review.csv (71 rows) from the classification checkpoint.

Evidence-only. Never merges into the index, never invents an ID for a name whose
identity is not confirmed by an exact User/1 search hit plus an economy details check.
"""
import csv
import json
import sys
import time

import l9_common as C

sys.path.insert(0, "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/scripts")
import l9_common as C

CLASSIFIED = C.RAW / "unresolved_classified.json"
REVIEW_DETAILS = C.RAW / "unresolved_name_details.jsonl"
DETAILS = C.RAW / "asset_details.jsonl"
CAND = C.OUT / "coverage_candidates.csv"
OUTP = C.OUT / "unresolved_review.csv"

COLS = ["hist_key", "historical_display_name", "classification", "candidate_asset_ids",
        "candidate_names", "evidence", "recommendation"]

# Historical rows whose own provenance note says the name is unverified / possibly custom
# or game-only. An official name twin is not proof of the historical item's identity.
CAUTIOUS_ZERO_RESULT = {"HIST-050", "HIST-056", "HIST-070", "HIST-102"}


def main():
    classified = json.load(open(CLASSIFIED, encoding="utf-8"))
    details = {}
    for rec in C.load_jsonl(DETAILS):
        details[str(rec["asset_id"])] = rec
    cand = {r["asset_id"]: r for r in csv.DictReader(open(CAND, encoding="utf-8"))}
    _, _, unresolved, index_ids = C.load_index()

    # Details checks for exact-name hits that no candidate row has covered yet.
    wanted = []
    for c in classified:
        for cand_item in c["item_candidates"]:
            aid = cand_item["id"]
            if aid not in details and aid not in cand and aid not in wanted:
                wanted.append(aid)
    for rec in C.load_jsonl(REVIEW_DETAILS):
        details.setdefault(str(rec["asset_id"]), rec)
    wanted = [a for a in wanted if a not in details]
    state = {"last_t": 0.0}
    for n, aid in enumerate(wanted, 1):
        C.check_stop("step7 details %d/%d" % (n, len(wanted)))
        rec = C.fetch(C.DETAILS_URL.format(aid), C.DETAILS_MIN_INTERVAL, "details", state)
        rec["asset_id"] = aid
        rec["endpoint"] = "economy.roblox.com/v2/assets/{id}/details"
        C.append_jsonl(REVIEW_DETAILS, rec)
        details[aid] = rec
        b = rec.get("body") or {}
        C.log("  review details [%d/%d] %s status=%s name=%r forSale=%s limited=%s/%s"
              % (n, len(wanted), aid, rec["status"], b.get("Name"), b.get("IsForSale"),
                 b.get("IsLimited"), b.get("IsLimitedUnique")))
    notes = {r["catalogue_key"]: (r.get("notes") or "") for r in unresolved}

    rows = []
    for c in classified:
        key = c["hist_key"]
        cls = c["classification"]
        ids, names, ev = [], [], []
        ev.append("query=%r pages=%d u1_results=%d"
                  % (c["query_used"], c["pages"], c["u1_results"]))
        if c["statuses"]:
            ev.append("status=%s" % ",".join(str(s) for s in c["statuses"]))

        if cls in ("exact_name_user1_match", "multiple_matches"):
            for cand_item in c["item_candidates"]:
                aid = cand_item["id"]
                ids.append(aid)
                names.append(cand_item["name"])
                d = details.get(aid)
                if d:
                    b = d.get("body") or {}
                    cr = b.get("Creator") or {}
                    ev.append("%s details %s: creator=%s/%s type=%s limited=%s/%s forSale=%s sha=%s"
                              % (aid, d["retrieved_utc"], cr.get("CreatorType"),
                                 cr.get("CreatorTargetId"), b.get("AssetTypeId"),
                                 b.get("IsLimited"), b.get("IsLimitedUnique"), b.get("IsForSale"),
                                 d["response_sha256"][:16]))
                else:
                    ev.append("%s details not re-fetched (search-hit identity only)" % aid)

        if cls == "exact_name_user1_match":
            aid = ids[0]
            in_index = c["item_candidates"][0].get("in_index")
            restricted = c["item_candidates"][0].get("itemRestrictions") or []
            if in_index:
                rec = ("Name resolves to an official User/1 asset already present in the index "
                       "under another key; link the alias to %s. No new row." % aid)
            elif aid in cand:
                rec = ("Proposed as a coverage candidate (%s, %s) in coverage_candidates.csv; "
                       "owner review decides whether to add a verified row." % (aid, ",".join(restricted)))
            else:
                d = details.get(aid) or {}
                b = d.get("body") or {}
                rec = ("Exact-name official User/1 twin confirmed (%s, forSale=%s, limited=%s/%s) but it "
                       "is neither a Limited nor a classic off-sale pedestal item; not proposed. Keep "
                       "this historical row unresolved - a tile label does not prove it is that asset."
                       % (aid, b.get("IsForSale"), b.get("IsLimited"), b.get("IsLimitedUnique")))
        elif cls == "multiple_matches":
            rec = ("Two official User/1 assets share the exact name; both proposed as candidates "
                   "pending an owner decision on which (if either) the historical tile shows. Do not "
                   "pick one silently.")
        elif cls == "bundle_only":
            for b in c["bundle_candidates"]:
                ids.append(b["id"])
                names.append(b["name"])
            rec = ("Exact name exists only as a User/1 *Bundle*, and bundles are out of scope for an "
                   "asset-level catalogue. Leave unresolved / record as bundle-only reference.")
            ev.append("bundle ids=%s" % ",".join(b["id"] for b in c["bundle_candidates"]))
        else:
            if key in CAUTIOUS_ZERO_RESULT:
                rec = ("Printable query returns no User/1 result (name too short, truncated in the "
                       "record, or not a catalogue asset name). Historical tile remains unverifiable "
                       "from official search; do not guess an ID.")
            else:
                rec = ("No User/1 asset with this exact name found in the bounded official search. "
                       "Keep unresolved - likely a renamed/removed record, a game-only tile label, or "
                       "a name that differs from the official listing. Do not force a near-match.")
            if c.get("near_names"):
                ev.append("near_names=%s" % " | ".join(n for n in c["near_names"][:4] if n))

        note = (notes.get(key) or "").strip()
        if note and cls in ("no_user1_match", "bundle_only"):
            ev.append("row_note=%s" % (note[:150]))

        rows.append({
            "hist_key": key,
            "historical_display_name": c["historical_display_name"],
            "classification": cls,
            "candidate_asset_ids": "|".join(ids),
            "candidate_names": "|".join(n for n in names),
            "evidence": "; ".join(ev),
            "recommendation": rec,
        })

    with open(OUTP, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=COLS)
        w.writeheader()
        for r in rows:
            w.writerow(r)
    from collections import Counter
    C.log("step7 unresolved_review: %d rows %s" % (len(rows), dict(Counter(r["classification"] for r in rows))))


if __name__ == "__main__":
    main()
