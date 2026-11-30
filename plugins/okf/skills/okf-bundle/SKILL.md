---
name: okf-bundle
description: Scaffold a repository as an Open Knowledge Format (OKF) knowledge bundle — the whole-repo-as-knowledge-base convention with README/Roadmap/ToDo steering, a harness-neutral AGENTS.md, session resume/checkpoint playbooks, a bundle checker, a concept-doc template, an auto-provenance git hook, and the "analyze once, persist the full result" methodology. Scoped to solo project repositories — one goal, one working thread — not to collections of independent units or team-shared task tracking. Use when the user wants to set up OKF in a repo, add the Roadmap/ToDo steering convention, make a repo work the same way across Claude Code / Codex / Copilot, structure a repo as a knowledge bundle, or replicate this project-organization approach elsewhere.
---

# OKF bundle scaffold

This skill installs a project-agnostic scaffold that organizes a repository as an **Open Knowledge Format (OKF)** bundle, plus the steering conventions that go with it. The canonical template files live in `template/` next to this file — copy them, never re-invent them.

It exists to serve two goals:

1. **Harness heterogeneity.** The repository works the same way in Claude Code, Codex, Copilot, Gemini CLI or any other agent. Everything an agent needs is in the repo, in plain markdown; `AGENTS.md` is the single source of truth and every harness-specific file is a pointer to it.
2. **Cheap session resumption.** A new session gets oriented from two files (`ToDo.md`, then `Roadmap.md`) instead of re-reading sources or re-deriving past analysis. That only works if results are persisted as they are produced, which is what the methodology below enforces.

## Scope: solo project bundles

This skill scaffolds one shape of repository — a **project**, with a goal and a trajectory, worked by **one person at a time**. Both halves are load-bearing, and a repo that is neither should take the OKF core and leave the steering layer behind.

**First, knowledge or artifacts?** Before the shape question at all: does this repo accumulate knowledge that would be expensive to re-derive — analyses, findings, the reasoning behind decisions — or does it hold artifacts that describe themselves? OKF's payload is concept documents, analyze-once and provenance. A repo of code, plugins or configuration with a good README has nothing for that machinery to protect, and typing its files buys nothing but ceremony. If no session would ever re-derive anything here, do not scaffold it — say so and stop.

**Project, not collection.** `Roadmap.md` earns its place because "where are we" has a single answer. In a collection of independent units — a plugin marketplace, a monorepo of libraries, a docs site — it does not: the units have lifecycles, the collection has none, and a root Roadmap ends up saying nothing at all. Such a repo still wants the OKF core (`AGENTS.md`, `index.md`, `log.md`, concept docs, analyze-once), with the conventions for adding a unit written into `AGENTS.md` and the catalog kept in `index.md`; a unit that develops a trajectory of its own gets its own `Roadmap.md` in its own directory. Do not scaffold a root `Roadmap.md`/`ToDo.md` over a collection.

**Solo, not team.** The `Resume here` line is a single-writer artifact: it names *the* current focus, so two people editing it turn the most frequently touched line in the repo into contested state. A team repo with an issue tracker already has a shared, conflict-free tracker, and `ToDo.md` duplicates it worse than it does itself. On a team: drop `ToDo.md`, point `AGENTS.md` at the tracker, keep everything else. Decision records, if enabled, get *more* valuable with a team rather than less — their whole job is stopping a colleague who was not there from re-litigating a settled choice, and one file per decision never conflicts.

**Why one shape rather than modes.** A skill that scaffolds every shape must first ask which, then hedge every file it writes. The strength of this convention is that each file answers exactly one question; a mode switch reintroduces files that answer "it depends". One committed shape, plus an explicit statement of what falls outside it, is worth more than a configurable one — and the scaffold is cheap enough to fork if a genuinely different shape needs its own.

## What it installs

