---
type: Agent Guide
title: Agent instructions
description: Harness-neutral instructions for AI agents working in this repository.
tags: [agents, workflow, okf, conventions]
timestamp: <YYYY-MM-DD>
---

# AGENTS.md

Instructions for any AI agent (or human) working in this repository. Harness-neutral: no tool-specific assumptions. **This file is the single source of truth** — `CLAUDE.md` and any other harness file are pointers to it, never copies.

## Project

`<PROJECT-NAME>` is `<one-sentence description of what this repo is and its goal>`. `<Optional: where the primary/source material lives, e.g. "The original sources are archived under `src/`.">`

## Starting a session

Follow [`.okf/resume.md`](.okf/resume.md). In short: make sure the clone is in step with its remote (`sh .okf/sync-check.sh`), then read two files before doing anything else.

- **[`ToDo.md`](ToDo.md)** — start here. Its **Resume here** line names the current focus and the next concrete action; the rest is what is pending and what is done.
- **[`Roadmap.md`](Roadmap.md)** — the big picture: the top-level goals, the state of each, and where each one's results live.

Then go to the documents the Roadmap points at. Do not reconstruct context by re-reading raw sources or re-deriving past analysis: if it was worth knowing, it is written down.

As you work, keep `ToDo.md` current — update **Resume here**, add new pending items, move finished ones to **Done** with a completion date. Shifts in direction or newly-settled results belong in `Roadmap.md`.

## Ending a session

Follow [`.okf/checkpoint.md`](.okf/checkpoint.md) before you stop: persist anything that exists only in the conversation, update `ToDo.md` and `Roadmap.md`, rewrite the **Resume here** line, run `python3 .okf/check.py`, commit and push. A session that ends without a checkpoint costs the next one an hour of re-derivation.

### What goes where

| File | Question | Contents |
|---|---|---|
| [`README.md`](README.md) | **why** | Purpose, approach, entry point for humans. All motivation and rationale. |
| [`Roadmap.md`](Roadmap.md) | **where are we** | Top-level goals, the state of each, links to where the results live. No motivation, no tasks. |
| [`ToDo.md`](ToDo.md) | **what next** | The resume point, and the pending/done task list. |

Substantive results go in neither: they get their own documents, in the area they concern.

## Persist your results

Do not leave substantive results only in the conversation. Analyses, surveys, findings and decisions belong in the repository as OKF documents, in the area they concern — a source analysis as a concept doc sibling to the source, other results in the directory for the goal they serve, linked from `Roadmap.md`. Persist the *full* result, not a condensed version: if a chat summary is richer than what you wrote to a file, the file is wrong. Expensive reasoning is done once and committed, so the next session reads instead of re-deriving.

**No assistant memory.** Never keep state, preferences or conventions in a harness's own memory feature — Claude Code's auto-memory, Codex or Cursor memories, or anything like them. Whatever must outlive a session goes into the bundle:

- work in progress to `ToDo.md`;
- results and decisions to their documents;
- conventions for working here to this file.

Nor is such a memory a source. If a harness offers recollections of earlier sessions, the bundle wins, and what is not in the bundle is not established. A harness memory is unversioned, invisible to every other tool and every other person, and it drifts from the repository without anyone noticing. That is the reason this file is harness-neutral in the first place.

## This repository is an Open Knowledge Format bundle

The **whole repository** is an [Open Knowledge Format (OKF)](https://github.com/GoogleCloudPlatform/knowledge-catalog/blob/main/okf/SPEC.md) bundle: markdown files with YAML frontmatter, versioned alongside the material they describe. The **bundle root is the repository root**, so bundle-relative links start from there (e.g. `/src/thing.md`, `/Roadmap.md`).

- **Reserved files** (may appear per directory): `index.md` — table of contents; `log.md` — chronological provenance. **Every other `*.md` is a concept document** and must carry a `type` in its frontmatter, the root steering files included (`Overview`, `Roadmap`, `Task Tracker`, `Agent Guide`).
- **Outside the knowledge layer:** dot-directories hold tooling and VCS state, not knowledge — `.git/`, `.okf/` (hooks, installer, templates) and any harness config (`.claude/`, `.github/`, …). Their `*.md` files are **not** concept documents.

### Analyze once, never re-preprocess

The knowledge layer is built **incrementally and on demand**, never in a bulk preprocessing pass. When you analyze a source:

1. **Check for an existing concept doc first** — by convention a sibling of the source at the mirrored path (`src/foo.md` describes `src/foo/`). If it exists and covers what you need, **read it instead of the raw source.**
2. **If none exists,** analyze the source and write a concept doc from `.okf/concept-template.md`, as a sibling of what it describes. `type` is the only required field (a free string: `Academic Paper`, `Design Note`, `API Reference`, …).
3. **Register it:** add a one-line pointer under the `<!-- okf:concepts -->` marker in the relevant `index.md`.

### Be permissive (per the OKF spec)

While the bundle is partial, expect and tolerate missing concept docs, unknown `type` values, broken links and stale indexes. Never reject or "repair" the bundle over these — they are the normal state of an incrementally built knowledge layer.

## Tooling (`.okf/`)

Versioned in the bundle, harness-neutral, installed once per clone:

```sh
sh .okf/install.sh                  # the provenance hook (add --harness=… for harness pointers)
python3 .okf/check.py               # advisory bundle checks; --strict to fail in CI
```

Files added under the watched area are recorded in `log.md` by the pre-commit hook (`.okf/hooks/pre-commit`) — do not hand-edit the dated entries. The playbooks [`resume.md`](.okf/resume.md) and [`checkpoint.md`](.okf/checkpoint.md) live there too, alongside the document templates.

## Decision records

<!-- OPTIONAL — keep only if this repo has a `decisions/` area. Delete otherwise. -->

When you settle a question where another answer was genuinely defensible, write a decision record: `decisions/NNNN-slug.md` from `.okf/decision-template.md`, with the context as it stood, the decision, **the alternatives rejected and why**, and the consequences. Never revise one — a later decision gets the next number and supersedes it. Do not put this reasoning in `Roadmap.md`, which is rewritten constantly, and do not file it as a ToDo item: a decision is a result.

## Writing markdown

<!-- OPTIONAL — keep only if your target renderer treats a single newline as a hard break. Delete otherwise. -->

Write every paragraph and list item on a **single physical line** — do not hard-wrap prose at a column width. The target renderer treats a single newline as a line break, so wrapped paragraphs render with spurious mid-sentence breaks. Separate blocks with blank lines as usual; leave tables, fenced code and frontmatter untouched.

## `<Repo-local tooling>`

<!-- OPTIONAL — one section per piece of repo-local tooling (a skill, a renderer, a script). Delete if none.
     The pattern: versioned inside the bundle, harness-neutral, imported per clone by an uncommitted one-liner. -->

`<What it does and where it is specified.>` It is harness-neutral — `<the plain invocation, e.g. `python3 path/to/script.py <args>`>`. Claude Code discovers it once you import it per clone (kept out of version control, like the hook):

```sh
ln -sfn "$PWD/<path/to/skill-dir>" .claude/skills/<name>
```

Other harnesses point their skill/command loader at `<path/to/skill-dir>/SKILL.md`, or just call the script.
