#!/usr/bin/env python3
"""OKF bundle checks — advisory by default.

    python3 .okf/check.py            # report findings, exit 0
    python3 .okf/check.py --strict   # exit 1 if anything was reported (CI)

Per the OKF spec, consumption is permissive: a partial bundle — missing concept
docs, unknown types, broken links — is the normal state of an incrementally
built knowledge layer. These checks exist to keep a growing bundle honest, not
to gate work. Nothing here rejects or repairs the bundle.
"""

import os
import re
import subprocess
import sys

SKIP_DIRS = {"node_modules", "target", "build", "dist", "vendor", "__pycache__"}
RESERVED = {"index.md", "log.md"}                  # per-directory OKF files
POINTERS = {"CLAUDE.md", "GEMINI.md", "QWEN.md"}   # harness config, not knowledge

LINK = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")
COMMENT = re.compile(r"<!--.*?-->", re.S)
PLACEHOLDER = re.compile(r"<[A-Za-z0-9][^<>\n]{0,120}>")
RESUME = re.compile(r"\*\*Resume here \((\d{4}-\d{2}-\d{2})\)")
RESUME_LINE = re.compile(r"\*\*Resume here \(")
STEERING = ("README.md", "Roadmap.md", "ToDo.md", "AGENTS.md", "index.md")


def git(*args):
    try:
        out = subprocess.run(["git", *args], capture_output=True, text=True, check=True)
        return out.stdout.strip()
    except (OSError, subprocess.CalledProcessError):
        return ""


def markdown_files(base):
    for dirpath, dirnames, filenames in os.walk(base):
        dirnames[:] = sorted(d for d in dirnames if not d.startswith(".") and d not in SKIP_DIRS)
        for name in sorted(filenames):
            if name.endswith(".md"):
                yield os.path.join(dirpath, name)


def read(path):
    try:
        with open(path, encoding="utf-8") as fh:
            return fh.read()
    except (OSError, UnicodeDecodeError):
        return ""


def frontmatter_type(text):
    if not text.startswith("---"):
        return None
    end = text.find("\n---", 3)
    if end == -1:
        return None
    match = re.search(r"^type:[ \t]*(\S.*)$", text[3:end], re.M)
    return match.group(1).strip() if match else None


def link_target(link, base, filedir):
    """Resolve a markdown link to a path, or None if it is not ours to check."""
    if "://" in link or link.startswith(("mailto:", "#", "<")):
        return None
    path = link.split("#", 1)[0].split("?", 1)[0]
    if not path or PLACEHOLDER.search(path):
        return None
    if path.startswith("/"):
        return os.path.normpath(os.path.join(base, path.lstrip("/")))
    return os.path.normpath(os.path.join(filedir, path))


def clip(stub, width=44):
    return stub if len(stub) <= width else stub[:width - 1] + "…>"


def main():
    strict = "--strict" in sys.argv[1:]
    base = git("rev-parse", "--show-toplevel") or os.getcwd()
    files = list(markdown_files(base))
    texts = {path: read(path) for path in files}
    # Links inside HTML comments are examples and instructions, not links.
    bodies = {path: COMMENT.sub("", text) for path, text in texts.items()}

    def rel(path):
        return os.path.relpath(path, base)

    findings = []

    def report(check, detail):
        findings.append((check, detail))

    # 1. Every non-reserved, non-pointer *.md is a concept doc and needs a type.
    for path, text in texts.items():
        name = os.path.basename(path)
        if name in RESERVED or name in POINTERS:
            continue
        if frontmatter_type(text) is None:
            report("missing type", f"{rel(path)} — no `type` in frontmatter")

    # 2. Links that point at nothing.
    for path, text in bodies.items():
        filedir = os.path.dirname(path)
        for link in LINK.findall(text):
            target = link_target(link, base, filedir)
            if target and not os.path.exists(target):
                report("broken link", f"{rel(path)} → {link}")

    # 3. Concept docs below the root that no index.md points at.
    indexed = set()
    for path, text in bodies.items():
        if os.path.basename(path) != "index.md":
            continue
        filedir = os.path.dirname(path)
        for link in LINK.findall(text):
            target = link_target(link, base, filedir)
            if target:
                indexed.add(target)
    for path in texts:
        name = os.path.basename(path)
        if name in RESERVED or name in POINTERS or os.path.dirname(path) == base:
            continue
        if path not in indexed:
            report("unregistered", f"{rel(path)} — not linked from any index.md")

    # 4. A resume point that has fallen behind the work.
    todo = os.path.join(base, "ToDo.md")
    if todo in texts:
        match = RESUME.search(texts[todo])
        if not match:
            # An unfilled date is the placeholder check's business, not ours.
            if not RESUME_LINE.search(texts[todo]):
                report("resume point", "ToDo.md — no `**Resume here (YYYY-MM-DD):**` line")
        else:
            last = git("log", "-1", "--date=short", "--format=%cd")
            if re.fullmatch(r"\d{4}-\d{2}-\d{2}", last) and match.group(1) < last:
                report("resume point",
                       f"ToDo.md — stamped {match.group(1)}, last commit {last}: "
                       "checkpoint before you stop")

    # 5. Scaffold placeholders never filled in.
    for name in STEERING:
        path = os.path.join(base, name)
        text = texts.get(path)
        if not text:
            continue
        stubs = {m.group(0) for m in PLACEHOLDER.finditer(text)}
        if stubs:
            shown = ", ".join(clip(stub) for stub in sorted(stubs)[:3])
            more = f" (+{len(stubs) - 3} more)" if len(stubs) > 3 else ""
            report("placeholder", f"{name} — {len(stubs)} unfilled: {shown}{more}")

    if not findings:
        print(f"okf check: {len(files)} documents, nothing to report.")
        return 0

    width = max(len(check) for check, _ in findings)
    order = ["missing type", "broken link", "unregistered", "resume point", "placeholder"]
    for check in order:
        group = [detail for name, detail in findings if name == check]
        for detail in group:
            print(f"{check.rjust(width)}  {detail}")
    print(f"\nokf check: {len(findings)} finding(s) across {len(files)} documents. "
          "Advisory — a partial bundle is expected.")
    return 1 if strict else 0


if __name__ == "__main__":
    sys.exit(main())
