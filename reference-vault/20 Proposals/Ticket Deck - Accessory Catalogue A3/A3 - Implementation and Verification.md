# Accessory Catalogue A3 — Implementation and verification

## What changed

Detached local A3 v5 build SHA-256: `b02e9f1294a20e03acdeeb65be5a6daa1d41a6997d1cc42d8c63a121fd7f2c43`. The byte-matched, distinct-inode A1 backup and prior AGENTS.md are in Backups. The place XML outside the Ticket Deck client source, case selector and owned mock fixtures match A1; all 45 scripts compiled. This does not substitute for native verification. No uploads, purchases, owned catalogue items, scope expansion into Trading/Marketplace, or public release.

In local Studio Play, open **Inventory → List**, search the item, select the record, and use the item’s Thumb, R6 or R15 control when present. For historical Gear, use Metadata only. Official items are excluded from mock owned inventory, rewards, valuations, Auto-Sell and the active character. Existing Blackglass Signal (the lantern) gets more preview clearance and a light rig caption.

## Actual native tests

| Item | Native metadata identity | Thumbnail | Private avatar preview |
| --- | --- | --- | --- |
| Valkyrie Helm (1365767) | Roblox User 1; Hat | Loaded, desktop | Not enabled |
| Black Iron Horns (628771505) | Roblox User 1; Hat | Loaded, desktop | Not enabled |
| Workclock Headphones (172309919) | Roblox User 1; Hat | Loaded, desktop | Not enabled |
| Ban Hammer (10468797) | Roblox User 1; Gear | Intentionally blocked | Intentionally blocked |
| The Classic ROBLOX Fedora (1029025) | Roblox User 1; Hat | Loaded, desktop | Not enabled |
| Paper Hat (10476359) | Roblox User 1; Hat | Loaded desktop and phone landscape | Verified exact head attachment, R6 and R15, both modes |
| Nerd Glasses (11884330) | Roblox User 1; face accessory | Loaded desktop and phone landscape | Verified exact head attachment, R6 and R15, both modes |

Evidence: [Native Studio markers](Studio%20Evidence/A3%20native%20preview%20markers.txt). Mobile is iPhone 17 Pro emulation in official Roblox Studio, not a physical-device benchmark. Engine markers prove successful loads and validated joints; only visual checks establish perceived scale, clipping and pose. Raw log timestamps lagged host wall time after sleep. Labels for Limited/Limited U/off-sale identify the archived A1 discovery categories; the A3 live gate validated origin, exact asset ID and type, not RAP, sale flags or historical release dates.

The four historical native thumbnail checks and Ban Hammer metadata ran using the same small native catalogue, and are not clearance to use those items in the game economy. The two documented samples also passed separately in the original A2 fixture: both thumbnails and both R15 previews on desktop and iPhone 17 Pro landscape. See A2 Studio Evidence. The technical “load” status is not published-game behavior, asset export rights, actual ownership, or showpiece clearance. See [A3 native integration contract](A3%20-%20Native%20Integration%20Contract.md) for official sources and permissions scopes.

## Scaling the authorized path

The current shortlist is deliberately explicit. List navigation uses bounded pages, media starts only after an explicit tap, positive identity checks are cached five minutes and failed checks 15 seconds for those few entries, and only one native request and preview can be active. The 18-second UI timeout discards late results; a still-yielding engine call retains the single-request gate until it returns. The selected accessory and head bounds control framing. Accessory instances remain in a disposable local viewport.

For additional authorized items, add explicit IDs, creator/type expectations and independent media flags, revalidate the new rows on demand, and keep the native request cap. Keep versioned metadata snapshots with source and observed time. Do not treat short runtime caching as a persistent sync, a license, a batch scrape or a production pipeline. Previews for other accessories must pass item-level source/policy review, native fit checks and rights clearance for the intended use. No live wardrobe or actual collectibles authorized.

Existing catalogue, rights, coding and Studio verification workers were reused; actual per-worker model and effort were not independently exposed. No substitute model was launched.

## V5 visual QA: failed; do not ship this candidate

With the recorder off, the live Studio viewport showed the Paper Hat and Nerd Glasses away from the head on both rigs, despite validated joint endpoints. Paper Hat R6 floated left and below, R15 far above the mannequin; Nerd Glasses R6 floated above the head, and R15 was tiny and high above the body. The previous table's “verified exact head attachment” refers to pair validation only, not visible fit. Keep v5 as a failed visual regression fixture, not the deliverable. The Blackglass Signal original lantern was fully visible with a legible caption on desktop and on both emulated phone orientations.

## Final v7 — desktop native visual pass

Final place SHA-256 `66b5705585078bd6eb8ea822466eefe1cbdd500d625b891f16f2f4598536a80b`. Archive SHA-256 `4e92454c94a3efc5d81582ad2edf9697eed01b2fd4cb72903560b199768ec6e2`. A1, mock ownership, cases, economy, rarity and valuation unchanged. Final exact build compiled 45 scripts.

The fix uses an explicit rest pose on native Roblox character joints (legacy Motor6D and current [AnimationConstraint](https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint)), then aligns the native accessory with the validated head attachment before presenting it in the static viewport. Roblox documents that [WorldModel viewport parts are not physically simulated](https://create.roblox.com/docs/reference/engine/classes/WorldModel). This is an inspection mannequin, not live-avatar equipment, animation, physics or a gameplay claim.

Four live desktop views passed on final v7: Paper Hat upright with centered, fully visible brim on R6 and R15; Nerd Glasses bridge and lenses centered on the upper face, fully visible and proportionate on R6 and R15. Dark rims have limited contrast with the mannequin; the original official asset itself was not changed. All checked results showed 0.000000 studs of positional gap and 0.000000 axis error at log precision. The full native mannequin was used on all four, six R6 joints and 15 R15 joints; no head-only fallback. The evaluator viewed the official samples in Studio with recording off; no screenshots or videos containing their art were saved or shared.

[A3 v7 pose markers](Studio%20Evidence/A3%20V7%20Final%20-%20Native%20Pose%20markers.txt) record measured alignment. Earlier v5 records establish supported live metadata/thumbnail loads; v5 fit is explicitly failed above. V6 improved R6, but failed closed on upgraded R15 topology; v7 fixes both. None of this clears official assets for inventory ownership, case drops, or published wardrobe.

## Final mobile and recording evidence

After the explicit second Studio handoff, the final v7 Paper Hat R15 in the iPhone 17 Pro landscape emulator sat upright with a centered brim, clear margins, and no floating. Nerd Glasses final-v7 mobile visual fit and physical devices were not separately verified. Desktop v7 verified all four fit combinations. Both mobile orientations visibly showed the fully framed original Blackglass lantern; desktop and mobile contact sheets were reviewed.

Actual final-v7 Studio recordings: desktop 10.633 s (638 frames), mobile 10.150 s (609 frames), 1920×1080 at 60 FPS, 48 kHz stereo streams. The mobile clip has an audible HUD cue; desktop audio is very quiet. Clips show original project art and the verification UI, not Roblox-owned thumbnails or mannequin assets. Direct in-Studio native verification and recorded shareable footage are separate evidence. This does not measure Studio render FPS or large-catalogue performance. Both releases and all earlier builds were preserved; OBS settings restored and one Studio window was returned to the original A1 in Edit.
