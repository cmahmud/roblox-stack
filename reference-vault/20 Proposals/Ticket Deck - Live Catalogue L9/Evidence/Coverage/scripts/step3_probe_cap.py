#!/usr/bin/env python3
"""L9 step 3: bounded probe of documented keyword search reach vs a capped control.

Control: `Dominus`, which ends at 96 items (p4) with sorting disabled.
Probe:   `Korblox`, paged with both SortType=0 (relevance) and SortType=3 (updated).
Question: can documented keyword search reach past the 400-result cursor wall that the
L6 categorical partitions hit at 1000? Read-only research; writes only to this dir.
"""
import json
import sys
import urllib.parse

sys.path.insert(0, "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/scripts")
import l9_common as C

RAW = C.RAW / "probe_pages.jsonl"
MAX_PAGES = 22

JOBS = [
    ("ctl_dominus_sort0", "Dominus", {"SortType": "0"}, 6),
    ("probe_korblox_sort0", "Korblox", {"SortType": "0"}, MAX_PAGES),
    ("probe_korblox_sort3", "Korblox", {"SortType": "3"}, MAX_PAGES),
    ("probe_valkyrie_sort0", "Valkyrie", {"SortType": "0"}, MAX_PAGES),
]


def main():
    existing = {}
    for rec in C.load_jsonl(RAW):
        existing[(rec["query_key"], rec["page_num"])] = rec
    C.log("step3 probe start: %d checkpointed pages, %d jobs" % (len(existing), len(JOBS)))
    state = {"last_t": 0.0}

    for qkey, kw, extra, maxp in JOBS:
        cursor = ""
        pnum = 0
        u1 = 0
        for pnum in range(1, maxp + 1):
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
            params = C.search_params(kw, cursor=cursor if cursor else None, extra=extra)
            url = C.SEARCH_URL + "?" + urllib.parse.urlencode(params)
            r = C.fetch(url, C.SEARCH_MIN_INTERVAL, "search", state)
            body = r.get("body") or {}
            data = body.get("data") or [] if r["status"] == 200 else []
            nxt = (body.get("nextPageCursor") or "") if r["status"] == 200 else ""
            rec = {"query_key": qkey, "keyword": kw, "extra": extra, "page_num": pnum,
                   "params": params, "url": r["url"], "status": r["status"],
                   "retrieved_utc": r["retrieved_utc"], "response_sha256": r["response_sha256"],
                   "headers_rl": r["headers_rl"], "items_count": len(data),
                   "next_cursor": nxt, "error": r["error"], "data": data}
            C.append_jsonl(RAW, rec)
            existing[ck] = rec
            u1 += sum(1 for d in data
                      if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1")
            if r["status"] != 200:
                C.log("  %s p%d status=%s err=%s" % (qkey, pnum, r["status"], (r["error"] or "")[:120]))
                break
            if not nxt or not data:
                break
            cursor = nxt
        C.log("PROBE %s (%s %s): pages=%d u1=%d" % (qkey, kw, extra, pnum, u1))

    # Distinct-id accounting across all probe/control pages
    ids = set()
    per = {}
    for rec in existing.values():
        if rec.get("status") != 200:
            continue
        for d in rec.get("data") or []:
            if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                ids.add(str(d.get("id")))
        per.setdefault(rec["query_key"], set()).update(
            str(d.get("id")) for d in (rec.get("data") or [])
            if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1")
    C.log("step3 done: distinct user1 ids across probe=%d per_query=%s stats=%s"
          % (len(ids), json.dumps({k: len(v) for k, v in per.items()}, sort_keys=True),
             json.dumps(C.STATS, sort_keys=True)))


if __name__ == "__main__":
    main()
