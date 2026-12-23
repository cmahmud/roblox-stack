# Case Clicker · Cases Quantity

**Isolated extension of Rebirth R1 · mock only · owner review pending.**  
This refinement does not change the world, case art, loot odds, price tables, gamepasses, upgrade persistence or Settings.

## Behavior contract

- A normal opening starts at the case register and shows one quantity slip before anything is charged or rolled. Level 1 opens at most one case; a permanent Tix upgrade increases the upper limit by one. Type a positive whole number, use − or +, or tap MAX for the highest affordable amount at or below the unlocked limit. Total = unit price × quantity.
- Invalid, fractional, out-of-range and unaffordable submissions must be blocked before RNG or state changes. Commit once against the current in-session mock wallet, roll once, and attach the chosen quantity to that accessory. No production balance, odds, inventory or purchase changes.
- Open Again uses the quantity in the last receipt. If it is no longer affordable, restore the picker; cancel goes back to the same receipt, including SOLD if applicable. With mock Skip Animation enabled, bypass physical opening, reel, reveal transitions and cooldowns; no new prompt on affordable repeats.
- Reward shows the accessory, name, quantity, and combined RAP. **Sell** applies the entire stack's mock payout once, preserving the reward view and remaining buttons. Existing sale confirmation/opt-out, Equip and Keep stay in place.
- Rebirth still accumulates using exact whole Tix plus billionths. The reward distinguishes Tix earned from whole Tix newly available. With an initial zero remainder, two 1.5B rebirths each earn 1.5 Tix; the first makes one whole Tix available, the second makes two available. No mechanics or confirmation change.

## Historical and design evidence

See [[Historical Amount - Reference Evidence]]. Video 9 sampled directly at 06:26.000, 06:26.304 and 06:27.261. The old overlay had one editable amount, a separate total and explicit Yes/No. Preserve that hierarchy and the faceted light finish rather than the old tiny hit regions. Steppers and MAX are new affordances, not claimed to be historical. Do not use creator footage or art as runtime assets.

