# Gauntlet Loop Skill

An agent skill that stops your AI from shipping its first draft.

[![License: MIT](https://img.shields.io/badge/License-MIT-black.svg)](LICENSE)
[![Format: SKILL.md](https://img.shields.io/badge/Format-SKILL.md-black.svg)](#install)

Install it once, then work normally. When you ask for something ambitious, the agent sets a real quality bar, splits the work, builds each piece, has a separate critic judge it blind against the bar, and keeps looping until it wins or you stop it. You never write a special prompt or paste anything.

Works with Claude Code, Claude apps, Cursor, VS Code and GitHub Copilot, Codex, and any agent that reads the `SKILL.md` standard and can inspect its own output.

---

## Credits

The method is **Matt Shumer's**, not mine.

- Article: [How to Run a Gauntlet Loop](https://somethingbig.ai/gauntlet-loop)
- The run that proved it: [Claude of Duty](https://github.com/mshumer/Claude-of-Duty), a Call of Duty-class FPS in Three.js from a single prompt
- Matt on X: [@mattshumer_](https://x.com/mattshumer_)

This repository packages his method as a reusable, installable skill so more people can benefit from it, and so the community can improve the packaging together. Read the original article first. It is better than this README.

Packaging by [Emerson Nunes](https://github.com/emernuness). Not affiliated with, or endorsed by, Matt Shumer or Something Big.

---

## Why this exists

Agents stop early. Not because they run out of capability, but because the thing grading the work is the thing that produced it, and it always finds its own work reasonable.

The result is the "good for AI" ceiling: output that impresses relative to expectations for a machine and disappoints relative to the best work in its category. Most developers never see past that ceiling, not because their model is weak, but because nothing in the loop ever tells the model it lost.

This skill removes both the conflict of interest and the natural stopping point. The goal is simple: better results from the same model, on the work you were already doing.

## How it works

Six moves, applied automatically:

1. **Goal, not implementation.** No prescribed architecture or task list. Modern models are good at deciding how to approach a large goal, and prescribing the route replaces their judgment with yours.
2. **A bar the agent cannot argue with.** Not "make it amazing". A real external artifact it can open and lose against: competitor screenshots, live URLs, a test suite, a latency target, reference paragraphs, a benchmark report.
3. **Work split into the smallest judgeable pieces.** "Make the site better" is untreatable. "Make this pricing section beat that pricing section" is a problem you can attack until you win.
4. **The builder never grades itself.** Each piece gets a separate critic with clean context, judging the real artifact in a blind A/B against the bar. No transcript, no explanation, no labels.
5. **No final round.** Any agreed round count becomes a ceiling. It stops when you like it, when gains stop mattering, or when the budget runs out.
6. **A live progress file** the agent updates as it works, so you can check from a phone instead of breaking the run every twenty minutes.

Plus a smoothing pass between waves, so independently-improved parts still feel like one thing.

## Cost control

*An addition of this packaging, not part of Matt's original method.*

A loop that fans out multiplies calls. Eight pieces, four rounds, one builder and one critic each, is sixty-four agent calls before the smoothing pass. If every one of them inherits the session's frontier model at maximum reasoning, most of the bill is spent on calls where nothing was being decided. Renaming a variable does not need the model that designed the architecture.

So the skill routes every spawn itself, before it makes it:

- **Four tiers.** T0 is a command with no model at all, which is the cheapest worker available and the right one for anything a test or a measurement can answer. T1 is a small fast model for mechanical edits, retrieval and bookkeeping. T2 is a mid model for ordinary building. T3 is the frontier at high effort for the lead, for novel or visual work, and for judgment.
- **Three questions per spawn.** Is success checkable by a command? Is the target state already fully specified? Or does closing the gap require deciding what good looks like? The answer picks the tier.
- **Two dials, not one.** Reasoning effort is usually the bigger multiplier, and the one left at maximum by accident. Losing on a reasoning-shaped gap raises effort; losing on a taste-shaped gap raises the model. Effort does not buy taste.
- **Escalation on evidence.** Builders start a tier below instinct and move up only after repeated losses on the same gap, never on a hunch, and drop back down once a piece is only being polished.
- **A budget with a reserve.** Roughly a quarter is held for critics and never spent on more building rounds.

Two rules override every saving. **Judgment is never routed to the cheapest tier**, because a critic that approves early turns the run back into a first draft, which is the one thing this method exists to prevent. And **a piece that is about taste or novelty starts high**, because a cheap builder losing four rounds costs more than an expensive one winning in the first, and burns four critic calls doing it.

Model names are never hardcoded. The skill enumerates what your harness actually exposes at run start, maps it into the four tiers by positioning, price and whether the model has a reasoning dial, and records the table in the progress file. It works the same whether you are on Anthropic, OpenAI, Gemini, Grok, DeepSeek, open-weight models, a router such as OpenRouter, or a mix. Where the harness has no per-agent model selection, it routes with the effort dial and separate sessions instead.

Details, per-role table and per-harness wiring: [`references/model-routing.md`](gauntlet-loop/references/model-routing.md).

## Install

The skill is a plain folder with a `SKILL.md` inside, which is the open format most coding agents now read. Installing it means putting that folder where your agent looks for skills.

### Quick install (any tool with a skills folder)

```bash
git clone https://github.com/emernuness/gauntlet-loop-skill.git
cd gauntlet-loop-skill
./install.sh
```

The installer detects which agents you have, asks nothing you do not need to answer, and copies the folder into place. To target one tool explicitly:

```bash
./install.sh --claude     # ~/.claude/skills   (Claude Code)
./install.sh --cursor     # ~/.cursor/skills   (Cursor)
./install.sh --codex      # ~/.codex/skills    (Codex CLI)
./install.sh --copilot    # ~/.copilot/skills  (GitHub Copilot / VS Code)
./install.sh --agents     # ~/.agents/skills   (shared open-standard location)
./install.sh --all        # every location above
./install.sh --project    # ./.claude/skills in the current repository
./install.sh --project --cursor    # ./.cursor/skills in the current repository
./install.sh --all --force         # reinstall over an existing copy
```

Nothing is compiled, downloaded, or run in the background. The installer only copies files.

### Manual install, by tool

Copy the `gauntlet-loop/` folder into the location your tool reads.

| Tool | Personal (global) | Project (per repository) |
|---|---|---|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Cursor | `~/.cursor/skills/` or `~/.agents/skills/` | `.cursor/skills/` or `.agents/skills/` |
| VS Code / GitHub Copilot | `~/.copilot/skills/` | `.github/skills/` |
| Codex CLI | `~/.codex/skills/` | `.codex/skills/` |
| Any other agent on the open standard | `~/.agents/skills/` | `.agents/skills/` |

For example, on Cursor:

```bash
mkdir -p ~/.cursor/skills
cp -r gauntlet-loop ~/.cursor/skills/
```

The folder must keep its name and its internal structure. The skill's identity comes from the folder that contains `SKILL.md`.

### Claude Code

```bash
git clone https://github.com/emernuness/gauntlet-loop-skill.git
mkdir -p ~/.claude/skills
cp -r gauntlet-loop-skill/gauntlet-loop ~/.claude/skills/
```

Verify it loaded:

```bash
claude
> /skills
```

`gauntlet-loop` should be listed. Nothing else to configure. This is the harness the method was demonstrated on: real subagents, so builder and critic get genuinely separate context windows.

### Claude apps (claude.ai, desktop)

Package the skill folder as a ZIP and upload it:

1. Use `gauntlet-loop.zip` from this repository, or run `./scripts/build-zip.sh` to rebuild it.
2. In Claude, go to **Settings → Capabilities → Skills** (shown as *Customize → Skills* in some builds).
3. Click **+ Create skill → Upload a skill**, and select the ZIP.

The uploaded skill has no file system or subagents, so it runs the degraded variant described in `references/harness-setup.md`: hard-separated build and critique passes instead of independent critics. Useful for writing, research, and analysis. For anything that must be rendered or executed, use a coding agent.

### Cursor

```bash
mkdir -p ~/.cursor/skills
cp -r gauntlet-loop ~/.cursor/skills/
```

Cursor discovers skills automatically and also exposes them in the slash-command menu, so `/gauntlet-loop` works if you want to invoke it explicitly. Project-scoped installs go in `.cursor/skills/` and can be committed so the whole team gets the same loop. Cursor also reads the legacy `~/.claude/skills/` path, so a Claude Code install is picked up as-is.

### VS Code and GitHub Copilot

```bash
mkdir -p ~/.copilot/skills
cp -r gauntlet-loop ~/.copilot/skills/
```

For a repository-scoped install that also applies to Copilot's cloud agent and code review, put it in `.github/skills/` and commit it:

```bash
mkdir -p .github/skills
cp -r /path/to/gauntlet-loop-skill/gauntlet-loop .github/skills/
```

Skills are read in agent mode. Ask for the work in the agent panel, not inline completion.

### Codex

```bash
mkdir -p ~/.codex/skills
cp -r gauntlet-loop ~/.codex/skills/
```

If your build does not autoload skills, point `AGENTS.md` at the file instead. The protocol does not depend on any skill-loading mechanism:

```markdown
For any ambitious build or improvement task, follow the protocol in
./gauntlet-loop/SKILL.md before producing a first draft.
```

Where true fan-out is unavailable, the skill detects it and runs the loop as explicit sequential rounds with a hard context reset between the build pass and the critique pass. Codex is strong at backend work and at judging a rendered result, weaker at producing high-end visual output. A good pairing is a visual-strong model as the builder and Codex as the critic, which makes the builder/critic separation physically impossible to violate.

### Any other agent

The protocol needs three things: the agent can inspect its own output, the critic can run without the builder's context, and the run can continue without you. `gauntlet-loop/references/harness-setup.md` lists the substitutions when any of those is missing, down to plain chat with no tools.

If your tool has no skills folder at all, reference `gauntlet-loop/SKILL.md` from whatever always-on instruction file it does read (`AGENTS.md`, a rules file, a system prompt).

## Usage

There are no commands to learn. Ask for what you want, ambitiously.

```
Build the landing page for my API monitoring tool. It should hold up
against the best developer-tool sites out there.
```

```
Rewrite this onboarding flow so it beats Linear's for clarity and speed.
```

```
Build the ingestion service. Production quality, not a prototype.
```

```
Write the technical deep-dive on our caching layer, at the level of
the best engineering blogs.
```

In every case the agent picks the bar, tells you what it chose in one line, and starts. It does not ask you which references to use, and it does not stop to check in.

### Steering it, if you want to

You do not need to, but these all work:

- **Name the bar yourself**: "the bar is stripe.com, linear.app and vercel.com" and it will use exactly those.
- **Raise the bar mid-run**: stop it, say "that bar was too low, use X instead", and start again.
- **Give it a budget**: "keep this under $20" or "stay under 5M tokens". A stated budget is honored exactly and becomes the stopping condition.
- **Pin or ban a model**: "never use anything but the local model for edits", "critics run on GPT". It routes the rest around your constraint.
- **Ask for checkpoints**: "check in with me between waves" overrides the autonomous default.
- **Turn it off** for a piece of work: "no gauntlet loop, just a quick draft".

### While it runs

The agent tells you where the live progress file is in its first line. Open it instead of asking for updates. Every interruption costs a context window and breaks the loop.

In Claude Code, raise the effort ceiling before large runs:

```
/effort
> ultracode
```

It costs meaningfully more and produces better work on long multi-agent runs. On tools without an effort setting, run at the highest reasoning mode available.

## What is in the box

```
gauntlet-loop/
├── SKILL.md                        the protocol: execution contract, runbook, anti-patterns
├── references/
│   ├── origin.md                   the method's source, and the original prompt
│   ├── harness-setup.md            Claude Code, Cursor, Copilot, Codex, plain chat
│   ├── quality-bars.md             how to pick the bar, across ten domains
│   ├── critic-protocol.md          what the critic sees, verdict format, calibration
│   └── model-routing.md            tiers, per-role routing, escalation, budget
└── assets/
    └── delegation-templates.md     briefs the agent uses to spawn builders and critics
```

`quality-bars.md` is the one worth reading yourself. Choosing the bar is the part people get wrong, and it is the part that decides whether the run works.

## Notes from using it

- **A bar cleared on round one was too low.** The bar does not need to be reachable. Claude of Duty never beat Call of Duty, and that was the point.
- **Cheap models make bad critics.** A weak critic approves early, which defeats the whole method. If the budget is tight, save on builder rounds, not on judgment.
- **The expensive mistake is rarely the expensive model.** It is the cheap builder that loses four rounds on a piece that needed taste, and the four critic calls it burned along the way.
- **This costs real compute.** It is the wrong tool for lookups, small fixes, and anything where speed beats quality. The skill knows this and stays out of the way for simple requests.
- **Skipping the smoothing pass on large artifacts** gives you parts that are individually good and collectively uneven.
- **The last unclosed gap is the most useful line of the output.** It is the handoff for whoever picks the work up next, including you tomorrow.

## Contributing

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

The most valuable contributions are new entries in `quality-bars.md`. If you found a bar that worked well for a domain not covered there, that is worth more than any refactor of the protocol.

Harness adaptations are the second most valuable. If you got this running cleanly on a tool not documented here, document the wiring.

## License

MIT. See [LICENSE](LICENSE).

The method belongs to Matt Shumer and this packaging does not change that. Keep the attribution if you fork or redistribute.
