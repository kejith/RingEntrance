#!/usr/bin/env python3
"""Privacy scanner for public repositories.

Scans staged changes (--staged, used by the pre-commit hook) or all tracked and untracked-but-not-ignored
files (--all, used by `just check`) for private home paths, private keys, webhook URLs and the private
literals listed one per line in ~/.config/privacy/literals.txt (override with PRIVACY_LITERALS=<file>).
The literals file exists only on the developer's machine; in CI only the generic patterns run.
"""
from __future__ import annotations

import argparse
import os
import pathlib
import re
import subprocess
import sys

GENERIC_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("Windows user path", re.compile(r"(?:[A-Za-z]:\\|/mnt/[a-z]/)Users[\\/](?!<|YourName|example|runneradmin|Default|Public)[A-Za-z0-9._-]+", re.I)),
    ("Linux home path", re.compile(r"/home/(?!<|user|runner|example)[a-z_][a-z0-9_-]{1,31}/")),
    ("WSL UNC path", re.compile(r"\\\\wsl(?:\.localhost|\$)\\[^\s\"'`]+", re.I)),
    ("Discord webhook URL", re.compile(r"https://(?:canary\.|ptb\.)?discord(?:app)?\.com/api/webhooks/\d+/[A-Za-z0-9_-]+")),
    ("Slack webhook URL", re.compile(r"https://hooks\.slack\.com/services/[A-Za-z0-9/]+")),
    ("Private key header", re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----")),
    ("GitHub token", re.compile(r"\b(?:ghp|gho|ghs|ghu|github_pat)_[A-Za-z0-9_]{20,}")),
]

# Files that legitimately contain the patterns themselves.
SELF_SKIP = {"scripts/privacy_check.py"}


def load_literals() -> list[tuple[str, re.Pattern[str]]]:
    path = pathlib.Path(os.environ.get("PRIVACY_LITERALS", "~/.config/privacy/literals.txt")).expanduser()
    if not path.is_file():
        return []
    patterns = []
    for line in path.read_text(encoding="utf-8", errors="ignore").splitlines():
        lit = line.strip()
        if lit and not lit.startswith("#"):
            # Whole-word match; the label never repeats the literal, so output stays safe to paste.
            patterns.append(("private literal from " + path.name, re.compile(r"(?<![\w.@-])" + re.escape(lit) + r"(?![\w@-])")))
    return patterns


def git_lines(repo: pathlib.Path, args: list[str]) -> list[str]:
    res = subprocess.run(["git", "-C", str(repo), *args], capture_output=True, text=True, check=False)
    return [line for line in res.stdout.splitlines() if line] if res.returncode == 0 else []


def scan(rel: str, content: str, patterns: list[tuple[str, re.Pattern[str]]]) -> list[str]:
    hits = []
    for lineno, line in enumerate(content.splitlines(), 1):
        for label, rx in patterns:
            if rx.search(line):
                hits.append(f"{rel}:{lineno}: [{label}]")
    return hits


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--repo", default=".", help="repository root (default: current directory)")
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--staged", action="store_true", help="scan staged files only")
    mode.add_argument("--all", action="store_true", help="scan all tracked and unignored files")
    args = ap.parse_args()

    repo = pathlib.Path(args.repo).resolve()
    patterns = GENERIC_PATTERNS + load_literals()
    findings: list[str] = []

    if args.staged:
        for rel in git_lines(repo, ["diff", "--cached", "--name-only", "--diff-filter=ACMR"]):
            if rel in SELF_SKIP:
                continue
            blob = subprocess.run(["git", "-C", str(repo), "show", f":{rel}"], capture_output=True, check=False)
            if blob.returncode == 0 and b"\x00" not in blob.stdout[:4096]:
                findings += scan(rel, blob.stdout.decode("utf-8", errors="ignore"), patterns)
    else:
        for rel in git_lines(repo, ["ls-files", "--cached", "--others", "--exclude-standard"]):
            fp = repo / rel
            if rel in SELF_SKIP or not fp.is_file():
                continue
            raw = fp.read_bytes()
            if b"\x00" not in raw[:4096]:
                findings += scan(rel, raw.decode("utf-8", errors="ignore"), patterns)

    if findings:
        print(f"Privacy check FAILED in {repo.name} ({len(findings)} match(es)):", file=sys.stderr)
        for item in findings[:40]:
            print(f"  {item}", file=sys.stderr)
        if len(findings) > 40:
            print(f"  ... and {len(findings) - 40} more", file=sys.stderr)
        return 1
    print(f"Privacy check OK ({repo.name}, {'staged files' if args.staged else 'all files'})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
