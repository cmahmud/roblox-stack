#!/usr/bin/env python3
"""Round 2 coverage closure: C1 recursive MinPrice/MaxPrice bands + C2 keyword token partitions on Hats."""
import csv
import hashlib
import json
import re
import time
import urllib.error
import urllib.parse
import urllib.request
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

WORKDIR = Path("~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit/_work")
RAW_PATH = WORKDIR / "raw" / "search_pages.jsonl"
COV_PATH = WORKDIR / "coverage_queries.csv"
LOG_PATH = WORKDIR / "step1c_round2_coverage.log"
STATS_PATH = WORKDIR / "round2_method_stats.json"
BASE_URL = "https://catalog.roblox.com/v1/search/items/details"
UA = "catalogue-audit/1.0"
MAX_TOTAL_QUERIES = 120

STOPWORDS = {
    "the", "and", "for", "with", "that", "from", "you", "your", "are", "was",
    "hat", "cap", "helm", "helmet", "mask", "hood", "head", "of", "in", "on", "to", "a", "an",
    "not", "all", "new", "old", "big", "little", "top", "my", "his", "her", "its", "this",
}

def log(msg):
    ts = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    line = f"[{ts}] {msg}"
    with open(LOG_PATH, "a", encoding="utf-8") as f:
        f.write(line + "\n")
    print(line, flush=True)

def load_checkpoint():
    pages = {}
    lim_ids = set()
    hat_names = {}
    if not RAW_PATH.exists():
        return pages, lim_ids, hat_names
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
                        if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1" and d.get("itemType") != "Bundle":
                            r = set(d.get("itemRestrictions") or [])
                            if "Limited" in r or "LimitedUnique" in r:
                                aid = str(d.get("id"))
                                lim_ids.add(aid)
                                if str(d.get("assetType")) == "8":
                                    hat_names[aid] = d.get("name") or ""
            except Exception:
                continue
    return pages, lim_ids, hat_names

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

def run_query(qkey, params, checkpoint, seen_lim_ids, hat_names, rl_state, max_pages=38):
    cursor = ""
    page_num = 0
    total_items = 0
    u1_ids = set()
    new_lim = []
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
                if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1" and d.get("itemType") != "Bundle":
                    aid = str(d.get("id"))
                    u1_ids.add(aid)
                    r = set(d.get("itemRestrictions") or [])
                    if ("Limited" in r or "LimitedUnique" in r) and aid not in seen_lim_ids:
                        seen_lim_ids.add(aid)
                        new_lim.append((aid, d.get("name") or ""))
                        if str(d.get("assetType")) == "8":
                            hat_names[aid] = d.get("name") or ""
            next_cursor = rec.get("next_cursor") or ""
            if status != 200:
                stop_reason = f"http_{status}: {rec.get('error','')[:100]}"
                break
            if not next_cursor:
                hit_cap = total_items >= 995 and page_num >= 34
                stop_reason = f"roblox_1000_result_server_cap ({total_items} items at p{page_num})" if hit_cap else "completed_end_of_cursor"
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
            if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1" and d.get("itemType") != "Bundle":
                aid = str(d.get("id"))
                u1_ids.add(aid)
                r = set(d.get("itemRestrictions") or [])
                if ("Limited" in r or "LimitedUnique" in r) and aid not in seen_lim_ids:
                    seen_lim_ids.add(aid)
                    new_lim.append((aid, d.get("name") or ""))
                    if str(d.get("assetType")) == "8":
                        hat_names[aid] = d.get("name") or ""
        if status != 200:
            stop_reason = f"http_{status}: {(err or '')[:100]}"
            break
        if not next_cursor:
            hit_cap = total_items >= 995 and page_num >= 34
            stop_reason = f"roblox_1000_result_server_cap ({total_items} items at p{page_num})" if hit_cap else "completed_end_of_cursor"
            break
        cursor = next_cursor
    else:
        hit_cap = True
        stop_reason = f"hit_max_pages_{max_pages}"

    cov_row = {
        "query_key": qkey,
        "params_json": json.dumps(params, sort_keys=True),
        "pages_fetched": page_num,
        "items_returned": total_items,
        "unique_user1_ids": len(u1_ids),
        "hit_cap": "yes" if hit_cap else "no",
        "stop_reason": stop_reason,
        "last_status": last_status,
        "last_retrieved_utc": last_utc,
    }
    return cov_row, new_lim, hit_cap

def extract_tokens(names, already_queried, top_n=60):
    c = Counter()
    for nm in names:
        for tok in re.findall(r"[A-Za-z]{3,}", nm):
            tl = tok.lower()
            if tl not in STOPWORDS and tl not in already_queried:
                c[tl] += 1
    return [tok for tok, _ in c.most_common(top_n)]

