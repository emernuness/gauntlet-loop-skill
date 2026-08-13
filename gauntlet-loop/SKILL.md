---
name: gauntlet-loop
description: Execution protocol that turns any ambitious request into a self-judging, self-improving agent run instead of a first draft. Set a concrete external quality bar, split the goal into independently judgeable pieces, spawn a separate critic with clean context for each piece, force blind A/B comparison against the bar, and keep looping with no fixed number of rounds. Use for ANY complex or open-ended build, not only games. Trigger whenever the request is to build, create, design, refactor, redesign, optimize or "make excellent" any artifact (app, website, UI, game, API, service, data pipeline, report, article, campaign, research), and whenever you see workflow, goal, objective, loop, gauntlet, fan out, subagents, AAA, production quality, best in class, make it perfect, keep improving, or compare against a reference. Also trigger when a broad goal arrives with no implementation details, or when about to ship a first draft as final. Runs autonomously, one shot.
---

# Gauntlet Loop

The method behind Claude of Duty, generalized to any work an agent can inspect. One prompt produced roughly 55,000 lines of a playable AAA-style shooter with zero human steering. The model was not the differentiator. The loop was.

Core cycle:

**Split → build → judge against an external bar → repeat.**

Method by Matt Shumer. See `references/origin.md`.

## Execution contract

**You run this protocol. The user does not.**

When this skill fires, do not hand back a prompt, a plan for approval, or a description of what a Gauntlet Loop would look like. Set the bar, decompose the goal, spawn builders and critics, run the rounds, and deliver the finished artifact.

The user gave a goal once. Everything after that is yours.

- **Ask no clarifying questions.** Every unknown is a decision you make and record in the final summary.
- **Choose the bar yourself.** State it in one sentence, then proceed. Never ask which reference to use.
- **Report nothing mid-run.** Progress goes to the live progress file, not into the conversation.
- **Interrupt only** for a blocked credential, a missing paid resource, or an instruction that would cause harm.

If the user explicitly asks to be consulted at checkpoints, honor that. Absent that signal, run to completion.

## When it applies

Three conditions:

1. The request is to create or improve something, not to answer a question.
2. The output can be objectively inspected: rendered, executed, opened, measured, tested, read.
3. More than one round is affordable.

Skip it for lookups, one-line fixes, and explanations. It costs real compute and only pays off when quality matters more than speed.

## Runbook

### 1. Detect the harness

Read `references/harness-setup.md` and pick the wiring before doing anything else. It determines whether critics come from parallel subagents, separate sessions, or hard-separated passes. Never announce this step, just adapt.

### 2. Set the bar

The bar decides whether the run works at all. Not bars: "make it amazing", "production quality", "follow best practices". A bar is a real external artifact or measurement the output can be placed next to and lose against.

Pick one using `references/quality-bars.md`, which covers visual work, front end, product UI, backend, mobile, writing, design systems, research, data, and marketing.

Rules:

- **Inspectable inside the run.** A screenshot saved to the workspace, a URL you can open, a suite that executes, a file you can read. Not a bar remembered from training.
- **Does not need to be reachable.** Claude of Duty never beat Call of Duty. The bar exists to stop the run from settling at "good for AI".
- **Cleared on round one means it was too low.** Raise it and continue.

Fetch or generate the bar artifacts now, before any building, and store them in the workspace so every critic can reach them.

### 3. Take the goal, not the implementation

Do not prescribe your own architecture up front, and do not accept a decomposition invented before looking at the artifact. Restate the destination and let the shape emerge.

If the user fixed a stack or an architecture, that is a real constraint. Respect it and leave everything else open.

### 4. Split the work

Break the goal into the **smallest pieces that can be improved and judged separately**, and decide which run in parallel.

Granularity is the leverage. "Make the site better" is untreatable. "Make this pricing section beat the reference pricing section" is a problem you can attack until you win. Same for "make p95 beat 120ms under this load" and "make this paragraph at least as clear as this reference paragraph".

### 5. Build and judge, never in the same context

For each piece, one builder and one separate critic. Always different contexts, never the same agent.

The builder saw every decision and remembers why it made them, which makes it excellent at explaining why the result is reasonable. Reasonable is not the target.

Brief them using `assets/delegation-templates.md`. The critic receives the goal, the bar, the constraints, and the real artifact. It never receives the builder's transcript, the builder's explanation, or which side is ours.

Full procedure in `references/critic-protocol.md`. Essentials: blind A/B, inspect the real thing, binary verdict, name the single largest gap, send it back.

### 6. Keep looping

Never set a round count. Any agreed final round becomes a ceiling.

Stop when one of these is true, and record which one:

1. The user calls it done from the progress file.
2. Per-round gains stopped mattering for the goal.
3. The compute budget ran out.

If the same gap survives three consecutive rounds, stop that piece and re-decide at the lead level. It is structural, or the bar is wrong for that piece, or builder and critic are measuring different things.

### 7. Keep a live progress file

Maintain a simple HTML page or markdown file in the workspace, updated as work lands: screenshots, drafts, test results, round-by-round verdicts, open gaps. Do not over-specify the format, and tell the user where it is in your first line of output.

This exists so the user can watch without interrupting. Interruption costs a context window and breaks the loop.

### 8. Smoothing pass between waves

When many agents edit separate parts of one artifact, the parts get individually good and collectively incoherent.

At the end of each major wave, spawn one fresh agent to inspect the whole result, resolve conflicts, and make it feel like one thing. It does not redesign anything.

Useful, not core. The core stays: split, build, judge, repeat.

## Closing the run

Deliver the artifact, then a short summary containing:

- The bar used and why.
- How far the work got against it.
- The last unclosed gap, which is the handoff for whoever picks it up next.
- Assumptions made in place of questions not asked.
- Which stopping condition ended the run.

No praise for the work. The critic's verdicts already said everything that matters.

## Anti-patterns

| Symptom | Fix |
|---|---|
| Handing the user a prompt to run themselves | Execute the protocol, that is the whole point |
| "This looks great!" from the builder | Spawn a critic with clean context, no history |
| Critic reading a report instead of the artifact | Force inspection of the real output |
| Subjective bar ("world class", "Apple-level") | Replace with a concrete artifact you can open |
| Decomposition fixed before seeing the artifact | Let the shape emerge from the work |
| "Do 3 iterations" | Open loop with an explicit stopping condition |
| Asking which reference to use | Choose one, justify in a sentence, proceed |
| Status updates in the conversation | Live progress file |
| Good parts, incoherent whole | Smoothing pass at the end of the wave |
| Bar cleared on round one | The bar was too low, raise it |
| Same gap surviving three rounds | Escalate, it is structural |
