# Contributing

This repository packages a method created by [Matt Shumer](https://somethingbig.ai/gauntlet-loop). Contributions improve the packaging, not the method. If you think the method itself should change, say so in an issue with the run that convinced you.

## What is most useful

1. **New quality bars.** `gauntlet-loop/references/quality-bars.md` is the file that decides whether a run works. If you found a bar that held up in a domain that is thin or missing there, that is the single most valuable contribution. Include what the bar was, how the critic inspected it, and what it caught.
2. **Harness adaptations.** If you ran this cleanly on a tool that is not documented in `references/harness-setup.md`, document the wiring: how the critic gets clean context, how the artifact gets inspected, how the loop continues without a human.
3. **Failure reports.** A run where the loop stalled, the critic went soft, or the bar was wrong is more useful than a run that went well. Open an issue with the goal, the bar, and where it broke.

## What to avoid

- Rewrites of `SKILL.md` that soften the execution contract. The skill is deliberately blunt: it runs the protocol, it does not ask permission, and it does not hand the user a prompt to run themselves.
- Prescribing implementations. The protocol gives goals and gaps to workers, never solutions.
- Adding round counts, checklists of fixes, or anything that creates a natural stopping point.
- Extra dependencies. This is a folder of Markdown files and two shell scripts. It should stay that way.

## Ground rules for edits

- Everything in this repository is in English, including comments and commit messages.
- Keep the writing dense. No filler, no praise, no marketing voice.
- One concern per pull request.
- After editing anything inside `gauntlet-loop/`, rebuild the uploadable package:

```bash
./scripts/build-zip.sh
```

## Testing a change

There is no test suite. The check is a real run:

1. Install your branch (`./install.sh --force`).
2. Give the agent an ambitious task in the domain you touched.
3. Confirm it set a concrete bar, spawned a separate critic, lost at least one round, and reported the last unclosed gap.

Describe that run in the pull request. A change to the protocol without a run behind it is hard to review.
