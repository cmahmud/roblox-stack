# Ticket Deck v4: live Studio verification

Use the separate **Case Clicker - Ticket Deck v4 Final Playtest.rbxlx** place. This supersedes the initial v4 and intermediate verification copies without replacing them. No production gameplay, server economy, asset uploads or publication.

- The initial wallet script tried to set two text limits that hadn't been created. Both currency labels now have their own text-size constraints.
- Live Simulator checks caught movement/jump overlap on tablet and compact landscape. The final HUD reserves space for native touch controls, adjusts its row layout to usable width, and moves the wallet/tray independently. On very short landscape layouts Top center deliberately falls back to Docked; opening a menu can briefly hide the wallet, then restore it.
- At startup the HUD renders the outlined player username and gold RAP. Studio desktop input advanced the mock balance and activated the buttons while it was being recorded. Scale and wallet changes in the review take use local Studio QA settings. The phone footage is from Studio's Device Simulator; physical touch hardware, Roblox's pop-up overlays and device-specific behavior outside the sampled profiles are not verified.
- Tests covered closed-HUD geometry, rendered text fit, eight distinct hitboxes of at least 48 px, wallet/dock separation, the native movement/jump rectangles exposed by the simulator, and large mock balances (9,007,199,254,740,991 Case-Bux and 888,888,888,888 Tix). There were no failures among the 66 retest configurations. Small native viewport differences reflect the simulator and window insets.
- The review is actual Roblox Studio Play footage, 24.05 seconds, 1920×1080 at 60 fps: desktop first, then portrait and landscape iPhone 13 Simulator. The audio stream was silent despite the game loading its cues; the recording does not verify audible sound. No replacement soundtrack was added.

## Studio matrix

Each profile requested 90%, 100%, and 115% with Docked and Top center (six configurations). See [raw matrix](Live%20Studio%20matrix.jsonl) for actual label, rectangle and size values.

| Profile | Actual viewport | HUD safe area | Layout checks | Wallet |
|---|---:|---:|---:|---|
| 720p desktop | 1279 × 720 | 1279 × 662 | 6/6 | Both rendered |
| 1080p desktop | 1918 × 1080 | 1918 × 1022 | 6/6 | Both rendered |
| 1440p desktop | 2558 × 1440 | 2558 × 1382 | 6/6 | Both rendered |
| 4K desktop | 3837 × 2160 | 3837 × 2102 | 6/6 | Both rendered |
| ultrawide | 3440 × 1439 | 3440 × 1381 | 6/6 | Both rendered |
| tablet-P | 767 × 1022 | 767 × 964 | 6/6 | Both rendered |
| tablet-L | 1023 × 767 | 1023 × 709 | 6/6 | Both rendered |
| phone-P | 389 × 762 | 389 × 704 | 6/6 | Both rendered |
| phone-L | 749 × 389 | 749 × 331 | 6/6 | Docked fallback |
| compact-P | 319 × 486 | 319 × 428 | 6/6 | Both rendered |
| compact-L | 473 × 319 | 473 × 261 | 6/6 | Docked fallback |

## Preservation

Build 11 and Ticket Deck v3 matched their pre-v4 backups byte for byte. Unsaved changes from the prior open v3 session were saved to a separate dated recovery place rather than overwriting v3. The final v4 place also matches the bytes in its ZIP.

- Build 11 SHA-256: `403609ba4f88b240feaad3ff42c3c1a6d73ffa20046e459e8cca6d6db120b173`
- Ticket Deck v3 SHA-256: `a9d674d4e04444b5a893777ba61e1f863c70dfe01ad6aa0f4e573921d51c57f8`
- Final v4 SHA-256: `ff93b498e67f075eef0a609b3aa51189d2391f5980a53fc069cce058801ee9ad`
