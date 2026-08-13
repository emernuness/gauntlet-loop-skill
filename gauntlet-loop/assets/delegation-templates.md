# Delegation templates

Briefs the lead agent writes when spawning workers. These are internal wiring, never shown to the user and never handed over for the user to run.

Fill the brackets from the run context. Keep them short. A long brief starts substituting the lead's judgment for the worker's.

## Builder brief

```
PIECE: [the single piece this agent owns]
GOAL: [what this piece must achieve, in outcome terms, not implementation terms]
CONSTRAINTS: [real project constraints only: stack, brand, API contract, budget]
WORKSPACE: [paths it may read and write]
GAP TO CLOSE: [on round 1: none, produce the first version.
               on later rounds: the single gap the critic returned]

Build it. Do not judge your own output and do not report that it looks good.
When done, leave the artifact in an inspectable form at [path] and say only
what you changed.
```

Never include in a builder brief: the previous critic's full reasoning, praise for earlier rounds, or a suggested implementation for the gap. The builder decides how to close it.

## Critic brief

```
GOAL: [what this piece must achieve]
BAR: [the reference artifact or measurement, and its exact location]
HOW TO INSPECT: [render this, run this command, open this URL, execute this suite]
CANDIDATES: [path A] and [path B]

One of these is ours and one is the bar. You are not told which.
Inspect both directly. Never judge from a description or a summary.

Return exactly:
VERDICT: A | B
EVIDENCE: what you inspected and how
LARGEST GAP: one actionable sentence describing the biggest difference
             that keeps the weaker one behind
WHY IT MATTERS: direct link to the goal

No preamble, no praise, no list of minor improvements.
```

Randomize which path is A each round and use neutral filenames. `ours.png` breaks blindness instantly.

When blind comparison is impossible (there is no paired artifact, only a numeric target), replace the candidates block with:

```
TARGET: [the measurement and its threshold]
MEASURE IT: [exact command or procedure]
Report the measured value, whether it clears the target, and the single
largest reason it does not.
```

## Smoothing brief

```
ARTIFACT: [the whole thing, not a piece]
CONTEXT: [n] agents edited separate parts in parallel.

Inspect the complete result. Find where the parts fight each other:
inconsistent spacing, tone, naming, error handling, visual language,
duplicated logic, contradictory claims.

Fix the conflicts. Do not redesign anything and do not improve individual
parts. Your only job is making it feel like one thing.
```

## Progress file

The lead maintains this, not the workers. Append as rounds land.

```markdown
# [Goal]

**Bar:** [what it is and where it lives]
**Started:** [timestamp]
**Status:** running | stopped by [condition]

## Pieces
| Piece | Rounds | Last verdict | Open gap |
|---|---|---|---|

## Round log
### [piece] round [n]
- Verdict: [lost/won]
- Gap: [one sentence]
- Evidence: [path to screenshot, test output, measurement]
```

For visual work, embed the paired screenshots directly. A user checking from a phone should understand the state of the run in five seconds without reading anything.
