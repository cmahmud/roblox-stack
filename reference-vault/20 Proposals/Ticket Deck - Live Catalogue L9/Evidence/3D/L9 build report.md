# L9 local preview review

Only the TicketDeckV4 LocalScript CDATA changed. See client.patch for the full diff. The builder splices that source into the verified L8 backup. All nine data shards, wear allowlist and server, thumbnail code, pricing and gameplay remain unchanged.

- Before `551bd6a01adc4b34ac3935195dc099b84504029ad5c510636977270ec960090c`
- After `b59e62849c84fd480d6bb6bb7af077a73b2fc904768298cc01e19dadb9d693b4`

The [Players API](https://create.roblox.com/docs/reference/engine/classes/Players#CreateHumanoidModelFromDescriptionAsync) lists a yielding method with AvatarAppearance and Players capabilities and no stated server-only restriction. Planner confirmed client creation for Paper Hat on both rigs in revision 1. No remote added. Exact live User/1 metadata, matching index type, applied slot ID, one accessory and native joint required. A 24-entry session LRU holds sanitized parentless templates. Selection changes dispose of displayed clones. A 12-second timeout discards late results. Retry once after two seconds once the outstanding call returns. A hung engine call blocks further builds to preserve single flight. Throttle pauses builds for 60 seconds and denial blocks the ID for this session.

Coverage includes 2,184 rigid candidates, 319 blocked gear, 63 partner holds, 71 unresolved, two unsupported classic faces and five unsupported layered items. Thumbnail availability indicates provider completion plus L8 access only. Six prior wear entries cite the L8 allowlist without asserting successful fit. Revision 2 rendering remains untested.

## Offline evidence

Pinned rbx-headless 0.6.1, seed 919, two jobs. Disposable place compile passed 55 scripts (compile.json). Synthetic fixture passed mapping, hold and gear exclusions, ID comparison, selection and reopen tokens, eviction destruction, timeout decisions, retry, throttle and denial (results.json). Deliberate wrong ID failed as expected (control.json). Run sh test.sh from this directory. No network, visual or timing proof.

## Studio checklist

1. Open detached L9 locally and Play. Open catalogue, select Local Index and all items, search by exact ID, select card, scroll to VERIFY SELECTED RECORD. After success scroll back above price references.
2. Choose PREVIEW R15, TURN four times, CLOSE PREVIEW, repeat with PREVIEW R6. Capture visible art, binding, framing and status separately per rig. Check desktop and both phone orientations. Confirm character unchanged.
3. Repeat for Paper Hat 10476359, Nerd Glasses 11884330, Valkyrie Helm 1365767, Black Iron Horns 628771505, Workclock Headphones 172309919, Classic ROBLOX Fedora 1029025 and Dominus Empyreus 21070012. Check pending 335133696 independently of its withheld thumbnail.
4. Verify explicit unsupported status for faces 86485810 and 440739518, blocked gear for Ban Hammer 10468797 and partner hold for Gucci Guitar Case 6803395856. No Tool or partner art should appear.
5. Back out during loading, select another item, close and reopen. Check no stale model, duplicate loads or character mutation. Record exact errors and any rig failures. Stop Play.

## Revision 2

Planner measured 282 R15 and 70 R6 descendants for Paper Hat in revision 1. The original 256 cutoff rejected R15. Caps of 512 and 128 allow about 82% additional room for accessory variation. Before fit checks, remove only direct Animate LocalScript and set PreviewRemovedAnimate on the rig. Reject other script containers, Tools and WrapLayers including nested Animate content. Status now reports the failed check. Seeded synthetic fixtures reproduce both initial counts, MeshPart versus Part handles, head welds and Animate removal, and reject forbidden classes and oversized rigs. Rerun the Studio checklist before marking coverage.

## Studio round 2 and revision 3

Planner observed both rigs for the six pilot items on b59e62849c84fd480d6bb7af077a73b2fc904768298cc01e19dadb9d693b4. Dominus Empyreus matched both applied IDs and Astra matched R15. Switching and cleanup passed, character accessories stayed empty, and gear, face, pending and partner states behaved as expected. Both phone orientations displayed grid and preview. The Ban Hammer detail cover sometimes obscured loaded art. Existing code already connected before assignment and read immediately, so the precise engine cause remains unknown.

Revision 3 SHA-256 `ca65e621e47beb24783127f530fb617e94b5d662ca7d8536bd8342a842c4a448`. The builder asserted byte identity outside TicketDeckV4 LocalScript source against revision 2. See round2.patch. Detail artwork now checks on bind, on change and every quarter second while waiting for up to 12 seconds. Explicit no-image states bypass binding. Preview uses the head forward vector and head/handle bounds, six neutral gray description colors, 80% minimum Results height and one scroll adjustment on mount. Player styling is unchanged.

Seed 919, two jobs. compile.json passed 55 scripts. results.json passed lifecycle and shape tests plus cached, signaled and missed image loads, opposite rig orientations and all six gray colors. control.json failed deliberately. Revision 3 still needs Studio retest of Ban Hammer, Nerd Glasses, dark Dominus items, long-page scrolling and landscape sizing. Known issue left unchanged by request — reopening retains search text while resetting results to the full index.
