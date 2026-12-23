# Final v2.3.2 - reel timing and private publish

**NOT READY FOR LAUNCH.** Local candidate only at handoff; owner publish and live testing are separate gates. No public launch, sales, uploads or save over the canonical RC.

- Backup `Backups/Final v2.3.1 candidate - verified before v2.3.2.rbxlx`: `48a87113727decd9e1aa3aa5a7fc3be8b975e0dbe1bd4437ac099f0c3ecebad6` (input SHA-256 and byte comparison).
- Candidate `Studio Test Build/Case Clicker - v2.3.2 validation candidate.rbxlx`: `f5b2f28368f54dd80698be8791a50a46cab52140a4c8bd3a43454b83dcc260c0`.
- Canonical `Studio Test Build/Case Clicker - Final.rbxlx` remains v2.2.1: `de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd`.
- Build: `Evidence/build_v232.py` with verified backup (`--base`), Evidence index (`--evidence`), scratch directory (`--out`) and `--patch 'Evidence/v232 support/apply_reel.py'`. Reversing the one source replacement reproduces the original serialized bytes. Patches, diff and SHA are recorded in Evidence.
- Scope: only TicketDeckV4 changes. Picker and receipt preload lanes are retained but never gate the actual reel or actionable reward. The fast reel and 3–8s configured sequence preserve midpoint braking, physical latch, and exact final winner. Rarity tiles persist while art loads. Only the individual reward image can be temporarily covered; its cover stops after about a second, and native art can still arrive. Batch rows retain independent lazy placeholders. Server scripts, drop pools, 73 confirmed exclusions, uncertain records and all gamepass prices/sale settings are unchanged.

## Offline gates and independent review

PASS: existing builder lints (including retired QA checks and unchanged pass config); luau-lsp 0 new non-Roblox unknown globals and 0 syntax errors; rbx-headless 0.6.1 --check compiled 92/92; all 22 suites passed with --jobs 2. A former fixture fed the repeat queue a bare number; the v2.3.2 fixture now uses the same receipt context as production. The known failing control restoring the artwork wait failed as expected. The targeted test checked all seven tiers at both normal speed extrema, synthetic pending artwork, one-second maximum cover, late swap and unchanged placeholder/receipt/picker behavior. Exact desktop Studio: 92/92 CRC32 and source lengths matched; four ordinary openings including three first-in-session opens, four real thumbnails loaded at reveal, zero covers, zero client errors. Actual Skip veil, strict empty external cache and narrow live layout remain unmeasured; owner live access is needed for real ownership. Studio closed the exact file with Don’t Save.

Independent diff review, two rounds. Round 1 found the reel-end marker excluded the settle interval, batch art was incorrectly counted as an opaque overlay, and passive placeholders could expire before images loaded. Round 2 confirmed the separate reel-stop and motion-complete timers, accurate veil status, persistent rarity placeholders and result timing even without an art node. No blocking findings remain. Reused native Astra workers previously launched as GPT-6.2 Astra Ultra; no more precise runtime telemetry was exposed on follow-up. No T3.

## Exact local Studio measurements (milliseconds)

ACK is the successful receipt-presenter entry. “Reel start” is the first changed belt pixel the client assigns, not a network or monitor scan-out measurement. The reel-stop measure includes the existing authored settling phase; motion-complete → reward measures UI mount after that, not the settle time. The initial opening of a fresh Studio Play session is not proof of an empty client or CDN disk cache. The private real Skip and two-account paths cannot be inferred from this local evidence.

| Sample | Click → reel | ACK → reel | Reel stop → reward | Motion complete → reward | Veil visibly mounted | Veil ms | Thumbnail state | Client errors |
|---|---:|---:|---:|---:|---|---:|---|---:|
| session-1-first | 71 | 6 | 533 | 0 | False | 0 | ready | 0 |
| session-2-first | 71 | 6 | 518 | 0 | False | 0 | ready | 0 |
| session-3-first | 72 | 8 | 533 | 0 | False | 0 | ready | 0 |
| session-1-again | 54 | 5 | 519 | 1 | False | 0 | ready | 0 |

## Private publication, owner test and promotion

Pre-publish Open Cloud GETs verified universe 10791243107 PRIVATE, root place 133744165255328, and all four isForSale=false at Skip 399, VIP 399, Radio 149, Custom Tag 99 Robux. Hosted Studio Edit currently reports place version 29; v2.3.2 is not yet published. Post-publish privacy, prices and published version are pending the owner action.

See [Live Test v2.3.2](Release/Live%20Test%20v2.3.2.md) for the publish instructions, server version and full owner checklist. No hosted checklist result has been inferred and no F9 hosted log has been collected. Keep the canonical save unchanged until engineering gates and independent review pass, the owner publishes to the exact private place and the owner checklist has no failures and enough evidence.
