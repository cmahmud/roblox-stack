# Rebirth R1 detached regression

Run on the project Mac with its pinned, audited rbx-headless 0.6.1:

    python3 -I -B run.py --model "../model/RebirthModel.luau"
    python3 -I -B run.py --candidate "/absolute/path/to/Rebirth R1.rbxlx" \
      --baseline "/absolute/path/to/Upgrades U3.rbxlx" --compile

The first command independently checks the pure model against a seeded Python arbitrary-precision oracle. The second binds evidence to the final place, confirms the byte-for-byte U3 XML baseline outside the designated UI client, compiles a disposable copy, and executes only extracted, reviewed computation/state slices with synthetic inputs.

Two strict, bounded runs per positive fixture use seeds 117 and 118, plus known-failing negative controls. Wealth vectors cover split ownership and the 1B boundary, exact changes beyond 2^53, fractional Tix carry, display as lossless decimal text, near-precision pitfalls, whole-price spending, and invalid amounts. Oracle generation uses Python integers; no Luau expectation is sourced from another model implementation.

Detached check limitations: no Roblox client rendering, touch event delivery, audio, production economy, or persistence. Studio release verification remains distinct.

Final candidate place SHA-256 and source SHA-256 are in rebirth-regression.json. Tests cover the actual session mock commit, inventory reset, permanent-vs-standard upgrade split, exact HUD projection setter, layout geometry, and stale or duplicated view actions. Pure exact arithmetic supports decimal magnitudes above safe-double bounds; the U3-derived integrated wallet intentionally cannot commit a quote whose whole-Tix balance would not fit a safe Luau number. The test proves rejection is inert.

Readback: baseline Shop mock model source is unchanged. Tests also drive real Shop pass previews, but only official Studio verifies navigation continuity, visible exact-value tooltip, animation/render quality, and audio. No shop integration or production persistence was exercised by this test.
