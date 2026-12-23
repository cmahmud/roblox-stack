"""Detached C1 character-material transform. Source/output must be distinct."""
from argparse import ArgumentParser
from difflib import unified_diff
from pathlib import Path

START = "-- Video 7 00:46 shows RAP-labeled skins, not automatic unlock logic."
END = "    local M={names=table.freeze(names)}"
STYLES = """-- C1 footage shows old swatches, not their unlock logic. These are local-session bands.
-- Use only owned inventory value, not the initial wallet or Roblox account RAP.
local ClassicStyle=(function()
    local names={"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
    local bands={
        {min=0,key="Classic",material="Plastic",rgb={232,229,219}},
        {min=20,key="Harbor blue wool",material="Fabric",rgb={79,126,177}},
        {min=60,key="Brick red wool",material="Fabric",rgb={160,71,67}},
        {min=120,key="Honey wool",material="Fabric",rgb={185,142,73}},
        {min=220,key="Sage wool",material="Fabric",rgb={106,147,97}},
        {min=400,key="Orchid wool",material="Fabric",rgb={144,106,167}},
        {min=650,key="Charcoal stone",material="Basalt",rgb={83,91,107}},
        {min=950,key="Moss stone",material="Granite",rgb={104,130,84}},
        {min=1_400,key="Ember stone",material="Slate",rgb={179,105,66}},
        {min=2_000,key="Amethyst stone",material="Slate",rgb={137,102,176}},
        {min=2_800,key="Gold stone",material="Sandstone",rgb={200,161,76}},
        {min=3_500,key="Glacier stone",material="Slate",rgb={83,156,179}},
        {min=5_000,key="Pale stone",material="Marble",rgb={212,224,227}},
        {min=7_500,key="Obsidian stone",material="Basalt",rgb={54,56,66}},
        {min=12_000,key="Ruby neon",material="Neon",rgb={227,68,83}},
        {min=18_000,key="Amber neon",material="Neon",rgb={233,138,57}},
        {min=25_000,key="Jade neon",material="Neon",rgb={65,202,125}},
        {min=35_000,key="Glacier neon",material="Neon",rgb={58,172,224}},
        {min=50_000,key="Amethyst neon",material="Neon",rgb={165,96,229}},
        {min=75_000,key="Sunlight neon",material="Neon",rgb={233,197,75}},
        {min=100_000,key="Aurora neon",material="Neon",rgb={227,105,189}},
        {min=250_000,key="Pearl neon",material="Neon",rgb={212,221,231}},
    }
"""
BASELINE = """        {min=0,key="Classic",material="Plastic",rgb={232,229,219}},
        {min=1_000_000,key="Charcoal stone",material="Basalt",rgb={80,87,93}},
        {min=5_000_000,key="Moss stone",material="Granite",rgb={103,125,86}},
        {min=100_000_000,key="Amber stone",material="Slate",rgb={183,113,65}},
        {min=1_000_000_000,key="Warm mineral",material="Granite",rgb={200,145,86}},
        {min=5_000_000_000,key="Violet stone",material="Slate",rgb={137,112,169}},
        {min=10_000_000_000,key="Gold stone",material="Sandstone",rgb={207,170,81}},
        {min=100_000_000_000,key="Green slate",material="Slate",rgb={73,111,87}},
        {min=500_000_000_000,key="Pale stone",material="Marble",rgb={220,226,217}},
        {min=750_000_000_000,key="Black stone",material="Basalt",rgb={59,62,70}},
        {min=1_000_000_000_000,key="Cyan stone",material="Slate",rgb={88,179,191}},
        {min=10_000_000_000_000,key="Warm neon",material="Neon",rgb={247,208,100}},
"""
NAMES = '    local names={"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}'
READ = 'local amount=mine and sf:GetAttribute("InventoryRAP") or 0'

def transform(src):
    if any(src.count(marker)!=1 for marker in (START, END, NAMES, READ)):
        raise ValueError("Expected exact, unique C1 appearance anchors")
    head, rest=src.split(START, 1)
    original, tail=rest.split(END, 1)
    want='\\n-- C1 uses these observed denominations as provisional automatic bands; Neon is a new capstone.\\nlocal ClassicStyle=(function()\\n'+NAMES+'\\n    local bands={\\n'+BASELINE+'    }\\n'
    want=want.replace('\\n','\n')
    if original!=want:
        raise ValueError("C1 anchor contents differ from exact source; no edits applied")
    clean=head+STYLES+END+tail
    assert clean.count(READ)==1
    return clean

