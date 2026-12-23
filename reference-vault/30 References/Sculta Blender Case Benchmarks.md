# Sculta vs. Blender: Case Clicker benchmarks

**Recommendation:** Try Sculta for quick shell variations and blockouts; keep Blender for final geometry, materials and close-ups, and Roblox Studio for visual acceptance. Do not switch the primary workflow.

## Preflight and provenance
- [Sculta source audit pin](https://github.com/wrong-nebula/sculta/tree/ad920b892b0e4db71b7876c4367418a1d02ffeca): Rust 1.82+, 14 lockfile entries from crates.io, direct serde, serde_json, smallvec and thiserror. No repository build scripts or Git dependencies observed; not a full audit of transitive build code.
- [Forma v0.4.6 release](https://github.com/wrong-nebula/sculta/releases/tag/v0.4.6): native release assets are Linux-only, including aarch64. Native macOS build compatibility was not tested.
- [Tested npm package](https://www.npmjs.com/package/sculta-3d/v/0.4.6): archive digest checked against the registry's SHA-512 integrity metadata, not a signature or reproducible-build proof. GPL-3.0-or-later, Node 18+, no runtime dependencies, no WASM imports. Ran on Apple Silicon with Node 26.13.0 as an isolated, unpacked WASM CLI; no global install or persistent integration. The npm gitHead differs from the release and audited main pin.
- [MCP API](https://github.com/wrong-nebula/sculta/blob/ad920b892b0e4db71b7876c4367418a1d02ffeca/docs/reference/apis.md): stdio eval, inspect, transaction and export. File-root scoping is opt-in; input/output logging is possible. Native .blend export calls Blender separately. A registered MCP server was not tested.
- GPL obligations apply to redistribution of the tool; do not bundle it with the game or assume the GPL automatically governs ordinary original models exported with it.

## Same Mac, fresh process, median of three
| Case | Sculta DSL evaluation + GLB | Blender load + GLB |
|---|---:|---:|
| Common | 0.18 s | 0.80 s |
| Legendary | 0.16 s | 0.80 s |
| Ultimate | 0.16 s | 0.76 s |

Approximate peak RSS: Sculta 126 MiB, Blender 277 MiB. Common one-color revision plus export: 0.16 s / 1.00 s. Separate Sculta 640 px cold preview commands: roughly 0.15–0.17 s. These are cold batch commands, not equivalent modeling workloads, warmed visual editing, artist time or production throughput. Sculta DSL sizes in bytes were 5,750 / 6,707 / 5,279; actual tokens, model effort and token savings were not independently measurable. The [publisher benchmark](https://github.com/wrong-nebula/sculta/blob/main/docs/EXTENDED_BENCHMARK_REPORT.md) does not establish savings on this project.

## Quality and interchange
Sculta produced recognizable colorful cases with the tested silhouettes; Blender showed sharper seams and more convincing layered hardware. Colored GLBs imported into Blender with 7 / 8 / 9 materials. The Sculta Ultimate appeared in [Studio's 3D Importer](https://create.roblox.com/docs/studio/importer) with geometry but gray materials in the preview. The import was canceled; no upload, committed import, side-by-side Studio material control or gameplay verification. The new 21-case Studio board uses separate native preview geometry. The three Ultimate Sculta meshes rendered in Blender are a separate comparison, not Studio captures.

Proceed only with the user's chosen direction. Do a held-out fresh Studio import/material test before treating Sculta as part of production.
