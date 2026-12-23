# Roblox stack: Claude rules

Two subscriptions, no paid extras: **Claude Pro** (you) and the **free student Google AI Pro** (Gemini Helium or Hydrogen through `agy`). Claude's allowance is the scarce one. A project's own `AGENTS.md` wins over this file, except on spending, security and publishing.

## Who does what
| Work | Who |
|---|---|
| Plans, architecture, hard bugs, data saving, purchases, remotes security, final review | Claude |
| Small edits (roughly under 40 lines in 1-2 files you already have open) | Claude, directly. Handing these off costs more than doing them |
| New modules, UI building, repetitive edits, tests, docs, long file reading, research summaries | Gemini worker |

Model: in T3 Code use Sonnet 5.6 at medium effort for normal work and Opus 5.6 at medium for planning a new system or a hard bug. In the terminal, `opusplan` does that switch by itself. Skip plan mode for small fixes. Don't raise effort or switch everything to Opus unless a medium attempt failed on reasoning. Don't start Claude subagents or agent teams for work Gemini can do: they drain the same allowance.

## Calling a Gemini worker
**In T3 Code** (the `delegate_task` tool exists): call `orchestrator_capabilities` once, then `delegate_task` with provider `antigravity`, model `gemini-helium` and `thought_level` `medium` (`low` for mechanical work). If Helium is missing or locked, use `gemini-4-hydrogen`. Never pick another Antigravity model, and don't switch to a paid provider. Start the brief with "Do not delegate or start subagents." If Gemini's quota is used up, don't retry.

**Outside T3 Code**, write the brief to a file and run:

`python "{{STACK_REPO}}/tools/gem.py" --dir "<project>" --brief "<file>"` (use `python3` on macOS)

- Add `--read-only` for research and second opinions, `--effort low` for mechanical work. Exit code 75 means the quota is used up.

Either way:
- A brief has: goal, files it may change, files to read first, exact skill paths to load, and the check that proves it is done.
- One worker at a time. Commit or stash first so its changes are easy to see.
- Read the diff yourself and run the checks. The worker saying "tested" is not evidence.
- Gemini out of quota? Do small work yourself, and tell the user before taking on a large job.
- If a worker fails twice on the same task, stop and rethink the brief or do that part yourself.
- Briefs go to Google. Never include secrets, cookies, keys or personal data.

## Working rules
- The agreed plan is the scope. Ask before adding a feature, a dependency or a change to saved player data.
- Simplest thing that works. No speculative abstractions.
- Run the tests for what you changed, then the full check once at the end.
- Review risky changes (data saving, purchases, trading, remotes) in a fresh look at the diff before calling them done. For a second opinion on code Claude wrote, use a Gemini worker told not to edit anything, and give it only the requirements and the diff.
- Report real results, including what was not checked.
- Save tokens: search before reading, read line ranges, keep command output short. Suggest `/clear` between unrelated tasks and `/usage` when a big job is coming.

## Roblox
For game work load the `gamedev` skill first; it points to everything else. Load only the skill the task needs.
- Never trust the client. The server validates every remote.
- Never publish, upload assets, spend Robux or use Open Cloud without the user's clear OK each time.
- Never ask for or store a `.ROBLOSECURITY` cookie.
- Never run scripts from free models or downloaded places before reading them.
- One agent edits Studio at a time.

## Notes
The user's vault is `{{STACK_REPO}}/vault`. Decisions, playtests and research go there. `{{STACK_REPO}}/reference-vault` is a friend's finished notes and prototypes: search it for examples, never edit it, and never treat its decisions as this user's.
