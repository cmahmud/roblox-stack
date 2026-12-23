# Settings S1 v3 · independent detached regression

    python3 -I -B run.py '/absolute/path/to/Ticket Deck v4 - Settings S1.rbxlx' --compile --pure --view --wiring
    python3 -I -B run.py '/absolute/path/to/Settings S1 - QA.rbxlx' --compile --pure --view --wiring --name settings-s1-detached-regression

Runner verifies the trusted Cases Quantity R1 and its distinct-inode pre-Settings backup before reading the staged asset. It checks that only one LocalScript changed, compiles a disposable copy, then runs selected actual source slices in pinned rbx-headless 0.6.1 (--strict --empty, seeds 117/118, two workers). Simulation services use a minimal purpose-built host. Neither place is started in headless. Final stock and QA copies differ only by a 148-byte Studio fixture marker.

S1 v3 passes 45 script compilations and 52,019 assertions per seed per place: 45,947 policy/math (11,520 Auto-Sell combinations), 3,743 simulated direct view and interaction checks, 499 actual adapter/effects checks and 1,830 exact Cases hooks/transactions. Four intentional negative controls demonstrate the test catches rarity, locked-item, Skip entitlement and master-gain regressions.

Coverage includes one roll per stack; Auto-Sell only classifies and never pays/retires; manual sale payout/confirmation/opt-out; actual Shop Skip preview/confirmation before the entitlement bridge; isolated bias-free gfx/reset flags, master × channel gain, real local preview calls in fake Sound host, retained playable state; visible Restore Defaults + Cancel and stale modal after resize; synthetic phone/tablet/desktop panels, slider scroll/drag arbitration, focused RAP field retained during reflow; edge input safety. Cases manual award, Shop model and Rebirth commit slices match the baseline byte-for-byte.

Native GUI rendering, platform keyboard/player controls, audio audibility, OS performance, actual network trading or radio activity, and Roblox release behavior are outside this harness. No persistence or uploads. Each case exercised in place here is a local mock, and visual synthesis is not a recording.

V2 to the final v3 only changes view string literals, independently proved in settings-stock-v-detached.json. The complete regression was rerun on both exact v3 place files.
