Set up the Roblox stack from https://github.com/cmahmud/roblox-stack. My friend Mahmud made it for me. I'm new to this, so explain things simply and do as much as you can yourself.

I have exactly two AI subscriptions: Claude Pro, and the free student year of Google AI Pro (used through Antigravity). Never turn on extra usage, credits, API billing or any paid service. I don't have a GitHub account and don't need one.

1. Check my operating system. If the repo isn't downloaded yet, install Git if needed, then run `git clone -c core.longpaths=true https://github.com/cmahmud/roblox-stack.git C:\roblox-stack` (`~/roblox-stack` on Mac). If that folder already exists and isn't this repo, stop and ask me.
2. Read `README.md` and `install.py` in it before running anything.
3. Check what I already have: Git, Python 3.11 or newer, Claude Code, the Antigravity CLI (`agy`), Rokit, Roblox Studio and Obsidian. Install what is missing from the official sources in the README. Ask me before anything that needs my password or a click.
4. Run `python install.py --dry-run` (`python3` on Mac), tell me in a few lines what it will change, then run it for real. It keeps and backs up my existing settings. If one pack fails to download, run it again once and then tell me which one failed.
5. Check that Claude and Antigravity are both connected in T3 Code. Antigravity has its own sign-in here, separate from the terminal: Settings > Providers > Antigravity > turn it on > Sign in, using the Google account with the student plan. The sign-in method must be Google account, not an API key. If something needs me, tell me exactly where to click and wait. Never ask me to paste a password, cookie or key into this chat.
6. Check which Antigravity models T3 Code offers me (use `orchestrator_capabilities` if you have it, otherwise have me look in the model picker) and tell me whether I have Gemini Helium, Hydrogen or both. The other models being locked is normal for the student plan.
7. Walk me through connecting Roblox Studio: Assistant > ... > Manage MCP Servers > turn on "Enable Studio as MCP server", then turn on Claude Code and Antigravity under Quick connect. Wait for me to say it's done.
8. Create a test project in a new folder outside `roblox-stack` with `tools/new_project.py`, run `rokit install` inside it, then run its `scripts/check.py`. Show me the real result.
9. Tell me to open the `vault` folder in Obsidian as my own notes. `reference-vault` holds Mahmud's own notes for looking things up: never edit it.

Finish with a short list: what works, what failed, and what I still need to do. Then tell me to restart T3 Code and start a new thread so the new rules load, using Claude Sonnet 5.6 at medium effort, and give me one good first message for planning a small Roblox game.
