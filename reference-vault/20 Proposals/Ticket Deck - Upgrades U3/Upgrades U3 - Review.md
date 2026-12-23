# Ticket Deck · Upgrades U3

## Owner correction, Dec 16, 2026
Multi-Open starts at level 1. Tix upgrades add exactly one level. Each opening makes one weighted draw for the selected case, awarding the result as a single stack (quantity = level). Opening cost is case price × level; insufficient mock balance blocks before drawing. Total RAP and full-stack sale preview equal unit RAP × level. Permanent and Tix-only, with no design cap; Rebirth survival is a design requirement, not a tested lifecycle. Values beyond exact safe integer arithmetic are rejected rather than silently rounded. U2 independent-per-case rolls remain a separately preserved experiment. Prices, probabilities, and reward catalog are placeholders; Case-Bux charges and payouts are visual quotes, not wallet mutations. No economy balancing, real gameplay persistence, purchases or Rebirth implemented.

## Interaction
The U1 compact white geometric single reward returns. It shows one accessory, stack quantity, individual RAP and combined RAP. Full-stack sale supports existing confirmation and opt-out, leaves SOLD and payout visible, prevents duplicate sale or equip, and leaves Open Again primed. Keep and Equip previews remain. Instant Skip goes directly into the next reward in the same window. Normal openings retain the existing unlock and reel.

## Verification and rollback
- Original U2 and separate pre-U3 backup (different inodes, 84,598,034 bytes) SHA-256: `252da822e1ade3314f5cb3f6969625c9608614952e0434299ed8ca2f3555c0b8`. Original remains in the U2 proposal and the backup in U2/Backups. Prior AGENTS.md is in this proposal's Backups.
- U3 place SHA-256: `e245a8e907613820cd80413ff272f46070b6f56f4af3cc65045611423b2c4220`. The U3 package opens locally in Studio; no publishing or asset upload. Only the existing client script was changed inside the place.
- Studio desktop release: Level 1 → 2 → 3 using Tix; Ultimate ×3 correctly needed 500 more Case-Bux; normal Rare yielded Bayside Shades ×3 at 55 RAP each / 165 combined; opt-out, SOLD, repeated instant opening and sale, and Equip tested in live Play.
- Separate Studio fixture at ×100: Rare quote 150 × 100 = 15,000 blocked against a 10,000 mock balance. Common Skip opening yielded Bayside Shades ×100 with 55 RAP each, 5,500 total. Confirming full-stack sale left the red SOLD mark and +5,500 mock payout visible, Open Again ready, and Sell and Equip disabled.
- Studio device simulator iPhone 13, not a physical device: ×3 portrait instant opening, Sell All, Open Again, then another sale; same SOLD state and usable actions in landscape. Large quantities beyond ×100 and broader scale/size combinations were exercised by fixtures, not physical hardware.
- rbx-headless: 45 scripts compiled, two fixed seeds with 356,150 checks each; 1,732 accepted controller openings / exactly 1,732 RNG draws, 813 sales, 200 rapid reopen/sell loops, 612 mock-responsive combinations, and very large values through level 1T in fixtures. Tested cost, short balance, formatting, overflow, outdated receipts, and mock timing. Mutants for wrong currency, only-unit payout and a second draw failed as expected. Full evidence in Authoring/Regression.
- Reference check: Historical video 9 at 01:00, 02:30 and 05:00 for centered compact reward shape and green value; video 8 at 09:25 for the diagonal SOLD treatment. Art was not copied.
- Private review clips under Studio Evidence: desktop and mobile actual Studio Play, 1080p60, original Studio audio. Portrait effects are audible; landscape segment demonstrates the retained SOLD layout and has no distinct sound event. Full media notes in [[media-review]].
- Four native workers requested Astra, three Ultra and one Persistent; actual runtime model and effort were not exposed. Studio was operated sequentially; no T3Code, Pstack or paid external APIs.

Rebirth stays on hold pending U3 review.