- `AGENTS.md` — harness-neutral entry point: how to work in the repo. The heart of the scaffold.
- `CLAUDE.md` — one-line pointer to `AGENTS.md`.
- `README.md` — **why**: purpose, approach, entry point for humans.
- `Roadmap.md` — **where are we**: the top-level goals, the state of each, links to where the results live.
- `ToDo.md` — **what next**: the resume point plus a `[ ]`/`[x]` tracker with completion dates.
- `index.md` — machine-navigable root TOC declaring bundle conventions.
- `log.md` — provenance log, auto-maintained by the git hook.
- `.okf/` — the tooling, versioned in the bundle and harness-neutral:
  - `resume.md`, `checkpoint.md` — the session playbooks (see below).
  - `check.py` — advisory bundle checks.
  - `sync-check.sh` — is this clone (and the sibling clones in `.okf/siblings`) in step with its remote?
  - `hooks/pre-commit`, `install.sh` — provenance hook and the per-clone installer.
  - `concept-template.md`, `area-index-template.md`, `decision-template.md`, `README.md`.

The plugin also ships `/okf-resume` and `/okf-checkpoint`, which are thin pointers at the two playbooks — the procedures live in the bundle so any harness can follow them.

## The three steering files: one question each

Keep the split honest; collapsing it is the common failure.

| File | Question | Contents |
|---|---|---|
| `README.md` | **why** | Purpose, approach, principles. All motivation and rationale. |
| `Roadmap.md` | **where are we** | Top-level goals, state of each, links to the documents holding the results. No motivation, no tasks. |
| `ToDo.md` | **what next** | The **Resume here** line, then pending and done items with dates. |

`Roadmap.md` is an overview and an index, not a container: the concrete results for each goal live in their own documents, in the area they concern, and the Roadmap links to them. A Roadmap that absorbs the results stops being readable at a glance, which is exactly what a resuming session needs from it.

`ToDo.md` carries the resume point. One sentence naming the current focus and the next concrete action, kept current as work proceeds — this is the single highest-value line in the repo for a session picking work back up.

## The session playbooks

Persisting results and leaving a resume point is the discipline the whole scaffold rests on, and stating it in `AGENTS.md` is not enough to make it happen. Two playbooks make it executable:

