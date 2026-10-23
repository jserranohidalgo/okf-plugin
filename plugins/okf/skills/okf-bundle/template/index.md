---
type: Index
title: <PROJECT-NAME>
description: Root OKF entry point for the <PROJECT-NAME> repository.
resource: /
tags: [index, okf]
timestamp: <YYYY-MM-DD>
---

# <PROJECT-NAME>

This repository is an [Open Knowledge Format](https://github.com/GoogleCloudPlatform/knowledge-catalog/blob/main/okf/SPEC.md) bundle. `<One sentence on the repo's purpose.>`

This `index.md` is the machine-navigable entry point. The bundle root is the repository root; every `*.md` outside dot-directories is an OKF document.

## Where to start

- [README.md](/README.md) — the purpose and the approach, and orientation for a human reader.
- [AGENTS.md](/AGENTS.md) — how to work in this repo: the conventions and the workflow, for agents.

Current state and next actions live in [Roadmap.md](/Roadmap.md) and [ToDo.md](/ToDo.md); the two files above say when to read which.

## Knowledge base

`<One line per area of the bundle, each with its own index.md where useful. Delete/adjust to match your layout.>`

- [`<area>/`](/<area>/index.md) — `<what lives here>`.
- [`<source-area>/`](/<source-area>/index.md) — the OKF sub-bundle over `<the raw source archive>`; has its own index, provenance log and concept docs.

## Bundle conventions

- **Reserved files:** `index.md` (this file / per-directory tables of contents) and `log.md` (chronological provenance). Every other `*.md` is a **concept document** carrying a `type` in its frontmatter.
- **Outside the knowledge layer:** dot-directories hold tooling and VCS state, not knowledge — `.git/`, `.okf/` (OKF tooling: hooks, installer, templates), and any harness config. OKF consumers should ignore them.
- **Provenance:** file additions under the watched area are logged automatically to `log.md` by the `.okf/hooks/pre-commit` git hook (install once per clone with `sh .okf/install.sh`).

Per the OKF spec, consumption is permissive: missing concept docs, unknown `type` values, broken links, and partial indexes are all expected while the bundle grows.
