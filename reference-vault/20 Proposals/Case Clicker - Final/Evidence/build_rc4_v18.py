#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.7.5 -> v1.8 (RC4 text & availability cleanup).

Changes:
  1. TicketDeckV4:
     - Top header & nav notes: remove Demo/preview/not-connected/local-only copy.
     - Hide Trade (index 4) and Market (index 6) cleanly; reflow dock to 7 balanced
       buttons (1x7 desktop/wide landscape, 3+4 two-row grid on portrait/compact landscape).
     - Cases: remove "(Session) " prefix and "Session wallet" / "session limit" / "session inventory".
     - Inventory: rename mobile sort label "RAP" -> "Value" (matches desktop "Stack value").
     - Shop S2: preserve visual design; remove all "Proposed <price> R$" prices for unlaunched
       items; remove fake Custom Tag private sample editor flow; mark passes "Not available yet"
       and off-sale items (Unobtainables, Double Case-Bux, Boosts, Case-Bux packs) "Off sale".
       Codes tab shows "Not available".
     - Upgrades: remove "[U1]" tag, "This session" / "this session's", and "Not connected".
     - Settings: remove "in this build", "not connected", "session item value", and "test sound".
  2. CCLiveCatalogueL9:
     - Label saved Roblox RAP with snapshot date (never live); missing values show "—".
     - Strip "[partial read]" suffix from historical seed title.
     - Remove "playtest" / "not connected" / "Local Index is a snapshot..." jargon.
     - Keep real 3D accessory preview labels ("Preview", "PREVIEW ", "CLOSE PREVIEW").

