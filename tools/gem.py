#!/usr/bin/env python3
"""Run one bounded Gemini worker through the official Antigravity CLI (agy).

    gem.py [--dir PATH] [--model auto|helium|hydrogen] [--effort low|medium]
           [--read-only] [--timeout MIN] (--brief FILE | -)
    gem.py status
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import secrets
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

MODELS = {"helium": "gemini-helium-{}", "hydrogen": "gemini-4-hydrogen-{}"}
EXIT_QUOTA = 75
EXIT_TIMEOUT = 124

PREFIX = """Rules for this task:
- Do not delegate and do not start subagents.
- Stay inside the files named in the brief and inside this workspace.
- Do not publish, upload or use Open Cloud.
- Report the commands you ran and their real output.

Task:
"""

# Matched only against agy's error output, never against the worker's answer.
QUOTA_RE = re.compile(
    r"RESOURCE_EXHAUSTED|quota (limit )?(reached|exhausted|exceeded)|reached your .{0,40}quota"
    r"|exhausted your capacity|\b429\b",
    re.I,
)
UNAVAILABLE_RE = re.compile(
    r"MODEL_UNAVAILABLE|is not recognized as a known model|unknown model|failed to resolve model"
    r"|model.{0,60}(unavailable|not available|not found|not supported)"
    r"|not (available|included|supported).{0,30}(plan|tier)|upgrade your plan|/upgrade to unlock",
    re.I,
)


def die(message: str, code: int = 1) -> None:
    print(f"gem: {message}", file=sys.stderr)
    raise SystemExit(code)


def run(cmd: list[str], **kwargs) -> subprocess.CompletedProcess:
    return subprocess.run(
        cmd, capture_output=True, text=True, encoding="utf-8", errors="replace",
        stdin=subprocess.DEVNULL, **kwargs,
    )


def find_agy() -> str:
    return shutil.which("agy") or die("agy (Antigravity CLI) is not on PATH")


def list_models(agy: str) -> dict[str, str]:
    """slug -> label, as printed by `agy models`."""
    result = run([agy, "models"], timeout=120)
    if result.returncode != 0:
        output = result.stderr + result.stdout
        if QUOTA_RE.search(output):
            quota_exit(agy)
        die(f"`agy models` failed: {output.strip()}")
    models = {}
    for line in result.stdout.splitlines():
        slug, _, label = line.strip().partition("\t")
        if slug.startswith(("gemini-", "claude-")):
            models[slug] = label.strip()
    return models


def quota_exit(agy: str) -> None:
    print("gem: Gemini quota is exhausted. Do not retry: Claude should do this task itself, "
          "or wait for the reset.", file=sys.stderr)
    try:
        usage = run([agy, "usage"], timeout=60).stdout
    except (OSError, subprocess.TimeoutExpired):
        usage = ""
    rows = [line.split("\t") for line in usage.splitlines() if line.startswith("Gemini")]
    empty = [row for row in rows if len(row) > 2 and row[2].strip() == "0%"]
    for row in empty or rows:
        print("gem: " + "  ".join(cell.strip() for cell in row if cell.strip()), file=sys.stderr)
    if not rows:
        print("gem: reset time unavailable (run `agy usage`)", file=sys.stderr)
    raise SystemExit(EXIT_QUOTA)


def git(directory: Path, *args: str) -> subprocess.CompletedProcess:
    return run(["git", "-C", str(directory), *args])


def workspace_state(directory: Path) -> tuple[str, dict[str, tuple[str, str]]] | None:
    """(HEAD, {path: (git status code, content hash)}), or None outside a git repo."""
    if not shutil.which("git"):
        return None
    top = git(directory, "rev-parse", "--show-toplevel")
    if top.returncode != 0:
        return None
    root = Path(top.stdout.strip())
    fields = iter(git(directory, "status", "--porcelain", "-z", "-uall").stdout.split("\0"))
    files = {}
    for field in fields:
        if not field:
            continue
        code, name = field[:2], field[3:]
        if "R" in code or "C" in code:
            next(fields, None)  # the original name
        try:
            digest = hashlib.sha256((root / name).read_bytes()).hexdigest()
        except OSError:
            digest = ""
        files[name] = (code, digest)
    return git(directory, "rev-parse", "HEAD").stdout.strip(), files


def print_changes(before, after) -> None:
    print("\n--- git status changes ---")
    old, new = before[1], after[1]
    lines = [f"HEAD moved: {before[0]} -> {after[0]}"] if before[0] != after[0] else []
    for name in sorted(old.keys() | new.keys()):
        if old.get(name) == new.get(name):
            continue
        if name not in new:
            lines.append(f"no longer changed: {name}")
        elif name in old and old[name][0] == new[name][0]:
            lines.append(f"{new[name][0]} {name} (edited again)")
        else:
            lines.append(f"{new[name][0]} {name}")
    print("\n".join(lines) or "(none)")


def lock() -> object:
    """One worker at a time. The OS drops the lock if the holder dies, so it cannot go stale."""
    handle = open(Path(tempfile.gettempdir()) / "roblox-stack-gem.lock", "a+", encoding="utf-8")
    try:
        if os.name == "nt":
            import msvcrt

            handle.seek(0)
            msvcrt.locking(handle.fileno(), msvcrt.LK_NBLCK, 1)
        else:
            import fcntl

            fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        die("another Gemini worker is already running; wait for it to finish")
    return handle


def call_agy(agy: str, directory: Path, slug: str, brief: str, args) -> tuple[int, str, str]:
    """Returns (exit code, answer, error text). The brief travels in a file, not on the command line."""
    name = f".gem-brief-{secrets.token_hex(4)}.md"
    path = directory / name
    path.write_text(PREFIX + brief, encoding="utf-8")
    prompt = (f"Read the file {name} in the current workspace and carry out the task in it. "
              "Do not edit or delete that file.")
    try:
        result = run(
            [agy, "-p", prompt, "--model", slug,
             "--mode", "plan" if args.read_only else "accept-edits",
             "--output-format", "json", "--print-timeout", f"{args.timeout}m"],
            cwd=directory, timeout=args.timeout * 60 + 60,
        )
    except subprocess.TimeoutExpired:
        return EXIT_TIMEOUT, "", f"worker exceeded {args.timeout} minutes and was stopped"
    finally:
        path.unlink(missing_ok=True)

    try:
        data = json.loads(result.stdout)
        answer = str(data.get("response") or "")
        ok = result.returncode == 0 and data.get("status") == "SUCCESS" and answer.strip()
        error = str(data.get("error") or "")
    except (json.JSONDecodeError, AttributeError):
        answer, error = "", result.stdout
        ok = False
    if ok:
        return 0, answer, ""
    errors = "\n".join(part.strip() for part in (error, result.stderr) if part.strip())
    return result.returncode or 1, answer, errors or "agy returned no answer"


def work(args) -> int:
    directory = Path(args.dir).resolve()
    if not directory.is_dir():
        die(f"not a directory: {directory}")
    if args.brief is None and args.stdin != "-":
        die("give the brief with --brief FILE, or - to read stdin", 2)
    if args.brief in (None, "-"):
        brief = sys.stdin.buffer.read().decode("utf-8-sig", errors="replace")
    else:
        brief = Path(args.brief).read_text(encoding="utf-8-sig")
    if not brief.strip():
        die("the brief is empty", 2)

    agy = find_agy()
    handle = lock()  # released when the process exits
    available = list_models(agy)
    families = ["helium", "hydrogen"] if args.model == "auto" else [args.model]
    slugs = [MODELS[f].format(args.effort) for f in families]
    slugs = [s for s in slugs if s in available]
    if not slugs:
        die(f"no allowed Gemini model is available for effort {args.effort} "
            f"(asked for: {args.model}); see `gem.py status`")

    before = workspace_state(directory)
    for index, slug in enumerate(slugs):
        print(f"gem: using {slug}", file=sys.stderr, flush=True)
        code, answer, errors = call_agy(agy, directory, slug, brief, args)
        if code == 0:
            break
        if QUOTA_RE.search(errors):
            report(answer, before, directory)
            quota_exit(agy)
        if index + 1 < len(slugs) and code != EXIT_TIMEOUT and UNAVAILABLE_RE.search(errors):
            # Outside git nothing proves the workspace is untouched, so only retry a read-only run.
            unchanged = args.read_only if before is None else workspace_state(directory) == before
            if unchanged:
                print(f"gem: {slug} is unavailable; retrying once with {slugs[index + 1]}",
                      file=sys.stderr, flush=True)
                continue
            print("gem: not retrying: the workspace may have changed", file=sys.stderr)
        break

    report(answer, before, directory)
    if code != 0:
        print(f"gem: worker failed: {errors}", file=sys.stderr)
    return code


def report(answer: str, before, directory: Path) -> None:
    if answer.strip():
        print(answer.strip())
    if before is not None:
        print_changes(before, workspace_state(directory))
    sys.stdout.flush()


def status() -> int:
    agy = find_agy()
    for slug, label in list_models(agy).items():
        if "helium" in slug or "hydrogen" in slug:
            print(f"{slug}\t{label}")
    usage = run([agy, "usage"], timeout=120)
    print(usage.stdout.strip() or usage.stderr.strip())
    return usage.returncode


def main(argv: list[str] | None = None) -> int:
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8", errors="replace")
    argv = sys.argv[1:] if argv is None else argv
    if argv == ["status"]:
        return status()
    parser = argparse.ArgumentParser(description="Run one bounded Gemini worker through agy.",
                                     epilog="`gem.py status` shows models and quota.")
    parser.add_argument("stdin", nargs="?", choices=["-"], help="read the brief from stdin")
    parser.add_argument("--brief", help="brief file, or - for stdin")
    parser.add_argument("--dir", default=".", help="workspace (default: current directory)")
    parser.add_argument("--model", choices=["auto", *MODELS], default="auto")
    parser.add_argument("--effort", choices=["low", "medium"], default="medium")
    parser.add_argument("--read-only", action="store_true", help="plan mode, no edits")
    parser.add_argument("--timeout", type=int, default=15, help="minutes (default 15)")
    args = parser.parse_args(argv)
    if args.timeout < 1:
        parser.error("--timeout must be at least 1")
    return work(args)


if __name__ == "__main__":
    sys.exit(main())
