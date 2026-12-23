# Case Clicker · Main Game L9 Integration

Open the place under Studio Test Build. In Play mode go to Inventory → List (on narrow layouts: Inventory → Filter → Accessory catalogue).

## Scope
C1 v2 was the latest identified full-game/HUD branch. It shares the exact 21,731-instance world with the standalone L9 donor. The integrated file preserves the C1 world, HUD, Cases, Inventory, Settings, Shop, Upgrades, Rebirth, and character rules. C1 gameplay prototypes remain local and unchanged. Marketplace and Trading remain paused.
 
The original Inventory catalogue entry now opens L9's exact-ID native browse and optional R6/R15 mannequin preview. No official item entered Cases drops, no new equipping was enabled (C1's existing Paper Hat/Nerd Glasses server is unchanged), no new pricing or RAP, and nothing was published. L9 standalone remains archived unchanged, with its own existing permissions. See [[Ticket Deck - Live Catalogue L9/L9 - On-demand native 3D preview]] for per-item evidence; broad type support is not individual visual verification.

## Verification
All 56 scripts compiled. The detached fixture exercised actual Inventory routes, a guarded Paper Hat preview under UI/runtime doubles, Close and Back routing, desktop and narrow layouts, and the Studio-only gate. Independent QA reproduced C1 byte-for-byte by reversing the one UI adapter and removing the new L9 catalogue controller. Nine L9 data shards and 14 C1 case modules are unchanged. Both source builds are backed up and their original hashes were rechecked.

In native desktop Studio Play on the exact candidate: the C1 world/HUD and original Inventory rendered; Inventory → List opened one L9 catalogue with 2,573 results; exact ID 10476359 verified and loaded the official Paper Hat thumbnail and visible R6 mannequin; Close restored Inventory; Cases opened with the original Common case artwork and quantity action. Escape did not close the overlay in that Studio key test; the on-screen Close did. Mobile integration is only covered by the offline fixture, not native device testing. A prior L9 session save prompt was handled by a new recovery file, not by overwriting the donor.
 
Integrated place SHA-256: c83dd0b80328f57a98adbb7d3a4120862093c24acef304a84a49755f4d0ae1c7.