TEST = r'''
local n=0
local function check(b,why) n+=1; assert(b,why) end
local exp={
 {0,"Classic","Plastic"},{20,"Harbor blue wool","Fabric"},{60,"Brick red wool","Fabric"},
 {120,"Honey wool","Fabric"},{220,"Sage wool","Fabric"},{400,"Orchid wool","Fabric"},
 {650,"Charcoal stone","Basalt"},{950,"Moss stone","Granite"},{1400,"Ember stone","Slate"},
 {2000,"Amethyst stone","Slate"},{2800,"Gold stone","Sandstone"},{3500,"Glacier stone","Slate"},
 {5000,"Pale stone","Marble"},{7500,"Obsidian stone","Basalt"},{12000,"Ruby neon","Neon"},
 {18000,"Amber neon","Neon"},{25000,"Jade neon","Neon"},{35000,"Glacier neon","Neon"},
 {50000,"Amethyst neon","Neon"},{75000,"Sunlight neon","Neon"},{100000,"Aurora neon","Neon"},{250000,"Pearl neon","Neon"},
}
local char=Instance.new("Model")
for _,name in ipairs(ClassicStyle.names) do
 local part=Instance.new("Part");part.Name=name;part.Parent=char
end
local root=Instance.new("Part");root.Name="HumanoidRootPart";root.Parent=char
local untouchedOriginal=root.Color
local accessory=Instance.new("Accessory");accessory.Parent=char
local attachment=Instance.new("Part");attachment.Name="Handle";attachment.Parent=accessory
local nested=Instance.new("Part");nested.Name="Torso";nested.Parent=accessory
local distinct={}
for i,e in ipairs(exp) do
 local v,name,kind=table.unpack(e)
 local b=ClassicStyle.choose(v)
 check(b.min==v and b.key==name and b.material==kind,"exact boundary or material " .. name)
 check(Enum.Material[kind]~=nil,"material enum " .. kind)
 check(ClassicStyle.choose(v+1)==b,"above boundary " .. name)
 check(ClassicStyle.choose(v+.75)==b,"fraction above boundary " .. name)
 if i>1 then
  check(ClassicStyle.choose(v-1).key==exp[i-1][2],"below boundary " .. name)
  check(ClassicStyle.choose(v-.25).key==exp[i-1][2],"fraction below boundary " .. name)
 end
 local c=tostring(b.color)
 check(not distinct[c],"distinct RGB " .. name);distinct[c]=true
 ClassicStyle.paint(char,b)
 for _,partName in ipairs(ClassicStyle.names) do
  local p=char:FindFirstChild(partName)
  check(p.Material==Enum.Material[kind] and p.Color==b.color,"six-part paint only " .. partName)
 end
 check(attachment.Material==Enum.Material.Plastic and attachment.Color==untouchedOriginal,"accessory handle untouched")
 check(nested.Material==Enum.Material.Plastic and nested.Color==untouchedOriginal,"nested torso untouched")
 check(root.Material==Enum.Material.Plastic and root.Color==untouchedOriginal,"root untouched")
end
for _,v in ipairs({-1,math.huge,-math.huge,0/0,"12000",{},false}) do
 check(ClassicStyle.choose(v).min==0,"invalid value fallback")
end
check(ClassicStyle.choose(nil).min==0,"missing value fallback")
local wallet=10000
local owned={{inventoryValue=20},{inventoryValue=58},{inventoryValue=571}}
local value=0
check(wallet==10000 and ClassicStyle.choose(value).key=="Classic","unspent wallet is not owned value")
value+=owned[1].inventoryValue
check(ClassicStyle.choose(value).key=="Harbor blue wool","first owned item unlocks wool")
value+=owned[2].inventoryValue
check(ClassicStyle.choose(value).key=="Brick red wool","second owned item changes wool despite fixed wallet")
value+=owned[3].inventoryValue
check(value==649 and ClassicStyle.choose(value).key=="Orchid wool","near first stone")
value+=1
check(ClassicStyle.choose(value).key=="Charcoal stone","inventory growth changes tier")
value-=571
check(ClassicStyle.choose(value).key=="Brick red wool","inventory sale lowers tier")
check(ClassicStyle.choose(1e12).key=="Pearl neon","clamp to elite palette")
local arm=char:FindFirstChild("Left Arm");arm:Destroy()
local wrongType=Instance.new("Folder");wrongType.Name="Left Arm";wrongType.Parent=char
local expected=ClassicStyle.choose(0)
ClassicStyle.paint(char,expected)
check(wrongType.Parent==char,"non-part left arm skipped")
check(char:FindFirstChild("Right Arm").Material==Enum.Material.Plastic,"remaining anatomical parts reset")
check(root.Material==Enum.Material.Plastic and attachment.Material==Enum.Material.Plastic,"root and handle unchanged on reset")
char:Destroy()
print(string.format("PASS %d assertions across %d material/color bands", n, #exp))
'''
def main():
    ap=ArgumentParser(description=__doc__)
    ap.add_argument("source",type=Path)
    ap.add_argument("out",type=Path)
    ap.add_argument("--diff",type=Path)
    ap.add_argument("--fixture",type=Path)
    a=ap.parse_args()
    paths=[x.resolve() for x in (a.source,a.out,a.diff,a.fixture) if x is not None]
    if len(set(paths))!=len(paths):ap.error("source/output/diff/fixture must be distinct")
    src=a.source.read_bytes().decode("utf-8")
    new=transform(src)
    a.out.write_bytes(new.encode("utf-8"))
    if a.diff:
        a.diff.write_text(''.join(unified_diff(src.splitlines(True),new.splitlines(True),"a/TicketDeckMainSessionFinal.client.luau","b/TicketDeckMainSessionFinal.client.luau")))
    if a.fixture:
        block=new.split("local ClassicStyle=(function()",1)[1].split("\n-- Display the derived value",1)[0]
        a.fixture.write_text("local ClassicStyle=(function()"+block+"\n"+TEST)

if __name__=="__main__": main()

