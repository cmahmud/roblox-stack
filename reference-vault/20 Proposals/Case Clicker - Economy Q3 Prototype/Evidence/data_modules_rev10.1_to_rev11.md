# Data-module diff summary (rev 10.1 → rev 11)

Applied offline on 2026-12-19 from approved L7 scenario S4 outputs (`Case Clicker - Luck L1 Proposal/Evidence/L5 Rolimons RAP refresh/L7 Profitable cases/`).

- Rev 10.1 backup SHA-256: `942abcc056872def37bcf354d1c88ecad18ee5ff21a0cb41d2696563760d5882`
- Rev 11 place SHA-256: `50e0840118776c482a9dc57c171a6a75805adc0e8d43ce5725817e89acef0047`

## Item values (`CCOfficialCopyData01..08`)

Updated field 5 (`unitValue`) using exact rational round-half-even matching `L7 Profitable cases/sim.py`:
`max(1, round(Fraction(rev10_1_unitValue * 138, 90)))`.
All 1,949 items matched L6b `values_by_item.csv` with 0 mismatches and 0 values clamped below 1 (minimum new value: `561`). Asset IDs, item names, field 3, and field 4 (tier) are unchanged.

| Module | Items | Changed |
| --- | ---: | ---: |
| `CCOfficialCopyData01` | 255 | 255 |
| `CCOfficialCopyData02` | 255 | 255 |
| `CCOfficialCopyData03` | 255 | 255 |
| `CCOfficialCopyData04` | 255 | 255 |
| `CCOfficialCopyData05` | 255 | 255 |
| `CCOfficialCopyData06` | 255 | 255 |
| `CCOfficialCopyData07` | 255 | 255 |
| `CCOfficialCopyData08` | 164 | 164 |
| **Total** | **1,949** | **1,949** |

Sample values:

| Module | Asset ID | Name | Rev 10.1 | Rev 11 |
| --- | --- | --- | ---: | ---: |
| `CCOfficialCopyData07` | `4390890198` | Viridian Domino Crown | 196,296 | 300,987 |
| `CCOfficialCopyData08` | `382881237` | Tixvalk | 1,718,190 | 2,634,558 |
| `CCOfficialCopyData08` | `21070012` | Dominus Empyreus | 15,498,181 | 23,763,878 |

## Luck tilt strength (`TicketDeckV4`)

Changed per-level tilt in `luckTiltWeights` from `0.0012` (`0.12%/level`) to `0.013` (`1.3%/level`) and updated its comment (lines 667 and 678). Level-0 draw path, pricing (`round(500 * 1.1416^k)`), limit `100`, and rebirth reset remain unchanged.

## `ClassicStyle` thresholds (`TicketDeckV4`)

Updated the 22 `min` values in order (keys, materials, and RGB colors unchanged):
`0, 280, 840, 3_600, 5_200, 15_000, 25_000, 36_000, 50_000, 67_000, 84_000, 97_000, 130_000, 160_000, 210_000, 260_000, 360_000, 420_000, 570_000, 800_000, 1_000_000, 1_800_000`.

## Recomputed S4 RTP (in-place data, tilt `0.013`)

| Case | Price | Base RTP (`k=0`) | Max-luck RTP (`k=100`) |
| --- | ---: | ---: | ---: |
| Common | 2,500 | 137.998726% | 186.435585% |
| Uncommon | 5,000 | 137.999549% | 178.254367% |
| Rare | 17,500 | 137.999955% | 173.395941% |
| Epic | 50,000 | 137.999981% | 169.389529% |
| Legendary | 125,000 | 138.000021% | 155.769807% |
| Mythical | 250,000 | 138.000000% | 194.597124% |
| Divine | 1,000,000 | 138.000000% | 172.480542% |

`CCOfficialCopyCaseConfig`, weights, click multiplier `1.93`, HUD fix, Divine rename, hidden odds, spin lock, QA tools, and Q3 were not modified.
