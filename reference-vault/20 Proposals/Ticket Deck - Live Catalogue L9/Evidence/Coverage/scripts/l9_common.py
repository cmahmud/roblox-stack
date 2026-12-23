#!/usr/bin/env python3
"""L9 coverage reconciliation - shared HTTP + checkpoint helpers.

Owned output dir only. Read-only elsewhere. No cookies, no credentials, no XSRF.
Endpoints (documented, public, unauthenticated):
  GET https://catalog.roblox.com/v1/search/items/details
  GET https://economy.roblox.com/v2/assets/{id}/details
"""
import hashlib
import json
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

OUT = Path("~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage")
RAW = OUT / "raw"
LOG = OUT / "run.log"
INDEX = Path(
    "~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L6/"
    "Catalogue Audit/Case Clicker - Master Item Catalogue.csv"
)
UA = "l9-coverage-audit/1.0"

SEARCH_URL = "https://catalog.roblox.com/v1/search/items/details"
DETAILS_URL = "https://economy.roblox.com/v2/assets/{}/details"

# Budgets: search <=10/min -> 6.5s spacing (9.2/min); details <=20/min -> 3.2s spacing (18.7/min)
SEARCH_MIN_INTERVAL = 6.5
DETAILS_MIN_INTERVAL = 3.2

STATS = {"search_requests": 0, "details_requests": 0, "retries_429": 0, "retries_5xx": 0, "rl_sleeps": 0}


def utc_now():
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def log(msg):
    line = "[%s] %s" % (utc_now(), msg)
    LOG.parent.mkdir(parents=True, exist_ok=True)
    with open(LOG, "a", encoding="utf-8") as f:
        f.write(line + "\n")
    print(line, flush=True)


def _headers_subset(headers):
    out = {}
    for k, v in headers.items():
        kl = k.lower()
        if "rate" in kl or "retry" in kl:
            out[kl] = v
    return out


def fetch(url, min_interval, kind, state):
    """GET url with pacing, 429/5xx retries, and full response checkpointing."""
    now = time.monotonic()
    wait = min_interval - (now - state["last_t"])
    if wait > 0:
        time.sleep(wait)

    retries = 0
    retries_5xx = 0
    while True:
        state["last_t"] = time.monotonic()
        STATS["%s_requests" % kind] += 1
        req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "application/json"})
        utc = utc_now()
        try:
            with urllib.request.urlopen(req, timeout=30) as resp:
                raw = resp.read()
                hdrs = _headers_subset(resp.headers)
                sha = hashlib.sha256(raw).hexdigest()
                body = json.loads(raw.decode("utf-8"))
                try:
                    rem = int(hdrs.get("x-ratelimit-remaining", "99"))
                    reset = int(float(hdrs.get("x-ratelimit-reset", "0")))
                    if rem <= 0 and reset > 0:
                        STATS["rl_sleeps"] += 1
                        log("rate-limit remaining=0, sleeping %ss" % (reset + 1))
                        time.sleep(reset + 1)
                except ValueError:
                    pass
                return {"url": url, "status": 200, "retrieved_utc": utc, "response_sha256": sha,
                        "headers_rl": hdrs, "body": body, "error": None}
        except urllib.error.HTTPError as e:
            raw = e.read() if e.fp else b""
            hdrs = _headers_subset(e.headers) if e.headers else {}
            sha = hashlib.sha256(raw).hexdigest()
            err = raw.decode("utf-8", "replace")[:300]
            if e.code == 429 and retries < 3:
                retries += 1
                STATS["retries_429"] += 1
                ra = hdrs.get("retry-after")
                try:
                    sleep_s = max(60, int(ra)) if ra else 65
                except ValueError:
                    sleep_s = 65
                log("HTTP 429 retry %d/3; sleeping %ss" % (retries, sleep_s))
                time.sleep(sleep_s)
                continue
            if 500 <= e.code < 600 and retries_5xx < 3:
                retries_5xx += 1
                STATS["retries_5xx"] += 1
                log("HTTP %d retry %d/3; sleeping 15s" % (e.code, retries_5xx))
                time.sleep(15)
                continue
            return {"url": url, "status": e.code, "retrieved_utc": utc, "response_sha256": sha,
                    "headers_rl": hdrs, "body": None, "error": err}
        except Exception as e:  # noqa: BLE001 - network/timeout robustness
            if retries_5xx < 3:
                retries_5xx += 1
                STATS["retries_5xx"] += 1
                log("network error %s retry %d/3; sleeping 10s" % (e, retries_5xx))
                time.sleep(10)
                continue
            return {"url": url, "status": 0, "retrieved_utc": utc, "response_sha256": "",
                    "headers_rl": {}, "body": None, "error": str(e)[:300]}


def load_jsonl(path):
    """Return list of records; later records win on duplicate key fields."""
    out = []
    if not path.exists():
        return out
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                out.append(json.loads(line))
            except ValueError:
                continue
    return out


def append_jsonl(path, rec):
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "a", encoding="utf-8") as f:
        f.write(json.dumps(rec, ensure_ascii=False) + "\n")


def load_index():
    import csv
    rows = list(csv.DictReader(open(INDEX, encoding="utf-8-sig")))
    verified = [r for r in rows if r["row_type"] == "verified_official"]
    unresolved = [r for r in rows if r["row_type"] == "unresolved_historical"]
    ids = set()
    for r in verified:
        aid = (r.get("roblox_asset_id") or "").strip()
        if aid.isdigit():
            ids.add(aid)
    return rows, verified, unresolved, ids


def search_params(keyword, cursor=None, extra=None):
    p = {
        "CreatorType": "User",
        "CreatorTargetId": "1",
        "IncludeNotForSale": "true",
        "Keyword": keyword,
        "Limit": "30",
    }
    if extra:
        p.update(extra)
    if cursor:
        p["Cursor"] = cursor
    return p

HARD_STOP = Path("~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/SIGNAL_hard_stop")


def hard_stop(reason):
    """Owner-requested immediate halt. Another worker creates the signal file."""
    if HARD_STOP.exists():
        return True
    return None


def check_stop(run_tag=""):
    if HARD_STOP.exists():
        log("HARD STOP signal present (%s): halting %s" % (HARD_STOP.read_text().strip()[:300], run_tag))
        raise SystemExit(99)
