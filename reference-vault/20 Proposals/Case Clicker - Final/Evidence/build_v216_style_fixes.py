#!/usr/bin/env python3
"""Offline CDATA patcher: Case Clicker Final v2.1.5 -> v2.1.6 (independent review fixes).

Fixes 2 P2 review findings:
  1. (TicketDeckV4) Remote characters permanently lose tier/VALUE if Head or
     Humanoid arrives after a 12s WaitForChild timeout. Replace with event-driven
     ChildAdded/ChildRemoved watcher that binds when ready, rebinds when Head or
     Humanoid is replaced, and disconnects cleanly on CharacterRemoving/PlayerRemoving.
  2. (Bootstrap + InventoryService) Departing player's value-publisher state can
     be recreated after cleanup if they leave while refilterSavedTag yields during
     join. Recheck isActive() / isJoinActive(uid, joinGen) / player.Parent right
     after refilterSavedTag, and guard ensureState() with isPresent(player) so
     publishNow/schedule cannot create state for a departed player.
"""
import argparse
import difflib
from pathlib import Path

import build_rc5_v21 as base

root = Path(base.ROOT)
backup = root / "Backups/Final v2.1.5 - verified before style fixes.rbxlx"
place = Path(base.CANONICAL_PATH)
diff_path = root / "Evidence/v2.1.5-to-v2.1.6-style fixes.diff"
expected_backup_sha = "2901528ad81b8484b0962c1e16252896b9371fd0d0e51377e1231faf9dc5e864"


def one(s, a, b, label=""):
    count = s.count(a)
    assert count == 1, f"{label or a[:40]}: expected 1 match, got {count}"
    return s.replace(a, b, 1)


def patch_inventory_service(s):
    s = one(
        s,
        "\tlocal function ensureState(player, profile)\n"
        "\t\tlocal uid = (player and player.UserId) or (profile and profile.userId)\n"
        "\t\tif uid == nil then return nil, nil end\n",
        "\tlocal function ensureState(player, profile)\n"
        "\t\tif isPresent and player ~= nil and not isPresent(player) then\n"
        "\t\t\treturn nil, nil\n"
        "\t\tend\n"
        "\t\tlocal uid = (player and player.UserId) or (profile and profile.userId)\n"
        "\t\tif uid == nil then return nil, nil end\n",
        "InventoryService ensureState presence guard",
    )
    return s


def patch_bootstrap(s):
    s = one(
        s,
        "\t\t-- Refilter saved custom tag on join (author is in the server).\n"
        "\t\tpassPerks:refilterSavedTag(profile, uid)\n"
        "\t\tinvValuePublisher:publishNow(player, profile)\n",
        "\t\t-- Refilter saved custom tag on join (author is in the server).\n"
        "\t\tpassPerks:refilterSavedTag(profile, uid)\n"
        "\t\tif not isActive() or not playerData:isJoinActive(uid, joinGen) or player.Parent ~= Players then\n"
        "\t\t\tif playerJoinGen[player] == joinGen then\n"
        "\t\t\t\tplayerJoinGen[player] = nil\n"
        "\t\t\tend\n"
        "\t\t\treturn\n"
        "\t\tend\n"
        "\t\tinvValuePublisher:publishNow(player, profile)\n",
        "Bootstrap post-yield guard before publishNow",
    )
    return s


