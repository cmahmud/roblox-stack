#!/usr/bin/env python3
"""Build, lint, format-check, typecheck and test this project."""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SENTINEL = "RBX_TEMPLATE_EXPECTED_CONTROL_FAILURE"
SUMMARY: list[str] = []


def finish(code: int) -> None:
    print("\n=== Check Summary ===")
    for line in SUMMARY:
        print(f"  {line}")
    raise SystemExit(code)


def run(command: list[str], capture: bool = False) -> subprocess.CompletedProcess:
    sys.stdout.flush()
    tool = shutil.which(command[0])
    if not tool:
        print(f"ERROR: {command[0]} is not on PATH (versions are pinned in rokit.toml)",
              file=sys.stderr)
        return subprocess.CompletedProcess(command, 127, "")
    return subprocess.run(
        [tool, *command[1:]], cwd=ROOT, text=True, encoding="utf-8", errors="replace",
        stdout=subprocess.PIPE if capture else None,
        stderr=subprocess.STDOUT if capture else None,
    )


def step(label: str, command: list[str]) -> None:
    print(f"-> {label}")
    passed = run(command).returncode == 0
    SUMMARY.append(f"{'PASS' if passed else 'FAIL'}: {label}")
    if not passed:
        finish(1)


def test_command(test: str) -> tuple[str, list[str]]:
    """rbx-headless when installed, otherwise Lune. The tests run under both."""
    path = str(ROOT / "tests" / test)
    if shutil.which("rbx-headless"):
        return "rbx-headless", ["rbx-headless", "--empty", "--plain", "--jobs", "2",
                                "--heap-mib", "128", "--timeout", "15", path]
    return "lune", ["lune", "run", path]


def main() -> None:
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8", errors="replace")
    defs = os.environ.get("ROBLOX_DEFS") or str(ROOT / "roblox.d.luau")
    if not Path(defs).is_file():
        print("ERROR: roblox.d.luau not found. Set ROBLOX_DEFS or place roblox.d.luau in the "
              "project root.", file=sys.stderr)
        raise SystemExit(1)
    (ROOT / "build").mkdir(exist_ok=True)

    step("rojo build", ["rojo", "build", "default.project.json", "-o", "build/place.rbxlx"])
    step("rojo sourcemap", ["rojo", "sourcemap", "default.project.json", "-o", "sourcemap.json"])
    step("stylua --check", ["stylua", "--syntax", "Luau", "--check", "src", "tests"])
    step("selene", ["selene", "src"])
    step("luau-lsp analyze", ["luau-lsp", "analyze", "--platform=roblox", f"--definitions={defs}",
                              "--sourcemap=sourcemap.json", "src"])

    runner, command = test_command("pass.test.luau")
    step(f"{runner} pass test", command)

    runner, command = test_command("control_fail.test.luau")
    print(f"-> {runner} negative control (expected failure)")
    result = run(command, capture=True)
    if result.returncode != 0 and SENTINEL in result.stdout:
        print("  (failed as expected)")
        SUMMARY.append(f"PASS: {runner} negative control failed as expected")
    else:
        print(result.stdout, file=sys.stderr)
        problem = ("unexpectedly passed" if result.returncode == 0
                   else "failed without the expected sentinel")
        SUMMARY.append(f"FAIL: {runner} negative control {problem}")
        finish(1)

    lint = Path.home() / ".agents" / "skill-packs" / "roblox-luau-lint" / "scripts" / "luau_lint.py"
    if lint.is_file():
        step("roblox-luau-lint", [sys.executable, "-I", str(lint), str(ROOT)])
    else:
        print(f"-> roblox-luau-lint (not installed at {lint}; skipped)")
        SUMMARY.append("SKIP: roblox-luau-lint (not installed)")
    finish(0)


if __name__ == "__main__":
    main()
