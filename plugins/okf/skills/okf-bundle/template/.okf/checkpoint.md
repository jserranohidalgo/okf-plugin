# Session checkpoint

Run this before you stop working, every session. Its purpose: leave the repository in a state a **fresh session with no memory of this one** can resume from by reading two files. Harness-neutral — any agent can follow it, and a human can too.

Every step is idempotent. Skip a step only when it genuinely does not apply.

1. **Survey what changed.** `git status --short` and `git diff --stat`. Note which files you touched and which you only read.

2. **Find the results that exist only in the conversation.** Ask, concretely: *what did we establish this session that a reader of this repository could not recover?* Analyses, findings, conclusions, the reasoning behind a choice, and dead ends worth not repeating. For each one, write it to the document it belongs to — a concept doc sibling to the source it analyzes, otherwise a document in the area serving the goal it belongs to. Write the **full** result, not a summary of it: if the conversation is richer than the file, the file is wrong and the next session pays for it. Write it to the repository, never to a harness's own memory feature: a fresh session in another tool, or another person, must be able to find it. This step is the whole point of the checkpoint; the rest is bookkeeping.

3. **Write down anything that was *decided*.** If this session settled a question where another answer was genuinely defensible, that is a decision record, not a ToDo entry and not a Roadmap paragraph: a new numbered file from [`decision-template.md`](decision-template.md) — context as it stood, the decision, **the alternatives rejected and why**, the consequences. Written once, never revised; superseded later by a higher number. Skip this step if the repository has no `decisions/` area, unless it is time to start one.

4. **Update [`ToDo.md`](../ToDo.md).** Move finished items to **Done** with today's date. Add the pending items this session revealed, each naming where its result will land. Drop items that are no longer wanted — and if that reflects a change of direction rather than a change of mind about a task, say so in the Roadmap.

5. **Rewrite the `Resume here` line.** One sentence naming the current focus and the next concrete action, plus the document to read first; stamp today's date. Write it for someone who was not here. This is the single highest-value line in the repository — do not leave it stale, and do not use it to summarize the session.

6. **Update [`Roadmap.md`](../Roadmap.md)** for any goal whose state changed: adjust its **State** and **Remaining**, and link the documents written in step 2. Keep it an overview — no tasks, no motivation, and no result text that belongs in a document of its own.

7. **Register new concept docs** under the `<!-- okf:concepts -->` marker of the relevant `index.md`, and add the area to the root [`index.md`](../index.md) if it is new.

8. **Run the checks:** `python3 .okf/check.py`. Fix what is cheap to fix; add anything else to `ToDo.md`. The checks are advisory — a partial bundle is expected.

9. **Commit.** The pre-commit hook stamps provenance for newly added files in `log.md`.

10. **Push, and confirm it landed:** `sh .okf/sync-check.sh` must report the bundle in step with its remote. A checkpoint that stays on one machine is not a checkpoint for a session anywhere else: it resumes from the remote, and silently forks the history. If the repository has no remote, or pushing is not yours to do, say so in your report instead of skipping the step quietly.