def patch_ticket_deck_v4(s):
    old_block = (
        'local function billboard(who, char)\n'
        '    local head=char:WaitForChild("Head",12)\n'
        '    local hum=char:FindFirstChildOfClass("Humanoid")\n'
        '    if not hum then\n'
        '        local h=char:WaitForChild("Humanoid",12)\n'
        '        if h and h:IsA("Humanoid") then hum=h end\n'
        '    end\n'
        '\tif not head or not head:IsA("BasePart") or who.Character~=char then return end\n'
        '\tif hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end\n'
        '\tlocal tagname="TicketTag_"..who.UserId\n'
        '\tlocal old=pg:FindFirstChild(tagname);if old then old:Destroy() end\n'
        '\tlocal q=Instance.new("BillboardGui");q.Name=tagname;q.Size=UDim2.fromOffset(170,45)\n'
        '\tq.StudsOffsetWorldSpace=Vector3.new(0,2.08,0);q.MaxDistance=66;q.AlwaysOnTop=false;q.Adornee=head;q.Parent=pg\n'
        '\tlocal uname=label(q,"Username","@"..who.Name,"bold",17,white)\n'
        '\tlocal initRaw=who:GetAttribute("CC_InventoryValue")\n'
        '\tlocal initAmt=(type(initRaw)=="number") and initRaw or (who==lp and (sf:GetAttribute("InventoryRAP") or 0) or 0)\n'
        '\tlocal rap=label(q,"RAP",compact(ClassicStyle.value(initAmt)).." VALUE","number",14,gold)\n'
        ' rap:SetAttribute("LocalInventoryValue",who==lp)\n'
        ' rap.Visible=settings.model:get("overheadRap")\n'
        '\tbox(uname,0,0,170,25);box(rap,0,23,170,19)\n'
        '\tbindClassicAppearance(who,char,hum,q,rap)\n'
        '\tfor _,t in ipairs({uname,rap}) do\n'
        '\t\tt.TextStrokeColor3=C("07101A");t.TextStrokeTransparency=.10\n'
        '\t\tlocal o=Instance.new("UIStroke");o.ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual;o.Color=C("07101A");o.Thickness=1.35;o.Transparency=.12;o.Parent=t\n'
        '\tend\n'
        'end\n'
        'local function bind(p)\n'
        '\tp.CharacterAdded:Connect(function(c) task.spawn(billboard,p,c) end)\n'
        '\tp.CharacterRemoving:Connect(function(c)\n'
        '\t\tlocal q=pg:FindFirstChild("TicketTag_"..p.UserId);if q and q.Adornee and q.Adornee.Parent==c then q:Destroy() end\n'
        '\tend)\n'
        '\tif p.Character then task.spawn(billboard,p,p.Character) end\n'
        'end\n'
        'for _,p in ipairs(Players:GetPlayers()) do bind(p) end\n'
        'Players.PlayerAdded:Connect(bind)\n'
        'Players.PlayerRemoving:Connect(function(p) local q=pg:FindFirstChild("TicketTag_"..p.UserId);if q then q:Destroy() end end)\n'
    )
    new_block = (
        'local charWatchers={}\n'
        'local function detachChar(who,char)\n'
        '\tlocal w=charWatchers[who]\n'
        '\tif w and (char==nil or w.char==char) then\n'
        '\t\tw.closed=true\n'
        '\t\tfor _,c in ipairs(w.cons) do c:Disconnect() end\n'
        '\t\ttable.clear(w.cons)\n'
        '\t\tcharWatchers[who]=nil\n'
        '\tend\n'
        '\tlocal q=pg:FindFirstChild("TicketTag_"..who.UserId)\n'
        '\tif q and (char==nil or not q.Adornee or q.Adornee.Parent==char) then q:Destroy() end\n'
        'end\n'
        'local function billboard(who, char)\n'
        '\tdetachChar(who)\n'
        '\tif not char or who.Character~=char then return end\n'
        '\tlocal w={char=char,cons={},closed=false,boundHead=nil,boundHum=nil}\n'
        '\tcharWatchers[who]=w\n'
        '\tlocal function mountIfReady()\n'
        '\t\tif w.closed or who.Character~=char then return end\n'
        '\t\tlocal head=char:FindFirstChild("Head")\n'
        '\t\tlocal hum=char:FindFirstChildOfClass("Humanoid")\n'
        '\t\tif not head or not head:IsA("BasePart") or not hum or not hum:IsA("Humanoid") then return end\n'
        '\t\tif w.boundHead==head and w.boundHum==hum then return end\n'
        '\t\tw.boundHead=head\n'
        '\t\tw.boundHum=hum\n'
        '\t\thum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None\n'
        '\t\tlocal tagname="TicketTag_"..who.UserId\n'
        '\t\tlocal old=pg:FindFirstChild(tagname);if old then old:Destroy() end\n'
        '\t\tlocal q=Instance.new("BillboardGui");q.Name=tagname;q.Size=UDim2.fromOffset(170,45)\n'
        '\t\tq.StudsOffsetWorldSpace=Vector3.new(0,2.08,0);q.MaxDistance=66;q.AlwaysOnTop=false;q.Adornee=head;q.Parent=pg\n'
        '\t\tlocal uname=label(q,"Username","@"..who.Name,"bold",17,white)\n'
        '\t\tlocal initRaw=who:GetAttribute("CC_InventoryValue")\n'
        '\t\tlocal initAmt=(type(initRaw)=="number") and initRaw or (who==lp and (sf:GetAttribute("InventoryRAP") or 0) or 0)\n'
        '\t\tlocal rap=label(q,"RAP",compact(ClassicStyle.value(initAmt)).." VALUE","number",14,gold)\n'
        '\t\trap:SetAttribute("LocalInventoryValue",who==lp)\n'
        '\t\trap.Visible=settings.model:get("overheadRap")\n'
        '\t\tbox(uname,0,0,170,25);box(rap,0,23,170,19)\n'
        '\t\tbindClassicAppearance(who,char,hum,q,rap)\n'
        '\t\tfor _,t in ipairs({uname,rap}) do\n'
        '\t\t\tt.TextStrokeColor3=C("07101A");t.TextStrokeTransparency=.10\n'
        '\t\t\tlocal o=Instance.new("UIStroke");o.ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual;o.Color=C("07101A");o.Thickness=1.35;o.Transparency=.12;o.Parent=t\n'
        '\t\tend\n'
        '\tend\n'
        '\tw.cons[#w.cons+1]=char.ChildAdded:Connect(function(child)\n'
        '\t\tif child.Name=="Head" or child:IsA("Humanoid") then mountIfReady() end\n'
        '\tend)\n'
        '\tw.cons[#w.cons+1]=char.ChildRemoved:Connect(function(child)\n'
        '\t\tif child==w.boundHead or child==w.boundHum then\n'
        '\t\t\tw.boundHead=nil\n'
        '\t\t\tw.boundHum=nil\n'
        '\t\t\tlocal q=pg:FindFirstChild("TicketTag_"..who.UserId)\n'
        '\t\t\tif q then q:Destroy() end\n'
        '\t\t\tmountIfReady()\n'
        '\t\tend\n'
        '\tend)\n'
        '\tmountIfReady()\n'
        'end\n'
        'local function bind(p)\n'
        '\tp.CharacterAdded:Connect(function(c) billboard(p,c) end)\n'
        '\tp.CharacterRemoving:Connect(function(c) detachChar(p,c) end)\n'
        '\tif p.Character then billboard(p,p.Character) end\n'
        'end\n'
        'for _,p in ipairs(Players:GetPlayers()) do bind(p) end\n'
        'Players.PlayerAdded:Connect(bind)\n'
        'Players.PlayerRemoving:Connect(function(p) detachChar(p) end)\n'
    )
    return one(s, old_block, new_block, "TicketDeckV4 event-driven billboard/rebind")


