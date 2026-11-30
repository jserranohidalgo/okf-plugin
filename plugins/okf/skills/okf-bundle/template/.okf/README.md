# .okf — Open Knowledge Format tooling

Machinery for the repository-wide OKF knowledge bundle (root: [`/index.md`](../index.md)). This `.okf/` directory is a dot-directory and therefore sits **outside** the knowledge layer — its `*.md` files are tooling docs, not OKF concept documents.

> The agent-facing workflow (how to analyze sources into concept docs) is defined in [`../AGENTS.md`](../AGENTS.md). This file documents the tooling that supports it.

- [`hooks/pre-commit`](hooks/pre-commit) — appends newly-added files under the watched area to a `log.md` at commit time, grouped by date, and stages the log into the same commit. Ignores dot-directories, the OKF meta files, and editor/VCS cruft. Set `WATCH` and `LOG` at the top of the hook.
- [`install.sh`](install.sh) — symlinks the hook into `.git/hooks/`. Run once per clone: `sh .okf/install.sh`. Add `--harness=claude,codex,copilot,cursor,gemini` (or `--harness=all`) to create the harness pointer files that defer to `AGENTS.md`; for `claude` it also wires `sync-check.sh` to run at session start. Safe to re-run; never clobbers an existing file.
- [`sync-check.sh`](sync-check.sh) — says whether this clone, and each sibling clone listed in the optional `.okf/siblings` (one relative path per line), is ahead of or behind its remote, and what to do about it. Fast-forwards the bundle when its tree is clean and it is only behind; never touches anything else, never fails. `sh .okf/sync-check.sh` — first step of `resume.md`, last of `checkpoint.md`.
- [`check.py`](check.py) — advisory bundle checks: missing `type` frontmatter, links that point at nothing, concept docs no `index.md` registers, a stale resume point, unfilled scaffold placeholders. `python3 .okf/check.py`, or `--strict` to exit non-zero in CI. Requires `python3`; reports, never repairs.
- [`resume.md`](resume.md) — the playbook for starting a session.
- [`checkpoint.md`](checkpoint.md) — the playbook for ending one. Between them they are what makes a resumed session cheap.
- [`concept-template.md`](concept-template.md) — the shape every OKF concept document follows.
- [`decision-template.md`](decision-template.md) — the shape of a decision record: context, decision, **alternatives rejected**, consequences. Optional, and off unless the repo has a `decisions/` area. Append-only: a record is written once and superseded by a higher number, never rewritten.
- [`area-index-template.md`](area-index-template.md) — the shape a per-area (or source-area) `index.md` follows: state, contents, and the `okf:concepts` marker.

## The bundle

The **repository root** is the bundle root; every `*.md` outside dot-directories is an OKF document with a `type`. Reserved files per directory: `index.md` (navigable table of contents) and `log.md` (chronological provenance). Everything else `*.md` is a concept document.

## Incremental conversion workflow

Concept documents are written **on demand**, the first time a source is analyzed — never in a bulk preprocessing pass. When analyzing a source:

1. Check for an existing concept doc next to it (mirrored path, e.g. `src/foo.md` describes `src/foo/`). **If it exists and covers what you need, read it instead of re-reading the raw source.** That is the whole point — analyze once.
2. If not, analyze the source and write a concept doc from [`concept-template.md`](concept-template.md), placed as a sibling of the source it describes.
3. Add a one-line pointer under the `<!-- okf:concepts -->` marker in the relevant `index.md`.

Consumers must be permissive (per the OKF spec): missing concept docs, unknown `type` values, and broken links are all expected while the bundle is partial. That is why `check.py` is advisory and exits 0 by default.

## Session discipline

The knowledge layer only stays useful if results land in it as they are produced. [`resume.md`](resume.md) and [`checkpoint.md`](checkpoint.md) are the two procedures that enforce that, written to be followed by any agent in any harness (Claude Code exposes them as `/okf-resume` and `/okf-checkpoint`).
