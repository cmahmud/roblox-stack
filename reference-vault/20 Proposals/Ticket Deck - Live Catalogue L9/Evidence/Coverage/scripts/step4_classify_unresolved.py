#!/usr/bin/env python3
"""L9 step 4: classify each unresolved historical row from its search checkpoint.

Never writes the index. Candidates are evidence-only.
Classes:
  exact_name_user1_match - a User/1 result whose name equals the historical name (case-insensitive)
  multiple_matches       - 2+ User/1 exact-name results
  bundle_only            - exact-name hit exists only as itemType=Bundle
  no_user1_match         - no User/1 exact-name result (custom/game-only or UGC-held name)
"""
import json
import sys

sys.path.insert(0, "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/scripts")
import l9_common as C

RAW = C.RAW / "unresolved_search_pages.jsonl"
OUTP = C.RAW / "unresolved_classified.json"


def norm(s):
    s = (s or "").strip().lower().replace("\u2019", "'").replace("\u2018", "'")
    s = s.replace("\u2026", "").replace("[partial read]", " ")
    return " ".join(s.split())


def load_candidate_ids():
    """IDs already proposed as coverage candidates (step 5 / 5b) - evidence, not index merges."""
    import csv
    p = C.OUT / "coverage_candidates.csv"
    if not p.exists():
        return set()
    return {r["asset_id"] for r in csv.DictReader(open(p, encoding="utf-8"))}


def main():
    _, _, unresolved, index_ids = C.load_index()
    pages = C.load_jsonl(RAW)
    by_key = {}
    for rec in pages:
        by_key.setdefault(rec["hist_key"], []).append(rec)

    import csv
    from step2_unresolved_search import clean_name

    results = []
    covered = load_candidate_ids()
    for row in unresolved:
        key = row["catalogue_key"]
        q = clean_name(row["item_name"])
        recs = sorted(by_key.get(key, []), key=lambda r: r["page_num"])
        u1 = []
        for r in recs:
            if r.get("status") != 200:
                continue
            for d in r.get("data") or []:
                if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                    u1.append(d)
        # dedupe by id
        seen = {}
        for d in u1:
            seen[str(d["id"])] = d
        u1 = list(seen.values())

        truncated = ("\u2026" in (row["item_name"] or "")) or ("[partial" in (row["item_name"] or ""))
        exact = [d for d in u1 if norm(d.get("name")) == norm(q)] if q and not truncated else []
        items = [d for d in exact if (d.get("itemType") or "Asset") == "Asset"]
        bundles = [d for d in exact if (d.get("itemType") or "") == "Bundle"]

        if not q:
            cls = "no_user1_match"
            exact, items, bundles = [], [], []
        elif len(items) >= 2:  # noqa: SIM108 - explicit class order
            cls = "multiple_matches"
        elif len(items) == 1:
            cls = "exact_name_user1_match"
        elif bundles:
            cls = "bundle_only"
        else:
            cls = "no_user1_match"

        results.append({
            "hist_key": key,
            "historical_display_name": row["item_name"],
            "query_used": q,
            "classification": cls,
            "pages": len(recs),
            "u1_results": len(u1),
            "item_candidates": [
                {"id": str(d["id"]), "name": d.get("name"), "assetType": d.get("assetType"),
                 "itemRestrictions": d.get("itemRestrictions") or [], "price": d.get("price"),
                 "isOffSale": d.get("isOffSale"), "in_index": str(d["id"]) in index_ids,
                 "coverage_candidate": str(d["id"]) in covered}
                for d in items],
            "bundle_candidates": [
                {"id": str(d["id"]), "name": d.get("name"), "price": d.get("price"),
                 "in_index": str(d["id"]) in index_ids} for d in bundles],
            "near_names": [d.get("name") for d in u1 if q and norm(q) in norm(d.get("name"))][:6],
            "statuses": sorted({r.get("status") for r in recs}),
        })

    with open(OUTP, "w", encoding="utf-8") as f:
        json.dump(results, f, indent=1, ensure_ascii=False)

    from collections import Counter
    c = Counter(r["classification"] for r in results)
    C.log("step4 classify: %d rows %s" % (len(results), dict(c)))
    for r in results:
        if r["item_candidates"]:
            for cnd in r["item_candidates"]:
                C.log("  CAND %s %r -> %s %r idx=%s cand=%s %s"
                      % (r["hist_key"], r["historical_display_name"], cnd["id"], cnd["name"],
                         cnd["in_index"], cnd["coverage_candidate"],
                         ",".join(cnd["itemRestrictions"])))


if __name__ == "__main__":
    main()