- **Impeccable / distill and typeset:** one slip, one decision, distinguish input from live total; same color/type system as Rivetline. Remove the reward's competing per-copy valuation and retain one stack value. Use detail text rather than a second panel for the Rebirth distinction.
- **Impeccable / adapt and polish; LihFolk V2:** safe-area placement (N0087), keyboard focus (N0076), uninterrupted repeat/reduced-motion behavior (N0095), audio synchronized to input and sale (N0713).
- Roblox engine references: [TextBox focus and keyboard behavior](https://create.roblox.com/docs/reference/engine/classes/TextBox), [on-screen keyboard metrics](https://create.roblox.com/docs/reference/engine/classes/UserInputService), [Studio VirtualInput](https://create.roblox.com/docs/reference/engine/classes/VirtualInput). Automated input in official Studio is recorded as such, not a claim of physical handset testing.

## Backup

Canonical Rebirth R1 and the pre-quantity backup are byte-identical, 84,628,040 bytes, distinct inodes. SHA-256: `266623ac91a6898dcca15e6a2dceaefb444bf79ec6620a04548b0e3c89f9cb5c`. Source untouched; AGENTS.md likewise copied and verified before its update. The prior U3 behavior and U2 experimental alternative remain in their original builds.

## Detached verification

- Release SHA-256: `940676091095fc6bfe8aa0a9eb858fa97a4857b92bf9e5ee1abb678b391d48c1`; detached QA SHA-256: `5a49dcc87dd76672d4ce2ac0aa4f30f38c57d6dd4a018f27a9f50319177c9d97`. Both archives verified against exact place bytes. Only the intended LocalScript changed. The Shop block is byte-identical. No test attributes are installed in the release clone.
- Pinned rbx-headless 0.6.1: **45 scripts compiled and 51,194 assertions passed per build** across two seeded runs, with three deliberate regressions detected. Covers exact cost/MAX, 209 one-roll receipts per seed, stale and invalid inputs, exact payout/overflow handling, normal and skipped repeats, sold cancel restoration, 102 responsive scenarios and 48px targets, and the two fractional Rebirth receipts. Synthetic keyboard tests verify focus continuity and no accidental submission. They do not verify physical mobile keyboard behavior, visuals, or audio. See [[Authoring/Integrated Regression/README|integrated regression evidence]].
- Independent quantity model: 11,368 assertions in each of two runs, four intentional defects caught. Extremely large mock values are bounded by exact safe-integer representation of quotes and payouts, not a designed permanent Multi-Open level cap.
- The first candidate had overlapping Close/MAX hit areas and accidentally changed one Shop caption. These were corrected before final playback. V2 keeps the native quantity TextBox mounted during reflow, moves the slip above a measured keyboard where space permits, and defers rebuilding until blur. Keyboard Done only dismisses the keyboard. In very short layouts, dismiss it to bring the Open button back.
- Existing Case Clicker workers were reused for implementation, logic, independent regression, visual review and native capture. No fresh model launch or silent substitution. Current worker model and effort telemetry were not exposed; historical requests are not proof of current runtime. No paid APIs, T3Code, publication or Settings work.

## Review entry points

Open the release clone in official Studio and press Play → Cases → Choose quantity. The release starts in the standard mock state. Use the separate detached QA place for seeded amounts, Multi-Open levels, Skip, and the two 1.5B Rebirth scenarios. See `Authoring/CasesQuantityQA.luau` for the QA-only attribute names. No screenshot or fixture is production approval.

## Official Studio Play and visual review

One Studio instance, real clicks and text entry in Play. The captured place is the byte-verified V2 detached test copy, not a mockup or a production save. Studio and OBS were closed afterward without saving QA state; prior OBS selections restored. No trust setting changed. The phone tests use the **iPhone 17 Pro emulator** in portrait and landscape, not hardware. Actual operating-system keyboard overlays still need a device check.

- **Desktop:** 240 Case-Bux, level 8, Common priced at 25. Typing 9 showed the 225 quote but blocked Open at the level cap. Steppers and typed ×2 opened one Harbor Cap stack with combined 70 RAP; wallet 240→190, protected sale +70→260 and SOLD stayed visible. Normal Open Again reused ×2 (260→210). MAX selected ×8 for 200, leaving 10 and one ×8 reward worth 280 RAP. Next Open Again reopened the picker; it showed MAX 0 and a 190 shortfall. Cancel restored the same reward.
- **Phone:** Skip Animation opened ×2 straight to Bayside Shades with 110 combined RAP. Sell retained the SOLD receipt and payout; repeated Open Again reused ×2 without a picker or reel. Rotating retained the receipt; landscape Open Again and sale completed with thumbstick and jump still outside the reward window. This tested phone layout/input in Studio, not a real iPhone keyboard or desktop-equivalent playback performance.
- **Rebirth:** In the separate trusted 1.5B preseed fixture (SHA-256 `10ce4898acc163d5330831eaaa7aea74ea30641612ba352d360b9a40ed1d9a85`, only the detached fixture default changed), native Play showed **+1.5 Tix earned**, **+1 whole Tix available now**, and HUD **36→37**. The two-rebirth carry to +2 available and 3 cumulative Tix is covered by exact seeded regressions, not claimed as part of this clip.
- **Visual check:** Historical amount, live total, and explicit confirmation remain in that order. The case icon/title keeps the slip anchored to its case; one high-contrast green primary action and separate shortfall feedback remain legible over the dark world. Reward's single RAP line is legible in both phone orientations. The modern −, +, MAX and 48px targets are intentional departures from the source. See `Studio Evidence/Visual Review/` for direct crops.

### Actual gameplay files

- [Desktop gameplay](Studio%20Evidence/Cases%20Quantity%20R1%20-%20Desktop%20Gameplay.mp4): **35.600 s, 1920×1080 at 60 fps**, 2,136 decoded frames. Rebirth begins at 29.55 s. SHA-256 `654562aee92c27da0d51d6cb17931690a68cef4fcd98eced07cf2a7bde51de98`. A higher-bitrate desktop master is also retained locally.
- [Mobile gameplay](Studio%20Evidence/Cases%20Quantity%20R1%20-%20Mobile%20Gameplay.mp4): **14.700 s, 1920×1080 at 60 fps**, 882 decoded frames, portrait and landscape. SHA-256 `5d6b09fdabe197b6508185857b4b08d1ba3a055442813451092ef4f60b729924`.
- Both are trimmed native captures with game-only original 48 kHz stereo audio. Action peaks near −19 dBFS desktop and −21 dBFS mobile. Original vs exported waveforms were checked. Idle time was removed; there is no added sound and the clips do not assert the game renders at a stable 60 FPS.

**Settings remains on hold pending Mahmud’s review.**
