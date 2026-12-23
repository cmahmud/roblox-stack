# Build contract

Goal: a Roblox development stack for one person with exactly two subscriptions: Claude Pro (Claude Code) and the free student Google AI Pro (Antigravity CLI `agy`). No API keys, no pay-as-you-go, no paid extras required. The main way it is used is inside T3 Code; the terminal also works. macOS (arm64/x64) and Windows 10/11.

Plan facts: the student plan is treated as a trial in Antigravity. Models: Gemini Helium and Gemini Hydrogen only (some trial accounts report only Hydrogen). Quota is lower than paid Pro and has a weekly limit. Never use Neon, Carbon, Orchestrator or Claude models through Antigravity.

## Files

### `install.py` (Python 3.11+, standard library only)
Flags: `--dry-run`, `--extras`, `--home PATH` (testing), `--uninstall`, `--skip-packs`.
1. Read `packs.json`: list of `{name, repo, commit, license, kind: "pack"|"skill", copy: [{from, to}], extra: bool, notes}`. Fetch with git at the exact commit into a temp directory (init, `fetch --depth 1 origin <sha>`, checkout FETCH_HEAD, sparse checkout where practical, `core.symlinks=false`, `core.longpaths=true`). Verify HEAD equals the pin. Copy only the listed paths plus the upstream LICENSE/NOTICE. Never run upstream code. Reject paths that escape source or destination and never copy symlinks that leave the source.
2. Skills go to `~/.agents/skills/<name>`; packs to `~/.agents/skill-packs/<name>`. Repo-owned skills come from `skills/`. `packs.json` entries marked `extra` install only with `--extras`.
3. Expose every installed skill to Claude Code (`~/.claude/skills/<name>`) and Antigravity (`~/.gemini/config/skills/<name>`): symlink, falling back to a copy on Windows when symlinks are not permitted.
4. Install rules: `rules/CLAUDE.md` to `~/.claude/CLAUDE.md`, `rules/AGENTS.md` to `~/.gemini/AGENTS.md` (T3 Code links or copies that file into its own Antigravity profile; it does not pick up `~/.gemini/config/AGENTS.md`), inside `<!-- roblox-stack:begin -->` / `<!-- roblox-stack:end -->` markers. Preserve all other text in an existing file; replace only our block on rerun.
5. Merge into `~/.claude/settings.json` only when the key is absent: `"model": "opusplan"`. Preserve everything else. If the JSON is invalid, stop before changing anything and say so.
6. Copy `tools/gem.py` and `tools/new_project.py` to `~/.agents/bin/`. In installed rules and skills replace the literal token `{{STACK_REPO}}` with the absolute repo path (forward slashes).
7. Back up any pre-existing file or folder it would replace to `~/.agents/backups/<UTC timestamp>/` first. Never overwrite a pre-existing skill it did not install: keep it, report it. Record what it installed in `~/.agents/roblox-stack.json`. `--uninstall` removes only recorded items and our marker blocks.
8. Rerun is idempotent. Finish with a doctor report: found/missing for git, python, claude, agy, rokit, Roblox Studio, Obsidian, with an install hint for each missing item. A missing tool is a warning, not a failure. One pack failing to download must not stop the others; exit 1 at the end and name it.

### `tools/gem.py` (standard library only)
Runs one bounded Gemini worker through the official `agy` CLI.
`python gem.py [--dir PATH] [--model auto|helium|hydrogen] [--effort low|medium] [--read-only] [--timeout MIN] (--brief FILE | -)`; also `gem.py status`.
- Reads the brief from a file or stdin. Brief text must not go through a shell. Check how `agy` accepts prompts (`agy --help`, `agy help`, 1.6.x) and handle the Windows command length limit, for example by passing a short prompt that points to a brief file inside the workspace and deleting that file afterwards.
- `auto`: list models with `agy models`; prefer `gemini-helium-<effort>`, else `gemini-4-hydrogen-<effort>`. Default effort `medium`. Refuse every other model.
- If Helium fails with a model-availability or plan error (not a task failure), retry once with Hydrogen, but only if the workspace git state did not change. On quota exhaustion: do not retry, exit 75, and print that Claude should do the task or wait, with the reset time from `agy usage` when available.
- `--read-only` uses `--mode plan`; otherwise `--mode accept-edits`. Never use `--dangerously-skip-permissions`. 
- Prefix every brief with: do not delegate; stay inside the named files; do not publish, upload or use Open Cloud; report commands run and their real output.
- Prints the worker's final answer, then `git status --short` before/after difference if the directory is a git repo. One worker at a time through a lock file in the temp directory that recovers from a stale lock.
- `status` prints `agy models` (filtered to the two families) and `agy usage`.

### `tools/new_project.py`
Cross-platform port of `skills/roblox-gamedev/scripts/new-roblox-project.sh` (delete the .sh): `new_project.py <dir> [name]`. Same behaviour. Template in `skills/roblox-gamedev/templates/rojo-project`. Skips the initial commit with a clear message if git has no user identity.

### Template `scripts/check.py`
Port of `scripts/check.sh` (delete the .sh), cross-platform. Same steps and failure behaviour. For tests use `rbx-headless` when on PATH, else `lune run` the same two tests (adapt the tests so both runners work, keep the negative control and its sentinel). Lint pack is optional. Update the template README/AGENTS commands. Pins in `rokit.toml` stay unchanged.

### `tests/test_stack.py`
unittest, offline, run with `python3 -m unittest discover -s tests`. Use temporary homes, a local git repo as a fake upstream, and a fake `agy` executable. Cover: fresh install, idempotent rerun, existing CLAUDE.md text and settings preserved, invalid settings.json changes nothing, foreign skill kept, uninstall, copy-path escape rejected, gem model choice, Helium to Hydrogen fallback, no fallback after file changes, quota exit 75, forbidden model refused.

## Acceptance
- `python3 -m unittest discover -s tests` passes.
- `python3 install.py --home <tmp>` works against the real network with the real `packs.json`, and a second run reports no changes.
- `python3 tools/new_project.py <tmp>/demo` creates a project whose `scripts/check.py` passes with real tools on this Mac, both with and without `rbx-headless` on PATH.
- No machine-specific paths, names, emails or secrets.
