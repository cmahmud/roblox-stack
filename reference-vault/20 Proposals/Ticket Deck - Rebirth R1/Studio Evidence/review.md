# Rebirth R1 Studio video evidence

Documented only fresh, actual desktop and phone-emulated Roblox Studio Play. Captures were Roblox Studio app only, 3024×1964 / 60, stereo at 48 kHz. Exports crop to actual game/emulated device view, preserve aspect ratio and remove idle time. No retiming, visual fabrication or replacement audio.

## Desktop

19.1167 s at 1920×1080 / 60. All 1,147 decoded frames have matching 1/60 s presentation cadence; frame comparisons against the source viewport (max MAE 3.312/255). 14,139,246 bytes, SHA-256 4f6e2ab9be770d4ad4aeb74a994065dded9351ab34b32123519afc03c1df514c.

| Export time | Observed state |
|---|---|
| 0.00–2.45 s | 1.5B eligible wealth and 36 Tix; explicit reset and keep confirmation. |
| 2.45–6.30 s | Cancel protected, open confirmation again and confirm first rebirth. +1 Tix, Case-Bux clears, 37 total Tix. Audible Rebirth score. |
| 6.30–11.50 s | Next confirmation and second successful mock rebirth: +2 Tix and 39 total. |
| 11.50–14.98 s | Retained locked inventory and equipped Brasswing Mantle. |
| 14.98–19.12 s | Standard upgrade levels reset to 0; permanent Multi-Open stays at Lv. 3. |

First desktop take gameplay audio (peak −19.1 dBFS) was retained. Original audio envelope agrees >.9999; three characteristic pitched bundled-sample cues detected in the export at 3.252s, 3.337s, 3.412s. No original native-waveform synthesis claim: the available route in this capture was an arrangement of bundled Studio sounds. The later desktop take was silent; it stays silent in the export.


## Mobile V2 fallback recording

9.4167 s at 1920×1080 / 60. 565 frames decoded with exact presentation cadence. Crop MAE ≤0.842/255. 8,175,230 bytes; SHA-256 d408a065eb04ba637198bb8fc6e52068dfbbf1069b6b209104f64ed3ac30763e.

- 0.00–2.62 s: portrait, exact 1B eligibility and compact reset/keep confirmation.
- 2.62–6.15 s: successful +1 mock Tix and wallet 40 after reset, with recorded Rebirth sound.
- 6.15–9.42 s: rotate into landscape. The same reward fits between gameplay controls. No distinct landscape cue in that settled state.

Original Android/iOS hardware was not used. These are iPhone 16 emulated touch layouts in official Roblox Studio Play. Actual captured fallback bell tones matched at 3.0388, 3.1135 and 3.1988 s; waveform envelopes match source in both portrait segments within floating point rounding.
