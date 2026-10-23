# okf-plugin

A [Claude Code](https://claude.com/claude-code) [plugin marketplace](https://code.claude.com/docs/en/plugin-marketplaces) with a single plugin, `okf`, for working with [Open Knowledge Format](https://github.com/GoogleCloudPlatform/knowledge-catalog/blob/main/okf/SPEC.md) knowledge bundles.

## Install

Inside a Claude Code session:

```
/plugin marketplace add jserranohidalgo/okf-plugin
/plugin install okf@jserranohidalgo
```

To pick up later changes: `/plugin update okf`.

## `okf`

Sets a repository up as an Open Knowledge Format knowledge bundle — markdown with frontmatter, versioned alongside the material it describes, with the repository root as the bundle root. It installs an `AGENTS.md` that any agent reads first, `README`/`Roadmap`/`ToDo` steering files that each answer exactly one question, playbooks for opening and closing a session, a concept-document template, an advisory bundle checker, and a git hook that records provenance as files are added.

The point of all that is two things. The repository works the same in Claude Code, Codex or Copilot, because everything an agent needs is plain markdown committed next to the code. And a new session gets oriented from two files instead of re-reading sources or re-deriving analysis someone already paid for — which only holds if results are written down as they are produced, so the scaffold makes that a step rather than a good intention.

For the same reason, nothing is kept in a harness's own memory feature. `AGENTS.md` rules it out as a place to write and as a source to read, because no other tool and no other person can see it. With `--harness=claude` the installer also switches off Claude Code's auto-memory for the project.

**Which repositories it suits.** The full scaffold assumes a *project*: a goal, a trajectory, and one person working at a time. That is what the `Roadmap`/`ToDo` steering and the resume point built on it are for. Other shapes take less of it — a collection of independent units, like a plugin marketplace or a monorepo of libraries, takes the core and leaves the root `Roadmap`/`ToDo` out; a repo a team works in every day keeps the rest but drops `ToDo`, the issue tracker already doing that job; and a repo that accumulates artifacts rather than knowledge, where nothing would ever be re-derived, needs none of it. The skill applies those tests before scaffolding anything.

| Skill | What it does |
| --- | --- |
| `okf-bundle` | The scaffold itself: copies the templates, fills them in from what the repo and the user already say, configures and installs the provenance hook, and reports what the checker still flags. |

| Command | What it does |
| --- | --- |
| `/okf-resume` | Orients a new session from the bundle's resume point before it touches anything. |
| `/okf-checkpoint` | Ends a session: persists results, updates `Roadmap`/`ToDo`, leaves the next resume point. |

Both commands are thin pointers at `.okf/resume.md` and `.okf/checkpoint.md` inside the target repo — the procedures live in the bundle, so a Codex or Copilot session follows the same steps.

## Other agents

Nothing here depends on Claude Code once a repository is scaffolded: `AGENTS.md` and `.okf/` are plain files. Codex, Mistral Vibe and other agents that read `AGENTS.md` work in the same bundle; tell them to follow `.okf/resume.md` at the start of a session and `.okf/checkpoint.md` at the end. `sh .okf/install.sh --harness=copilot,gemini,cursor` adds pointer files for harnesses that do not read `AGENTS.md` natively.

## Provenance

This plugin is published from Habla Computing's internal plugin marketplace. This copy corresponds to `okf` 1.2.0.
