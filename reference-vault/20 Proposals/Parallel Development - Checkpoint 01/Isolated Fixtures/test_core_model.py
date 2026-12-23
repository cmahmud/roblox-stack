"""python3 -B -m unittest -v test_core_model"""
from itertools import permutations
import unittest
from core_model import Common, Trade, Refused, freeze


class SingleOwner(unittest.TestCase):
    def setUp(self):
        self.m = Common()

    def open(self, n=1, **kwargs):
        return self.m.issue("A", "open1", 0, "open", case="Common", quantity=n, **kwargs)

    def toggle(self, serial, kind, on):
        r = self.m.s["rev"]
        return self.m.issue("A", f"{kind}_{r}", r, kind, serial=serial, on=on)

    def reject(self, message, fn, *a, **kw):
        before = freeze(self.m.s)
        with self.assertRaisesRegex(Refused, message):
            fn(*a, **kw)
        self.assertEqual(before, freeze(self.m.s))

    def test_contract_golden_path(self):
        m = self.m
        self.assertEqual(m.stats(), (1000, 7, 12, 12))
        receipt = self.open()
        self.assertEqual(receipt["won"], ["D01#02"])
        self.assertEqual(m.stats(), (975, 7, 12, 13))
        selected = receipt["won"][0]
        self.toggle(selected, "wear", True)
        self.reject("unequip_first", m.quote, "A", selected, "a", 9)
        self.toggle(selected, "wear", False)
        self.toggle(selected, "lock", True)
        self.reject("locked", m.quote, "A", selected, "b", 9)
        self.toggle(selected, "lock", False)
        before = freeze(m.s)
        self.assertEqual(m.quote("A", selected, "cancelled", 9), 80)
        # Cancel is a client close + quote invalidation; no inventory command.
        m.cancel_quote("A","cancelled")
        self.assertEqual(freeze(m.s), before)
        r = m.s["rev"]
        self.reject("requote", m.issue, "A", "sell1", r, "confirm", serial=selected, token="cancelled")
        self.assertEqual(m.quote("A", selected, "q", 10), 80)
        confirmed = m.issue("A", "sell1", r, "confirm", serial=selected, token="q", now=9)
        self.assertEqual(confirmed["delta"], 80)
        self.assertEqual(m.stats(), (1055, 7, 12, 12))
        self.assertTrue(m.s["items"]["D01#01"]["locked"])
        self.assertNotIn(selected, m.s["items"])
        final_state = freeze(m.s)
        for _ in range(5):
            self.assertEqual(self.open(), receipt)
            self.assertEqual(m.issue("A","sell1",r,"confirm",serial=selected,token="q",now=22), confirmed)
        self.assertEqual(freeze(m.s), final_state)
        self.reject("not_owned", m.issue, "A", "sell2", r+1, "confirm", serial=selected, token="q", now=9)

    def test_two_serials_one_total_debit_no_auto_next(self):
        r = self.open(2)
        self.assertEqual((r["delta"], r["won"]), (-50, ["D01#02","D01#03"]))
        self.assertEqual(self.open(2), r)
        self.assertEqual(self.m.stats(), (950, 7, 12, 14))
        self.assertEqual(self.m.s["rev"], 1)

    def test_repeated_tap_different_key_stale_revision(self):
        self.open()
        self.reject("stale_version", self.m.issue, "A","other",0,"open",case="Common",quantity=1)

    def test_actor_and_amount_are_not_input(self):
        m = self.m
        self.reject("wrong_owner", m.issue, "B","ask",0,"click")
        self.reject("bad_click", m.issue, "A","ask",0,"click",amount=99)
        self.assertEqual(m.issue("A","ask",0,"click")["delta"], 10)
        self.reject("disabled", m.issue, "A","ask2",1,"rebirth")
        self.reject("disabled", m.issue, "A","ask2",1,"pay")

    def test_insufficient_invalid_or_unavailable(self):
        m = self.m
        for n in [True, 0, -1, 1.0, 3, 10**30, "1"]:
            self.reject("qa_only", self.open, n)
        self.reject("bad_case", m.issue, "A","a",0,"open",case="Rare",quantity=1)
        self.reject("bad_case", self.open, price=1)
        m.s["bux"] = 49
        self.reject("insufficient", self.open, 2)
        m.s["bux"] = 25
        self.assertEqual(self.open()["bux"], 0)

    def test_request_receipt_immutable_and_collision_rejected(self):
        receipt = self.open()
        receipt["won"].clear()
        self.assertEqual(self.open()["won"], ["D01#02"])
        self.reject("id_conflict", self.open, 2)
        self.reject("wrong_owner", self.m.issue, "B","open1",0,"open",case="Common",quantity=1)
        self.reject("id_conflict", self.m.issue, "A","open1",1,"click")

    def test_stale_expired_mismatched_missing_rap(self):
        m = self.m
        self.open()
        m.quote("A", "D01#02", "q", 10)
        def sell(serial="D01#02", now=1):
            return m.issue("A","sell",m.s["rev"],"confirm",serial=serial,token="q",now=now)
        self.reject("expired", sell, now=10)
        self.reject("requote", sell, "D02#01")
        self.reject("locked", sell, "D01#01")
        m.prices["epoch"] += 1
        self.reject("requote", sell)
        del m.prices["rap"]["D01"]
        self.reject("no_price", sell)

    def test_quote_rechecks_lock_and_item_even_after_unlock(self):
        m = self.m
        self.open()
        m.quote("A","D01#02","q",50)
        self.toggle("D01#02","lock",True)
        self.reject("locked", m.issue,"A","sell",2,"confirm",serial="D01#02",token="q")
        self.toggle("D01#02","lock",False)
        self.reject("requote", m.issue,"A","sell",3,"confirm",serial="D01#02",token="q")

    def test_unknown_write_result_recovery_before_and_after(self):
        for point in ["before", "after"]:
            self.m = Common()
            with self.assertRaises(TimeoutError):
                self.open(fail=point)
            self.m = Common(freeze(self.m.s))
            self.open()
            self.assertEqual(self.m.stats(), (975,7,12,13))
            self.m.quote("A","D01#02","q",100)
            with self.assertRaises(TimeoutError):
                self.m.issue("A","sale",1,"confirm",serial="D01#02",token="q",fail=point)
            self.m = Common(freeze(self.m.s))
            if point == "before":
                self.reject("requote",self.m.issue,"A","sale",1,"confirm",serial="D01#02",token="q")
                self.m.quote("A","D01#02","new",100)
                self.m.issue("A","sale-reauthorized",1,"confirm",serial="D01#02",token="new")
            else:
                self.m.issue("A","sale",1,"confirm",serial="D01#02",token="q")
            self.assertEqual(self.m.stats(), (1055,7,12,12))

    def test_rebirth_is_only_a_preview_unlocked_equipped_not_kept(self):
        m = self.m
        self.open()
        self.toggle("D01#01","wear",True)
        self.toggle("D01#02","wear",True)
        old = freeze(m.s)
        p = m.preview_rebirth()
        self.assertEqual(p, {"sacrifice":975+80+sum(range(2,13)),
                          "retained":["D01#01"],"worn":["D01#01"],
                          "retainedTix":7,"award":None,"eligible":None})
        self.assertEqual(freeze(m.s),old)
        self.toggle("D01#02","lock",True)
        self.assertEqual(m.preview_rebirth()["sacrifice"],p["sacrifice"]-80)
        m.s["escrow"] = ["D03#01"]
        self.reject("pending",m.preview_rebirth)
        self.reject("reserved",m.quote,"A","D03#01","esc",55)

    def test_permutations_of_replays_and_ui_callbacks(self):
        for order in permutations(["skip","resize","finish","repeat","keep"]):
            self.m = Common()
            first = self.open()
            for action in order:
                result = self.open() if action == "repeat" else self.m.receipt("A","open1")
                self.assertEqual(result, first)
            self.assertEqual(self.m.stats(), (975,7,12,13))



    def test_no_reissued_serial_or_cancelled_token(self):
        self.open()
        m = self.m
        m.quote("A", "D01#02", "old", 5)
        m.cancel_quote("A", "old")
        self.reject("reused_token",m.quote,"A","D01#02","old",10)
        m.quote("A", "D01#02", "new", 10)
        m.issue("A", "sell", 1, "confirm", serial="D01#02",token="new")
        recovered = Common(freeze(m.s))
        r = recovered.issue("A", "open2", 2,"open", case="Common",quantity=1)
        self.assertEqual(r["won"], ["D01#03"])
        self.assertNotIn("D01#02",recovered.s["items"])

    def test_private_receipt_and_unchanged_epoch_price_shock(self):
        self.open()
        m = self.m
        self.reject("wrong_owner", m.receipt, "B","open1")
        self.reject("not_found",m.receipt,"A","missing")
        m.quote("A","D01#02","q",10)
        m.prices["rap"]["D01"] = 90
        self.reject("requote",m.issue,"A","sale",1,"confirm",serial="D01#02",token="q")


