#!/usr/bin/env python3
"""L9 step 1: Dominus / iconic-family keyword sweep against official User/1 catalogue.

Resumable: each page is checkpointed to raw/search_pages.jsonl.
"""
import json
import sys
import urllib.parse

sys.path.insert(0, "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/scripts")
import l9_common as C

# Ordered so the highest-value families run first. max_pages bounds each term.
QUERIES = [
    ("kw_dominus", "Dominus", 10),
    ("kw_valkyrie", "Valkyrie", 10),
    ("kw_domino", "Domino", 8),
    ("kw_sparkle_time", "Sparkle Time", 8),
    ("kw_federation", "Federation", 8),
    ("kw_antlers", "Antlers", 8),
    ("kw_clockwork", "Clockwork", 6),
    ("kw_fedora", "Fedora", 8),
    ("kw_korblox", "Korblox", 6),
    ("kw_ban_hammer", "Ban Hammer", 4),
    ("kw_tablet", "Tablet", 6),
    ("kw_intern", "Intern", 6),
    ("kw_admin", "Admin", 6),
    ("kw_bloxy", "Bloxy", 6),
    ("kw_eggmin", "Eggmin", 6),
]

RAW = C.RAW / "search_pages.jsonl"


def main():
    C.RAW.mkdir(parents=True, exist_ok=True)
    existing = {}
    for rec in C.load_jsonl(RAW):
        existing[(rec["query_key"], rec["page_num"])] = rec
    C.log("step1 start: %d checkpointed pages, %d terms" % (len(existing), len(QUERIES)))

    state = {"last_t": 0.0}
    for qkey, kw, max_pages in QUERIES:
        cursor = ""
        pnum = 0
        items_total = 0
        u1_ids = set()
        while pnum < max_pages:
            pnum += 1
            ck = (qkey, pnum)
            if ck in existing:
                rec = existing[ck]
                data = rec.get("data") or []
                items_total += len(data)
                for d in data:
                    if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                        u1_ids.add(str(d.get("id")))
                if rec["status"] != 200 or not rec.get("next_cursor"):
                    break
                cursor = rec["next_cursor"]
                continue

            params = C.search_params(kw, cursor=cursor if cursor else None)
            url = C.SEARCH_URL + "?" + urllib.parse.urlencode(params)
            r = C.fetch(url, C.SEARCH_MIN_INTERVAL, "search", state)
            body = r.get("body") or {}
            data = body.get("data") or [] if r["status"] == 200 else []
            nxt = (body.get("nextPageCursor") or "") if r["status"] == 200 else ""
            rec = {
                "query_key": qkey, "keyword": kw, "page_num": pnum, "params": params,
                "url": r["url"], "status": r["status"], "retrieved_utc": r["retrieved_utc"],
                "response_sha256": r["response_sha256"], "headers_rl": r["headers_rl"],
                "items_count": len(data), "next_cursor": nxt, "error": r["error"], "data": data,
            }
            C.append_jsonl(RAW, rec)
            existing[ck] = rec
            items_total += len(data)
            for d in data:
                if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                    u1_ids.add(str(d.get("id")))
            C.log("  %s p%d status=%s items=%d u1_cum=%d next=%s rl=%s"
                  % (qkey, pnum, r["status"], len(data), len(u1_ids), bool(nxt),
                     r["headers_rl"].get("x-ratelimit-remaining", "?")))
            if r["status"] != 200:
                C.log("  stop %s after status %s: %s" % (qkey, r["status"], (r["error"] or "")[:120]))
                break
            if not nxt or not data:
                break
            cursor = nxt
        C.log("TERM %s (%s): pages=%d items=%d u1=%d" % (qkey, kw, pnum, items_total, len(u1_ids)))

    all_u1 = {}
    for rec in existing.values():
        if rec.get("status") != 200:
            continue
        for d in rec.get("data") or []:
            if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                all_u1[str(d.get("id"))] = d
    C.log("step1 done: %d unique User/1 items across all keyword pages; stats=%s"
          % (len(all_u1), json.dumps(C.STATS, sort_keys=True)))


if __name__ == "__main__":
    main()
