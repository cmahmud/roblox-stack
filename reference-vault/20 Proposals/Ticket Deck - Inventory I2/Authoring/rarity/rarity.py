"""Inline the standalone module and make one controller per Inventory."""
from pathlib import Path
def apply(s):
    anchor="local function installInventory()\n"
    assert s.count(anchor)==1 and "local RarityBackdrop=(function()" not in s
    mod=Path(__file__).with_name("RarityBackdrop.luau").read_text()
    insert="local RarityBackdrop=(function()\n"+mod+"\nend)()\n"+anchor+"\tlocal rarityFx=RarityBackdrop.new(reduced)\n"
    return s.replace(anchor,insert)
