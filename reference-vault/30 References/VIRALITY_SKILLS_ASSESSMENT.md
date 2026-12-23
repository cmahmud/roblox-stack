# Virality Skills Assessment

**External reference evaluation · Research only · 13 December 2026**

- **Repository:** [Intelfy-Co/virality-skills](https://github.com/Intelfy-Co/virality-skills)
- **Pinned commit:** `16a211a45b0d7e578614333dcab3f520a182f5b4` (version `0.7.1`, tree `f147feb19cb5aeb6aa241edca8259669ad09f8da`)
- **Local pin:** [Virality Skills README](../../Reference%20Library/Virality%20Skills/README.md) · [pin.json](../../Reference%20Library/Virality%20Skills/pin.json)
- **License:** MIT License (code and documentation); third-party game thumbnails remain property of their respective creators.

## 1. Summary recommendation

Pin `virality-skills` as a **static, compressed, inactive external reference library** alongside [LihFolk Vault V2](REF-001.md). Do **not** install its `.claude-plugin` manifests, `SKILL.md` prompts, update checkers, or scripts into active T3Code or Obsidian workflows.

- **Useful later (marketing/UI research):** `skills/roblox-thumbnails/reference/what-works.md` (empirical study of 7,882 top Roblox games / 15,673 images) and `API.md` (schema for Intelfy's public read-only thumbnail/genre API).
- **Keep inactive:** `check_update.py` (networked version checks), `generate_images.py` (requires paid `GEMINI_API_KEY`), `remix.py` / `render.js` (Figma Plugin API workflow), and `SKILL.md` instruction prompts.

## 2. Repository contents (29 verified files)

| Component | Files | Purpose | Status in project |
|---|---:|---|---|
| Plugin manifests | 2 | `.claude-plugin/plugin.json`, `marketplace.json` | Inactive |
| Root docs & config | 4 | `.gitignore`, `LICENSE`, `README.md`, `API.md` | Static reference only |
| `roblox-thumbnails` skill | 5 | `SKILL.md`, `reference/what-works.md`, 3 Python scripts | Static reference only; scripts inactive |
| `roblox-ui-packs` skill | 11 | `SKILL.md`, `VERSION`, `agents/openai.yaml`, `public-packs.zip` (4.75 MB), 7 scripts | Static reference only; scripts inactive |
| Tests & bundling tool | 7 | 6 `unittest` files in `tests/`, `tools/bundle_ui.py` | Inactive |

All 29 regular files in the pinned tarball (`3,867,138` bytes, SHA-256 `b3e5fbd203cd5b16d0d4d15a77db7f1457e0df4caf3eefdcfd2de9195cf37438`) were verified against GitHub blob IDs.

## 3. Licensing, dependencies, and compatibility

- **Licensing:**
  - Repository software and documentation are **MIT-licensed** (`Copyright (c) 2026 Intelfy`).
  - Thumbnails indexed by `intelfy.co/api/public/roblox/thumbnails` point to Roblox CDN URLs belonging to their respective game creators (`README.md` explicitly states: *"Use them to learn what works in a genre, not as material for your own"*).
  - UI pack artwork in `public-packs.zip` is created by Intelfy as independent designs inspired by listed games, not endorsed by those creators.
- **Dependencies:**
  - Core scripts use Python 3.9+ standard library.
  - Optional `pillow` for contact sheets / 1920x1080 exports.
  - Optional `GEMINI_API_KEY` (paid per image via Google AI Studio) for `generate_images.py`.
  - Optional Figma MCP / Figma Plugin API for `roblox-ui-packs` layer editing.
- **T3Code & R1 compatibility:**
  - **Conflict if activated:** `SKILL.md` files embed autonomous workflow instructions, network update checks (`check_update.py`), and telemetry-bearing search context (`INTELFY_UI_SEARCH_CONTEXT` in `styles.py`). Activating them would bypass T3Code's routing, approval, and no-paid-API rules.
  - **Safe when pinned inactive:** Keeping the archive compressed outside Obsidian (`Reference Library/Virality Skills/`) introduces zero runtime dependencies, zero token overhead, and zero conflict with R1 (`3f02f7d745f8`).

## 4. Relevance to Case Clicker research

- **Current phase (Economy & Catalogue):** Not directly required for Case Clicker's case/RAP economy modeling.
- **Future pre-launch / UI & presentation phase:** `what-works.md` provides quantitative benchmarks (e.g., 3D renders vs. raw screenshots, subject count, avoiding genre text on icons) that can inform future icon/thumbnail proposals once gameplay development is authorized.