- **`.okf/checkpoint.md`** — run before stopping. Survey the diff; **find the results that exist only in the conversation and write them where they belong** (the step that matters — the rest is bookkeeping); update ToDo Done/pending; rewrite the `Resume here` line for someone who was not there; update Roadmap state; register new concept docs; run the checks; commit; push, and confirm with `sync-check.sh` that it landed.
- **`.okf/resume.md`** — run at session start. `sync-check.sh` first — a clone that is worked in without being pulled drifts without a symptom, and the resume point it shows is stale; then ToDo (resume point) → Roadmap (that goal's state) → the documents they point at, and nothing else yet; never re-derive what a concept doc already holds; report the orientation *before* working, so a wrong resume point is caught in the first minute.

They are plain markdown in the bundle, not harness features, so a Codex or Copilot session follows the same procedure. For the same reason `AGENTS.md` rules out a harness's own memory feature, both as a place to write and as a source to read. A memory is a second, private bundle that no other tool or person can see, and it undoes the harness heterogeneity the scaffold exists for. `/okf-resume` and `/okf-checkpoint` are the Claude Code affordance for them and nothing more.

## The checks

`python3 .okf/check.py` reports five things: `*.md` missing a `type`, links that resolve to nothing, concept docs below the root that no `index.md` registers, a `Resume here` line older than the last commit, and unfilled scaffold placeholders in the steering files. `--strict` exits non-zero for CI.

It is **advisory and exits 0 by default** — deliberately. Per the OKF spec a partial bundle is the normal state, so a hard-failing linter would contradict the format it is checking. Run it at checkpoint time; fix what is cheap and put the rest in `ToDo.md`.

## Decision records (off by default)

Not part of the default scaffold — `decision-template.md` ships in `.okf/` and nothing uses it until someone opts in. Add it when the project makes its first choice you would hate to argue twice, not at scaffold time.

The convention: `decisions/NNNN-slug.md`, `type: Decision Record`, four sections — context as it stood, the decision, **the alternatives rejected and why**, the consequences. Written once and never revised; the only later edits are a `superseded-by` key and the status line when a higher-numbered record overturns it. `decisions/index.md` (from `area-index-template.md`) lists them; the Roadmap and ToDo link to numbers and never summarize them.

Why not simply keep this in `Roadmap.md`:

- **The Roadmap is rewritten at every checkpoint**; a decision's worth is that it preserves what was believed *on its date*, including what is now false. The two edit disciplines cannot share a file.
- **Decisions only accumulate.** Thirty of them by year two, against a Roadmap whose whole job is to be readable at a glance by a resuming session.
- **Rejected alternatives have nowhere else to live.** `README.md` holds the approach as adopted, `Roadmap.md` holds where we are. Neither has room for "we tried X and it drifted within a week" — the one kind of knowledge unrecoverable from the artifact, and therefore the one a fresh session re-litigates. This is analyze-once applied to reasoning rather than sources.

To enable it: create `decisions/` with an index, add it to the root `index.md`, and drop the "unless the repository has no `decisions/` area" caveat from step 3 of `.okf/checkpoint.md`. Leave the `AGENTS.md` section in place only if you do this.

## Harness pointer files

`AGENTS.md` holds the content. Every other harness file points at it — **never a copy**, since copies drift silently. Create pointers only for the harnesses the user actually uses:

| Harness | File | How |
|---|---|---|
| Codex, and other AGENTS.md-aware tools | `AGENTS.md` | Read natively — nothing to add. |
| Claude Code | `CLAUDE.md`, `.claude/settings.json` | The template's one-liner, using the `@AGENTS.md` import. Plus `"autoMemoryEnabled": false`, which switches off Claude Code's auto-memory for the project so the rule in `AGENTS.md` does not depend on the agent obeying it. If a settings file already exists, the installer leaves it alone and says to add the key by hand. |
| GitHub Copilot | `.github/copilot-instructions.md` | One line instructing it to read `AGENTS.md` first (no import syntax available). |
| Gemini CLI | `GEMINI.md` | A committed symlink to `AGENTS.md`. |
| Cursor | `.cursor/rules/okf.mdc` | An always-apply rule pointing at `AGENTS.md`. |

`sh .okf/install.sh --harness=claude,copilot` creates them (or `--harness=all`), so a clone by a Codex or Copilot user needs nothing from Claude Code. It never clobbers an existing file.

Keep `AGENTS.md` short and imperative: it is prepended to every session in every harness, so its length is a cost paid per turn. Harness-specific commands and quirks belong in that harness's pointer file, not in `AGENTS.md`.

## Procedure

1. **Confirm the target and the shape.** Default to the current working directory / repo root; confirm with the user if ambiguous, and confirm it is a git repo (the provenance hook needs one). Then check the scope above against what the repo actually is: if it is a collection of independent units, or a repo several people work in day to day, say so rather than scaffolding anyway — install the OKF core (`AGENTS.md`, `index.md`, `log.md`, `.okf/`, concept docs) and leave out the steering files the shape cannot support.

2. **Check for collisions.** For each template file, check whether it already exists in the target. Never clobber an existing `AGENTS.md`, `README.md`, `Roadmap.md`, etc. — if one exists, show the user the difference and ask whether to merge, skip, or overwrite that file. Copy the rest.

3. **Copy the template tree** from this skill's `template/` directory into the target root, preserving the `.okf/` subtree and dotfiles. Copy `.okf/hooks/pre-commit`, `.okf/install.sh`, `.okf/check.py` and `.okf/sync-check.sh` with their executable bit set.

4. **Optional — interview first.** For a new or thinly-documented project, ask before filling anything in: what are we producing · what does *done* look like · the first two or three goals · **what we are explicitly not doing**. That last answer earns its own line in `README.md`: scope drift is the failure mode agents cause most reliably, and one sentence of non-goals prevents more of it than a page of approach. Skip this entirely when the repo already answers these questions, or when the user just wants the files.

5. **Fill in placeholders.** Search every copied file for `<` and replace: `<PROJECT-NAME>`, `<YYYY-MM-DD>` (use the current date), and the prose stubs in `README.md`, `Roadmap.md`, `ToDo.md`, `index.md`. Draw the description, purpose and initial goals from what the user tells you and from what the repo already contains (README, package manifest, directory layout) — don't leave stubs unfilled where you can infer the answer. Ask the user for the purpose/approach if it isn't derivable. Everything you write that explains *why* belongs in `README.md`, not in `Roadmap.md`.

6. **Configure the provenance hook.** In `.okf/hooks/pre-commit`, set `WATCH` (which directory's file-additions get logged; `.` = whole repo) and `LOG` (the log path; defaults to root `log.md`). If you point `LOG` at a sub-area, move the seed `log.md` there to match — the hook is a no-op rather than inventing a headerless file if the log is missing.

7. **Trim the optional sections of `AGENTS.md`.** The "Writing markdown" section (single-physical-line paragraphs) matters only when the target renderer treats a single newline as a hard break — keep it if so, delete it otherwise. Delete the repo-local-tooling section unless the repo ships a skill or script of its own, and the decision-records section unless the user opts into that convention. Shorter is better here.

8. **Install.** Ask which harnesses the user works in, then run `sh .okf/install.sh --harness=<theirs>` from the repo root — that installs the hook and creates the pointer files; for `claude` it also adds a `SessionStart` hook that runs `.okf/sync-check.sh`. If the bundle is read against other clones (a model, a shared library), list them in `.okf/siblings`, one relative path per line. Plain `sh .okf/install.sh` installs the hook only. `CLAUDE.md` already ships in the template.

9. **Run `python3 .okf/check.py`** and act on it: it will list every placeholder you left unfilled and every link that points nowhere. Leave the bundle clean apart from findings that are genuinely future work.

10. **Summarize** what was created, which files were skipped or merged, the hook and pointer configuration, and what the checks still report. Point the user at `AGENTS.md` and `README.md` as the next things to flesh out, and at `/okf-checkpoint` for ending sessions.

## The methodology (what the scaffold encodes)

- **Whole repo = OKF bundle.** Markdown-with-frontmatter versioned next to what it describes; repo root = bundle root; links are bundle-relative from root. `type` is required on every concept doc, the root steering files included (`Overview`, `Roadmap`, `Task Tracker`, `Agent Guide`, `Index`); `CLAUDE.md` and the other harness pointers are the exception, being harness config rather than knowledge. `index.md` and `log.md` are reserved per-directory files; dot-directories sit outside the knowledge layer.
- **Analyze once, never re-preprocess.** Expensive analysis of a source is written to a sibling concept doc once and committed; thereafter read the doc, not the raw source.
- **Persist the full result** to the repo, never only to the conversation, in the area it concerns. If a chat summary is richer than the file, the file is wrong. This is what makes a resumed session cheap.
- **Three steering files, one question each** (why / where are we / what next), kept in sync as work proceeds, with the results themselves living elsewhere.
- **Decisions are append-only and live where results live** (opt-in): what was rejected and why is the only knowledge no artifact can recover, so it is written once, numbered, and superseded rather than edited.
- **Sessions open and close on a procedure,** not on goodwill: resume from two files, checkpoint before stopping. Persistence that depends on remembering to persist does not happen.
- **One source of truth per audience:** `AGENTS.md` for agents, `README.md` for humans, harness files as pointers only.
- **Repo-local tooling is versioned in the bundle and imported per clone** by an uncommitted one-liner — the hook via `install.sh`, a skill via a symlink into the harness's skills directory. The tool itself stays harness-neutral.
- **Be permissive:** a partial bundle with missing docs, unknown `type`s, or broken links is the normal state — never reject or "repair" it over that.
