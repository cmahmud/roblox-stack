# HUD and case selection · visual approval pending

13 December 2026 · Proposal only · R1 `3f02f7d745f8` · [World and interface](../10%20Decisions/DEC-002.md) · [Case selection](../10%20Decisions/DEC-003.md)

Open [Case Study ABC](../../UI%20Prototypes/Case%20Study%20ABC.rbxl) locally in Studio and press Play. The preview starts on B. Choose A, B or C at upper right or press 1, 2 or 3. Cases toggles the list. B and C also have a close button. Choose a row to compare its highlight across styles. Selection lasts only for this play session.

**Recommendation for review — B.** The second owner screenshot sets the proportions and color order. The low translucent strip, small stacked balances and short colored rules keep the center clear when closed. The first screenshot informs the vertical list and colored cases. Trade occupies the blue slot and Tix replaces gems. Other tabs are visual placeholders. No earning, spending, opening, trading or persistence occurs.

![B with closed menu](UI%20Captures/B-HUD.jpg)

## Compare the same seven tiers

| Concept | Visual treatment | Landscape | Portrait |
|---|---|---|---|
| A | Classic warm charcoal bar, paper list, serif text and prices in parentheses | [Phone](UI%20Captures/A-phone.jpg) | [Phone](UI%20Captures/A-portrait.jpg) |
| B | Muted slate, colored capitals, aligned prices and highlighted selection | [Phone](UI%20Captures/B-phone.jpg) | [Phone](UI%20Captures/B-portrait.jpg) |
| C | Shorter bar, mixed case, thin color rules, simplified icons and light list | [Phone](UI%20Captures/C-phone.jpg) | [Phone](UI%20Captures/C-portrait.jpg) |

### A · desktop

![A desktop](UI%20Captures/A-desktop.jpg)

### B · desktop

![B desktop](UI%20Captures/B-desktop.jpg)

### C · desktop

![C desktop](UI%20Captures/C-desktop.jpg)

## Data and boundaries

The sample wallet shows 36 Tix and 10,000 Case-Bux with [10 per click](../10%20Decisions/DEC-005.md). [Economy simulation v2](../30%20References/ECONOMY_SIMULATION_V2.md) supplies placeholder Case-Bux prices.

| Common | Uncommon | Rare | Epic | Legendary | Mythical | Ultimate |
|---|---|---|---|---|---|---|
| 250 | 1,750 | 12,000 | 85,000 | 600,000 | 4,500,000 | 32,000,000 |

[Preview](../../UI%20Prototypes/Preview.client.luau) and [original frame art](../../UI%20Prototypes/CaseArt.luau) live under StarterGui → CaseStudy. The default template world remains untouched. No files from the [inventory](../../ASSET_INVENTORY.md) were imported. The screenshots informed layout only. [LihFolk](../30%20References/REF-001.md) at `43ba05dbad93e9ff4e4b06633d10260ca59f0602`, `05 UI and UX/HUD Design.md` lines 8–13 informed overlap checks. [Virality](../30%20References/REF-004.md) at `16a211a45b0d7e578614333dcab3f520a182f5b4` concerns presentation research. Its packs and executable integrations stayed inactive.

## Studio checks

Native MCP verified the blank local target before edits. Desktop captures use a 1223 × 599 usable area. In a second 1223 × 366 desktop test, all seven row selections, close and reopen returned the expected state. The iPhone 17 Pro simulation used 750 × 323 landscape and 401 × 720 portrait safe areas. All three styles fit with no reported text overflow. Phone balances move up, portrait uses two navigation rows and short screens can scroll. The preview hides the player list and touch movement controls to avoid overlap. Retest with movement controls before considering any gameplay integration.

Phone checks used simulated input, not physical hardware. MCP instance targeting landed one row high in portrait. Viewport clicks confirmed Ultimate, switching A/C and toggling Cases. Independent Hydrogen review passed without findings. Studio returned to Edit with device simulation off. Local place SHA-256 `68fb6c0f70e2f89530df20988b75b26bf8e54a68c972b583aca8982b084cf239`.

**Owner review pending.** Choose a direction or request revisions to the HUD and case list. No other interface or R1 change is approved by this note.