class TradeTests(unittest.TestCase):
    def setUp(self):
        self.t = Trade()
        self.give = {"A":["x"],"B":["y"]}

    def begin(self):
        n = self.t.propose(self.give)
        self.t.accept("A",n)
        self.t.accept("B",n)

    def test_no_gifts_currency_duplicate_protected_foreign(self):
        for bad in [{"A":[],"B":["y"]},{"A":["x"],"B":["y"],"bux":1},
            {"A":["x","x"],"B":["y"]},{"A":["y"],"B":["x"]}]:
            with self.assertRaises(Refused):
                self.t.propose(bad)
        for key in ["locked", "worn", "held"]:
            self.t = Trade()
            self.t.s[key] = {"x":9} if key == "held" else ["x"]
            with self.assertRaises(Refused):
                self.t.propose(self.give)

    def test_same_server_and_eligibility_are_rechecked(self):
        for field, bad in [("server","other"),("server",None),("eligible",False),("eligible",None)]:
            self.t = Trade()
            n = self.t.propose(self.give)
            self.t.accept("A",n)
            self.t.s["players"]["B"][field] = bad
            with self.assertRaises(Refused):
                self.t.accept("B",n)

    def test_counter_invalidates_both_signatures(self):
        n = self.t.propose(self.give)
        self.t.accept("A",n)
        self.t.accept("A",n)
        self.assertEqual(self.t.s["tx"]["accepted"], ["A"])
        q = self.t.propose({"A":["z"], "B":["y"]})
        with self.assertRaisesRegex(Refused, "stale_offer"):
            self.t.accept("B",n)
        self.t.accept("B",q)
        self.assertEqual(self.t.s["tx"]["accepted"], ["B"])
        with self.assertRaisesRegex(Refused,"not_ready"):
            self.t.advance()

    def test_disconnect_or_lock_every_boundary_with_reload(self):
        for change in ("leave", "lock", "policy"):
            for cut in range(10):
                self.t = Trade()
                self.begin()
                for _ in range(cut):
                    self.t.advance()
                committed = self.t.s["tx"]["stage"] != "preparing"
                if change == "leave":
                    self.t.s["players"]["A"]["server"] = None
                elif change == "policy":
                    self.t.s["players"]["B"]["eligible"] = False
                else:
                    # Inject a last-moment validation failure in precommit only.
                    if not committed:
                        self.t.s["locked"].append("y")
                for _ in range(12):
                    self.t = Trade(freeze(self.t.s))
                    self.t.advance()
                    s = self.t.s
                    self.assertEqual(set(s["owner"]), {"x","y","z"})
                    if s["tx"]["stage"] == "committed":
                        self.assertEqual(set(s["held"]), {"x","y"})
                expected = {"x":"B","y":"A","z":"A"} if committed else {"x":"A","y":"B","z":"A"}
                self.assertEqual(s["owner"], expected)
                self.assertEqual(s["held"], {})
                self.assertEqual(s["tx"]["stage"], "settled" if committed else "aborted")

    def test_quarantine_after_commit_if_escrow_is_unexpected(self):
        n = self.t.propose({"A":["x","z"],"B":["y"]})
        with self.assertRaisesRegex(Refused, "stale_offer"):
            self.t.accept("A",True)
        self.t.accept("A",n)
        self.t.accept("B",n)
        for _ in range(3):
            self.t.advance()
        self.assertEqual(self.t.s["tx"]["stage"],"committed")
        self.t.s["held"]["z"] = 99
        old = freeze(self.t.s)
        with self.assertRaisesRegex(Refused, "quarantine"):
            self.t.advance()
        self.assertEqual(freeze(self.t.s), old)

    def test_unrelated_reservation_not_cleared_during_abort(self):
        self.begin()
        self.t.advance()
        self.t.s["held"]["y"] = 42
        for _ in range(6):
            self.t.advance()
        self.assertEqual(self.t.s["held"], {"y":42})
        self.assertEqual(self.t.s["tx"]["stage"], "aborted")


if __name__ == "__main__":
    unittest.main(verbosity=2)

