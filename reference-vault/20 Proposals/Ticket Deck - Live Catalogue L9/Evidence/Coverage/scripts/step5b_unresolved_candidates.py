#!/usr/bin/env python3
"""L9 step 5b: add coverage candidates recovered from the unresolved-name searches.

Rule (narrow, same spirit as step 5):
  An explicit User/1 *Asset* result found by searching an unresolved historical
  display name, absent from the verified index, that is
    (a) Limited / LimitedUnique, or
    (b) a classic-identity pedestal hat (no restrictions + assetType 8 + off-sale,
        13+ digit (modern) IDs excluded),
  and is NOT a bundle, branded / IP / event / year item.

Merged with the step-5 rows; details verification still happens in step 6.
Writes raw/candidates_from_unresolved.json for audit.
"""
import csv
import json
import sys

sys.path.insert(0, "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/scripts")
import l9_common as C

RAWUNRES = C.RAW / "unresolved_search_pages.jsonl"
BASE = C.OUT / "coverage_candidates.csv"
AUDIT = C.RAW / "candidates_from_unresolved.json"

BRANDED = [
    "new year", "new years", "new year's", "new year’s", "lunar new year", "happy new year",
    "bloxcon", "nerf", "nfl", "super bowl", "adventure time", "hello kitty", "kung fu panda",
    "ksi", "why don", "legb", "how to train", "dragon 2", "scrooge", "mcduck", "chainsmokers",
    "camilo", "world builder", "winter games", "faberg", "international", "vancouver",
    "dover", "orlando", "detroit", "london", "uk maker", "video creator", "roblox 10th",
    "fill a", "8-bit jack", "turk", "argentina", "australia", "canada", "germany", "mexico",
    "peru", "turkey", "ukraine", "united kingdom", "vietnam", "patriots",
]
# Curated classic-identity vocabulary (the same collector language as step 5).
THEME = [
    "sparkle time", "sparkling", "bluesteel", "midnight", "antlers", "fedora", "domino",
    "dominus", "korblox", "clockwork", "federation", "phoenix", "bombastic",
    "peppermint", "headstack", "warthulu", "darcy", "bowler", "valkyrie",
    "time keeper", "eccentric", "palliolum",
]
# Narrow series that only read as classic collector stock when unnamed; keep out
# generic seasonal / novelty / article-colour items.
DROP_IF_ONLY = ["neon", "lucky", "panda", "hood", "hoodie", "sweater", "goggles",
                "glowsticks", "visor", "mask", "paintball", "eyes", "shades"]
# Podcast / creator tie-ins are still branded inventory even without a partner tag.
CREATOR_TIEIN = ["headphones and", "podcast", "show", "\"the ", "feat."]


def is_classic(aid):
    return len(str(aid)) < 13


def main():
    _, _, _, index_ids = C.load_index()
    picked = {}
    for rec in C.load_jsonl(RAWUNRES):
        if rec.get("status") != 200:
            continue
        for d in rec.get("data") or []:
            if d.get("creatorType") != "User" or str(d.get("creatorTargetId")) != "1":
                continue
            aid = str(d["id"])
            if aid in index_ids or (d.get("itemType") or "Asset") != "Asset":
                continue
            e = picked.setdefault(aid, {"d": d, "h": set()})
            e["h"].add(rec["hist_key"])

    rows = []
    for aid, e in picked.items():
        d = e["d"]
        restr = d.get("itemRestrictions") or []
        limited = [r for r in restr if r in ("Limited", "LimitedUnique")]
        atype = d.get("assetType")
        offsale = d.get("isOffSale")
        nm = (d.get("name") or "").lower()
        if limited:
            cls = limited[0]
            why = ("Limited/LimitedUnique official User/1 item absent from the verified index; "
                   "surfaced while resolving unresolved historical name(s) %s"
                   % ",".join(sorted(e["h"])))
        elif (not limited and (restr == ["Collectible"] and offsale is True
                                and atype in (8, 19, 42, 41, 43, 44))) or \
             (not limited and not restr and atype == 8 and offsale is True and is_classic(aid)):
            if any(b in nm for b in BRANDED):
                continue
            if "headphones and" in nm or "podcast" in nm:
                continue
            if restr != ["Collectible"]:
                hits = [t for t in THEME if t in nm]
                if not hits or ("neon" in nm and hits == ["neon"]):
                    continue
                if len(hits) == 1 and hits[0] in DROP_IF_ONLY and nm.count(" ") < 3:
                    continue
            cls = ""
            if restr == ["Collectible"]:
                why = ("Official off-sale Collectible (not Limited/Limited U) matching an "
                       "unresolved historical name; absent from the index; surfaced while "
                       "resolving %s" % ",".join(sorted(e["h"])))
            else:
                why = ("Classic off-sale pedestal hat of an unresolved historical family "
                       "(assetType 8, off-sale, pre-2013 ID space) absent from the index; "
                       "surfaced while resolving %s" % ",".join(sorted(e["h"])))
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
            "found_by_query": "unresolved_name_search:" + "|".join(sorted(e["h"])),
            "why_in_scope": why,
            "details_verified_utc": "",
            "details_sha256": "",
        })

    AUDIT.write_text(json.dumps(rows, indent=1), encoding="utf-8")

    base = list(csv.DictReader(open(BASE, encoding="utf-8")))
    have = {r["asset_id"] for r in base}
    merged = base + [r for r in rows if r["asset_id"] not in have]
    merged.sort(key=lambda r: (r["limited_class"] == "", int(r["asset_id"])))
    cols = ["asset_id", "name", "asset_type_id", "limited_class", "off_sale", "creator_type",
            "creator_id", "found_by_query", "why_in_scope", "details_verified_utc",
            "details_sha256"]
    with open(BASE, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        for r in merged:
            w.writerow(r)
    C.log("step5b: +%d unresolved-recovery candidates -> %d total (%d limited, %d off-sale classic)"
          % (len(merged) - len(base), len(merged),
             sum(1 for r in merged if r["limited_class"]),
             sum(1 for r in merged if not r["limited_class"])))


if __name__ == "__main__":
    main()
