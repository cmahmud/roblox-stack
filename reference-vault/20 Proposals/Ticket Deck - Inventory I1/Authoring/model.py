from pathlib import Path

def apply(source):
    anchor="local function mountMockCases()"
    assert source.count(anchor)==1
    model=Path(__file__).with_name("InventoryModel.luau").read_text()
    assert model.rstrip().endswith("return InventoryModel") or model.rstrip().endswith("return Inventory"),model[-80:]
    return source.replace(anchor,"local InventoryModel=(function()\n"+model+"\nend)()\n"+anchor)
