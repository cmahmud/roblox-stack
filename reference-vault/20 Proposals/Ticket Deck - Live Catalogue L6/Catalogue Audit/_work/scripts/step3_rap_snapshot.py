#!/usr/bin/env python3
"""Step 2: One-time RAP snapshot for every verified User/1 asset classified Limited or Limited U."""
import csv
import hashlib
import json
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

BASE_DIR = Path("~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit")
BACKUP_DIR = BASE_DIR / "Input Backup"
WORKDIR = BASE_DIR / "_work"
SEARCH_JSONL = WORKDIR / "raw" / "search_pages.jsonl"
DETAILS_JSONL = WORKDIR / "raw" / "asset_details.jsonl"
RAP_JSONL = WORKDIR / "raw" / "rap_snapshot.jsonl"
LOG_PATH = WORKDIR / "step3_rap_snapshot.log"
UA = "catalogue-audit/1.0"
MIN_INTERVAL = 1.25  # ~48/min, under observed 50/60s

def log(msg):
    ts = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    line = f"[{ts}] {msg}"
    with open(LOG_PATH, "a", encoding="utf-8") as f:
        f.write(line + "\n")
    print(line, flush=True)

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

def load_target_ids():
    # Maps asset_id -> limited_class (Limited or Limited U) for verified User/1 items only
    targets = {}
    if SEARCH_JSONL.exists():
        with open(SEARCH_JSONL, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    rec = json.loads(line)
                    if rec.get("status") != 200:
                        continue
                    for d in rec.get("data") or []:
                        if d.get("creatorType") == "User" and str(d.get("creatorTargetId")) == "1":
                            aid = str(d.get("id"))
                            cls = classify_from_restrictions(d.get("itemRestrictions"))
                            if cls in ("Limited", "Limited U"):
                                targets[aid] = cls
                except Exception:
                    continue

    if DETAILS_JSONL.exists():
        with open(DETAILS_JSONL, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    rec = json.loads(line)
                    if rec.get("status") != 200 or not rec.get("body"):
                        continue
                    b = rec["body"]
                    cr = b.get("Creator") or {}
                    if cr.get("CreatorType") == "User" and str(cr.get("CreatorTargetId")) == "1":
                        aid = str(rec["asset_id"])
                        cls = classify_from_details(b)
                        if cls in ("Limited", "Limited U"):
                            targets[aid] = cls
                except Exception:
                    continue
    return targets

def load_checkpoint():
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
                out[str(rec["asset_id"])] = rec
            except Exception:
                continue
    return out

def fetch_rap(asset_id, rl_state):
    now = time.monotonic()
    wait = MIN_INTERVAL - (now - rl_state["last_t"])
    if wait > 0:
        time.sleep(wait)

    url = f"https://economy.roblox.com/v1/assets/{asset_id}/resale-data"
    retries = 0
    while True:
        rl_state["last_t"] = time.monotonic()
        req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "application/json"})
        utc = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        try:
            with urllib.request.urlopen(req, timeout=25) as resp:
                raw = resp.read()
                headers = {k.lower(): v for k, v in resp.headers.items()}
                rl = {k: v for k, v in headers.items() if "rate" in k or "retry" in k}
                sha = hashlib.sha256(raw).hexdigest()
                body = json.loads(raw.decode("utf-8"))
                # Respect x-ratelimit-remaining strictly
                try:
                    rem = int(headers.get("x-ratelimit-remaining", "99"))
                    reset = int(headers.get("x-ratelimit-reset", "0"))
                    if rem <= 1 and reset > 0:
                        log(f"Rate limit remaining={rem}, sleeping {reset+2}s")
                        time.sleep(reset + 2)
                except ValueError:
                    pass
                rap = body.get("recentAveragePrice")
                pdp = body.get("priceDataPoints") or []
                latest_pt = pdp[0].get("date") if pdp and isinstance(pdp[0], dict) else None
                return {
                    "asset_id": str(asset_id),
                    "url": url,
                    "status": resp.status,
                    "retrieved_utc": utc,
                    "response_sha256": sha,
                    "headers_rl": rl,
                    "recentAveragePrice": rap,
                    "assetStock": body.get("assetStock"),
                    "sales": body.get("sales"),
                    "numberRemaining": body.get("numberRemaining"),
                    "originalPrice": body.get("originalPrice"),
                    "latest_price_point_date": latest_pt,
                    "price_points_count": len(pdp),
                    "error": None,
                }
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
                log(f"HTTP 429 on {asset_id} retry {retries}/3; sleeping {sleep_s}s")
                time.sleep(sleep_s)
                continue
            if 500 <= e.code < 600 and retries < 3:
                retries += 1
                log(f"HTTP {e.code} on {asset_id} retry {retries}/3; sleeping 15s")
                time.sleep(15)
                continue
            return {
                "asset_id": str(asset_id),
                "url": url,
                "status": e.code,
                "retrieved_utc": utc,
                "response_sha256": sha,
                "headers_rl": rl,
                "recentAveragePrice": None,
                "error": err_txt,
            }
        except Exception as e:
            if retries < 3:
                retries += 1
                log(f"Error {e} on {asset_id} retry {retries}/3; sleeping 10s")
                time.sleep(10)
                continue
            return {
                "asset_id": str(asset_id),
                "url": url,
                "status": 0,
                "retrieved_utc": utc,
                "response_sha256": "",
                "headers_rl": {},
                "recentAveragePrice": None,
                "error": str(e)[:300],
            }

def main():
    targets = load_target_ids()
    # Prioritize baseline IDs first so core items are captured immediately
    baseline_ids = set()
    with open(BACKUP_DIR / "Case Clicker - L6 Complete Item List.csv", "r", newline="", encoding="utf-8-sig") as f:
        for row in csv.DictReader(f):
            aid = (row.get("roblox_asset_id") or "").strip()
            if aid:
                baseline_ids.add(aid)

    done = load_checkpoint()
    ordered = sorted(targets.keys(), key=lambda x: (0 if x in baseline_ids else 1, int(x) if x.isdigit() else 0))
    pending = [aid for aid in ordered if aid not in done]

    log(f"Total Limited/Limited U targets: {len(targets)} (baseline={sum(1 for x in targets if x in baseline_ids)}) | Already done: {len(done)} | Pending: {len(pending)}")
    rl_state = {"last_t": 0.0}
    RAP_JSONL.parent.mkdir(parents=True, exist_ok=True)
    for i, aid in enumerate(pending, 1):
        rec = fetch_rap(aid, rl_state)
        with open(RAP_JSONL, "a", encoding="utf-8") as f:
            f.write(json.dumps(rec, ensure_ascii=False) + "\n")
        if i % 25 == 0 or i == len(pending) or rec["status"] not in (200, 400):
            log(f"  [{i}/{len(pending)}] {aid}: status={rec['status']} rap={rec.get('recentAveragePrice')} rl={rec['headers_rl'].get('x-ratelimit-remaining','?')}")
    log("DONE step3_rap_snapshot.")

if __name__ == "__main__":
    main()
