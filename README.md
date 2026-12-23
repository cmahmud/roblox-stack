# Roblox stack

An AI setup for making Roblox games with two subscriptions and nothing else:

- **Claude Pro** plans, handles the risky code and checks the work.
- **Google AI Pro (free student year)** does the bulk of the building through Antigravity.

Works on Windows and Mac.

## What you get from the student plan

Google treats the free student year as a trial inside Antigravity. You get **Gemini Helium and Gemini Hydrogen**, with a smaller weekly limit than paid Pro. Neon, Carbon and the Claude models in Antigravity stay locked. Some student accounts only show Hydrogen. The stack uses Helium when you have it and Hydrogen when you don't. (Checked 22 December 2026: [models](https://antigravity.google/docs/models/), [plans](https://antigravity.google/docs/plans/).)

The student year renews as a paid plan, so set a reminder to cancel if you don't want that.

## Setup

**Using T3 Code?** Skip this section: paste the prompt from `SETUP_PROMPT.md` into a new thread and it does most of this for you. T3 Code has its own Antigravity sign-in under Settings > Providers.

**1. Install these first**

| | Windows | Mac |
|---|---|---|
| [Roblox Studio](https://create.roblox.com/) | installer | installer |
| [Git](https://git-scm.com/downloads) | installer | `xcode-select --install` |
| [Python 3.11+](https://www.python.org/downloads/) | installer, tick "Add to PATH" | installer |
| [Claude Code](https://code.claude.com/docs/en/setup) | see link | see link |
| Antigravity CLI (PowerShell on Windows) | `irm https://antigravity.google/cli/install.ps1 \| iex` | `curl -fsSL https://antigravity.google/cli/install.sh \| bash` |
| [Rokit](https://github.com/rojo-rbx/rokit#installation) | see link | see link |
| [Obsidian](https://obsidian.md/) | installer | installer |
| [Blender 5.2](https://www.blender.org/download/) (for custom 3D models) | installer | installer |

**2. Sign in.** Run `claude` and sign in with your Claude Pro account. Run `agy login` with the Google account that has the student plan. In both, leave extra paid usage and credits **off**.

**3. Download and install.** You don't need a GitHub account. Keep it somewhere short and don't move it afterwards; if you do, run the installer again.

```
git clone -c core.longpaths=true https://github.com/cmahmud/roblox-stack.git C:\roblox-stack
cd C:\roblox-stack
python install.py
```

On Mac use `python3` wherever this page says `python`. To preview without changing anything, add `--dry-run`. Existing Claude settings and rules are kept and backed up. For extra UI design skills, add `--extras`.

**4. Connect Studio.** In Roblox Studio open Assistant, click **... > Manage MCP Servers** and turn on **Enable Studio as MCP server**. Under **Quick connect** turn on **Claude Code** and **Antigravity**, then restart both. A green dot in Studio means it worked. ([Roblox's guide](https://create.roblox.com/docs/studio/mcp))

**5. Open your notes.** In Obsidian choose *Open folder as vault* and pick `vault`. Open `reference-vault` as a second vault when you want to look around.

**6. Make a project.**

```
python tools/new_project.py C:\games\my-first-game
cd C:\games\my-first-game
rokit install
python scripts/check.py
claude
```

## Using it

In T3 Code, open your game folder as a project and start a thread with **Claude Sonnet 5.6, medium**. Pick Opus 5.6 only for planning something big or a bug Sonnet can't solve. In a terminal, run `claude` in the folder.

Then talk normally. Good first messages:

- *"Use the gamedev skill and grill me on this idea: ..."*
- *"Plan a coin shop with saved data. Have Gemini build the UI, you do the saving."*
- *"Playtest this in Studio and fix what's broken."*

Claude decides what to do itself and what to give Gemini. You can also run `agy` in your project and work with Gemini directly, which uses none of your Claude allowance.

### Making both plans last
- Use Sonnet for most things. In the terminal the default is `opusplan`: Opus while planning, Sonnet while building.
- Start a new thread (or type `/clear`) when you switch tasks. Long chats use up your limit faster.
- Check limits with `/usage` in Claude and `python tools/gem.py status` for Gemini.
- Claude out? Keep building in `agy`. Gemini out? Use Claude for small jobs.
- Ask for one thing at a time, and commit when it works.

### Safety
- Never paste a `.ROBLOSECURITY` cookie or an API key into a chat. Anyone with that cookie has your account.
- Publish and upload things yourself. Bulk uploads by an AI have got accounts banned.
- Free models can hide scripts. Have Claude read them first.
- Save a copy of your place before letting an agent edit it in Studio.

## What's in here

| Folder | What it is |
|---|---|
| `vault` | Your notes, with templates |
| `reference-vault` | Mahmud's real Roblox notes: design decisions, reviews, economy tests, Luau code and screenshots. Read-only examples |
| `skills` | Roblox skills written for this setup |
| `packs.json` | Other people's skills, downloaded from their authors at fixed versions, including LihFolk Vault V2 |
| `rules` | What Claude and Gemini are told to do |
| `tools` | Gemini worker and project creator |

Links in `reference-vault` to place files, videos and 3D models won't open. Those 22 GB don't fit on GitHub.

## Updating and removing
For a newer version, run `git pull` in this folder, then `python install.py`. To remove everything it installed: `python install.py --uninstall`.

## Credits
Skill packs belong to their authors; see `packs.json` for sources and licenses. LihFolk Vault V2 is [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). `reference-vault` is there to learn from: please don't re-release its games, code or art as your own.
