"""Build a private Accessory Catalogue A1 register from two vetted JSON manifests.
No network, Roblox calls, price fetches or game data mutation.
Usage: python3 build_register.py REFERENCES.json PLAYABLE.json OUTPUT.sqlite
"""
import datetime as dt
import json
import pathlib
import sqlite3
import sys

SCOPES = ("metadata", "thumbnail", "preview_3d", "equip_preview", "reward", "transfer", "redistribute")
PERMITTED_LOCAL = {"metadata", "thumbnail", "preview_3d", "equip_preview", "reward"}
RARITIES = ("Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Ultimate", "Unobtainable")
SCHEMA = """
PRAGMA foreign_keys=ON;
CREATE TABLE items (
  item_id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  creator TEXT NOT NULL,
  category TEXT NOT NULL,
  origin TEXT NOT NULL CHECK(origin IN ('platform-reference', 'project-original')),
  roblox_asset_id TEXT UNIQUE,
  asset_created_date TEXT,
  release_date TEXT,
  limited INTEGER CHECK(limited IN (0,1)),
  limited_u INTEGER CHECK(limited_u IN (0,1)),
  primary_off_sale INTEGER CHECK(primary_off_sale IN (0,1)),
  exclusive INTEGER CHECK(exclusive IN (0,1)),
  availability TEXT NOT NULL,
  rarity TEXT CHECK(rarity IN ('Common','Uncommon','Rare','Epic','Legendary','Mythical','Ultimate','Unobtainable')),
  provisional_game_rap INTEGER CHECK(provisional_game_rap >= 0),
  thumbnail TEXT,
  model_3d TEXT,
  equipment TEXT,
  raw_json TEXT NOT NULL,
  CHECK((origin='platform-reference' AND roblox_asset_id IS NOT NULL AND rarity IS NULL AND provisional_game_rap IS NULL
     AND thumbnail IS NULL AND model_3d IS NULL AND equipment IS NULL)
    OR (origin='project-original' AND roblox_asset_id IS NULL AND rarity IS NOT NULL AND provisional_game_rap IS NOT NULL))
);
CREATE TABLE asset_rights (
  item_id TEXT NOT NULL REFERENCES items(item_id),
  scope TEXT NOT NULL CHECK(scope IN ('metadata','thumbnail','preview_3d','equip_preview','reward','transfer','redistribute')),
  decision TEXT NOT NULL CHECK(decision IN ('reference-only','local-original','not-verified','out-of-scope')),
  evidence TEXT NOT NULL,
  PRIMARY KEY(item_id, scope)
);
CREATE TABLE rap_observations (
  item_id TEXT NOT NULL REFERENCES items(item_id),
  source TEXT NOT NULL,
  observed_utc TEXT NOT NULL,
  reference_rap_robux INTEGER NOT NULL CHECK(reference_rap_robux >= 0),
  note TEXT NOT NULL,
  PRIMARY KEY(item_id, source, observed_utc)
);
CREATE TABLE sources (item_id TEXT NOT NULL REFERENCES items(item_id), url TEXT NOT NULL,
  PRIMARY KEY(item_id,url));
CREATE INDEX by_name ON items(name COLLATE NOCASE, item_id);
CREATE INDEX by_category ON items(origin, category, name COLLATE NOCASE);
CREATE INDEX by_rarity ON items(origin, rarity, name COLLATE NOCASE);
CREATE VIEW research_catalogue AS SELECT * FROM items WHERE origin='platform-reference';
CREATE VIEW playable_catalogue AS SELECT i.* FROM items AS i JOIN asset_rights AS r
  ON i.item_id=r.item_id WHERE i.origin='project-original' AND r.scope='reward' AND r.decision='local-original';
"""

def normalize_list(doc):
    if isinstance(doc, list):
        rows = doc
    else:
        rows = next((doc[k] for k in ("items", "records", "references", "originals", "playable", "rows", "candidates") if isinstance(doc.get(k), list)), None)
    if not isinstance(rows, list) or not all(isinstance(row, dict) for row in rows):
        raise ValueError("expected a list of item objects")
    return rows

def string(v, default=None):
    if v is None:
        return default
    if isinstance(v, dict):
        return v.get("name") or json.dumps(v, sort_keys=True)
    if isinstance(v, list):
        return json.dumps(v, ensure_ascii=False)
    return str(v)

def flag(raw, *keys):
    for name in keys:
        if raw.get(name) is not None and isinstance(raw[name], bool):
            return int(raw[name])
    return None

def int_exact(value):
    if isinstance(value, bool) or value is None:
        return None
    if isinstance(value, int):
        return value if 0 <= value <= 2**53-1 else None
    if isinstance(value, str) and value.isdecimal():
        num = int(value)
        return num if 0 <= num <= 2**53-1 else None
    return None

def utc_ok(value):
    try:
        return dt.datetime.fromisoformat(value.replace("Z", "+00:00")).utcoffset() == dt.timedelta()
    except (ValueError, AttributeError, TypeError):
        return False

