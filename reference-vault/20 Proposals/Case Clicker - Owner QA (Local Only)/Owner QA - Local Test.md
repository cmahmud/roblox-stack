# Case Clicker — Owner QA (local Studio only)

Open `Case Clicker - Owner QA - LOCAL ONLY.rbxlx` in Roblox Studio as p1lr and choose **Play → Settings → yellow QA**. Do not publish this file, even to the private test universe. This is a detached copy of Final v2.2.1, not a new release candidate.

- Edit session-only Case-Bux, Tix and fractional Tix, rebirths, all five upgrade levels, Q3 bonus charges, lifetime counters, health, walk speed, and jump settings. Respawn resets temporary humanoid settings.
- Add copies of an existing case-pool item by asset ID (example 4773591735), or empty only this local inventory. For style tiers, change the inventory value by adding appropriate in-game copies; the normal R6 style system updates from the value.
- Toggle simulated Skip Animation, VIP, Radio and Custom Tag. VIP is still required for Custom Tag. Enable simulated Skip ownership here, then enable the regular Skip Animation switch in Settings to test Cases. These switches never change Roblox ownership, the catalogue, pass pricing, or sales.
- Access is tied to account ID 876031042. Both the endpoint and UI require a detached local Studio session (PlaceId and GameId 0). The entire QA bootstrap stops on a published place, with no endpoint. Studio profiles use memory only; stopping Play clears changes.
- No unrestricted attribute/instance editing, account data or other-player targeting. This does not fix or republish the rapid-open behavior.

Validation: byte-identical v2.2.1 backup `de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd`; detached QA SHA-256 `8fd581b916bc99f822a007dc71d8c0bf476bb0476a72b2fbb38461477a87216f`. Only Bootstrap and TicketDeckV4 source blocks changed. Headless compiled 90 scripts. Native unpublished Studio verified p1lr’s panel, “Saving is off”, starting 10,000 → 1,000,000 Case-Bux, simulated Skip unlocking the normal toggle, adding one supported item, and rejecting a negative balance and an unknown field. Non-owner and published gates were verified in source, not by publishing the debug build.
