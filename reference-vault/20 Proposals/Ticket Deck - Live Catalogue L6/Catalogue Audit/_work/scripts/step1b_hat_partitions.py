#!/usr/bin/env python3
"""F7: Supplemental Hat-limited (Category=11, Subcategory=54, SalesTypeFilter=2) partitions to mitigate the 1,000-result server cap."""
import csv
import hashlib
import json
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

WORKDIR = Path("~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit/_work")
RAW_PATH = WORKDIR / "raw" / "search_pages.jsonl"
COV_PATH = WORKDIR / "coverage_queries.csv"
LOG_PATH = WORKDIR / "step1b_hat_partitions.log"
BASE_URL = "https://catalog.roblox.com/v1/search/items/details"
UA = "catalogue-audit/1.0"

EXTRA_QUERIES = [
    ("cat11_sub54_head_st2_sort1_fav", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "54", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "SortType": "1", "Limit": "30"}, 40),
    ("cat11_sub54_head_st2_sort2_best", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "54", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "SortType": "2", "Limit": "30"}, 40),
    ("cat11_sub54_head_st2_sort4_pasc", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "54", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "SortType": "4", "Limit": "30"}, 40),
    ("cat11_sub54_head_st2_sort5_pdesc", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "54", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "SortType": "5", "Limit": "30"}, 40),
    ("cat11_sub54_head_st2_sort0_rel", {"CreatorType": "User", "CreatorTargetId": "1", "Category": "11", "Subcategory": "54", "SalesTypeFilter": "2", "IncludeNotForSale": "true", "SortType": "0", "Limit": "30"}, 40),
]

def log(msg):
    ts = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    line = f"[{ts}] {msg}"
    with open(LOG_PATH, "a", encoding="utf-8") as f:
        f.write(line + "\n")
    print(line, flush=True)

def load_checkpoint():
    pages = {}
    existing_lim_ids = set()
    if not RAW_PATH.exists():
        return pages, existing_lim_ids
    with open(RAW_PATH, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
                pages[(rec["query_key"], rec["page_num"])] = rec
                if rec.get("status") == 200:
                    for d in rec.get("data") or []:
                        if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                            r = set(d.get("itemRestrictions") or [])
                            if "Limited" in r or "LimitedUnique" in r:
                                existing_lim_ids.add(str(d.get("id")))
            except Exception:
                continue
    return pages, existing_lim_ids

def fetch_url(url, rl_state):
    wait = 5.2 - (time.monotonic() - rl_state["last_t"])
    if wait > 0:
        time.sleep(wait)
    retries = 0
    while True:
        rl_state["last_t"] = time.monotonic()
        req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "application/json"})
        utc = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        try:
            with urllib.request.urlopen(req, timeout=30) as resp:
                raw = resp.read()
                headers = {k.lower(): v for k, v in resp.headers.items()}
                rl = {k: v for k, v in headers.items() if "rate" in k or "retry" in k}
                sha = hashlib.sha256(raw).hexdigest()
                body = json.loads(raw.decode("utf-8"))
                try:
                    rem = int(headers.get("x-ratelimit-remaining", "99"))
                    reset = int(headers.get("x-ratelimit-reset", "0"))
                    if rem <= 0 and reset > 0:
                        log(f"Rate limit remaining=0, sleeping {reset+1}s")
                        time.sleep(reset + 1)
                except ValueError:
                    pass
                return resp.status, utc, sha, rl, body, None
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
                log(f"HTTP 429 retry {retries}/3; sleeping {sleep_s}s")
                time.sleep(sleep_s)
                continue
            if 500 <= e.code < 600 and retries < 3:
                retries += 1
                log(f"HTTP {e.code} retry {retries}/3; sleeping 15s")
                time.sleep(15)
                continue
            return e.code, utc, sha, rl, None, err_txt
        except Exception as e:
            if retries < 3:
                retries += 1
                log(f"Error {e} retry {retries}/3; sleeping 10s")
                time.sleep(10)
                continue
            return 0, utc, "", {}, None, str(e)[:300]

