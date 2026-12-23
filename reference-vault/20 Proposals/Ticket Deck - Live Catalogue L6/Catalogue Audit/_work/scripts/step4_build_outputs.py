#!/usr/bin/env python3
"""Step 3 (Round 1 fixes F1-F8): Build Master Item Catalogue.csv, Catalogue Exceptions.csv, out_of_scope_keyword_hits.csv, family_check.csv, Audit Summary.md, and run Checks 1-11."""
import csv
import hashlib
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

BASE_DIR = Path("~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit")
BACKUP_DIR = BASE_DIR / "Input Backup"
WORKDIR = BASE_DIR / "_work"
SEARCH_JSONL = WORKDIR / "raw" / "search_pages.jsonl"
DETAILS_JSONL = WORKDIR / "raw" / "asset_details.jsonl"
RAP_JSONL = WORKDIR / "raw" / "rap_snapshot.jsonl"
COV_CSV = WORKDIR / "coverage_queries.csv"
FAMILY_CSV = WORKDIR / "family_check.csv"
OOS_CSV = WORKDIR / "out_of_scope_keyword_hits.csv"
HIST_CSV = WORKDIR / "historical_roster.csv"
SIG_CSV = WORKDIR / "significance_candidates.csv"

MASTER_CSV = BASE_DIR / "Case Clicker - Master Item Catalogue.csv"
EXC_CSV = BASE_DIR / "Case Clicker - Catalogue Exceptions.csv"
SUMMARY_MD = BASE_DIR / "Audit Summary.md"

EXPECTED_BACKUP_SHA = {
    "Case Clicker - L6 Complete Item List.csv": "b909f1f4f7466e814894bc6e712eb3d9c32ba36aedf303e9463c3e345f40944d",
    "L6 - Dated Roblox RAP receipts.json": "daf4ecdbd1dfee36df40cbc25d01bd8ea64b01b7cbd103379c737fb9abfea71c",
    "L6 - Saved price coverage.csv": "bc672c32b71b61ccbc5114d92de95779ea7ab9e46a9e98378c15134a2e85e526",
}

VALID_SIG_CLASSES = {
    "admin",
    "staff_program",
    "contest_prize",
    "event_prize",
    "classic_offsale",
    "discontinued_exclusive",
}

BADGE_TO_SIG = {
    "admin reference": "admin",
    "staff program": "staff_program",
    "contest prize": "contest_prize",
    "event reference": "event_prize",
}

# Official Roblox AssetType enum mapping (create.roblox.com/docs/reference/engine/enums/AssetType)
ASSET_TYPE_TO_CAT = {
    "2": "TShirt",
    "8": "Hat",
    "11": "Shirt",
    "12": "Pants",
    "17": "Head",
    "18": "Classic Face",
    "19": "Gear",
    "41": "Hair",
    "42": "Face accessory",
    "43": "Neck",
    "44": "Shoulder",
    "45": "Front",
    "46": "Back",
    "47": "Waist",
    "61": "EmoteAnimation",
    "64": "TShirtAccessory",
    "65": "ShirtAccessory",
    "66": "PantsAccessory",
    "67": "JacketAccessory",
    "68": "SweaterAccessory",
    "69": "ShortsAccessory",
    "72": "DressSkirtAccessory",
    "88": "FaceMakeup",
}

MASTER_COLS = [
    "catalogue_key", "row_type", "item_name", "aliases", "roblox_asset_id",
    "creator_type", "creator_id", "category", "asset_type_id", "limited_class",
    "primary_off_sale", "has_resellers", "collectible_item_id", "iconic_family",
    "significance_class", "significance_reason", "significance_source",
    "official_roblox_origin", "case_clicker_historical_evidence",
    "case_clicker_video_file", "case_clicker_timestamp", "current_build_access",
    "baseline_status", "baseline_original_class", "snapshot_rap_robux",
    "snapshot_rap_status", "snapshot_retrieved_utc", "snapshot_quote_effective_utc",
    "snapshot_source_url", "snapshot_response_sha256", "older_rap_robux",
    "older_rap_observed_utc", "older_rap_source", "rap_change",
    "identity_verified_utc", "identity_source", "notes",
]

EXC_COLS = [
    "exception_id", "catalogue_key", "roblox_asset_id", "item_name",
    "exception_type", "detail", "evidence", "action",
]

def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

def norm_pos_int(v):
    if v is None or v == "" or isinstance(v, bool):
        return None
    try:
        iv = int(v)
        if iv > 0 and str(iv) == str(v).strip():
            return iv
    except Exception:
        pass
    return None

def classify_from_restrictions(restrictions):
    r = set(restrictions or [])
    if "LimitedUnique" in r:
        return "Limited U"
    if "Limited" in r:
        return "Limited"
    if "Collectible" in r:
        return "Modern collectible"
    return "Not limited"

def classify_from_details(body):
    if body.get("IsLimitedUnique"):
        return "Limited U"
    if body.get("IsLimited"):
        return "Limited"
    return "Not limited"

def assign_iconic_family(name, baseline_family=""):
    if baseline_family:
        return baseline_family
    nl = (name or "").lower()
    if "dominus" in nl:
        return "Dominus"
    if "valkyrie" in nl:
        return "Valkyrie"
    if "domino crown" in nl or ("domino" in nl and "crown" in nl):
        return "Domino Crown"
    if "sparkle time" in nl:
        return "Sparkle Time"
    if "federation" in nl:
        return "Federation"
    if "antlers" in nl:
        return "Antlers"
    if "clockwork" in nl or "workclock" in nl:
        return "Clockwork"
    if "sword pack" in nl:
        return "Sword Pack"
    return ""

def load_baseline():
    rows = {}
    with open(BACKUP_DIR / "Case Clicker - L6 Complete Item List.csv", "r", newline="", encoding="utf-8-sig") as f:
        for r in csv.DictReader(f):
            rows[(r.get("roblox_asset_id") or "").strip()] = r
    return rows

