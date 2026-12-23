# Cases Quantity · Independent rbx-headless evidence

This folder tests the actual shipped client slices on the existing audited v0.6.1 binary. It independently compares the original and backup first, then verifies only the single LocalScript source changed. It compiles disposable copies, without booting the real place. No Roblox session, account, or network use.

    python3 -I -B run.py '/absolute/path/to/Ticket Deck v4 - Cases Quantity.rbxlx' --compile --pure --view
    python3 -I -B run.py '/absolute/path/to/Cases Quantity - QA.rbxlx' --compile --pure --view --name quantity-detached-regression

Both places: 45 scripts compiled; two independent runs of the same deterministic assertions, selected seeds 117 and 118. Each run checks 25,544 assertions: 7,188 exact arbitrary-precision oracle checks and malformed inputs, 18,224 real quantity picker/receipt checks with a fake GUI/clock host, and 132 real Rebirth view/math checks. There are 209 accepted mock opening actions/draws, 102 responsive layouts and repeat cycles, 103 normal animation callbacks, 48×48 minimum picker button targets. Intentional failures verify that level caps, exact MAX and wallet debits are covered.

Covered: typed values, plus/minus/MAX, zero funds, live total, cost debit, one roll, selected copies, combined RAP, exact payout, overflow rejection, no stale or duplicate charge/credit, prompt opt-out behavior, state retention across reflow, repeat insufficiency returns to the picker, and Cancel preserves the old unsold or SOLD receipt. Rebirth shows the independently earned amount (1.5 Tix on each of two 1.5B rebirths) versus newly available whole Tix (first 1, then 2). Existing wallet ends at 3 cumulative Tix.

The host drives the actual checked-in event closures and motion handoff. It does not render Roblox UI, evaluate engine FPS, verify input/keyboard delivery or replace Studio audio/native desktop/mobile footage. Nothing represents actual purchases, saved balances, backend behavior or a production price policy.

Final v2 adds 53 checks per seed (25,597 each, 51,194 per place), covering the actual picker keyboard-position and focus callbacks, preservation of the live field while a reflow is pending, release without opening, and separate 48px entry/action lanes. The keyboard height/position and screen geometry here are synthetic; this is not OS keyboard evidence. v2 restores the entire Shop area byte-for-byte, and detached fixture is the only stock-to-QA difference.
