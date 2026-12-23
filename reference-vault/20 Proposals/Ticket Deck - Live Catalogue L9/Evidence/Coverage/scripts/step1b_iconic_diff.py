#!/usr/bin/env python3
"""L9 step 1b: diff iconic keyword sweep results against the verified index.

Reports User/1 items that are Limited/LimitedU (itemRestrictions) or explicit off-sale
significant items and are NOT in the verified index.
"""
import json
import sys

sys.path.insert(0, "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/scripts")
import l9_common as C

RAW = C.RAW / "search_pages.jsonl"


def main():
    _, _, _, index_ids = C.load_index()
    seen = {}
    for rec in C.load_jsonl(RAW):
        if rec.get("status") != 200:
            continue
        for d in rec.get("data") or []:
            if d.get("creatorType") != "User" or str(d.get("creatorTargetId")) != "1":
                continue
            aid = str(d.get("id"))
            if aid in seen:
                seen[aid]["found_by"].append(rec["query_key"])
                continue
            seen[aid] = {
                "id": aid,
                "name": d.get("name"),
                "assetType": d.get("assetType"),
                "itemType": d.get("itemType"),
                "price": d.get("price"),
                "lowestPrice": d.get("lowestPrice"),
                "lowestResalePrice": d.get("lowestResalePrice"),
                "itemRestrictions": d.get("itemRestrictions") or [],
                "isOffSale": d.get("isOffSale"),
                "creatorName": d.get("creatorName"),
                "found_by": [rec["query_key"]],
            }

    missing = {k: v for k, v in seen.items() if k not in index_ids}
    restricted = {k: v for k, v in missing.items()
                  if any(r in ("Limited", "LimitedUnique") for r in v["itemRestrictions"])}
    offsale = {k: v for k, v in missing.items()
               if v.get("isOffSale") is True or (v.get("price") is None and v.get("lowestPrice") is None)}

    print("swept_user1_ids=%d in_index=%d missing=%d restricted_missing=%d offsale_or_unpriced_missing=%d"
          % (len(seen), len(seen) - len(missing), len(missing), len(restricted), len(offsale)))
    print("\n-- MISSING + Limited/LimitedU --")
    for k in sorted(restricted, key=lambda x: int(x)):
        v = restricted[k]
        print("%s | %s | at=%s | %s | offsale=%s price=%s resale=%s | %s"
              % (k, v["name"], v["assetType"], ",".join(v["itemRestrictions"]),
                 v["isOffSale"], v["price"], v["lowestResalePrice"], ",".join(sorted(v["found_by"]))))
    print("\n-- MISSING other (offsale/unpriced) --")
    for k in sorted(set(offsale) - set(restricted), key=lambda x: int(x)):
        v = offsale[k]
        print("%s | %s | at=%s | %s | offsale=%s price=%s | %s"
              % (k, v["name"], v["assetType"], ",".join(v["itemRestrictions"]),
                 v["isOffSale"], v["price"], ",".join(sorted(v["found_by"]))))
    with open(C.RAW / "iconic_missing.json", "w", encoding="utf-8") as f:
        json.dump({"missing": missing, "restricted": list(restricted), "offsale": list(offsale)},
                  f, indent=1, sort_keys=True)


if __name__ == "__main__":
    main()
