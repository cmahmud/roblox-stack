# Reading the A1 catalogue

- **official-reference.json** holds evidence records only. Today's set adds ten individually identified records to the project's previous 21-row sample; it is not a claim of comprehensive enumeration of Roblox. The complementary notes describe the coverage gaps and why acquisition stopped.
- **playable-originals.json** records the project-original catalogue embedded in the detachable Roblox prototype. Asset IDs are intentionally null. Values, placeholder distribution and mock ownership are not a launch economy. For dated production revisions, freeze this manifest with the place and the writer adapter.
- **Accessory Catalogue A1.sqlite** combines both data sets for private research. It is not loaded by the game. Views `research_catalogue` and `playable_catalogue` are deliberately disjoint. `asset_rights` covers each use; `rap_observations` tracks reported historical reference values in Robux. `sources` identifies supporting URLs. `raw_json` preserves overlapping status flags, uncertainties and dates without forcing missing fields into negative claims.
- To extend this register, collect individually cited, authorized new metadata or add your own authored project objects, assign a stable semantic ID once, then run `python3 build_register.py official-reference.json playable-originals.json NEW.sqlite`. The builder will not overwrite an existing file; update IDs only by a deliberate reviewed migration. Unknowns remain null. Reject duplicate item/asset IDs, vendor IDs in the playable set, unverified original permission and any prototype release missing a rarity. New official assets should stay in research until the particular uses are cleared; a future rights review should explicitly revise the playable validator instead of flipping a generic status.
- Query for the starting catalogue without mixing market prices and game values:

```sql
SELECT name, category, rarity, provisional_game_rap
FROM playable_catalogue ORDER BY rarity, name;
SELECT i.name, r.reference_rap_robux, r.observed_utc, r.source
FROM items AS i JOIN rap_observations AS r USING (item_id)
ORDER BY r.observed_utc DESC;
```

No wide crawling, live price refresh, distributed player data or uploaded asset archive. This structure does not authorize stockpiling an endpoint's data. See [[Catalogue A1 - Rights, Values and Release Gates]] and [[Official reference notes]].
