# Final v2.3.4 — Multi-Open summary layout

- Source/byte-verified rollback SHA-256: `c80e280d1ba5b772fad233771a32dd7ee647f23ae3e4d68f3e2428b308b1f9b7`.
- Validation candidate SHA-256: `e8fe9dcc56498a7645e9e5b8778028ec5309c0a32488977734f1551e954e5202`.
- Canonical v2.2.1 remains byte-unchanged: `de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd`.
- UI only. TicketDeckV4 clears the shared stage's background before choosing a batch summary, normal opening or a single reward. Rebuild still removes the previous children, and Quantity and Cases still paint their own background. Affordable Open Again bypasses Quantity as before; insufficient funds returns to Quantity. No server logic, receipt rules, pass config, or styling of the centered card changed.
- PASS: existing lints, reverse patch is byte-identical, rbx-headless compile 92 scripts and all 25 suites, Luau LSP 0 new unknown globals or syntax errors. New regression runs actual dispatch code with fake GUI nodes in four sizes; reverting the order fails the direct Skip path.
- Independent round 1 passed. The reused reviewer independently rehashed the candidate and reversed its only change. No T3 used.
- See [Live Test v2.3.4](Release/Live%20Test%20v2.3.4.md) for visual and hosted evidence. No candidate promotion until all required live checks pass.

- Later owner adjustment: shared single-item footer button graphics, typography, edge, hover and press treatment. Batch labels are OPEN AGAIN, SELL ALL and KEEP; the latter two refer only to this receipt. Equip stays on each row because it targets one accessory. Matching casing and colors on row buttons; no transaction changes. Layout-only candidate archived byte-for-byte as `76053eeb8324bbcb611c4905c2a88cc1f9bcd4d780a91284b50b1ca6c900e868`.
