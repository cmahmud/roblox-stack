# Ticket Deck v4 · Rivetline R6 HUD

Compare the [[01 HUD, typography and case selection|historical HUD frames]] with the local Studio recording. The four priority references capture two different visual families. A recording number is not a release date.

| Primary footage | Observation | R6 decision |
|---|---|---|
| 6 · 00:05.000 | The world stays visible behind a charcoal dock and crisp colored rules. | Keep the low Ticket Deck footprint and separate gear. Retain a dark caption rail to prevent the world from swallowing the text. |
| 7 · 04:45.407 | The bright accessory award and the colored dock coexist. The wallet is a compact light field with a dark value. | Echo the white opening surfaces on a folded two-currency ticket. Keep the existing stamps and both wallet placements. Numbers lead, with the units immediately below. |
| 8 · 09:04.500 | The action color is a surface carrying a prominent white silhouette, not just a line surrounding a dark icon. | Put the original white-and-tinted glyphs over full-width enamel fields with short dark legends. Keep Cases second and the green click key distinct. |
| 9 · 00:12.000 | The spinning ribbon is the center of attention, with small contrasting dock labels well below it. | Preserve the eight destinations and the existing responsive switch to a compact dock or hidden dock while Cases is open. Do not add a second ticker. |

The glyphs are script-drawn; numerical readouts and dock captions use Source Sans Bold, not a claim as to the original font. The primary click key retains its condensed face. No borrowed assets or new asset IDs. The HUD's hit targets, scale options, wallet settings, RAP tags, sound controls and placeholder transitions are unchanged. Inventory remains a design stub.

## Studio finding and correction

The first live desktop pass exposed a v4 breakpoint mismatch: at 1094 × 559 safe pixels the idle dock reserved space for phone controls, then dropped to the bottom when Cases opened. R6 now uses the same compact decision as Cases, independent of the selected menu: touch enabled, safe height below 420, or safe width below 650. A regular desktop keeps a 21px lower inset both open and closed. The smaller mobile layouts still hide the dock when Cases is open so the register and action row have room.

A second desktop take verified the stable inset. Portrait at 00:41.9 (05-54-35 take) shows the dock, wallet and separate gear back in place after closing Cases, above both movement controls. In the first phone landscape take (05-55-42, 00:01.5), the centered gold RAP line crossed the wallet and gear. For docked short landscape only, the ticket now aligns 7px from the safe left and caps its width so a 749px canvas leaves 87.5px between the gear and viewport center. The nameplate is 170px wide. Safe vertical placements, top-center setting and label geometry remain unchanged. This protects a centered avatar, not every possible camera projection or nearby player; extremely narrow canvases retain a minimum readable ticket width and therefore cannot always reserve a full username lane.

### HUD verification in final Studio takes

These are raw take timestamps on the Mac, not chapter positions in the delivery edit.

- Desktop 05-58-33 · 00:02.60 / 00:16.00: the same bottom rail stays put from idle to the Rare unlock. The wallet leaves the stage clear.
- Studio device emulator in portrait 05-59-36 · 00:28.05: after closing Cases, both amounts, gear and four-by-two dock return above movement controls.
- Studio device emulator in landscape 06-00-15 · 00:00.50 / 00:02.20: both amounts and the gear now clear the centered gold RAP label. The stick and jump button remain below the single-row dock.

No physical phone, alternate cameras or multiplayer overlap were tested in these takes.

## Offline checks

A detached mock of the R6 HUD prefix passed 138 configurations: 23 viewport profiles, 90/100/115% and both wallet requests. Checks cover 1,104 navigation hitboxes, icon and caption boxes, safe-area and known mobile-control geometry, and 2,208 amount-format samples. These assertions do not establish rendered text bounds or physical-device touch behavior. A flat-color sRGB approximation using bright white scenery behind the dark dock and black behind the pale wallet yielded minima of 7.99:1 for idle navigation text, 5.81:1 for main icon strokes, and 5.56:1 for amounts. These are design estimates, not game-engine measurements.
