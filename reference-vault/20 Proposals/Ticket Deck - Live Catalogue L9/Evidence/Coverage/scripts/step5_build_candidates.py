#!/usr/bin/env python3
"""L9 step 5: build coverage_candidates.csv from User/1 search evidence.

Inclusion rule (deliberately narrow, to avoid re-litigating the L6 classification):
  A User/1 explicit Asset result found by an iconic-family keyword query that is
  (a) NOT in the verified index, and
  (b) either Limited/LimitedUnique, or a classic-identity pedestal hat
      (itemRestrictions empty + assetType 8 + isOffSale true + no 13+ digit ID),
  and which is not already a bundle or already covered.
Details verification happens in step 6.
"""
import csv
import json
import sys

sys.path.insert(0, "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/scripts")
import l9_common as C

RAW = C.RAW / "search_pages.jsonl"
OUTP = C.OUT / "coverage_candidates.csv"
PENDING = C.RAW / "candidates_pending_details.csv"

QUERIES = [
    "kw_dominus", "kw_valkyrie", "kw_domino", "kw_sparkle_time", "kw_federation",
    "kw_antlers", "kw_clockwork", "kw_korblox", "kw_ban_hammer", "kw_admin",
    "kw_tablet", "kw_intern", "kw_bloxy", "kw_eggmin", "kw_fedora",
]
HIGH_VALUE = {"kw_dominus", "kw_valkyrie", "kw_domino", "kw_sparkle_time",
              "kw_federation", "kw_antlers", "kw_clockwork", "kw_korblox"}

# Curated: an unseen name must read like a historic collectors' accessory, not a
# branded / licensed / event / series item. Brands and IP are excluded on principle.
THEME = [
    "sparkle time", "sparkling", "bluesteel", "midnight", "ghost", "antlers", "fedora",
    "domino", "dominus", "korblox", "pirate", "wizard", "archer", "knight", "clockwork",
    "time keeper", "harlequin", "jester", "magician", "eccentric", "lucky",
]
BRANDED = [
    "new year", "new york", "new england", "new orleans", "nfl", "super bowl", "bloxcon",
    "adventure time", "winter games", "patriots", "saints", "giants", "jets", "fabergegg",
    "faberg", "egg", "valkyrie", "new bunny", "new leaf", "new neons",
]


def is_new_id(aid):
    """IDs with 13+ digits are modern/recent uploads, not classic catalogue stock."""
    return len(str(aid)) < 13


def main():
    _, _, _, index_ids = C.load_index()
    hits = {}
    for rec in C.load_jsonl(RAW):
        if rec.get("status") != 200 or rec["query_key"] not in QUERIES:
            continue
        for d in rec.get("data") or []:
            if d.get("creatorType") != "User" or str(d.get("creatorTargetId")) != "1":
                continue
            aid = str(d["id"])
            if aid in index_ids:
                continue
            e = hits.setdefault(aid, {"d": d, "q": set()})
            e["q"].add(rec["query_key"])

    rows = []
    for aid, e in hits.items():
        d = e["d"]
        if (d.get("itemType") or "Asset") != "Asset":
            continue
        restr = d.get("itemRestrictions") or []
        limited = [r for r in restr if r in ("Limited", "LimitedUnique")]
        atype = d.get("assetType")
        offsale = d.get("isOffSale")
        q = sorted(e["q"])
        if limited:
            cls = limited[0]
            why = ("Limited/LimitedUnique official User/1 item absent from the verified index; "
                   "found by iconic-family keyword search %s" % ",".join(q))
        elif (not restr and atype == 8 and offsale is True and (not HIGH_VALUE or is_new_id(aid))
              and (set(q) & HIGH_VALUE)):
            nm = (d.get("name") or "").lower()
            if any(b in nm for b in BRANDED):
                continue
            if not any(t in nm for t in THEME):
                continue
            cls = ""
            why = ""
        else:
            continue
        rows.append({
            "asset_id": aid,
            "name": d.get("name") or "",
            "asset_type_id": "" if atype is None else str(atype),
            "limited_class": cls,
            "off_sale": "" if offsale is None else ("true" if offsale else "false"),
            "creator_type": d.get("creatorType"),
            "creator_id": str(d.get("creatorTargetId")),
            "found_by_query": "|".join(q),
            "why_in_scope": why if limited else (
                "Curated thematic off-sale pedestal hat (assetType 8, no restrictions, no price, "
                "no resale) absent from the index; classic collector styling; found by %s"
                % ",".join(q)),
            "details_verified_utc": "",
            "details_sha256": "",
        })

    rows.sort(key=lambda r: (r["limited_class"] == "", int(r["asset_id"])))
    cols = ["asset_id", "name", "asset_type_id", "limited_class", "off_sale", "creator_type",
            "creator_id", "found_by_query", "why_in_scope", "details_verified_utc",
            "details_sha256"]
    with open(OUTP, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        for r in rows:
            w.writerow(r)
    with open(PENDING, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["asset_id"])
        for r in rows:
            w.writerow([r["asset_id"]])
    C.log("step5 candidates: %d rows (%d limited, %d off-sale classic) -> %s"
          % (len(rows), sum(1 for r in rows if r["limited_class"]),
             sum(1 for r in rows if not r["limited_class"]), OUTP.name))


if __name__ == "__main__":
    main()
