"""Standalone Case Clicker contract oracle. No Roblox runtime, persistence APIs or network."""
from copy import deepcopy
from collections import Counter
from json import dumps, loads
from secrets import token_hex


class Refused(Exception):
    pass


def need(value, why):
    if not value:
        raise Refused(why)


def freeze(x):
    return dumps(x, sort_keys=True, separators=(",", ":"), allow_nan=False)


def item(definition, locked=False):
    return {"definition": definition, "locked": locked, "worn": False}


def seed():
    return {"owner": "A", "rev": 0, "bux": 1000, "tix": 7, "serial": 1,
            "items": {f"D{i:02}#01": item(f"D{i:02}", i == 1) for i in range(1, 13)},
            "receipts": {}, "escrow": []}


class Common:
    """Serialized single-owner reference. A successful command replaces exactly one aggregate."""
    def __init__(self, snapshot=None):
        self.s = loads(snapshot) if snapshot is not None else seed()
        # D01 is the only scripted QA winner. No production odds can be inferred.
        self.prices = {"epoch": 1, "rap": {f"D{i:02}": 80 if i == 1 else i for i in range(1,13)}}
        self.quotes = {}
        self.issued = set()
        # New local incarnation every time an account is hydrated. A real server
        # must also fence concurrent sessions at the durable write boundary.
        self.lease = token_hex(16)

    def stats(self):
        s = self.s
        stacks = Counter(i["definition"] for i in s["items"].values())
        return s["bux"], s["tix"], len(stacks), sum(stacks.values())

    @staticmethod
    def access(s, serial):
        need(isinstance(serial, str) and serial in s["items"], "not_owned")
        need(serial not in s["escrow"], "reserved")
        return s["items"][serial]

    def liquid(self, s, serial):
        i = self.access(s, serial)
        need(not i["locked"], "locked")
        need(not i["worn"], "unequip_first")  # conservative test rule
        value = self.prices["rap"].get(i["definition"])
        need(type(value) is int and value >= 0, "no_price")
        return value

    def quote(self, owner, serial, request_label, expires):
        s = self.s
        need(owner == s["owner"], "wrong_owner")
        need(type(request_label) is str and request_label and request_label not in self.issued, "reused_label")
        amount = self.liquid(s, serial)
        self.issued.add(request_label)
        token = self.lease + "." + token_hex(16)  # neither half is caller-controlled
        need(token not in self.quotes, "nonce_collision")
        self.quotes[token] = (owner, serial, s["rev"], self.prices["epoch"], amount, expires)
        return {"token": token, "amount": amount, "expires": expires}

    def cancel_quote(self, owner, token):
        need(owner == self.s["owner"], "wrong_owner")
        self.quotes.pop(token, None)

    def receipt(self, owner, rid):
        need(owner == self.s["owner"], "wrong_owner")
        need(type(rid) is str and rid in self.s["receipts"], "not_found")
        return deepcopy(self.s["receipts"][rid]["response"])

    def preview_rebirth(self):
        s = self.s
        need(not s["escrow"], "pending")
        retained, value = [], s["bux"]
        for serial, i in s["items"].items():
            if i["locked"]:
                retained.append(serial)
            else:
                price = self.prices["rap"].get(i["definition"])
                need(type(price) is int and price >= 0, "no_price")
                value += price
        return {"sacrifice": value, "retained": sorted(retained),
                "worn": sorted(k for k in retained if s["items"][k]["worn"]),
                "retainedTix": s["tix"], "award": None, "eligible": None}

    def issue(self, owner, rid, rev, kind, *, now=0, fail=None, **body):
        s = self.s
        need(owner == s["owner"], "wrong_owner")
        need(isinstance(rid, str) and 0 < len(rid) <= 64, "request_id")
        need(type(rev) is int and rev >= 0, "revision")
        fingerprint = freeze([owner, rev, kind, body])
        old = s["receipts"].get(rid)
        if old is not None:
            need(old["request"] == fingerprint, "id_conflict")
            return deepcopy(old["response"])  # never roll current UI back to this old snapshot
        need(rev == s["rev"], "stale_version")
        draft = deepcopy(s)
        won = []
        if kind == "open":
            need(set(body) == {"case", "quantity"} and body["case"] == "Common", "bad_case")
            n = body["quantity"]
            need(type(n) is int and n in (1, 2), "qa_only")
            need(draft["bux"] >= 25 * n, "insufficient")
            draft["bux"] -= 25 * n
            for _ in range(n):
                draft["serial"] += 1
                serial = f'D01#{draft["serial"]:02}'
                need(serial not in draft["items"], "serial_conflict")
                draft["items"][serial] = item("D01")
                won.append(serial)
        elif kind in ("lock", "wear"):
            need(set(body) == {"serial", "on"} and type(body["on"]) is bool, "bad_toggle")
            i = self.access(draft, body["serial"])
            i["locked" if kind == "lock" else "worn"] = body["on"]
        elif kind == "confirm":
            need(set(body) == {"serial", "token"} and type(body["token"]) is str, "bad_confirmation")
            q = self.quotes.get(body["token"])
            need(q is not None and body["token"].startswith(self.lease + "."), "requote")
            need(now < q[5], "expired")
            serial = body["serial"]
            amount = self.liquid(draft, serial)
            need(q[:5] == (owner, serial, rev, self.prices["epoch"], amount), "requote")
            del draft["items"][serial]
            draft["bux"] += amount
        elif kind == "click":
            need(not body, "bad_click")
            draft["bux"] += 10  # rate policy outside this oracle
        else:
            raise Refused("disabled")
        draft["rev"] += 1
        response = {"receiptId": rid, "rev": draft["rev"], "won": won,
                    "bux": draft["bux"], "tix": draft["tix"],
                    "delta": draft["bux"] - s["bux"]}
        draft["receipts"][rid] = {"request": fingerprint, "response": deepcopy(response)}
        if fail == "before":
            raise TimeoutError("before write")
        self.s = draft
        if fail == "after":
            raise TimeoutError("after write")
        return response


