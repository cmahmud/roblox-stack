#!/usr/bin/env python3
import csv
import hashlib
import json
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

WORKDIR = Path("~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit/_work")
RAW_PATH = WORKDIR / "raw" / "search_pages.jsonl"
COV_PATH = WORKDIR / "coverage_queries.csv"
LOG_PATH = WORKDIR / "step1_search.log"
BASE_URL = "https://catalog.roblox.com/v1/search/items/details"
UA = "catalogue-audit/1.0"

# Ordered list of (query_key, params_dict, max_pages)
QUERIES = [
    # Partitioned Collectible/Limited/LimitedU searches (User 1, IncludeNotForSale=true)
    ("cat11_sub22_neck_st2", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "22", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 40),
    ("cat11_sub23_shoulder_st2", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "23", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 40),
    ("cat11_sub24_front_st2", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "24", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 40),
    ("cat11_sub25_back_st2", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "25", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 40),
    ("cat11_sub26_waist_st2", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "26", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 40),
    ("cat11_sub21_faceacc_st2", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "21", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 40),
    ("cat18_sub20_hair_st2", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "18", "Subcategory": "20", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 40),
    ("cat18_sub10_faces_st2", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "18", "Subcategory": "10", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 40),
    ("cat11_sub5_gear_st2", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "5", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 40),
    # HeadAccessories (Hats) — likely largest; run default + PriceAsc + PriceDesc + Updated
    ("cat11_sub54_head_st2_default", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "54", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "Limit": "30"}, 50),
    ("cat11_sub54_head_st2_sort3", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "54", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "SortType": "3", "Limit": "30"}, 50),
    # Also broad Collectible search across All items (SortType=3, newest/updated) to catch any miscategorized
    ("cat1_all_st2_sort3", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "SortType": "3", "Limit": "30"}, 50),
    # Iconic family keyword searches (IncludeNotForSale=true, NO SalesTypeFilter to also find off-sale non-limited members)
    ("kw_dominus", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Dominus", "IncludeNotForSale": "true", "Limit": "30"}, 10),
    ("kw_valkyrie", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Valkyrie", "IncludeNotForSale": "true", "Limit": "30"}, 10),
    ("kw_domino", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Domino", "IncludeNotForSale": "true", "Limit": "30"}, 10),
    ("kw_sparkle_time", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Sparkle Time", "IncludeNotForSale": "true", "Limit": "30"}, 10),
    ("kw_federation", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Federation", "IncludeNotForSale": "true", "Limit": "30"}, 10),
    ("kw_antlers", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Antlers", "IncludeNotForSale": "true", "Limit": "30"}, 10),
    ("kw_clockwork", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Clockwork", "IncludeNotForSale": "true", "Limit": "30"}, 10),
    ("kw_workclock", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Workclock", "IncludeNotForSale": "true", "Limit": "30"}, 10),
    ("kw_fedora", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Fedora", "IncludeNotForSale": "true", "Limit": "30"}, 15),
    ("kw_crown", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "1", "Keyword": "Crown", "IncludeNotForSale": "true", "Limit": "30"}, 15),
]

def log(msg):
    ts = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    line = f"[{ts}] {msg}"
    with open(LOG_PATH, "a", encoding="utf-8") as f:
        f.write(line + "\n")
    print(line, flush=True)

def load_checkpoint():
    pages = {}  # (query_key, page_num) -> record
    if not RAW_PATH.exists():
        return pages
    with open(RAW_PATH, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
                pages[(rec["query_key"], rec["page_num"])] = rec
            except Exception:
                continue
    return pages

def save_record(rec):
    RAW_PATH.parent.mkdir(parents=True, exist_ok=True)
    with open(RAW_PATH, "a", encoding="utf-8") as f:
        f.write(json.dumps(rec, ensure_ascii=False) + "\n")

def fetch_url(url, min_interval_state):
    # Ensure at least 5.2s between requests (12/60s = 5.0s)
    last_t = min_interval_state["last_t"]
    now = time.monotonic()
    wait = 5.2 - (now - last_t)
    if wait > 0:
        time.sleep(wait)

    retries = 0
    while True:
        min_interval_state["last_t"] = time.monotonic()
        req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "application/json"})
        retrieved_utc = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        try:
            with urllib.request.urlopen(req, timeout=30) as resp:
                raw = resp.read()
                headers = {k.lower(): v for k, v in resp.headers.items()}
                rl = {k: v for k, v in headers.items() if "rate" in k or "retry" in k}
                sha = hashlib.sha256(raw).hexdigest()
                body = json.loads(raw.decode("utf-8"))
                # Respect x-ratelimit-remaining == 0
                try:
                    rem = int(headers.get("x-ratelimit-remaining", "99"))
                    reset = int(headers.get("x-ratelimit-reset", "0"))
                    if rem <= 0 and reset > 0:
                        log(f"Rate limit remaining=0, sleeping {reset+1}s")
                        time.sleep(reset + 1)
                except ValueError:
                    pass
                return resp.status, retrieved_utc, sha, rl, body, None
        except urllib.error.HTTPError as e:
            raw = e.read() if e.fp else b""
            headers = {k.lower(): v for k, v in e.headers.items()} if e.headers else {}
            rl = {k: v for k, v in headers.items() if "rate" in k or "retry" in k}
            sha = hashlib.sha256(raw).hexdigest()
            err_txt = raw.decode("utf-8", "replace")[:300]
            if e.code == 429 and retries < 3:
                retries += 1
                ra = headers.get("retry-after")
                try:
                    sleep_s = max(60, int(ra)) if ra else 65
                except ValueError:
                    sleep_s = 65
                log(f"HTTP 429 on retry {retries}/3; sleeping {sleep_s}s ({err_txt[:80]})")
                time.sleep(sleep_s)
                continue
            if 500 <= e.code < 600 and retries < 3:
                retries += 1
                log(f"HTTP {e.code} on retry {retries}/3; sleeping 15s")
                time.sleep(15)
                continue
            return e.code, retrieved_utc, sha, rl, None, err_txt
        except Exception as e:
            if retries < 3:
                retries += 1
                log(f"Network error {e} on retry {retries}/3; sleeping 10s")
                time.sleep(10)
                continue
            return 0, retrieved_utc, "", {}, None, str(e)[:300]

def write_coverage(cov_rows):
    cols = ["query_key", "params_json", "pages_fetched", "items_returned", "unique_user1_ids", "hit_cap", "stop_reason", "last_status", "last_retrieved_utc"]
    with open(COV_PATH, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        for r in cov_rows:
            w.writerow(r)

def main():
    checkpoint = load_checkpoint()
    log(f"Starting step1_search with {len(checkpoint)} checkpointed pages across {len(QUERIES)} queries.")
    rl_state = {"last_t": 0.0}
    cov_rows = []

    for qkey, params, max_pages in QUERIES:
        cursor = ""
        page_num = 0
        total_items = 0
        u1_ids = set()
        hit_cap = False
        stop_reason = ""
        last_status = ""
        last_utc = ""

        while page_num < max_pages:
            page_num += 1
            ck = (qkey, page_num)
            if ck in checkpoint:
                rec = checkpoint[ck]
                status = rec["status"]
                last_status = status
                last_utc = rec["retrieved_utc"]
                data = rec.get("data") or []
                total_items += len(data)
                for d in data:
                    if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                        u1_ids.add(str(d.get("id")))
                next_cursor = rec.get("next_cursor") or ""
                if status != 200:
                    stop_reason = f"http_{status}: {rec.get('error','')[:100]}"
                    break
                if not next_cursor:
                    stop_reason = "completed_end_of_cursor"
                    break
                cursor = next_cursor
                continue

            qparams = dict(params)
            if cursor:
                qparams["Cursor"] = cursor
            url = BASE_URL + "?" + urllib.parse.urlencode(qparams)
            status, utc, sha, rl, body, err = fetch_url(url, rl_state)
            last_status = status
            last_utc = utc
            data = (body or {}).get("data") or [] if status == 200 else []
            next_cursor = (body or {}).get("nextPageCursor") or "" if status == 200 else ""
            rec = {
                "query_key": qkey,
                "page_num": page_num,
                "params": qparams,
                "url": url,
                "status": status,
                "retrieved_utc": utc,
                "response_sha256": sha,
                "headers_rl": rl,
                "items_count": len(data),
                "next_cursor": next_cursor,
                "error": err,
                "data": data,
            }
            save_record(rec)
            checkpoint[ck] = rec
            total_items += len(data)
            for d in data:
                if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                    u1_ids.add(str(d.get("id")))

            log(f"  {qkey} p{page_num}: status={status} items={len(data)} u1_cum={len(u1_ids)} next={bool(next_cursor)} rl={rl.get('x-ratelimit-remaining','?')}")
            if status != 200:
                stop_reason = f"http_{status}: {(err or '')[:100]}"
                if status == 400 and page_num > 1:
                    hit_cap = True
                break
            if not next_cursor:
                stop_reason = "completed_end_of_cursor"
                break
            if len(data) == 0:
                stop_reason = "empty_page"
                break
            cursor = next_cursor
        else:
            hit_cap = True
            stop_reason = f"hit_max_pages_{max_pages}"

        cov_rows.append({
            "query_key": qkey,
            "params_json": json.dumps(params, sort_keys=True),
            "pages_fetched": page_num,
            "items_returned": total_items,
            "unique_user1_ids": len(u1_ids),
            "hit_cap": "yes" if hit_cap else "no",
            "stop_reason": stop_reason,
            "last_status": last_status,
            "last_retrieved_utc": last_utc,
        })
        write_coverage(cov_rows)
        log(f"DONE {qkey}: pages={page_num} items={total_items} u1={len(u1_ids)} hit_cap={hit_cap} reason={stop_reason}")

    # Summary of unique User/1 items across all search pages
    all_u1 = {}
    for rec in checkpoint.values():
        if rec["status"] != 200:
            continue
        for d in rec.get("data") or []:
            if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                aid = str(d.get("id"))
                if aid not in all_u1:
                    all_u1[aid] = tuple(sorted(d.get("itemRestrictions") or []))
    from collections import Counter
    log(f"TOTAL UNIQUE USER/1 ITEMS FOUND: {len(all_u1)} | restrictions={dict(Counter(all_u1.values()))}")

if __name__ == "__main__":
    main()