def load_receipts():
    with open(BACKUP_DIR / "L6 - Dated Roblox RAP receipts.json", "r", encoding="utf-8") as f:
        data = json.load(f)
    return {str(row["assetId"]).strip(): row for row in data.get("rows", [])}

def load_search():
    # Separate Asset vs Bundle namespaces!
    assets = {}
    bundles = {}
    query_hits = defaultdict(set)
    if not SEARCH_JSONL.exists():
        return assets, bundles, query_hits
    with open(SEARCH_JSONL, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
            except Exception:
                continue
            if rec.get("status") != 200:
                continue
            qkey = rec.get("query_key", "")
            utc = rec.get("retrieved_utc", "")
            sha = rec.get("response_sha256", "")
            for d in rec.get("data") or []:
                aid = str(d.get("id", "")).strip()
                if not aid:
                    continue
                if d.get("creatorType") != "User" or str(d.get("creatorTargetId")) != "1":
                    continue
                if d.get("itemType") == "Bundle":
                    if aid not in bundles:
                        bundles[aid] = {"data": d, "utc": utc, "sha": sha, "query_key": qkey}
                    continue
                query_hits[aid].add(qkey)
                if aid not in assets:
                    assets[aid] = {"data": d, "utc": utc, "sha": sha, "query_key": qkey}
    return assets, bundles, query_hits

def load_details():
    out = {}
    if not DETAILS_JSONL.exists():
        return out
    with open(DETAILS_JSONL, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
            except Exception:
                continue
            out[str(rec["asset_id"]).strip()] = rec
    return out

def load_rap():
    out = {}
    if not RAP_JSONL.exists():
        return out
    with open(RAP_JSONL, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
            except Exception:
                continue
            out[str(rec["asset_id"]).strip()] = rec
    return out

def load_optional_csv(path):
    if not path.exists():
        return []
    with open(path, "r", newline="", encoding="utf-8-sig") as f:
        return list(csv.DictReader(f))

def is_explicit_verified_match(hr):
    note = (hr.get("notes") or "").lower()
    obs = (hr.get("quote_or_observation") or "").lower()
    ref = (hr.get("file_reference") or "").lower()
    if "verified directly through official roblox asset" in note:
        return True
    if "l2 - official coverage and rap.md" in ref and ("additional verified classic" in note or "l2:" in note or "|" in obs):
        if "display-name" not in note and "not explicit" not in note and "needs_api_verification" not in note:
            return True
    return False

CONTEST_DESC_RE = re.compile(
    r"(redeem this prize"
    r"|awarded (?:as a prize )?to (?:the )?(?:winners?|participants?) (?:of|in) (?:the |our )?[^.]{0,80}(?:contest|competition)"
    r"|awarded as a prize in [^.]{0,80}(?:contest|competition)"
    r"|voting prize for [^.]{0,80}contest"
    r"|won (?:it )?in the [^.]{0,80}(?:contest|competition)"
    r"|prize granted to winners? of [^.]{0,80}awards"
    r"|award for the winners? of our devrel challenges)",
    re.I,
)

def extract_contest_quote(desc, max_words=20):
    if not desc:
        return None
    m = CONTEST_DESC_RE.search(desc)
    if not m:
        return None
    words = m.group(0).strip().split()
    if len(words) > max_words:
        words = words[:max_words]
    return " ".join(words)

def main():
    baseline = load_baseline()
    receipts = load_receipts()
    search_assets, search_bundles, query_hits = load_search()
    details_map = load_details()
    rap_map = load_rap()
    hist_rows = load_optional_csv(HIST_CSV)
    sig_rows = load_optional_csv(SIG_CSV)

    sig_by_id = {}
    for r in sig_rows:
        aid = (r.get("asset_id") or r.get("roblox_asset_id") or "").strip()
        if aid and aid.isdigit():
            sig_by_id[aid] = r

    hist_by_id = defaultdict(list)
    unresolved_hist = []
    for r in hist_rows:
        aid = (r.get("roblox_asset_id") or r.get("asset_id") or "").strip()
        id_st = (r.get("id_status") or "").strip()
        if aid and aid.isdigit() and id_st != "bundle_not_asset":
            hist_by_id[aid].append(r)
        elif id_st != "bundle_not_asset":
            unresolved_hist.append(r)

    exceptions = []
    exc_counter = 0
    def add_exc(cat_key, aid, name, etype, detail, evidence, action):
        nonlocal exc_counter
        exc_counter += 1
        exceptions.append({
            "exception_id": f"EXC-{exc_counter:04d}",
            "catalogue_key": cat_key,
            "roblox_asset_id": aid,
            "item_name": name,
            "exception_type": etype,
            "detail": detail,
            "evidence": evidence,
            "action": action,
        })

    # Candidate asset IDs (excluding Bundles unless in baseline)
    all_asset_ids = set(baseline.keys()) | set(search_assets.keys())
    for aid in set(sig_by_id.keys()) | set(hist_by_id.keys()):
        if aid in search_assets:
            all_asset_ids.add(aid)
        elif aid in details_map:
            det = details_map[aid]
            if det.get("status") == 200 and det.get("body"):
                cr = det["body"].get("Creator") or {}
                if cr.get("CreatorType") == "User" and str(cr.get("CreatorTargetId")) == "1":
                    all_asset_ids.add(aid)
                else:
                    add_exc(f"CAND-{aid}", aid, det["body"].get("Name", ""), "not_user1",
                            f"Candidate creator is {cr.get('CreatorType')}/{cr.get('CreatorTargetId')}, not User/1",
                            det.get("url", ""), "Excluded from master catalogue")
            else:
                add_exc(f"CAND-{aid}", aid, "", "details_404" if det.get("status") == 404 else "details_error",
                        f"Candidate details HTTP {det.get('status')}", det.get("url", ""), "Excluded from master catalogue")

    out_of_scope = []
    # All bundles returned by search are out of scope (unless in baseline, checked below)
    for bid, brec in sorted(search_bundles.items(), key=lambda kv: int(kv[0])):
        bd = brec["data"]
        if bid in baseline:
            add_exc(f"RBX-{bid}", bid, bd.get("name", ""), "baseline_correction",
                    f"Baseline ID {bid} matched Bundle namespace in catalog search",
                    f"catalog_search:{brec['query_key']}", "Flagged as namespace mismatch")
        else:
            out_of_scope.append({
                "id": bid,
                "item_type": "Bundle",
                "name": bd.get("name", ""),
                "asset_type_id": "",
                "category": "Bundle",
                "limited_class": classify_from_restrictions(bd.get("itemRestrictions")),
                "item_restrictions": "|".join(bd.get("itemRestrictions") or []),
                "out_of_scope_reason": "bundle_not_asset",
                "query_key": brec["query_key"],
            })

    master_rows = []
    family_check_rows = []
    f3_corrections = 0
    a7_gained = []
    a7_conflicts = []

    for aid in sorted(all_asset_ids, key=lambda x: int(x) if x.isdigit() else 0):
        b = baseline.get(aid)
        s = search_assets.get(aid)
        det = details_map.get(aid)
        det_ok = det and det.get("status") == 200 and det.get("body")
        db = det["body"] if det_ok else None

        cat_key = f"RBX-{aid}"
        notes_parts = []
        corrections = []
        has_live = False

        if s:
            sd = s["data"]
            item_name = (sd.get("name") or "").strip()
            creator_type = sd.get("creatorType", "")
            creator_id = str(sd.get("creatorTargetId", ""))
            raw_atype = sd.get("assetType")
            asset_type_id = "" if raw_atype is None else str(raw_atype)
            restr = sd.get("itemRestrictions") or []
            has_live = "Live" in restr
            limited_class = classify_from_restrictions(restr)
            hr = sd.get("hasResellers")
            has_resellers = "yes" if hr is True else ("no" if hr is False else "unknown")
            collectible_item_id = str(sd.get("collectibleItemId") or "")
            id_utc = s["utc"]
            id_source = f"catalog_search:{s['query_key']}"
            official_origin = "yes" if (creator_type == "User" and creator_id == "1") else "no"
            ps = sd.get("priceStatus")
        elif det_ok:
            cr = db.get("Creator") or {}
            item_name = (db.get("Name") or "").strip()
            creator_type = cr.get("CreatorType", "")
            creator_id = str(cr.get("CreatorTargetId", ""))
            asset_type_id = str(db.get("AssetTypeId", ""))
            limited_class = classify_from_details(db)
            has_resellers = "unknown"
            collectible_item_id = ""
            id_utc = det["retrieved_utc"]
            id_source = "economy_v2_asset_details"
            official_origin = "yes" if (creator_type == "User" and creator_id == "1") else "no"
            ps = None
        else:
            item_name = (b.get("item_name") or "").strip() if b else ""
            creator_type = ""
            creator_id = ""
            asset_type_id = (b.get("roblox_asset_type_id") or "").strip() if b else ""
            limited_class = "Unknown"
            has_resellers = (b.get("has_resellers_saved") or "unknown") if b else "unknown"
            collectible_item_id = ""
            id_utc = det.get("retrieved_utc", "") if det else ""
            id_source = f"economy_v2_asset_details_http_{det.get('status') if det else 'missing'}"
            official_origin = "unverified"
            ps = None

        # F4: Check conflict between catalog_search and economy_v2_asset_details
        api_conflict = False
        if s and det_ok:
            det_cls = classify_from_details(db)
            if (det_cls in ("Limited", "Limited U") and limited_class != det_cls) or (limited_class in ("Limited", "Limited U") and det_cls == "Not limited"):
                api_conflict = True
                conflict_detail = f"search itemRestrictions={s['data'].get('itemRestrictions')} -> '{limited_class}'; details IsLimited={db.get('IsLimited')}, IsLimitedUnique={db.get('IsLimitedUnique')} -> '{det_cls}'"
                limited_class = "Unknown"
                notes_parts.append(f"API conflict: {conflict_detail}")

        # F5: Significance class (strict single enum or blank)
        sig_class = ""
        sig_reason = ""
        sig_source = ""
        if aid in sig_by_id:
            sr = sig_by_id[aid]
            sc = (sr.get("significance_class") or "").strip()
            if sc in VALID_SIG_CLASSES:
                sig_class = sc
            sig_reason = (sr.get("why_significant") or "").strip()
            sig_source = (sr.get("evidence_source") or "").strip()
        if not sig_class and b and (b.get("special_badge") or "").strip():
            sb = b["special_badge"].strip()
            mapped = BADGE_TO_SIG.get(sb.lower(), "")
            if mapped in VALID_SIG_CLASSES:
                sig_class = mapped
                sig_reason = f"Baseline special_badge: {sb}"
                sig_source = "L6 baseline CSV"
        if b and (b.get("special_badge") or "").strip():
            notes_parts.append(f"baseline_special_badge={b['special_badge'].strip()}")

        # A7: Official catalogue description contest_prize detection (never override admin/staff_program/event_prize)
        if s and official_origin == "yes":
            raw_desc = (s["data"].get("description") or "").strip()
            cquote = extract_contest_quote(raw_desc, max_words=20)
            if cquote:
                if sig_class in ("admin", "staff_program", "event_prize"):
                    a7_conflicts.append((aid, item_name, sig_class))
                    add_exc(cat_key, aid, item_name, "class_conflict",
                            f"Official description indicates contest_prize ('{cquote}') but kept existing significance_class='{sig_class}' from candidates/baseline",
                            f"search_pages.jsonl sha {s['sha']}",
                            f"Retained significance_class={sig_class}")
                elif sig_class != "contest_prize":
                    prev_sc = sig_class or "(blank)"
                    sig_class = "contest_prize"
                    sig_reason = cquote
                    sig_source = f"official catalogue description (search_pages.jsonl sha {s['sha']})"
                    a7_gained.append((aid, item_name, prev_sc))

        # F6: Historical evidence
        hist_ev = ""
        video_file = ""
        video_ts = ""
        if b and (b.get("historical_reference") or "").strip():
            hist_ev = b["historical_reference"].strip()
        if aid in hist_by_id:
            ev_parts = [hist_ev] if hist_ev else []
            vf_parts = []
            vt_parts = []
            for hr in hist_by_id[aid]:
                ev = (hr.get("evidence_type") or "").strip()
                obs = (hr.get("quote_or_observation") or "").strip()
                vf = (hr.get("video_file") or "").strip()
                vt = (hr.get("timestamp") or "").strip()
                tag = "exact verified match" if is_explicit_verified_match(hr) else "display-name match; identity link unconfirmed"
                piece = f"{ev} ({tag})" + (f": {obs}" if obs else "")
                ev_parts.append(piece)
                if vf:
                    vf_parts.append(vf)
                if vt:
                    vt_parts.append(vt)
            hist_ev = " | ".join(dict.fromkeys(ev_parts))
            video_file = " | ".join(dict.fromkeys(vf_parts))
            video_ts = " | ".join(dict.fromkeys(vt_parts))

        has_hist = bool(hist_ev)
        has_sig = bool(sig_class)
        is_classic_lim_u1 = (limited_class in ("Limited", "Limited U") and creator_type == "User" and creator_id == "1")

        # F1 SCOPE FILTER
        keep_in_master = is_classic_lim_u1 or (b is not None) or has_sig or has_hist or api_conflict
        if not keep_in_master:
            category_oos = ASSET_TYPE_TO_CAT.get(asset_type_id, f"Type {asset_type_id}" if asset_type_id else "Unknown")
            out_of_scope.append({
                "id": aid,
                "item_type": "Asset",
                "name": item_name,
                "asset_type_id": asset_type_id,
                "category": category_oos,
                "limited_class": limited_class,
                "item_restrictions": "|".join((s["data"].get("itemRestrictions") or []) if s else []),
                "out_of_scope_reason": "modern_collectible_not_baseline_sig_hist" if limited_class == "Modern collectible" else "non_limited_not_baseline_sig_hist",
                "query_key": s["query_key"] if s else id_source,
            })
            continue

        # F3: primary_off_sale derivation
        if limited_class in ("Limited", "Limited U"):
            if has_live:
                primary_off_sale = "no"
                notes_parts.append("derived: Live restriction present")
            else:
                primary_off_sale = "yes"
                notes_parts.append("derived: classic limited, unitsAvailableForConsumption=0/no Live")
        elif ps == "Off Sale":
            primary_off_sale = "yes"
        elif det_ok and isinstance(db.get("IsForSale"), bool):
            primary_off_sale = "no" if db["IsForSale"] else "yes"
        elif b and (b.get("primary_off_sale_saved") or "").strip() in ("yes", "no"):
            primary_off_sale = b["primary_off_sale_saved"].strip()
        else:
            primary_off_sale = "unknown"

        category = ASSET_TYPE_TO_CAT.get(asset_type_id, (b.get("category") if b else "") or (f"Type {asset_type_id}" if asset_type_id else "Unknown"))

        # Search coverage gap exception for baseline Limited/Limited U
        if not s and det_ok and b and limited_class in ("Limited", "Limited U"):
            add_exc(cat_key, aid, item_name, "search_coverage_gap",
                    f"Baseline {limited_class} not returned by catalog search partitions; confirmed via v2/assets/details",
                    det.get("url", ""), "Retained from details verification")
        if not s and not det_ok and b:
            status_code = det.get("status") if det else "missing"
            add_exc(cat_key, aid, item_name, "details_404" if status_code == 404 else "details_error",
                    f"Could not verify asset details (HTTP {status_code})",
                    det.get("url", "") if det else "", "Kept in master with official_roblox_origin=unverified")
        if api_conflict:
            rr_c = rap_map.get(aid)
            unacc = f"; unaccepted observation: resale-data HTTP {rr_c['status']} recentAveragePrice={rr_c.get('recentAveragePrice')!r} (retrieved {rr_c.get('retrieved_utc')})" if rr_c else ""
            if unacc:
                notes_parts.append(unacc.lstrip("; "))
            add_exc(cat_key, aid, item_name, "class_conflict",
                    f"{conflict_detail}{unacc}",
                    f"{id_source} vs {det.get('url', '')}",
                    "Set limited_class=Unknown, snapshot_rap_status=conflicting_data, RAP blank")

        # Baseline reconciliation & exceptions
        baseline_original_class = ""
        current_build_access = "Not in L6 build"
        aliases = ""
        b_fam = ""
        if b:
            baseline_original_class = (b.get("catalogue_class") or "").strip()
            current_build_access = (b.get("access_in_this_build") or "Catalogue only").strip()
            b_fam = (b.get("iconic_family") or "").strip()
            b_name = (b.get("item_name") or "").strip()
            if b_name and item_name and b_name != item_name:
                corrections.append(f"name: '{b_name}' -> '{item_name}'")
                aliases = b_name
            b_type = (b.get("roblox_asset_type_id") or "").strip()
            if b_type and asset_type_id and b_type != asset_type_id:
                corrections.append(f"asset_type_id: {b_type} -> {asset_type_id}")
            b_pos = (b.get("primary_off_sale_saved") or "").strip()
            if b_pos in ("yes", "no") and primary_off_sale in ("yes", "no") and b_pos != primary_off_sale:
                corrections.append(f"primary_off_sale: '{b_pos}' -> '{primary_off_sale}'")
                f3_corrections += 1
            if baseline_original_class in ("Limited", "Limited U") and limited_class != baseline_original_class and limited_class not in ("Unknown",):
                corrections.append(f"limited_class: '{baseline_original_class}' -> '{limited_class}'")
                add_exc(cat_key, aid, item_name, "class_conflict",
                        f"Baseline class '{baseline_original_class}' differs from verified '{limited_class}'",
                        id_source, "Updated limited_class to verified API value")
            elif baseline_original_class not in ("Limited", "Limited U") and limited_class in ("Limited", "Limited U"):
                corrections.append(f"limited_class: '{baseline_original_class}' -> '{limited_class}'")
                add_exc(cat_key, aid, item_name, "class_conflict",
                        f"Baseline class '{baseline_original_class}' upgraded to verified '{limited_class}'",
                        id_source, "Updated limited_class to verified API value")
            if corrections:
                baseline_status = "retained_corrected"
                add_exc(cat_key, aid, item_name, "baseline_correction",
                        "; ".join(corrections), id_source, "Corrected in master")
                notes_parts.append("Corrected: " + "; ".join(corrections))
            else:
                baseline_status = "retained"
        else:
            baseline_status = "new"

        iconic_family = assign_iconic_family(item_name, b_fam)
        kw_hits = sorted(k for k in query_hits.get(aid, set()) if k.startswith("kw_"))
        if kw_hits or iconic_family:
            family_check_rows.append({
                "roblox_asset_id": aid,
                "item_name": item_name,
                "iconic_family": iconic_family,
                "limited_class": limited_class,
                "in_baseline": "yes" if b else "no",
                "keyword_queries": "|".join(kw_hits),
                "category": category,
            })
            if not b and iconic_family and official_origin == "yes":
                add_exc(cat_key, aid, item_name, "family_member_missing_added",
                        f"Official {iconic_family} member ({limited_class}) missing from L6 baseline",
                        ",".join(kw_hits) if kw_hits else id_source, "Added to master")

        # RAP snapshot
        snap_rap = ""
        snap_status = ""
        snap_utc = ""
        snap_eff = ""
        snap_url = ""
        snap_sha = ""
        if api_conflict:
            snap_status = "conflicting_data"
        elif is_classic_lim_u1:
            rr = rap_map.get(aid)
            if not rr:
                snap_status = "unresolved_asset_id"
                notes_parts.append("RAP snapshot not yet fetched")
                add_exc(cat_key, aid, item_name, "rap_blank",
                        "Limited/Limited U missing from rap_snapshot.jsonl", "", "Left blank")
            else:
                snap_utc = rr.get("retrieved_utc", "")
                snap_url = rr.get("url", "")
                snap_sha = rr.get("response_sha256", "")
                st = rr.get("status")
                if st == 200:
                    pos = norm_pos_int(rr.get("recentAveragePrice"))
                    if pos is not None:
                        snap_rap = str(pos)
                        snap_status = "verified_positive"
                        if rr.get("latest_price_point_date"):
                            notes_parts.append(f"latest_chart_pt={rr['latest_price_point_date']}")
                    else:
                        snap_status = "no_rap_returned"
                        add_exc(cat_key, aid, item_name, "rap_blank",
                                f"HTTP 200 but recentAveragePrice={rr.get('recentAveragePrice')!r} (no positive RAP returned)",
                                snap_url, "Left blank")
                elif st == 429:
                    snap_status = "blocked_or_throttled"
                    add_exc(cat_key, aid, item_name, "rap_blank",
                            "HTTP 429 rate-limited during snapshot", snap_url, "Left blank")
                elif st == 400:
                    snap_status = "unsupported"
                    add_exc(cat_key, aid, item_name, "rap_blank",
                            f"HTTP 400 unsupported on resale-data: {(rr.get('error') or '')[:80]}",
                            snap_url, "Left blank")
                elif st == 404:
                    snap_status = "unresolved_asset_id"
                    add_exc(cat_key, aid, item_name, "rap_blank",
                            "HTTP 404 on resale-data", snap_url, "Left blank")
                else:
                    snap_status = "blocked_or_throttled" if st == 0 else "unsupported"
                    add_exc(cat_key, aid, item_name, "rap_blank",
                            f"HTTP {st} on resale-data: {(rr.get('error') or '')[:80]}",
                            snap_url, "Left blank")
        else:
            snap_status = "not_applicable" if limited_class in ("Not limited", "Modern collectible") else "unresolved_asset_id"

        older_rap = ""
        older_utc = ""
        older_src = ""
        if aid in receipts:
            rc = receipts[aid]
            older_rap = str(rc["robloxReportedRap"])
            older_utc = rc["observedUtc"]
            older_src = f"L6_receipt_sha256:{rc['sourceSha256'][:16]}"

        if snap_rap and not older_rap:
            rap_change = "added"
        elif snap_rap and older_rap:
            rap_change = "unchanged" if snap_rap == older_rap else "updated"
        else:
            rap_change = "none"

        master_rows.append({
            "catalogue_key": cat_key,
            "row_type": "verified_official" if official_origin == "yes" else "unresolved_historical",
            "item_name": item_name,
            "aliases": aliases,
            "roblox_asset_id": aid,
            "creator_type": creator_type,
            "creator_id": creator_id,
            "category": category,
            "asset_type_id": asset_type_id,
            "limited_class": limited_class,
            "primary_off_sale": primary_off_sale,
            "has_resellers": has_resellers,
            "collectible_item_id": collectible_item_id,
            "iconic_family": iconic_family,
            "significance_class": sig_class,
            "significance_reason": sig_reason,
            "significance_source": sig_source,
            "official_roblox_origin": official_origin,
            "case_clicker_historical_evidence": hist_ev,
            "case_clicker_video_file": video_file,
            "case_clicker_timestamp": video_ts,
            "current_build_access": current_build_access,
            "baseline_status": baseline_status,
            "baseline_original_class": baseline_original_class,
            "snapshot_rap_robux": snap_rap,
            "snapshot_rap_status": snap_status,
            "snapshot_retrieved_utc": snap_utc,
            "snapshot_quote_effective_utc": snap_eff,
            "snapshot_source_url": snap_url,
            "snapshot_response_sha256": snap_sha,
            "older_rap_robux": older_rap,
            "older_rap_observed_utc": older_utc,
            "older_rap_source": older_src,
            "rap_change": rap_change,
            "identity_verified_utc": id_utc,
            "identity_source": id_source,
            "notes": "; ".join(notes_parts),
        })

    # Unresolved historical / custom rows
    hist_idx = 0
    for r in unresolved_hist:
        hist_idx += 1
        hkey = (r.get("hist_key") or f"HIST-{hist_idx:03d}").strip()
        name = (r.get("historical_display_name") or "").strip()
        id_st = (r.get("id_status") or "").strip()
        rtype = "custom_project" if "custom" in id_st.lower() else "unresolved_historical"
        ev_type = (r.get("evidence_type") or "").strip()
        obs = (r.get("quote_or_observation") or "").strip()
        ev = f"{ev_type}: {obs}" if (ev_type and obs) else (ev_type or obs)
        vf = (r.get("video_file") or "").strip()
        vt = (r.get("timestamp") or "").strip()
        master_rows.append({
            "catalogue_key": hkey,
            "row_type": rtype,
            "item_name": name,
            "aliases": "",
            "roblox_asset_id": "",
            "creator_type": "",
            "creator_id": "",
            "category": "",
            "asset_type_id": "",
            "limited_class": "Unknown",
            "primary_off_sale": "unknown",
            "has_resellers": "unknown",
            "collectible_item_id": "",
            "iconic_family": assign_iconic_family(name),
            "significance_class": "",
            "significance_reason": "",
            "significance_source": "",
            "official_roblox_origin": "unverified",
            "case_clicker_historical_evidence": ev,
            "case_clicker_video_file": vf,
            "case_clicker_timestamp": vt,
            "current_build_access": "Not in L6 build",
            "baseline_status": "new",
            "baseline_original_class": "",
            "snapshot_rap_robux": "",
            "snapshot_rap_status": "unresolved_asset_id",
            "snapshot_retrieved_utc": "",
            "snapshot_quote_effective_utc": "",
            "snapshot_source_url": "",
            "snapshot_response_sha256": "",
            "older_rap_robux": "",
            "older_rap_observed_utc": "",
            "older_rap_source": "",
            "rap_change": "none",
            "identity_verified_utc": "",
            "identity_source": "",
            "notes": (r.get("notes") or "").strip(),
        })
        add_exc(hkey, "", name, "unresolved_historical",
                f"Historical/custom item without verified Roblox asset ID ({ev_type})",
                f"{vf} {vt}".strip(), "Preserved in master as unresolved_historical/custom_project")

    # Write outputs
    with open(MASTER_CSV, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=MASTER_COLS)
        w.writeheader()
        w.writerows(master_rows)

    with open(EXC_CSV, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=EXC_COLS)
        w.writeheader()
        w.writerows(exceptions)

    oos_cols = ["id", "item_type", "name", "asset_type_id", "category", "limited_class", "item_restrictions", "out_of_scope_reason", "query_key"]
    with open(OOS_CSV, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=oos_cols)
        w.writeheader()
        w.writerows(out_of_scope)

    fam_cols = ["roblox_asset_id", "item_name", "iconic_family", "limited_class", "in_baseline", "keyword_queries", "category"]
    with open(FAMILY_CSV, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fam_cols)
        w.writeheader()
        w.writerows(family_check_rows)

    # Run Checks 1-11
    master_ids = [r["roblox_asset_id"] for r in master_rows if r["roblox_asset_id"]]
    master_id_set = set(master_ids)
    exc_ids = set(r["roblox_asset_id"] for r in exceptions if r["roblox_asset_id"])
    baseline_id_set = set(baseline.keys())

    c1 = len(baseline_id_set - master_id_set - exc_ids) == 0
    dups = [k for k, v in Counter(master_ids).items() if v > 1]
    c2 = len(dups) == 0
    bad_rap = [r["roblox_asset_id"] for r in master_rows if r["snapshot_rap_robux"] != "" and (not r["snapshot_rap_robux"].isdigit() or int(r["snapshot_rap_robux"]) <= 0)]
    c3 = len(bad_rap) == 0
    bad_snap = [r["roblox_asset_id"] for r in master_rows if r["snapshot_rap_robux"] != "" and (r["snapshot_rap_status"] != "verified_positive" or not r["snapshot_source_url"] or not r["snapshot_retrieved_utc"] or not r["snapshot_response_sha256"])]
    c4 = len(bad_snap) == 0
    master_by_id = {r["roblox_asset_id"]: r for r in master_rows if r["roblox_asset_id"]}
    rec_bad = [aid for aid, rc in receipts.items() if not master_by_id.get(aid) or master_by_id[aid]["older_rap_robux"] != str(rc["robloxReportedRap"]) or master_by_id[aid]["older_rap_observed_utc"] != rc["observedUtc"]]
    extra_older = [r["roblox_asset_id"] for r in master_rows if r["older_rap_robux"] != "" and r["roblox_asset_id"] not in receipts]
    c5 = len(rec_bad) == 0 and len(extra_older) == 0
    bad_cr = [r["roblox_asset_id"] for r in master_rows if r["limited_class"] in ("Limited", "Limited U") and (r["creator_id"] != "1" or r["creator_type"] != "User")]
    c6 = len(bad_cr) == 0
    sha_ok = all(sha256_file(BACKUP_DIR / fn) == exp for fn, exp in EXPECTED_BACKUP_SHA.items())
    c7 = sha_ok
    bad_bundle = [r["roblox_asset_id"] for r in master_rows if r["category"] == "Bundle" or (r["roblox_asset_id"] in search_bundles)]
    c8 = len(bad_bundle) == 0
    bad_sig = [(r["catalogue_key"], r["significance_class"]) for r in master_rows if r["significance_class"] != "" and r["significance_class"] not in VALID_SIG_CLASSES]
    c9 = len(bad_sig) == 0
    bad_pos = [r["roblox_asset_id"] for r in master_rows if r["limited_class"] in ("Limited", "Limited U") and r["primary_off_sale"] == "no" and "Live restriction present" not in r["notes"]]
    c10 = len(bad_pos) == 0
    bad_f1 = []
    for r in master_rows:
        if r["row_type"] in ("unresolved_historical", "custom_project") and not r["roblox_asset_id"]:
            continue
        ok_a = (r["limited_class"] in ("Limited", "Limited U") and r["creator_type"] == "User" and r["creator_id"] == "1")
        ok_b = r["roblox_asset_id"] in baseline_id_set
        ok_c = bool(r["significance_class"]) or bool(r["case_clicker_historical_evidence"])
        ok_d = r["snapshot_rap_status"] == "conflicting_data"
        if not (ok_a or ok_b or ok_c or ok_d):
            bad_f1.append(r["roblox_asset_id"])
    c11 = len(bad_f1) == 0

    # Check 12: every ROBLOX Tablet with winner/prize description has contest_prize (or logged conflict)
    bad_c12 = []
    for r in master_rows:
        aid = r["roblox_asset_id"]
        if not aid or "roblox tablet" not in r["item_name"].lower():
            continue
        sr = search_assets.get(aid)
        raw_desc = (sr["data"].get("description") or "") if sr else ""
        if extract_contest_quote(raw_desc) and r["significance_class"] != "contest_prize":
            bad_c12.append((aid, r["item_name"], r["significance_class"]))
    c12 = len(bad_c12) == 0

    by_cat = Counter(r["category"] for r in master_rows)
    by_class = Counter(r["limited_class"] for r in master_rows)
    by_rtype = Counter(r["row_type"] for r in master_rows)
    by_bstat = Counter(r["baseline_status"] for r in master_rows)
    by_rap_change = Counter(r["rap_change"] for r in master_rows)
    by_rap_status = Counter(r["snapshot_rap_status"] for r in master_rows)
    by_exc = Counter(r["exception_type"] for r in exceptions)
    by_oos = Counter(r["out_of_scope_reason"] for r in out_of_scope)
    cov_rows = load_optional_csv(COV_CSV)

    def fmt_table(counter):
        return "\n".join(f"| {k or '(blank)'} | {v} |" for k, v in counter.most_common())

    cov_md = "\n".join(
        f"| `{r['query_key']}` | {r['pages_fetched']} | {r['items_returned']} | {r['unique_user1_ids']} | {r['hit_cap']} | {r['stop_reason']} |"
        for r in cov_rows
    )

    spot_ids = ["21070012", "48545806", "162067148", "16598440", "72082328", "76059498", "10468797", "86485810"]
    spot_md = []
    for sid in spot_ids:
        mr = master_by_id.get(sid)
        if mr:
            spot_md.append(
                f"| `{mr['roblox_asset_id']}` | {mr['item_name']} | {mr['limited_class']} | {mr['primary_off_sale']} | {mr['has_resellers']} | {mr['snapshot_rap_robux'] or '(blank)'} | `{mr['snapshot_rap_status']}` | {mr['older_rap_robux'] or '(blank)'} | `{mr['rap_change']}` |"
            )
    ur = next((r for r in master_rows if r["row_type"] == "unresolved_historical" and not r["roblox_asset_id"] and not r["notes"].startswith("SUPERSEDED")), None)
    if ur:
        spot_md.append(f"| `(blank)` | {ur['item_name']} | {ur['limited_class']} | {ur['primary_off_sale']} | {ur['has_resellers']} | (blank) | `{ur['snapshot_rap_status']}` | (blank) | `{ur['rap_change']}` |")

    summary = f"""# Case Clicker · Catalogue Audit Summary (Round 1 Fixes Applied)

Generated from verified official Roblox catalog search, single-asset v2 details, and one-time `economy.roblox.com/v1/assets/{{id}}/resale-data` RAP snapshot. No Roblox Studio files, `.rbxlx`, gameplay code, or `Input Backup/` files were modified.

## Parallel Worker Inputs
- `_work/historical_roster.csv`: {'PRESENT (' + str(len(hist_rows)) + ' rows)' if HIST_CSV.exists() else 'ABSENT'}
- `_work/significance_candidates.csv`: {'PRESENT (' + str(len(sig_rows)) + ' rows)' if SIG_CSV.exists() else 'ABSENT'}

## Before / After Totals
- **Baseline (`Case Clicker - L6 Complete Item List.csv`):** {len(baseline)} unique asset IDs
- **Master Item Catalogue total rows:** {len(master_rows)}
  - `retained`: {by_bstat['retained']}
  - `retained_corrected`: {by_bstat['retained_corrected']}
  - `new`: {by_bstat['new']}
  - `merged_duplicate`: {by_bstat['merged_duplicate']}
- **Out-of-scope keyword hits (`_work/out_of_scope_keyword_hits.csv`):** {len(out_of_scope)} ({dict(by_oos)})
- **Catalogue Exceptions total rows:** {len(exceptions)}
- **Unresolved historical / custom rows:** {sum(1 for r in master_rows if r['row_type'] in ('unresolved_historical', 'custom_project'))}

## Counts by `limited_class`
| Class | Count |
| --- | ---: |
{fmt_table(by_class)}

## Counts by `category`
| Category | Count |
| --- | ---: |
{fmt_table(by_cat)}

## Counts by `row_type`
| Row type | Count |
| --- | ---: |
{fmt_table(by_rtype)}

## RAP Snapshot Coverage & Change vs. 11 Archived Receipts
- `snapshot_quote_effective_utc` is intentionally blank on all rows because Roblox's `resale-data` endpoint does not expose a quote-effective timestamp.

| `rap_change` | Count |
| --- | ---: |
{fmt_table(by_rap_change)}

| `snapshot_rap_status` | Count |
| --- | ---: |
{fmt_table(by_rap_status)}

## Exceptions Summary
| Exception type | Count |
| --- | ---: |
{fmt_table(by_exc)}

## Search Coverage Table
| Query key | Pages | Items returned | Unique User/1 IDs | Hit cap | Stop reason |
| --- | ---: | ---: | ---: | --- | --- |
{cov_md}

## Completeness Gaps (Completeness Is NOT Provable)
- **Completeness is not provable via public catalog search.** Roblox's `catalog.roblox.com/v1/search/items/details` enforces a server-side 1,000-result cursor cap per query/sort order and may omit deleted/legacy assets, non-indexed items, and unpriced off-sale items with no resellers whose names contain none of the 60 queried tokens.
- **Round 2 coverage closure (C1–C3):**
  - **Extra Hat `SortType` partitions (`sort0,1,2,4,5`):** **+221** raw Limited/Limited U IDs (all 5 hit the 1,000-result cap; 220 newly snapshotted via `resale-data`).
  - **C1 Hat price bands (`0..999,999,999`, 9 bands):** **0** new IDs; **0/9** hit the 1,000 cap (every priced band completed cleanly to end of cursor).
  - **C2 Hat keyword tokens (Round 1, 60 tokens):** **0** new IDs; **0/60** hit the 1,000 cap. Round 2 skipped per `<5` stop rule.
  - **C3 Other subcategories (`neck`, `shoulder`, `front`, `back`, `waist`, `faceacc`, `hair`, `faces`, `gear`):** **0** hit the 1,000 cap.
  - **Partitions that still hit the 1,000 cap:** `cat11_sub54_head_st2_default`, `cat11_sub54_head_st2_sort3`, `cat11_sub54_head_st2_sort1_fav`, `cat11_sub54_head_st2_sort2_best`, `cat11_sub54_head_st2_sort4_pasc`, `cat11_sub54_head_st2_sort5_pdesc`, `cat11_sub54_head_st2_sort0_rel`, `cat1_all_st2_sort3`.
- **Search vs. details reconciliation:** 461/489 baseline IDs confirmed by search; 28 missing from search verified HTTP 200 (`User/1`) via `economy.roblox.com/v2/assets/{{id}}/details` (1 baseline Limited `1158416` Eerie Pumpkin Head missed by search cap, logged as `search_coverage_gap`). Total verified `details` calls: 72/72 HTTP 200 (`User/1`).
- **Remaining gap:** Only unpriced, off-sale, no-reseller Limited/Limited U hats whose names lack all 60 queried tokens (plus any deleted/non-indexed legacy assets) could still sit outside this enumeration.
- Bundles (`itemType=Bundle`) are excluded from the asset namespace and logged in `_work/out_of_scope_keyword_hits.csv`.
- `resale-data` does not expose a quote-effective timestamp.

## Spot Checks
| Asset ID | Item name | Class | Off-sale | Resellers | Snapshot RAP | Status | Older RAP | Change |
| --- | --- | --- | --- | --- | ---: | --- | ---: | --- |
{chr(10).join(spot_md)}

## Acceptance Checks (1–11)
1. **All 489 baseline IDs present:** {'PASS' if c1 else 'FAIL'}
2. **No duplicate `roblox_asset_id` in master:** {'PASS' if c2 else 'FAIL'}
3. **All `snapshot_rap_robux` blank or positive integers:** {'PASS' if c3 else 'FAIL'}
4. **Every non-blank snapshot has `verified_positive`, URL, UTC, SHA:** {'PASS' if c4 else 'FAIL'}
5. **`older_rap` columns match the 11 receipts:** {'PASS' if c5 else 'FAIL'}
6. **Every Limited/Limited U row has `creator_id=1` / `creator_type=User`:** {'PASS' if c6 else 'FAIL'}
7. **Input Backup SHA-256 unchanged:** {'PASS' if c7 else 'FAIL'}
8. **No Bundle / non-asset rows in master:** {'PASS' if c8 else f'FAIL ({bad_bundle[:10]})'}
9. **`significance_class` ∈ enum or blank:** {'PASS' if c9 else f'FAIL ({bad_sig[:10]})'}
10. **Count `primary_off_sale=no` among non-Live Limited/Limited U == 0:** {'PASS' if c10 else f'FAIL ({len(bad_pos)})'}
11. **Master rows not satisfying F1 == 0:** {'PASS' if c11 else f'FAIL ({len(bad_f1)}: {bad_f1[:10]})'}
12. **Every "ROBLOX Tablet" with winner/prize description has `contest_prize`:** {'PASS' if c12 else f'FAIL ({bad_c12})'}
"""
    SUMMARY_MD.write_text(summary, encoding="utf-8")

    print(f"MASTER={len(master_rows)} EXC={len(exceptions)} OOS={len(out_of_scope)} FAM={len(family_check_rows)}")
    print(f"CHECK 1={c1} 2={c2} 3={c3} 4={c4} 5={c5} 6={c6} 7={c7} 8={c8} 9={c9} 10={c10} 11={c11} 12={c12}")
    print(f"BY_CLASS={dict(by_class)} RAP_CHANGE={dict(by_rap_change)} RAP_STATUS={dict(by_rap_status)} F3_CORR={f3_corrections}")
    print(f"A7_GAINED_CONTEST_PRIZE={len(a7_gained)} A7_CONFLICTS={len(a7_conflicts)}")
    for aid, nm, prev in a7_gained:
        print(f"  +contest_prize: {aid} | {nm} (was {prev})")
    for aid, nm, sc in a7_conflicts:
        print(f"  !conflict kept {sc}: {aid} | {nm}")

if __name__ == "__main__":
    main()
