# Session resume

How to pick up work in this repository at the start of a session. Harness-neutral. The counterpart of [`checkpoint.md`](checkpoint.md), which is what makes this cheap.

1. **Check the clone against its remote:** `sh .okf/sync-check.sh`. It fast-forwards the bundle when that is safe and reports everything else. If it says the clone has **diverged**, or is behind and could not be fast-forwarded, integrate the remote *before* reading further — the resume point you are about to read may be days stale, and every commit made on top of it makes the merge worse. A harness may already have run it at session start (`install.sh --harness=claude` wires it); then read its output instead of running it again.
2. **Read [`ToDo.md`](../ToDo.md)**, the `Resume here` line first. That is the current focus and the next concrete action.
3. **Read [`Roadmap.md`](../Roadmap.md)** — specifically the state of the goal that focus belongs to.
4. **Read the documents those two point at**, and nothing else yet.
5. **Do not re-derive what has already been established.** Before reading any raw source, look for an existing concept doc beside it and check the relevant `index.md`. Analysis in this repository is done once and committed; if you find yourself re-analyzing, you are reading the wrong file. Recollections that a harness carries over from earlier sessions (auto-memory and the like) are not a source: if something is not in the repository, it is not established.
6. **Report your orientation before doing work** — three or four lines: whether the clone is in step with its remote, where the project stands, what you understand the next action to be, and which documents you read. This is where a stale or wrong resume point gets caught.
7. **If the resume point is missing, stale, or contradicts the working tree,** say so. Reconstruct from `git log`, the ToDo **Done** section, and the Roadmap state lines; then fix the resume point before continuing.