def main():
    checkpoint, pre_lim_ids, hat_names = load_checkpoint()
    seen_lim_ids = set(pre_lim_ids)
    rl_state = {"last_t": 0.0}
    queries_used = 0
    price_new = 0
    kw_r1_new = 0
    kw_r2_new = 0
    log(f"Starting Round 2 coverage closure. Pre-existing Limited/Limited U IDs: {len(pre_lim_ids)}, Hat names: {len(hat_names)}")

    # C1: Recursive price bands on Hats
    base_params = {
        "CreatorType": "User",
        "CreatorTargetId": "1",
        "Category": "11",
        "Subcategory": "54",
        "SalesTypeFilter": "2",
        "IncludeNotForSale": "true",
        "Limit": "30",
    }
    queue = [
        (0, 1000), (1001, 2500), (2501, 5000), (5001, 10000),
        (10001, 25000), (25001, 50000), (50001, 150000),
        (150001, 1000000), (1000001, 999999999),
    ]
    log("=== C1: Price Bands ===")
    while queue and queries_used < MAX_TOTAL_QUERIES:
        lo, hi = queue.pop(0)
        qkey = f"price_hat_{lo}_{hi}"
        params = dict(base_params, MinPrice=str(lo), MaxPrice=str(hi))
        cov_row, new_lim, hit_cap = run_query(qkey, params, checkpoint, seen_lim_ids, hat_names, rl_state)
        queries_used += 1
        price_new += len(new_lim)
        upsert_coverage([cov_row])
        log(f"  [{queries_used}/{MAX_TOTAL_QUERIES}] {qkey}: items={cov_row['items_returned']} p={cov_row['pages_fetched']} new_lim={len(new_lim)} hit_cap={hit_cap}")
        if hit_cap and (hi - lo) > 10:
            mid = (lo + hi) // 2
            queue.insert(0, (mid + 1, hi))
            queue.insert(0, (lo, mid))
            log(f"    -> Splitting {lo}..{hi} into {lo}..{mid} and {mid+1}..{hi}")

    # C2: Keyword token partitions (Round 1)
    queried_tokens = set()
    kw_r1_tokens = extract_tokens(hat_names.values(), queried_tokens, top_n=60)
    log(f"=== C2 Round 1: {len(kw_r1_tokens)} keyword tokens (budget left: {MAX_TOTAL_QUERIES - queries_used}) ===")
    kw_r1_new_names = []
    for tok in kw_r1_tokens:
        if queries_used >= MAX_TOTAL_QUERIES:
            break
        queried_tokens.add(tok)
        qkey = f"kw_hat_r1_{tok}"
        params = dict(base_params, Keyword=tok)
        cov_row, new_lim, hit_cap = run_query(qkey, params, checkpoint, seen_lim_ids, hat_names, rl_state)
        queries_used += 1
        kw_r1_new += len(new_lim)
        kw_r1_new_names.extend([nm for _, nm in new_lim])
        upsert_coverage([cov_row])
        if len(new_lim) > 0 or hit_cap or queries_used % 10 == 0:
            log(f"  [{queries_used}/{MAX_TOTAL_QUERIES}] {qkey}: items={cov_row['items_returned']} new_lim={len(new_lim)} hit_cap={hit_cap}")

    # C2 Round 2: tokens from newly discovered names (stop if round 1 added <5 or budget exhausted)
    if kw_r1_new >= 5 and queries_used < MAX_TOTAL_QUERIES:
        kw_r2_tokens = extract_tokens(kw_r1_new_names, queried_tokens, top_n=max(0, MAX_TOTAL_QUERIES - queries_used))
        log(f"=== C2 Round 2: {len(kw_r2_tokens)} tokens from {len(kw_r1_new_names)} new names ===")
        for tok in kw_r2_tokens:
            if queries_used >= MAX_TOTAL_QUERIES:
                break
            queried_tokens.add(tok)
            qkey = f"kw_hat_r2_{tok}"
            params = dict(base_params, Keyword=tok)
            cov_row, new_lim, hit_cap = run_query(qkey, params, checkpoint, seen_lim_ids, hat_names, rl_state)
            queries_used += 1
            kw_r2_new += len(new_lim)
            upsert_coverage([cov_row])
            if len(new_lim) > 0 or hit_cap or queries_used % 10 == 0:
                log(f"  [{queries_used}/{MAX_TOTAL_QUERIES}] {qkey}: items={cov_row['items_returned']} new_lim={len(new_lim)} hit_cap={hit_cap}")
    else:
        log(f"Skipping C2 Round 2 (kw_r1_new={kw_r1_new}, budget_left={MAX_TOTAL_QUERIES - queries_used})")

    stats = {
        "pre_round2_limited_ids": len(pre_lim_ids),
        "post_round2_limited_ids": len(seen_lim_ids),
        "price_bands_new_ids": price_new,
        "kw_round1_new_ids": kw_r1_new,
        "kw_round2_new_ids": kw_r2_new,
        "total_extra_queries": queries_used,
        "total_round2_new_ids": len(seen_lim_ids) - len(pre_lim_ids),
    }
    STATS_PATH.write_text(json.dumps(stats, indent=2), encoding="utf-8")
    log(f"DONE Round 2 coverage closure: {json.dumps(stats)}")

if __name__ == "__main__":
    main()
