#!/usr/bin/env python3
"""Step 1b: Verify baseline IDs missing from search + any roster/significance candidate IDs via economy v2 asset details."""
import csv
import hashlib
import json
import re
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
LOG_PATH = WORKDIR / "step2_verify_details.log"
UA = "catalogue-audit/1.0"
MIN_INTERVAL = 2.1  # <= ~28.5 req/min (conservative under 30/min rule)

def log(msg):
    ts = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    line = f"[{ts}] {msg}"
    with open(LOG_PATH, "a", encoding="utf-8") as f:
        f.write(line + "\n")
    print(line, flush=True)

def load_search_ids():
    ids = set()
    if not SEARCH_JSONL.exists():
        return ids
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
                        ids.add(str(d.get("id")))
            except Exception:
                continue
    return ids

def load_details_checkpoint():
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
                out[str(rec["asset_id"])] = rec
            except Exception:
                continue
    return out

def extract_ids_from_csv(path):
    ids = set()
    if not path.exists():
        return ids
    with open(path, "r", newline="", encoding="utf-8-sig") as f:
        reader = csv.DictReader(f)
        for row in reader:
            for k, v in row.items():
                if not k or not v:
                    continue
                kl = k.lower()
                if "asset_id" in kl or "assetid" in kl or kl == "id":
                    val = v.strip()
                    if re.fullmatch(r"\d+", val):
                        ids.add(val)
    return ids

def fetch_details(asset_id, rl_state):
    now = time.monotonic()
    wait = MIN_INTERVAL - (now - rl_state["last_t"])
    if wait > 0:
        time.sleep(wait)

    url = f"https://economy.roblox.com/v2/assets/{asset_id}/details"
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
                try:
                    rem = int(headers.get("x-ratelimit-remaining", "99"))
                    reset = int(headers.get("x-ratelimit-reset", "0"))
                    if rem <= 1 and reset > 0:
                        log(f"Rate limit remaining={rem}, sleeping {reset+1}s")
                        time.sleep(reset + 1)
                except ValueError:
                    pass
                return {
                    "asset_id": str(asset_id),
                    "url": url,
                    "status": resp.status,
                    "retrieved_utc": utc,
                    "response_sha256": sha,
                    "headers_rl": rl,
                    "body": body,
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
                "body": None,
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
                "body": None,
                "error": str(e)[:300],
            }

def main():
    search_ids = load_search_ids()
    baseline_ids = set()
    with open(BACKUP_DIR / "Case Clicker - L6 Complete Item List.csv", "r", newline="", encoding="utf-8-sig") as f:
        for row in csv.DictReader(f):
            aid = (row.get("roblox_asset_id") or "").strip()
            if aid:
                baseline_ids.add(aid)

    missing_baseline = baseline_ids - search_ids
    roster_ids = extract_ids_from_csv(WORKDIR / "historical_roster.csv")
    sig_ids = extract_ids_from_csv(WORKDIR / "significance_candidates.csv")
    extra_ids = (roster_ids | sig_ids) - search_ids

    # Verify all missing baseline + all roster/sig IDs not in search (and also verify any roster/sig IDs in search just in case)
    to_verify = sorted(missing_baseline | roster_ids | sig_ids, key=lambda x: int(x) if x.isdigit() else 0)
    done = load_details_checkpoint()
    pending = [aid for aid in to_verify if aid not in done]

    log(f"Search User/1 IDs: {len(search_ids)} | Baseline IDs: {len(baseline_ids)} | Missing baseline: {len(missing_baseline)}")
    log(f"Roster IDs: {len(roster_ids)} | Significance candidate IDs: {len(sig_ids)} | Extra missing: {len(extra_ids)}")
    log(f"Total to verify: {len(to_verify)} | Already checkpointed: {len(done)} | Pending: {len(pending)}")

    rl_state = {"last_t": 0.0}
    DETAILS_JSONL.parent.mkdir(parents=True, exist_ok=True)
    for i, aid in enumerate(pending, 1):
        rec = fetch_details(aid, rl_state)
        with open(DETAILS_JSONL, "a", encoding="utf-8") as f:
            f.write(json.dumps(rec, ensure_ascii=False) + "\n")
        if i % 20 == 0 or i == len(pending) or rec["status"] != 200:
            name = (rec.get("body") or {}).get("Name", "") if rec["status"] == 200 else ""
            creator = (rec.get("body") or {}).get("Creator") or {}
            log(f"  [{i}/{len(pending)}] {aid}: status={rec['status']} creator={creator.get('CreatorType')}/{creator.get('CreatorTargetId')} name={name[:40]}")
    log("DONE step2_verify_details.")

if __name__ == "__main__":
    main()