def upsert_coverage(new_rows):
    cols = ["query_key", "params_json", "pages_fetched", "items_returned", "unique_user1_ids", "hit_cap", "stop_reason", "last_status", "last_retrieved_utc"]
    existing = {}
    order = []
    if COV_PATH.exists():
        with open(COV_PATH, "r", newline="", encoding="utf-8") as f:
            for r in csv.DictReader(f):
                qk = r["query_key"]
                existing[qk] = r
                order.append(qk)
    for r in new_rows:
        qk = r["query_key"]
        if qk not in existing:
            order.append(qk)
        existing[qk] = r
    with open(COV_PATH, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        for qk in order:
            w.writerow(existing[qk])

def main():
    checkpoint, pre_lim_ids = load_checkpoint()
    pre_count = len(pre_lim_ids)
    seen_lim_ids = set(pre_lim_ids)
    log(f"Starting step1b_hat_partitions. Pre-existing Limited/Limited U IDs: {pre_count}")
    rl_state = {"last_t": 0.0}
    cov_updates = []

    for qkey, params, max_pages in EXTRA_QUERIES:
        cursor = ""
        page_num = 0
        total_items = 0
        u1_ids = set()
        new_lim_this_q = 0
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
                        aid = str(d.get("id"))
                        u1_ids.add(aid)
                        r = set(d.get("itemRestrictions") or [])
                        if ("Limited" in r or "LimitedUnique" in r) and aid not in seen_lim_ids:
                            seen_lim_ids.add(aid)
                            new_lim_this_q += 1
                next_cursor = rec.get("next_cursor") or ""
                if status != 200:
                    stop_reason = f"http_{status}: {rec.get('error','')[:100]}"
                    break
                if not next_cursor:
                    stop_reason = f"roblox_1000_result_server_cap ({total_items} items at p{page_num})" if (total_items >= 995 and page_num >= 34) else "completed_end_of_cursor"
                    hit_cap = total_items >= 995 and page_num >= 34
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
            with open(RAW_PATH, "a", encoding="utf-8") as f:
                f.write(json.dumps(rec, ensure_ascii=False) + "\n")
            checkpoint[ck] = rec
            total_items += len(data)
            for d in data:
                if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                    aid = str(d.get("id"))
                    u1_ids.add(aid)
                    r = set(d.get("itemRestrictions") or [])
                    if ("Limited" in r or "LimitedUnique" in r) and aid not in seen_lim_ids:
                        seen_lim_ids.add(aid)
                        new_lim_this_q += 1

            if page_num % 10 == 0 or not next_cursor or status != 200:
                log(f"  {qkey} p{page_num}: status={status} items={len(data)} total={total_items} new_lim={new_lim_this_q} next={bool(next_cursor)} rl={rl.get('x-ratelimit-remaining','?')}")
            if status != 200:
                stop_reason = f"http_{status}: {(err or '')[:100]}"
                if status == 400 and page_num > 1:
                    hit_cap = True
                break
            if not next_cursor:
                if total_items >= 995 and page_num >= 34:
                    hit_cap = True
                    stop_reason = f"roblox_1000_result_server_cap ({total_items} items at p{page_num})"
                else:
                    stop_reason = "completed_end_of_cursor"
                break
            cursor = next_cursor
        else:
            hit_cap = True
            stop_reason = f"hit_max_pages_{max_pages}"

        cov_updates.append({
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
        upsert_coverage(cov_updates)
        log(f"DONE {qkey}: pages={page_num} items={total_items} u1={len(u1_ids)} new_lim={new_lim_this_q} hit_cap={hit_cap} reason={stop_reason}")

    log(f"TOTAL NEW Limited/Limited U DISCOVERED BY EXTRA HAT PARTITIONS: {len(seen_lim_ids) - pre_count} (total now {len(seen_lim_ids)})")

if __name__ == "__main__":
    main()
