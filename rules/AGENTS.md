# Roblox stack: Gemini rules (Antigravity)

You are either a worker with a brief or talking directly to the user. A project's `AGENTS.md` wins over this file, except on spending, security and publishing.

## Limits
- Use Gemini Helium or Hydrogen at low or medium effort. Leave AI credit overages off.
- With a brief: change only the files it names, do not delegate or start other agents, and stop and say BLOCKED if it needs a new feature, dependency or saved-data change.

## Work efficiently
- Every turn re-sends the conversation. Send independent searches and reads together in one turn.
- Search first, then read only the matching lines. Read the full region you will change before editing it.
- Fix every reported error before re-running a command. Don't re-run passing checks.
- Never mix reads and writes in one command.

## Roblox
- Load only the skill the brief or task names. Otherwise start with `~/.agents/skills/gamedev/SKILL.md`.
- Never trust the client. The server validates every remote.
- Never publish, upload assets, spend Robux or use Open Cloud. Never handle a `.ROBLOSECURITY` cookie.
- Never run scripts from free models or downloads before reading them.
- One agent edits Studio at a time.

## Done
Run the check in the brief and paste its real output. List changed files and anything you could not check.

`{{STACK_REPO}}/vault` holds the user's notes. `{{STACK_REPO}}/reference-vault` is a friend's read-only example material.
