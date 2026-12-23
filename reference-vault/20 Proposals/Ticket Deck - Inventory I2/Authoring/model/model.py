"""Embed I2's local inventory model. Patch exactly the original model region."""
from pathlib import Path

def apply(s):
    root = Path(__file__).resolve().parent
    start = "local InventoryModel=(function()\n"
    tail = "return InventoryModel\n\nend)()"
    assert s.count(start) == s.count(tail) == 1
    i = s.index(start) + len(start)
    j = s.index(tail, i) + len("return InventoryModel\n")
    assert s[i:j].startswith("-- Inventory I1:")
    model = (root / "InventoryModel.luau").read_text()
    assert model.endswith("return InventoryModel\n")
    return s[:i] + model + s[j:]