def lint(xml_text):
    base.run_lints(xml_text)
    inv_src = base.get_script_source(xml_text, "InventoryService")
    assert "if isPresent and player ~= nil and not isPresent(player) then" in inv_src
    boot_src = base.get_script_source(xml_text, "Bootstrap")
    assert (
        "passPerks:refilterSavedTag(profile, uid)\n"
        "\t\tif not isActive() or not playerData:isJoinActive(uid, joinGen) or player.Parent ~= Players then"
    ) in boot_src
    td_src = base.get_script_source(xml_text, "TicketDeckV4")
    for tok in ["local charWatchers={}", "detachChar", "mountIfReady", "char.ChildAdded:Connect", "char.ChildRemoved:Connect"]:
        assert tok in td_src, f"Missing {tok} in TicketDeckV4"
    assert 'char:WaitForChild("Head",12)' not in td_src
    print("Lint OK: v2.1.6 style fixes (event-driven late/replaced Head, post-yield publisher guard)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lint-only", action="store_true")
    args = ap.parse_args()

    if args.lint_only:
        lint(place.read_text())
        print("PASS lints")
        return

    assert base.sha256_file(backup) == expected_backup_sha, "Backup SHA mismatch"
    xml = backup.read_text()
    diff = []
    targets = [
        ("InventoryService", "ServerScriptService/Services/InventoryService", patch_inventory_service),
        ("Bootstrap", "ServerScriptService/Services/Bootstrap", patch_bootstrap),
        ("TicketDeckV4", "StarterPlayerScripts/TicketDeckV4", patch_ticket_deck_v4),
    ]
    for name, label_path, fn in targets:
        xml, old, new = base.replace_script_cdata(xml, name, fn, name)
        diff.extend(
            difflib.unified_diff(
                old.splitlines(True),
                new.splitlines(True),
                f"a/{label_path}",
                f"b/{label_path}",
            )
        )

    lint(xml)
    assert place.read_bytes() in (backup.read_bytes(), xml.encode()), "Canonical place has unexpected concurrent edits"
    tmp = place.with_suffix(".tmp")
    tmp.write_text(xml)
    tmp.replace(place)
    diff_path.write_text("".join(diff))

    n_scripts = base.extract_sources(place, base.PLACE_SOURCES_PATH)
    sha = base.sha256_file(place)
    log = Path(base.SHA_LOG_PATH)
    if sha not in log.read_text():
        with log.open("a") as f:
            f.write(f"{sha}  Studio Test Build/Case Clicker - Final.rbxlx (v2.1.6 style fixes)\n")
    print(f"Extracted {n_scripts} scripts -> {base.PLACE_SOURCES_PATH}")
    print(f"v2.1.6 SHA-256: {sha}")


if __name__ == "__main__":
    main()
