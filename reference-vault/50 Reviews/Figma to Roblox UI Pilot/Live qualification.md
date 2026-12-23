# Live qualification: Syndrid Education

[Private Figma scratch Design file](https://example.com/private-link-removed). Figma identity lookup succeeded independently in the parent and an Astra Ultra worker. It reported a View seat in Syndrid Education; despite that label, the owner-authorized creation of this private Design draft succeeded, as did parent writes. This demonstrates rights in this draft, not team-file, admin, or independent-user permissions. No seats, permissions, publishing, app settings, paid features or asset uploads changed.

## Parent receipt
- Created a named editable component set (Resting and Active), a private palette collection with seven bound color variables, and native Auto Layout instances constrained to 420 px maximum. Five reference frames show desktop/tablet/phone and two states. Edited the component description after creation.
- Added and separately read back both native click transitions: Change To the other variant, Smart Animate, 0.16 seconds, Ease Out. This is prototype state interpolation, not an exported Luau implementation.
- Actual Figma PNG captures in Live proof: desktop Resting 1440×900, phone Resting 390×844 and phone Active 390×844. Private asset download URLs are not retained.

## Matched geometry target
| Frame | viewport | card x/y/w/h |
| --- | --- | --- |
| Desktop | 1440×900 | 510 / 340 / 420 / 220 |
| Tablet | 768×1024 | 174 / 402 / 420 / 220 |
| Phone | 390×844 | 20 / 312 / 350 / 220 |
Card-relative Kicker (20,20), Title (20,49), Message (20,94), Toggle (20,127). Toggle height is 48. Font is Roboto in Figma. The standalone Studio counterpart must use native GuiObjects, not these PNGs. Match UI-plane geometry first, then inspect actual capture for text/contrast/corners and disclose engine-specific typography and inset differences.

## Preservation
Fresh verified backup includes Build 11, its ZIP, previous instructions and the prior workflow note. Build 11's frozen SHA-256 is 403609ba4f88b240feaad3ff42c3c1a6d73ffa20046e459e8cca6d6db120b173. The current production place and its Play session remain outside the pilot.

Backup: Figma live qualification 20261215T011056Z

## Independent worker and Motion proof
- The worker created a separate [Worker qualification page](https://example.com/private-link-removed) with a two-variant editable component and native 320/640 px responsive instances. It separately changed horizontal padding 16 → 24 px. Parent readback returned compact instance width 272 and wide width 376 (max cap), both with padding 24.
- A fresh interaction read returned both worker-authored 160 ms Ease Out Smart Animate transitions. Separate Figma Motion tracks also succeeded: parent authored opacity 0.55 → 1 over 160 ms on its own specimen; worker authored 1 → 0.74 → 1 at 0/160/320 ms on its instance. Both were retrieved via a separate Motion-context call. Playback was not recorded. Context export returned CSS/Motion snippets, not Luau. These were independent native writes using the same authorized connection, not tests with two separate Figma accounts.
- Native workers were requested at GPT‑6.3 Astra Ultra. Backend runtime identity / token use are not independently attested by the observed worker receipts.

## Native Roblox work and evidence boundary
- Open the isolated Live proof/SignalSample.rbxlx only. The native place contains a ScreenGui, Frame/TextLabel/TextButton hierarchy, UISizeConstraint, UIListLayout, corners and a real client Activated handler driving TweenService. Reduced motion skips the transition; repeated actions cancel the previous tween. No game dependencies.
- The trusted compile-only run passed both scripts. The strict one-client simulator boot passed with no warnings. A synthetic controller test passed state changes, reset, interrupted toggles and reduced motion; it did not exercise a mouse, touch or device UI.
- Static evaluation of the serialized place, applying the documented constraint/list rules, matched card/child bounds at 1440×900, 768×1024 and 390×844, with 0 PX declared geometry delta. Colors/radii and nominal text sizes match; actual text shaping and inset appearance remain unmeasured. The synthetic frame intentionally compares an inset-free UI plane, not device cutouts.
- Actual Play capture is pending a safe local Studio slot. The existing sessions were not repurposed: initially the official native interface showed Build 11 in Play, then later no connected blank document. Headless ignored list-layout placement and width constraints when asked for actual absolute bounds; it cannot attest visual fidelity. Use a safe idle blank Studio window to open only SignalSample, then compare desktop/phone rest and active frames and validate real pointer/touch, clipping, focus, and reduced motion. Do not reopen or edit Build 11 for this proof.
