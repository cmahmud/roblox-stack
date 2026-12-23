# Final v2.3.6: Admin grant duration

**NOT READY FOR LAUNCH.** Published only to Private Test as version **46** (prior published version 43). Canonical v2.2.1 unchanged.

- Source and byte-verified backup: `bab160934e3e38b86a22be49bbfe5de95496fa86c4b36813313e980acbe72084`.
- Validation candidate: `8769fb5e082a29151f0a651e133c81391d4f0081923958185e1058f98e4dba14`.
- Removed the arbitrary 24-hour duration limit. Accept positive decimal whole minutes up to the exact UTC timestamp representation; reject invalid and unrepresentable input. Long timers recheck at most hourly while the server is running, with exact deadline checks on use. Default remains 30 minutes.
- Perks still count down offline and survive rejoin. Confirmation and recipient notification show the actual minutes; large remaining times are compact. Real ownership, scope, permission and sale code are unchanged.
- Only Bootstrap and TicketDeckV4 script bodies changed. Lints and byte-for-byte reverse patch PASS; compiled all 92 scripts; Luau LSP 0 new non-Roblox unknown globals and 0 syntax errors; 26/26 suites PASS. Independent review passed. Automated cross-server cases included a 21-day grant and a near-numeric-limit grant. Live multi-account grant notification, rejoin and expiration still need confirmation.
- Use updated, regular Private Test servers. Older v43 jobs can reject a stored grant longer than one day without erasing it; no server was forcibly restarted.

Post-publish read-back: exact root and universe unchanged, PRIVATE; all four passes still off sale at 399 / 399 / 149 / 99. Hosted version 46 exact across 92 script lengths and CRCs. Studio closed without saving the disposable copy.

## Owner live test: 3-minute Skip grant

2026-12-20 20:21 ET, Private Test v46. Mahmud reported all steps passed: p1lr granted Skip to clnup, recipient notification appeared, the perk worked after leaving and rejoining before expiry, and the normal reel returned after the original deadline. Owner-reported; not independently observed or replayed. This does not verify Radio, normal progress persistence, leaderboard propagation or the simultaneous session-lock test.

## v46 normal save/rejoin

PASS (owner-reported, 2026-12-20 20:28 ET): clnup normal Case-Bux, Tix, Daily streak and kept Common reward quantity persisted after rejoin. Daily claim was conditional on availability; no independent claim evidence. Radio listener/mute, cross-server leaderboard propagation and simultaneous session lock are not verified by this reply. Public launch remains separate and gated.