def put(con, row, real):
    aid = row.get("robloxAssetId")
    key = row["id"]
    assert isinstance(key, str) and key and isinstance(row["name"], str) and row["name"].strip()
    assert (real and aid and str(aid).isdecimal()) or (not real and not aid), "origin and platform ID disagree"
    rarity = None
    value = None
    if not real:
        if row.get("permission") not in {"original-local", "local-original"} or row.get("playable") is False:
            raise ValueError(f"unverified playable rights for {key}")
        rarity = row["rarity"]
        if isinstance(rarity, int) and 1 <= rarity <= 8:
            rarity = RARITIES[rarity-1]
        if rarity not in RARITIES:
            raise ValueError(f"invalid local rarity {rarity}")
        value = int_exact(row.get("inGameRap", row.get("provisionalRap")))
        if value is None:
            raise ValueError(f"invalid provisional RAP for {key}")
    flat = row.get("status")
    if not isinstance(flat, dict): flat = {}
    flags = {**flat, **row}
    con.execute("INSERT INTO items VALUES("+",".join("?"*19)+")", (
        key, row["name"], string(row.get("creator"),"Unknown"), string(row.get("category"),"Unknown"),
        "platform-reference" if real else "project-original", str(aid) if real else None,
        string(row.get("assetCreatedDate", row.get("assetCreatedUtc",row.get("createdUtc")))),
        row.get("releaseDate") if isinstance(row.get("releaseDate"), str) else None,
        flag(flags, "limited", "isLimited"), flag(flags, "limitedU", "limitedUnique", "isLimitedUnique"),
        flag(flags, "offSale", "primaryOffSale"), flag(flags,"exclusive","isExclusive"),
        string(row.get("availability"), "Unknown" if real else "Local"),
        rarity,value, None if real else string(row.get("thumbnail")),
        None if real else string(row.get("model",row.get("model3d"))),
        None if real else string(row.get("equipment")),
        json.dumps(row, ensure_ascii=False, sort_keys=True)))
    source_urls = row.get("sourceUrls", []) or []
    if isinstance(source_urls, str): source_urls = [source_urls]
    if real:
        source_urls = list(source_urls) + [f"https://www.roblox.com/catalog/{aid}"]
    for url in sorted({s for s in source_urls if isinstance(s,str) and s.startswith("https://")}):
        con.execute("INSERT INTO sources VALUES (?,?)", (key,url))
    for scope in SCOPES:
        decision = "reference-only" if real and scope=="metadata" else "not-verified" if real else "local-original" if scope in PERMITTED_LOCAL else "out-of-scope"
        evidence = ("Primary listings and audited metadata only; no playable asset rights." if real
          else "Project-original mock prototype only; no avatar ownership grant, transfer or standalone redistribution.")
        con.execute("INSERT INTO asset_rights VALUES (?,?,?,?)", (key,scope,decision,evidence))
    if real:
        observations=row.get("rapObservations") or []
        if not isinstance(observations,list): raise ValueError("unexpected RAP observations")
        if row.get("referenceRap") is not None and isinstance(row.get("referenceSource"),str):
            observations = observations + [{"value": row["referenceRap"],"source":row["referenceSource"],"observedUtc":row.get("referenceRapObservedUtc") or row.get("observedUtc")}]
        for rap in observations:
            if not isinstance(rap,dict): continue
            v = int_exact(rap.get("referenceRap",rap.get("value",rap.get("rap"))))
            url = rap.get("source",rap.get("referenceSource"))
            t = rap.get("observedUtc")
            if v is not None and isinstance(url,str) and url.startswith("https://") and utc_ok(t):
                con.execute("INSERT OR IGNORE INTO rap_observations VALUES (?,?,?,?,?)",
                    (key,url,t,v,"Platform RAP in Robux; observed snapshot; never game valuation."))

def main():
    ref, local, output = map(pathlib.Path, sys.argv[1:])
    refs, originals = [normalize_list(json.loads(p.read_text())) for p in (ref, local)]
    with output.open("xb"):
        pass
    try:
        with sqlite3.connect(output) as con:
            con.executescript(SCHEMA)
            for real, rows in ((True, refs), (False, originals)):
                for row in rows: put(con,row,real)
            assert not con.execute("PRAGMA foreign_key_check").fetchall()
            assert con.execute("PRAGMA integrity_check").fetchone()[0] == "ok"
            assert con.execute("SELECT count(*) FROM playable_catalogue").fetchone()[0] == len(originals)
            assert con.execute("SELECT count(*) FROM research_catalogue").fetchone()[0] == len(refs)
            assert not con.execute("SELECT item_id FROM playable_catalogue WHERE roblox_asset_id IS NOT NULL").fetchall()
            if originals:
                assert {r[0] for r in con.execute("SELECT DISTINCT rarity FROM playable_catalogue")} == set(RARITIES)
            print(json.dumps({"reference":len(refs), "playable":len(originals),
                "rapObservations":con.execute("SELECT count(*) FROM rap_observations").fetchone()[0],
                "sourceLinks":con.execute("SELECT count(*) FROM sources").fetchone()[0]},sort_keys=True))
    except BaseException:
        output.unlink(missing_ok=True)
        raise

if __name__ == "__main__":
    main()