class Trade:
    """One transaction's durable-state model. Identity, membership and policy are fixture inputs."""
    def __init__(self, snapshot=None):
        if snapshot is not None:
            self.s = loads(snapshot)
            return
        self.s = {"players": {"A": {"server": "s1", "eligible": True},
                              "B": {"server": "s1", "eligible": True}},
                  "owner": {"x": "A", "y": "B", "z": "A"},
                  "ownerRev": {"x": 0, "y": 0, "z": 0}, "applied": {},
                  "locked": [], "worn": [], "held": {}, "tx": None, "generation": 0}

    def validate(self, give, txid=None, base=None):
        s = self.s
        a, b = s["players"].values()
        need(a["server"] and a["server"] == b["server"], "not_together")
        need(a["eligible"] is True and b["eligible"] is True, "ineligible")
        need(type(give) is dict and set(give) == {"A", "B"}, "accessories_only")
        seen = set()
        for p in ("A", "B"):
            need(type(give[p]) is list and give[p], "no_gifts")
            for k in give[p]:
                need(type(k) is str and s["owner"].get(k) == p, "not_owned")
                need(type(s["ownerRev"].get(k)) is int and s["ownerRev"][k] >= 0, "missing_version")
                if base is not None:
                    need(base.get(k) == s["ownerRev"][k], "changed_revision")
                need(k not in seen, "duplicate")
                need(k not in s["locked"] and k not in s["worn"], "protected")
                need(k not in s["held"] or (txid is not None and s["held"][k] == txid), "reserved")
                seen.add(k)

    def propose(self, give):
        self.validate(give)
        old = self.s["tx"]
        need(old is None or old["stage"] == "offer", "busy")
        self.s["generation"] += 1
        n = self.s["generation"]
        self.s["tx"] = {"id": n, "give": deepcopy(give), "accepted": [],
                        "base": {k: self.s["ownerRev"][k] for keys in give.values() for k in keys},
                        "stage": "offer", "done": [], "released": []}
        return n

    def accept(self, p, revision):
        t = self.s["tx"]
        need(type(revision) is int and t and t["id"] == revision and t["stage"] == "offer", "stale_offer")
        need(p in ("A", "B"), "not_party")
        self.validate(t["give"], base=t["base"])
        if p not in t["accepted"]:
            t["accepted"].append(p)
        if len(t["accepted"]) == 2:
            t["stage"] = "preparing"

    def proof(self, p, k):
        """Only a matching durable transfer receipt may stand in for the expected source."""
        t = self.s["tx"]
        return {"trade": t["id"], "source": p, "destination": "B" if p == "A" else "A",
                "serial": k, "base": t["base"][k]}

    def disposition(self, p, k):
        s, t = self.s, self.s["tx"]
        need(type(s["held"].get(k)) is int and s["held"].get(k) == t["id"], "quarantine_unexpected_hold")
        op = self.proof(p, k)
        owner, rev, receipt = s["owner"].get(k), s["ownerRev"].get(k), s["applied"].get(k)
        need(type(rev) is int, "quarantine_unknown_revision")
        if owner == p and rev == op["base"] and receipt is None:
            return "source"
        if owner == op["destination"] and rev == op["base"] + 1 and freeze(receipt) == freeze(op):
            return "proven"
        raise Refused("quarantine_owner_revision_or_proof")

    def advance(self):
        """One simulated durable step. This is an ordered oracle, not a multi-key store."""
        s, t = self.s, self.s["tx"]
        need(t and t["stage"] != "offer", "not_ready")
        if t["stage"] in ("aborted", "settled"):
            return
        if t["stage"] == "preparing":
            try:
                self.validate(t["give"], t["id"], t["base"])
            except Refused:
                t["stage"] = "aborting"
                return
            for p in ("A", "B"):
                if any(k not in s["held"] for k in t["give"][p]):
                    for k in t["give"][p]:
                        s["held"][k] = t["id"]
                    return
            t["stage"] = "committed"
            return
        if t["stage"] in ("committed", "releasing"):
            # Check ALL outstanding copies before any additional mutation. A hold
            # alone does not authorize overriding a changed durable owner.
            results = {}
            for p in ("A", "B"):
                for k in t["give"][p]:
                    if k in t["released"]:
                        continue
                    results[k] = self.disposition(p, k)
                    if p in t["done"] or t["stage"] == "releasing":
                        need(results[k] == "proven", "quarantine_missing_apply")
            if t["stage"] == "committed":
                for p in ("A", "B"):
                    if p not in t["done"]:
                        for k in t["give"][p]:
                            if results[k] == "source":
                                op = self.proof(p, k)
                                # One record in an eventual backing store: owner, revision AND proof.
                                s["owner"][k] = op["destination"]
                                s["ownerRev"][k] = op["base"] + 1
                                s["applied"][k] = op
                        t["done"].append(p)
                        return
                t["stage"] = "releasing"
                return
        need(t["stage"] in ("releasing", "aborting"), "unknown_stage")
        for k in list(s["held"]):
            if s["held"][k] == t["id"]:
                need(k in t["base"], "quarantine_unknown_copy")
                del s["held"][k]
                t["released"].append(k)
                return
        t["stage"] = "settled" if t["stage"] == "releasing" else "aborted"

