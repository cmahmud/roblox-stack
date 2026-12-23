"""Exact owner-approved reclassification; no default inferred subset and no network or disk IO on import."""
# The actual v2.3.1 verified confirmed-only manifest has 16, not 13, named eggs.
from pathlib import Path
import json
ELIGIBLE=(24830979,24832618,24832637,31149244,31149956,76692101,76692318,76692582,102614621,102618069,110705006,152980504,152980562,152980754,152980818,153563851)
def apply(sources,ids=None):
    if ids is None:
        # File lives alongside this transform only when there is an explicit owner decision.
        ids=json.loads(Path(__file__).with_name("approved_faberge_ids.json").read_text())
    if tuple(sorted(ids))!=ELIGIBLE:
        raise ValueError("Owner approved exactly the 16 archived Fabergé IDs; not a subset, duplicate or name match")
    k="ServerScriptService/Config/PoolRegistry"
    s=sources[k]
    def edit(a,b):
        nonlocal s
        assert s.count(a)==1,("version drift in PoolRegistry",a)
        s=s.replace(a,b)
    g="local PoolRegistry = {}"
    approved="\n".join(f"\t[{i}] = true," for i in sorted(ids))
    edit(g,g+"\n\n-- Owner-approved retired collectibles: keep old seven-tier ticket routing (for redirects)\n-- independent of the rarity shown for owned inventory. No grant or new drop path.\nlocal RETIRED_UNOBTAINABLE = table.freeze({\n"+approved+"\n})")
    a='local rowNumber,dropRows = {},{}'
    edit(a,a+'\n\tlocal sourceTierById = {}')
    a='local entry = table.freeze({\n\t\t\t\tname,\n\t\t\t\ttier,'
    edit(a,'local displayTier = tier\n\t\t\tif RETIRED_UNOBTAINABLE[localId] then\n\t\t\t\tassert(type(DRAW_REDIRECT[localId]) == "number", "Retired egg missing its draw redirect")\n\t\t\t\tdisplayTier = 8\n\t\t\tend\n\t\t\tsourceTierById[localId] = tier\n\t\t\tlocal entry = table.freeze({\n\t\t\t\tname,\n\t\t\t\tdisplayTier,')
    edit("art = tier,\n\t\t\t\trarity = tier,","art = displayTier,\n\t\t\t\trarity = displayTier,")
    edit("assert(target.rarity == entry.rarity and DRAW_REDIRECT[target.localId] == nil", "local originalTier = sourceTierById[entry.localId]\n\t\t\tassert(target.rarity == originalTier and DRAW_REDIRECT[target.localId] == nil")
    edit("local tier = tiers[entry.rarity]","local tier = tiers[originalTier]")
    sources[k]=s
    return sources
