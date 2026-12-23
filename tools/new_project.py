#!/usr/bin/env python3
"""Scaffold a Rojo + strict Luau project and run its checks: new_project.py <dir> [name]"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

# Same relative place in the repo (tools/) and when installed (~/.agents/bin/).
SKILL = Path(__file__).resolve().parent.parent / "skills" / "roblox-gamedev"


def fail(message: str, code: int = 1) -> None:
    print(f"ERROR: {message}", file=sys.stderr)
    raise SystemExit(code)


def has_identity(target: Path) -> bool:
    for key, env in (("user.name", "NAME"), ("user.email", "EMAIL")):
        configured = subprocess.run(["git", "-C", str(target), "config", key], capture_output=True)
        if configured.returncode != 0 and not all(
            os.environ.get(f"GIT_{who}_{env}") for who in ("AUTHOR", "COMMITTER")
        ):
            return False
    return True


def main(argv: list[str]) -> int:
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8", errors="replace")
    if not 1 <= len(argv) <= 2 or argv[0] in ("-h", "--help"):
        print("Usage: new_project.py <target-dir> [project-name]", file=sys.stderr)
        return 2
    target = Path(argv[0]).expanduser().resolve()
    template = SKILL / "templates" / "rojo-project"
    if not template.is_dir():
        fail(f"template directory not found: {template}")
    if target.exists() and not target.is_dir():
        fail(f"target exists and is not a directory: {target}")
    if target.is_dir() and any(target.iterdir()):
        fail(f"target directory is not empty: {target}")
    if not shutil.which("git"):
        fail("git is not on PATH")

    name = argv[1] if len(argv) == 2 else target.name
    slug = re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-") or "roblox-project"
    shutil.copytree(template, target, dirs_exist_ok=True,
                    ignore=shutil.ignore_patterns("__pycache__", ".DS_Store"))
    if not (target / "roblox.d.luau").is_file():
        shutil.copyfile(SKILL / "defs" / "roblox.d.luau", target / "roblox.d.luau")
    for path in target.rglob("*"):
        if not path.is_file():
            continue
        try:
            data = path.read_bytes()
            data.decode("utf-8")
        except UnicodeDecodeError:
            continue
        updated = data.replace(b"__PROJECT_NAME__", name.encode()).replace(
            b"__PROJECT_SLUG__", slug.encode())
        if updated != data:
            path.write_bytes(updated)

    def git(*args: str) -> None:
        if subprocess.run(["git", "-C", str(target), *args]).returncode != 0:
            fail(f"git {args[0]} failed in {target}")

    git("init", "-q")
    git("add", "-A")
    if has_identity(target):
        git("commit", "-q", "-m", f"Initial scaffold for {name}")
    else:
        print("Skipped the initial commit: git has no user identity. Set user.name and "
              "user.email with `git config`, then commit.")
    print(f"Scaffolded '{name}' ({slug}) at {target}", flush=True)
    return subprocess.run([sys.executable, str(target / "scripts" / "check.py")]).returncode


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
