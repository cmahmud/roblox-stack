#!/usr/bin/env python3
"""L9 step 2: search each unresolved historical display name against official User/1 catalogue.

Resumable via raw/unresolved_search_pages.jsonl. Queries are the exact historical display
name with trailing partial-read markers stripped (the raw name is kept in the record).
"""
import csv
import json
import re
import sys
import urllib.parse

sys.path.insert(0, "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/scripts")
import l9_common as C

RAW = C.RAW / "unresolved_search_pages.jsonl"
MAX_PAGES = 3


def clean_name(name):
    n = name
    n = re.sub(r"\s*\[.*?\]\s*", " ", n)          # [partial read ...] markers
    n = re.sub(r"^c:\s*$", "", n)                  # unreadable tile stub
    n = re.sub(r"\s+", " ", n).strip(" -")
    return n


def main():
    C.RAW.mkdir(parents=True, exist_ok=True)
    _, _, unresolved, _ = C.load_index()
    work = []
    for row in unresolved:
        q = clean_name(row["item_name"])
        if not q or len(q) < 3:
            continue
        work.append((row["catalogue_key"], row["item_name"], q))

    existing = {}
    for rec in C.load_jsonl(RAW):
        existing[(rec["query_key"], rec["page_num"])] = rec
    C.log("step2 start: %d unresolved rows, %d searchable, %d checkpointed pages"
          % (len(unresolved), len(work), len(existing)))

    state = {"last_t": 0.0}
    for wi, (key, raw_name, q) in enumerate(work, 1):
        C.check_stop("step2 unresolved %d/%d" % (wi, len(work)))
        qkey = "unres_%s" % key
        cursor = ""
        pnum = 0
        u1 = 0
        while pnum < MAX_PAGES:
            pnum += 1
            ck = (qkey, pnum)
            if ck in existing:
                rec = existing[ck]
                data = rec.get("data") or []
                u1 += sum(1 for d in data
                          if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1")
                if rec.get("status") != 200 or not rec.get("next_cursor"):
                    break
                cursor = rec["next_cursor"]
                continue
            params = C.search_params(q, cursor=cursor if cursor else None)
            url = C.SEARCH_URL + "?" + urllib.parse.urlencode(params)
            r = C.fetch(url, C.SEARCH_MIN_INTERVAL, "search", state)
            body = r.get("body") or {}
            data = body.get("data") or [] if r["status"] == 200 else []
            nxt = (body.get("nextPageCursor") or "") if r["status"] == 200 else ""
            rec = {
                "query_key": qkey, "hist_key": key, "historical_display_name": raw_name,
                "query_used": q, "page_num": pnum, "params": params, "url": r["url"],
                "status": r["status"], "retrieved_utc": r["retrieved_utc"],
                "response_sha256": r["response_sha256"], "headers_rl": r["headers_rl"],
                "items_count": len(data), "next_cursor": nxt, "error": r["error"], "data": data,
            }
            C.append_jsonl(RAW, rec)
            existing[ck] = rec
            u1 += sum(1 for d in data
                      if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1")
            if r["status"] != 200:
                C.log("  %s status=%s %s" % (qkey, r["status"], (r["error"] or "")[:100]))
                break
            if not nxt or not data:
                break
            cursor = nxt
        C.log("UNRES %s %r -> pages=%d user1_items=%d" % (key, q, pnum, u1))

    C.log("step2 done: stats=%s" % json.dumps(C.STATS, sort_keys=True))


if __name__ == "__main__":
    main()