Writes to --out (default: canonical) ONLY when requested; tests run before overwriting canonical.
"""
import argparse
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.7.5 - verified before RC4.rbxlx")
EXPECTED_BACKUP_SHA = "eec4436b1987054470b62c41ca5216d0c7c1f33d79b2f2c548db28edd7f83873"
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
PLACE_SOURCES_PATH = os.path.join(ROOT, "Evidence", "place_sources.luau")


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def replace_exact(src, old, new, label, count=1):
    found = src.count(old)
    assert found == count, f"[{label}] expected {count} match(es), found {found}\nOLD:\n{old[:400]}"
    return src.replace(old, new)


def replace_script_cdata(xml_text, name_marker, patch_fn, label):
    anchor = xml_text.find(f"{name_marker}</string>")
    assert anchor != -1, f"{label} item not found"
    src_open = '<ProtectedString name="Source"><![CDATA['
    s0 = xml_text.rfind(src_open, 0, anchor)
    if s0 == -1:
        s0 = xml_text.find(src_open, anchor)
    assert s0 != -1, f"{label} Source CDATA opening tag not found"
    s0 += len(src_open)
    s1 = xml_text.find("]]></ProtectedString>", s0)
    assert s1 != -1, f"{label} Source CDATA closing tag missing"
    old_src = xml_text[s0:s1]
    new_src = patch_fn(old_src)
    assert "]]>" not in new_src, f"CDATA terminator appeared in patched {label}"
    return xml_text[:s0] + new_src + xml_text[s1:], len(old_src), len(new_src)


def extract_sources(rbxlx_path, out_path):
    tree = ET.parse(rbxlx_path)
    root = tree.getroot()
    found = {}

    def walk(elem, prefix=""):
        cls = elem.attrib.get("class", "")
        props = elem.find("Properties")
        name = ""
        src = None
        if props is not None:
            for c in props:
                if c.attrib.get("name") == "Name":
                    name = c.text or ""
                elif c.attrib.get("name") == "Source":
                    src = c.text or ""
        cur = f"{prefix}/{name}" if name else prefix
        if cls in ("Script", "LocalScript", "ModuleScript") and src is not None:
            if (
                cur.startswith("/ReplicatedStorage/Shared/")
                or cur.startswith("/ServerScriptService/Config/")
                or cur.startswith("/ServerScriptService/Services/")
            ):
                found[cur.lstrip("/")] = src
        for c in elem.findall("Item"):
            walk(c, cur)

    for c in root.findall("Item"):
        walk(c, "")

    lines = [
        "-- Auto-generated from Studio Test Build/Case Clicker - Final.rbxlx",
        "-- Do not hand-edit. Regenerate via Evidence/build_rc4_v18.py",
        "return {",
    ]
    for path_key in sorted(found.keys()):
        src = found[path_key]
        eq = "=="
        while f"]{eq}]" in src or f"[{eq}[" in src:
            eq += "="
        lines.append(f'\t["{path_key}"] = [{eq}[\n{src}\n]{eq}],')
    lines.append("}\n")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    return len(found)


def patch_ticket_deck(src):
    # 1. Top-level nav notes
    old_notes = '''local notes={
	"Demo only.",
	"Items earned in this play session. Inventory resets when you leave.",
	"Trading is not connected. No requests or offers are available.",
	"The Shop is unavailable. Purchases and code redemption are not connected.",
	"Marketplace is not connected. No listings or sales are available.",
	"Local Rebirth preview.",
	"See where progression will live. This preview does not change click power."
}'''
    new_notes = '''local notes={
	"Open cases to collect accessories.",
	"View, lock, equip, or sell your collected items.",
	"Trading is not available yet.",
	"Browse passes and shop items.",
	"Marketplace is not available yet.",
	"Reset progress to earn Tix and permanent upgrades.",
	"Upgrade click power, luck, speed, and Multi-Open."
}'''
    src = replace_exact(src, old_notes, new_notes, "TD.notes")

    # 2. Top tray kicker
    src = replace_exact(
        src,
        'local trayK=label(trayGroup,"Kicker","TICKET DECK  /  PREVIEW","bold",9,subtle,Enum.TextXAlignment.Left)',
        'local trayK=label(trayGroup,"Kicker","CASE CLICKER","bold",9,subtle,Enum.TextXAlignment.Left)',
        "TD.trayK",
    )

    # 3. Hide Trade (4) and Market (6) cleanly in change(i), button creation, and layout()
    src = replace_exact(
        src,
        '''local function change(i)
	if surface.active and surface.isSpinLocked and surface.isSpinLocked() and i~=2 then return end''',
        '''local hiddenNav={[4]=true,[6]=true}
local visibleNav={1,2,3,5,7,8,9}
local function change(i)
	if hiddenNav[i] then return end
	if surface.active and surface.isSpinLocked and surface.isSpinLocked() and i~=2 then return end''',
        "TD.change_hide_nav",
    )

    src = replace_exact(
        src,
        '''	if i==9 then
		cells[8].button.NextSelectionRight=b
		b.NextSelectionLeft=cells[8].button
	end''',
        '''	if hiddenNav[i] then b.Visible=false;b.Selectable=false;b.Active=false end
	if i==9 then
		for vi=1,#visibleNav-1 do
			local a,nxt=cells[visibleNav[vi]].button,cells[visibleNav[vi+1]].button
			a.NextSelectionRight=nxt;nxt.NextSelectionLeft=a
		end
	end''',
        "TD.nav_hide_and_focus",
    )

    old_dock = '''	local n=two and 5 or 9
	local useful=dx-2*pad-(n-1)*g
	local primary=two and 0 or math.min(useful-48*8,math.floor(useful*(landscape and .158 or .17)))
	for i,q in ipairs(cells) do
		local row=two and i>4 and 1 or 0
		local x,b
		if two then
			local col=i==1 and 0 or row==0 and i or i-5
			local span=i==1 and 2 or 1
			local start=math.floor(useful*col/5)
			x=pad+start+g*col;b=math.floor(useful*(col+span)/5)-start+(span-1)*g
		elseif i==1 then
			x=pad;b=primary
		else
			local rest=useful-primary
			local start=math.floor(rest*(i-2)/8)
			x=pad+primary+start+(i-1)*g;b=math.floor(rest*(i-1)/8)-start
		end'''
    new_dock = '''	local n=two and 4 or #visibleNav
	local useful=dx-2*pad-(n-1)*g
	local primary=two and 0 or math.min(useful-48*(n-1),math.floor(useful*(landscape and .185 or .20)))
	for pos,i in ipairs(visibleNav) do
		local q=cells[i]
		local row=two and pos>3 and 1 or 0
		local x,b
		if two then
			local col=pos==1 and 0 or row==0 and pos or (pos-4)
			local span=pos==1 and 2 or 1
			local start=math.floor(useful*col/4)
			x=pad+start+g*col;b=math.floor(useful*(col+span)/4)-start+(span-1)*g
		elseif pos==1 then
			x=pad;b=primary
		else
			local rest=useful-primary
			local start=math.floor(rest*(pos-2)/(n-1))
			x=pad+primary+start+(pos-1)*g;b=math.floor(rest*(pos-1)/(n-1))-start
		end'''
    src = replace_exact(src, old_dock, new_dock, "TD.dock_layout_7")

    src = replace_exact(
        src,
        'local needed=two and (48*5+4*g+2*pad) or (48*9+8*g+2*pad)',
        'local needed=two and (48*4+3*g+2*pad) or (48*7+6*g+2*pad)',
        "TD.dock_needed_7",
    )

    src = replace_exact(
        src,
        'sf:SetAttribute("Layout",portrait and "Portrait 4+5" or landscape and (two and "Compact landscape 4+5" or "Landscape rail") or "Desktop rail")',
        'sf:SetAttribute("Layout",portrait and "Portrait 3+4" or landscape and (two and "Compact landscape 3+4" or "Landscape rail") or "Desktop rail")',
        "TD.layout_attr_3_4",
    )

    # 4. Cases wallet / session / limit strings
    src = replace_exact(
        src,
        'amount.Text=amount.Parent==drawer and (compact(balance).." Case-Bux") or ("(Session) "..compact(balance))',
        'amount.Text=compact(balance).." Case-Bux"',
        "TD.cases_wallet_prefix",
    )
    src = replace_exact(
        src,
        'readout(drawer,"Scope","Session wallet",6,by+25,ox-10,18,14,mid,nil,left)',
        'readout(drawer,"Scope","Wallet",6,by+25,ox-10,18,14,mid,nil,left)',
        "TD.cases_scope_wallet",
    )
    src = replace_exact(
        src,
        'elseif q.reason then status.Text="Quantity exceeds the session limit."',
        'elseif q.reason then status.Text="Quantity exceeds your Multi-Open limit."',
        "TD.cases_qty_limit",
    )
    src = replace_exact(
        src,
        'local note="In your session inventory"',
        'local note="Added to Inventory"',
        "TD.cases_kept_note",
    )

    # 5. Inventory mobile sort label RAP -> Value (matches desktop "Stack value")
    src = replace_exact(
        src,
        'local labels={"Recent","Name","Qty","Price","Price","RAP"}',
        'local labels={"Recent","Name","Qty","Price","Price","Value"}',
        "TD.inv_mobile_sort_value",
    )

    # 6. Shop S2: remove Proposed R$, concepts, archives, fake Tag sample save; accurate availability
    old_shop_model = '''Model.passes = {
    {id="skip", name="Skip Animation", price=1499,
        description="Requires its gamepass. Ownership checks are not connected, so Skip cannot be enabled here."},
    {id="unobtainables", name="Unobtainables", price=499,
        description="Archived idea for a special reward class. It does not add items to any case or make any item obtainable."},
    {id="vip", name="VIP", price=499,
        description="Proposed VIP tag, lounge, R15 and animation packs. None are granted here."},
    {id="double", name="Double Case-Bux", price=249,
        description="Proposed double credit from clicks. This does not change actual Case-Bux earnings."},
    {id="radio", name="Radio", price=249,
        description="Proposed radio with selectable stations. Audio selection and playback are not connected."},
    {id="tag", name="Custom Tag", price=249, requires="vip",
        description="Designed to require VIP. Try text, color and motion only on the private sample."},
}
Model.boosts = {
    {id="luck15", name="2x Luck", price=15, seconds=900,
        description="Archive design for a 15-minute boost. No boost, timer or game effect is active."},
    {id="luck30", name="2x Luck", price=25, seconds=1800,
        description="Archive design for a 30-minute boost. No boost, timer or game effect is active."},
}'''
    new_shop_model = '''Model.passes = {
    {id="skip", name="Skip Animation", price=0,
        description="Instantly reveal case rewards without waiting for the reel."},
    {id="unobtainables", name="Unobtainables", price=0, offSale=true,
        description="Off sale. Not currently available."},
    {id="vip", name="VIP", price=0,
        description="VIP perks are not available yet."},
    {id="double", name="Double Case-Bux", price=0, offSale=true,
        description="Off sale. Not currently available."},
    {id="radio", name="Radio", price=0,
        description="In-game radio is not available yet."},
    {id="tag", name="Custom Tag", price=0, requires="vip",
        description="Requires VIP. Custom tags are not available yet."},
}
Model.boosts = {
    {id="luck15", name="2x Luck", price=0, seconds=900, offSale=true,
        description="Off sale. Not currently available."},
    {id="luck30", name="2x Luck", price=0, seconds=1800, offSale=true,
        description="Off sale. Not currently available."},
}'''
    src = replace_exact(src, old_shop_model, new_shop_model, "TD.shop_model")

    src = replace_exact(
        src,
        'item.description = "Archived pack concept. There is no pack purchase or Case-Bux grant in this build."',
        'item.offSale = true; item.description = "Off sale. Case-Bux can only be earned in-game."',
        "TD.shop_pack_desc",
    )

    old_summaries = '''    local summaries = {
        unobtainables="Rare reward concept", vip="Tag, lounge & R15 concept", double="Double click earnings concept",
        radio="Radio station concept", tag="VIP tag concept",
    }'''
    new_summaries = '''    local summaries = {
        unobtainables="Off sale", vip="Not available yet", double="Off sale",
        radio="Not available yet", tag="Requires VIP · Not available",
    }'''
    src = replace_exact(src, old_summaries, new_summaries, "TD.shop_summaries")

    # Route Custom Tag through the clean Preview unavailable state (no fake "Save sample")
    src = replace_exact(
        src,
        '''        if item.id=="tag" then
            draft=table.clone(savedSample);state="Tag"
            ctx.play("open");redraw(true,"Customize")
            return
        end''',
        '''        -- Custom Tag has no live nameplate/VIP check yet; show the unavailable details card.''',
        "TD.shop_pick_tag_preview",
    )

    src = replace_exact(
        src,
        'text(p,"Mode","Concepts only · Not for sale",78,0,w-hit-83,hit,15,muted,body,R)',
        'text(p,"Mode","Not available yet",78,0,w-hit-83,hit,15,muted,body,R)',
        "TD.shop_mode_text",
    )

    old_amount = '''        text(b,"Price","Proposed "..money(item.price).." R$",1,0,w-2,top,large and 18 or 14,ink)
        local cta=item.id=="tag" and "Preview tag" or "View concept"'''
    new_amount = '''        local labelText=(item.offSale or item.kind=="pack" or item.kind=="boost") and "Off sale" or "Not available yet"
        text(b,"Price",labelText,1,0,w-2,top,large and 16 or 13,muted)
        local cta="Details"'''
    src = replace_exact(src, old_amount, new_amount, "TD.shop_amount")

    src = replace_exact(
        src,
        'local caption=w>=625 and "Requires its gamepass. Ownership checks not connected." or "Gamepass required. Unavailable."',
        'local caption=w>=625 and "Instantly reveal case rewards · Not available yet" or "Not available yet"',
        "TD.shop_flagship_caption",
    )

    src = replace_exact(
        src,
        'text(b,"Benefit",pass and subtitle(item) or "Case-Bux concept",1,ty+22,w-2,19,16,',
        'text(b,"Benefit",pass and subtitle(item) or "Off sale",1,ty+22,w-2,19,16,',
        "TD.shop_tile_pack_benefit",
    )

    src = replace_exact(
        src,
        'local sub=pack and "Case-Bux concept" or subtitle(item)',
        'local sub=pack and "Off sale" or subtitle(item)',
        "TD.shop_strip_pack_benefit",
    )

    src = replace_exact(
        src,
        'local note="Design prices only · Not for sale"',
        'local note=pass and "Passes are not available yet" or "Off sale"',
        "TD.shop_catalog_note",
    )

    src = replace_exact(
        src,
        '''        text(p,"BoostHeading","2× Luck concepts",0,yy,w,short and 22 or 30,23,ink,bold)
        text(p,"BoostUnavailable","Boosts unavailable · Not for sale",''',
        '''        text(p,"BoostHeading","2× Luck",0,yy,w,short and 22 or 30,23,ink,bold)
        text(p,"BoostUnavailable","Off sale · Not available",''',
        "TD.shop_boosts_header",
    )

    src = replace_exact(
        src,
        'text(p,"PreviewNote","Artwork and design prices only. No boost or timer.",0,endY,w,noteH,15,muted,body)',
        'text(p,"PreviewNote","Luck boosts are off sale.",0,endY,w,noteH,15,muted,body)',
        "TD.shop_boosts_note",
    )

    src = replace_exact(
        src,
        '''        local line="Proposed "..money(item.price).." R$ · Not for sale"
        text(p,"PreviewPrice",line,left,base+titleH,tw,23,20,sea,bold,L)
        text(p,"PreviewBenefit",item.description,left,base+titleH+24,tw,descH,17,muted,body,L,true)
        local yy=y+areaH
        text(p,"PreviewNote","Design reference only. No activation or purchase.",x,yy,stageW,26,15,muted,body)''',
        '''        local isOffSale=item.offSale or item.kind=="pack" or item.kind=="boost"
        local line=isOffSale and "Off sale" or "Not available yet"
        text(p,"PreviewPrice",line,left,base+titleH,tw,23,20,muted,bold,L)
        text(p,"PreviewBenefit",item.description,left,base+titleH+24,tw,descH,17,muted,body,L,true)
        local yy=y+areaH
        text(p,"PreviewNote",isOffSale and "Off sale. Not available for purchase." or "Not available for purchase yet.",x,yy,stageW,26,15,muted,body)''',
        "TD.shop_preview_card",
    )

    src = replace_exact(
        src,
        '''        text(p,"CodeUnavailable","Unavailable in this local build",at,top+44,w-at-7,28,16,muted,body,L,true)
        text(p,"CodeNote","No code is accepted and no gift or reward is granted.",at,top+75,w-at-7,37,15,muted,body,L,true)''',
        '''        text(p,"CodeUnavailable","Not available",at,top+44,w-at-7,28,16,muted,body,L,true)
        text(p,"CodeNote","Code redemption is not available yet.",at,top+75,w-at-7,37,15,muted,body,L,true)''',
        "TD.shop_codes",
    )

    src = replace_exact(
        src,
        'attr("Availability","Concept previews only");attr("CommerceAvailable",false)',
        'attr("Availability","Not available yet");attr("CommerceAvailable",false)',
        "TD.shop_availability_attr",
    )

    # 7. Upgrades strings
    src = replace_exact(
        src,
        '''   assert(readback~="Mismatch","U1 artwork integrity")
   return Content.fromObject(image)
  end)
  if ok then state="Ready";content=value
  else state="Unavailable";if image then image:Destroy();image=nil end;warn("[U1] Local artwork unavailable: ",value) end''',
        '''   assert(readback~="Mismatch","Upgrade artwork integrity")
   return Content.fromObject(image)
  end)
  if ok then state="Ready";content=value
  else state="Unavailable";if image then image:Destroy();image=nil end;warn("Upgrade artwork unavailable: ",value) end''',
        "TD.upgrades_art_warn",
    )
    src = replace_exact(
        src,
        'local status=text(panel,"Feedback","This session",muted,center,body)',
        'local status=text(panel,"Feedback","Case-Bux & Tix",muted,center,body)',
        "TD.upgrades_status_init",
    )
    src = replace_exact(
        src,
        'local info="This session"',
        'local info="Case-Bux & Tix"',
        "TD.upgrades_info_init",
    )
    src = replace_exact(
        src,
        'r.now.Text=r.unavailable and "Not connected" or q.current',
        'r.now.Text=r.unavailable and "Coming soon" or q.current',
        "TD.upgrades_slots_text",
    )
    src = replace_exact(
        src,
        '''        info=narrow and "This session" or "Uses this session’s Case-Bux and Tix"
        if sf:GetAttribute("UpgradesState")~="Open" or status.Text:sub(1,4)=="This" or status.Text:sub(1,4)=="Uses" then normal() end''',
        '''        info=narrow and "Case-Bux & Tix" or "Uses your Case-Bux and Tix"
        if sf:GetAttribute("UpgradesState")~="Open" or status.Text:sub(1,4)=="Case" or status.Text:sub(1,4)=="Uses" then normal() end''',
        "TD.upgrades_info_layout",
    )

    # 8. Settings strings
    src = replace_exact(
        src,
        'say("Gamepass ownership is unavailable in this build.",true)',
        'say("Skip Animation pass is not available yet.",true)',
        "TD.settings_skip_say",
    )
    src = replace_exact(
        src,
        'toggle("skipAnimation","Skip Animation","Gamepass ownership cannot be checked in this build.",true,true)',
        'toggle("skipAnimation","Skip Animation","Requires the Skip Animation pass (not available yet).",true,true)',
        "TD.settings_skip_desc",
    )
    src = replace_exact(
        src,
        'section("Incoming trade requests","Trading is not connected in this build.")',
        'section("Incoming trade requests","Trading is not available yet.")',
        "TD.settings_trade_desc",
    )
    src = replace_exact(
        src,
        'section("Auto-Sell","Automatic sales are not connected in this build.")',
        'section("Auto-Sell","Auto-Sell is not available yet.")',
        "TD.settings_autosell_desc",
    )
    src = replace_exact(
        src,
        'toggle("overheadRap","Show overhead value","See your session item value next to your name.",false,true)',
        'toggle("overheadRap","Show overhead value","Show your inventory value next to your name.",false,true)',
        "TD.settings_overhead_desc",
    )
    src = replace_exact(
        src,
        'section("Other players’ radios","Player radios are not connected in this build.")',
        'section("Other players’ radios","Player radios are not available yet.")',
        "TD.settings_radios_desc",
    )
    src = replace_exact(
        src,
        '''                for i,entry in ipairs({{"ui","Test sound effect"},{"ambience","Test ambience"}}) do
                    ctrl(host,"SettingsPreviewAudio_"..entry[1],entry[2],C.face,pad+(i-1)*(bw+4),y,bw,44,function()
                        if ctx.previewAudio(entry[1]) then
                            say("Playing a local test sound.")''',
        '''                for i,entry in ipairs({{"ui","Play sound effect"},{"ambience","Play ambience"}}) do
                    ctrl(host,"SettingsPreviewAudio_"..entry[1],entry[2],C.face,pad+(i-1)*(bw+4),y,bw,44,function()
                        if ctx.previewAudio(entry[1]) then
                            say("Playing sound preview.")''',
        "TD.settings_audio_preview",
    )

    return src


def patch_catalogue_l9(src):
    # 1. Dated snapshot label for archived Roblox RAP; missing = "—"
    src = replace_exact(
        src,
        'local quote=saved and ("Saved RAP: "..amount(saved.robloxReportedRap)) or "Saved RAP unavailable"',
        'local quote=saved and ((compact and "RAP (" or "Roblox RAP (snapshot ")..saved.observedUtc:sub(1,10).."): "..amount(saved.robloxReportedRap)) or (compact and "RAP: —" or "Roblox RAP: —")',
        "L9.priceRows_rap_snapshot",
    )
    # 2. Remove "[partial read]" tag from seeded entry
    src = replace_exact(
        src,
        '{"HIST-055","Fake Chestnut Perfection Genome [partial read]","8.mp4 06:29.000"},',
        '{"HIST-055","Fake Chestnut Perfection Genome","8.mp4 06:29.000"},',
        "L9.hist055_clean",
    )
    # 3. Clean playtest / not connected / snapshot wording
    src = replace_exact(
        src,
        'if not link then status="Local character wear service unavailable.";draw();return end',
        'if not link then status="Character preview wear unavailable.";draw();return end',
        "L9.wear_service_msg",
    )
    src = replace_exact(
        src,
        'local access=canWear(r) and "Wear in this playtest" or "Catalogue only"',
        'local access=canWear(r) and "Try on" or "Catalogue only"',
        "L9.card_wear_label",
    )
    src = replace_exact(
        src,
        'dimLabel(results,"RapAvailability","Live Roblox RAP is not connected",textLeft,nextDetail,rw-textLeft-8,23,13)',
        'dimLabel(results,"RapAvailability","Live Roblox RAP is not available",textLeft,nextDetail,rw-textLeft-8,23,13)',
        "L9.live_rap_unavail",
    )
    src = replace_exact(
        src,
        'dimLabel(pricePanel,"PurchaseNote","Roblox reference only · No purchase in this playtest",10,70,aw-20,19,11)',
        'dimLabel(pricePanel,"PurchaseNote","Roblox reference only · Not sold in-game",10,70,aw-20,19,11)',
        "L9.purchase_note",
    )
    src = replace_exact(
        src,
        'dimLabel(results,"DetailGameAccess",canWear(r) and "Wear in this playtest · exact verification required" or "Catalogue only",7,below,aw-4,23,13)',
        'dimLabel(results,"DetailGameAccess",canWear(r) and "Try on preview · verification required" or "Catalogue only",7,below,aw-4,23,13)',
        "L9.detail_wear_label",
    )
    src = replace_exact(
        src,
        'elseif mode=="archive" then msg="No saved matches. Local Index is a snapshot, not the full catalogue."',
        'elseif mode=="archive" then msg="No matches found in saved snapshot."',
        "L9.empty_archive",
    )
    return src


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default=CANONICAL_PATH, help="Output rbxlx path")
    parser.add_argument("--sources", default=PLACE_SOURCES_PATH, help="Output place_sources.luau path")
    args = parser.parse_args()

    assert os.path.isfile(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    with open(BACKUP_PATH, "r", encoding="utf-8") as f:
        xml_text = f.read()

    xml_text, td_old_len, td_new_len = replace_script_cdata(
        xml_text, "TicketDeckV4", patch_ticket_deck, "TicketDeckV4"
    )
    print(f"Patched CDATA: TicketDeckV4 ({td_old_len} -> {td_new_len} bytes)")

    xml_text, l9_old_len, l9_new_len = replace_script_cdata(
        xml_text, "CCLiveCatalogueL9", patch_catalogue_l9, "CCLiveCatalogueL9"
    )
    print(f"Patched CDATA: CCLiveCatalogueL9 ({l9_old_len} -> {l9_new_len} bytes)")

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as f:
        f.write(xml_text)

    out_sha = sha256_file(args.out)
    print(f"Wrote {args.out} ({len(xml_text)} bytes, SHA {out_sha})")

    n_src = extract_sources(args.out, args.sources)
    print(f"Extracted {n_src} module sources -> {args.sources}")


if __name__ == "__main__":
    main()
