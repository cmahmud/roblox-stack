"""Offline tests: temporary homes, a local git repo as upstream and a fake agy."""
from __future__ import annotations

import contextlib
import importlib.util
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

REPO = Path(__file__).resolve().parent.parent
GEM = REPO / "tools" / "gem.py"

FAKE_AGY = r'''
import json, os, pathlib, sys
here = pathlib.Path(__file__).resolve().parent
cfg = json.loads((here / "config.json").read_text(encoding="utf-8"))
argv = sys.argv[1:]
if argv == ["models"]:
    print("\n".join(f"{m}\tlabel" for m in cfg["models"]))
elif argv == ["usage"]:
    print("Gemini Models\tWeekly Limit Remaining\t0%\t2026-12-26T21:54:40Z")
else:
    model = argv[argv.index("--model") + 1]
    name = argv[argv.index("-p") + 1].split()[3]
    with (here / "calls.jsonl").open("a", encoding="utf-8") as log:
        log.write(json.dumps({"argv": argv, "model": model,
                              "brief": pathlib.Path(name).read_text(encoding="utf-8")}) + "\n")
    do = cfg.get("behaviour", {}).get(model, {})
    if do.get("write"):
        pathlib.Path(do["write"]).write_text("changed\n", encoding="utf-8")
    error = do.get("error")
    print(json.dumps({"status": "ERROR" if error else "SUCCESS", "error": error or "",
                      "response": "" if error else do.get("answer", "done")}))
    sys.exit(1 if error else 0)
'''


def git(directory: Path, *args: str) -> str:
    return subprocess.run(
        ["git", "-C", str(directory), "-c", "user.name=t", "-c", "user.email=t@example.invalid",
         "-c", "core.autocrlf=false", *args],
        check=True, capture_output=True, text=True, encoding="utf-8",
    ).stdout.strip()


def write(path: Path, text: str) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")
    return path


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def snapshot(folder: Path) -> dict:
    return {p.relative_to(folder).as_posix(): p.read_bytes() if p.is_file() else None
            for p in folder.rglob("*")}


class Temp(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(ignore_cleanup_errors=True)
        self.addCleanup(temporary.cleanup)
        self.tmp = Path(temporary.name).resolve()


class InstallTests(Temp):
    def setUp(self):
        super().setUp()
        upstream = self.tmp / "upstream"
        write(upstream / "LICENSE", "MIT text\n")
        write(upstream / "skills" / "up" / "SKILL.md", "upstream skill\n")
        write(upstream / "docs" / "a.md", "doc\n")
        git(upstream, "init", "-q")
        git(upstream, "add", "-A")
        git(upstream, "commit", "-qm", "init")
        commit = git(upstream, "rev-parse", "HEAD")

        def entry(name, kind, copy, extra=False):
            return {"name": name, "repo": upstream.as_posix(), "commit": commit, "license": "MIT",
                    "kind": kind, "extra": extra,
                    "copy": [{"from": a, "to": b} for a, b in copy]}

        self.entry = entry
        self.repo = self.tmp / "repo"
        shutil.copytree(REPO / "tools", self.repo / "tools",
                        ignore=shutil.ignore_patterns("__pycache__"))
        shutil.copy2(REPO / "install.py", self.repo / "install.py")
        write(self.repo / "skills" / "local" / "SKILL.md", "run {{STACK_REPO}}/tools/gem.py\n")
        write(self.repo / "rules" / "CLAUDE.md", "claude rules {{STACK_REPO}}\n")
        write(self.repo / "rules" / "AGENTS.md", "gemini rules\n")
        write(self.repo / "overlays" / "apack" / "LOCAL-RULES.md", "local\n")
        self.packs([entry("upskill", "skill", [("skills/up", ".")]),
                    entry("apack", "pack", [("docs", "docs")]),
                    entry("bonus", "skill", [("skills/up", ".")], extra=True)])
        self.home = self.tmp / "home"
        self.home.mkdir()

    def packs(self, entries):
        write(self.repo / "packs.json", json.dumps(entries))

    def install(self, *args, code=0):
        result = subprocess.run(
            [sys.executable, str(self.repo / "install.py"), "--home", str(self.home), *args],
            capture_output=True, text=True, encoding="utf-8")
        self.assertEqual(result.returncode, code, result.stdout + result.stderr)
        return result.stdout + result.stderr

    def test_fresh_install(self):
        self.install()
        home, repo = self.home, self.repo.as_posix()
        self.assertEqual(read(home / ".agents/skills/upskill/SKILL.md"), "upstream skill\n")
        self.assertEqual(read(home / ".agents/skills/upskill/LICENSE"), "MIT text\n")
        self.assertEqual(read(home / ".agents/skill-packs/apack/docs/a.md"), "doc\n")
        self.assertTrue((home / ".agents/skill-packs/apack/LOCAL-RULES.md").is_file())
        self.assertEqual(read(home / ".agents/skills/local/SKILL.md"), f"run {repo}/tools/gem.py\n")
        for folder in (".claude/skills", ".gemini/config/skills"):
            self.assertTrue((home / folder / "upskill/SKILL.md").is_file())
            self.assertTrue((home / folder / "local/SKILL.md").is_file())
            self.assertFalse((home / folder / "apack").exists())
        self.assertIn(f"claude rules {repo}", read(home / ".claude/CLAUDE.md"))
        self.assertIn("gemini rules", read(home / ".gemini/AGENTS.md"))
        self.assertFalse((home / ".gemini/config/AGENTS.md").exists())
        self.assertEqual(json.loads(read(home / ".claude/settings.json")), {"model": "opusplan"})
        self.assertTrue((home / ".agents/bin/gem.py").is_file())
        self.assertFalse((home / ".agents/skills/bonus").exists())
        self.install("--extras")
        self.assertTrue((home / ".claude/skills/bonus/SKILL.md").is_file())

    def test_rerun_is_idempotent(self):
        self.install()
        before = snapshot(self.home)
        self.assertIn("No changes.", self.install())
        self.assertEqual(snapshot(self.home), before)

    def test_dry_run_writes_nothing(self):
        self.assertIn("would install .agents/skills/upskill", self.install("--dry-run"))
        self.assertEqual(snapshot(self.home), {})

    def test_existing_rules_and_settings_preserved(self):
        claude = write(self.home / ".claude/CLAUDE.md", "my own text\n")
        settings = write(self.home / ".claude/settings.json", '{"model": "x", "theme": "dark"}')
        self.install()
        self.assertTrue(read(claude).startswith("my own text\n\n<!-- roblox-stack:begin -->"))
        self.assertEqual(read(settings), '{"model": "x", "theme": "dark"}')
        write(self.repo / "rules" / "CLAUDE.md", "new rules\n")
        claude.write_text(read(claude) + "after\n", encoding="utf-8")
        self.install()
        text = read(claude)
        self.assertIn("new rules", text)
        self.assertNotIn("claude rules", text)
        self.assertEqual(text.count("roblox-stack:begin"), 1)
        self.assertTrue(text.startswith("my own text\n") and text.endswith("after\n"))
        backups = list((self.home / ".agents/backups").rglob("CLAUDE.md"))
        self.assertIn("my own text\n", [read(b) for b in backups])

    def test_settings_key_added_and_others_kept(self):
        settings = write(self.home / ".claude/settings.json", '{"theme": "dark"}')
        self.install()
        self.assertEqual(json.loads(read(settings)), {"theme": "dark", "model": "opusplan"})

    def test_invalid_settings_changes_nothing(self):
        write(self.home / ".claude/settings.json", "{not json")
        before = snapshot(self.home)
        self.assertIn("not valid JSON", self.install(code=1))
        self.assertEqual(snapshot(self.home), before)

    def test_foreign_skill_kept(self):
        mine = write(self.home / ".agents/skills/upskill/SKILL.md", "mine\n")
        link = write(self.home / ".claude/skills/local/SKILL.md", "also mine\n")
        self.assertIn("kept existing .agents/skills/upskill", self.install())
        self.assertEqual(read(mine), "mine\n")
        self.assertEqual(read(link), "also mine\n")
        self.install("--uninstall")
        self.assertEqual(read(mine), "mine\n")
        self.assertEqual(read(link), "also mine\n")

    def test_uninstall(self):
        claude = write(self.home / ".claude/CLAUDE.md", "my own text\n")
        settings = write(self.home / ".claude/settings.json", '{"theme": "dark"}')
        other = write(self.home / ".agents/skills/other/SKILL.md", "other\n")
        self.install()
        self.install("--uninstall")
        self.assertEqual(read(claude), "my own text\n")
        self.assertEqual(json.loads(read(settings)), {"theme": "dark"})
        self.assertEqual(read(other), "other\n")
        self.assertFalse((self.home / ".gemini/AGENTS.md").exists())
        for gone in (".agents/skills/upskill", ".agents/skills/local", ".agents/skill-packs/apack",
                     ".claude/skills/local", ".agents/bin/gem.py", ".agents/roblox-stack.json"):
            self.assertFalse(os.path.lexists(self.home / gone), gone)

    def test_changed_source_updates_with_backup(self):
        self.install()
        write(self.repo / "skills" / "local" / "SKILL.md", "v2\n")
        self.install()
        self.assertEqual(read(self.home / ".claude/skills/local/SKILL.md"), "v2\n")
        self.assertTrue(list((self.home / ".agents/backups").rglob("local/SKILL.md")))

    def test_copy_path_escape_rejected_and_other_packs_continue(self):
        outside = write(self.tmp / "secret.txt", "s")
        self.packs([self.entry("bad-from", "pack", [("../secret.txt", "x")]),
                    self.entry("bad-to", "pack", [("docs", "../../../escaped")]),
                    self.entry("missing", "pack", [("nope", ".")]),
                    self.entry("good", "pack", [("docs", ".")])])
        output = self.install(code=1)
        self.assertIn("Failed: bad-from, bad-to, missing", output)
        self.assertTrue((self.home / ".agents/skill-packs/good/a.md").is_file())
        for name in ("bad-from", "bad-to", "missing"):
            self.assertFalse((self.home / ".agents/skill-packs" / name).exists())
        self.assertFalse((self.home / "escaped").exists())
        self.assertTrue(outside.is_file())

    def load(self):
        spec = importlib.util.spec_from_file_location("install_under_test", self.repo / "install.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def test_symlink_leaving_source_not_copied(self):
        source = self.tmp / "source"
        write(source / "real.md", "ok")
        write(self.tmp / "secret.txt", "s")
        try:
            (source / "leak").symlink_to(self.tmp / "secret.txt")
        except OSError:
            self.skipTest("symlinks not permitted")
        with contextlib.redirect_stdout(io.StringIO()):
            self.load().copy_tree(source, self.tmp / "dest", source)
        self.assertEqual(sorted(p.name for p in (self.tmp / "dest").iterdir()), ["real.md"])

    def test_copy_fallback_without_symlinks(self):
        """Simulates Windows without the symlink privilege."""
        module = self.load()
        with mock.patch.object(Path, "symlink_to", side_effect=OSError), \
                contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(module.main(["--home", str(self.home)]), 0)
            exposed = self.home / ".claude/skills/local"
            self.assertFalse(exposed.is_symlink())
            write(self.repo / "skills" / "local" / "SKILL.md", "v2\n")
            self.assertEqual(module.main(["--home", str(self.home)]), 0)
            self.assertEqual(read(exposed / "SKILL.md"), "v2\n")
            self.assertEqual(module.main(["--home", str(self.home), "--uninstall"]), 0)
        self.assertFalse(exposed.exists())

    def test_git_never_gets_the_long_path_prefix(self):
        module = self.load()
        done = subprocess.CompletedProcess([], 0, "", "")
        for given, expected in (("\\\\?\\C:\\t\\r0", "C:\\t\\r0"),
                                ("\\\\?\\UNC\\srv\\s\\r0", "\\\\srv\\s\\r0")):
            with mock.patch.object(module.subprocess, "run", return_value=done) as run:
                module.git(given, "status")
            command = run.call_args.args[0]
            self.assertEqual(command[command.index("-C") + 1], expected)

    def test_dangling_managed_symlink_is_repaired(self):
        self.install()
        exposed = self.home / ".claude/skills/local"
        if not exposed.is_symlink():
            self.skipTest("symlinks not permitted")
        exposed.unlink()
        exposed.symlink_to(self.tmp / "gone", target_is_directory=True)
        self.install()
        self.assertTrue((exposed / "SKILL.md").is_file())
        notes = list((self.home / ".agents/backups").rglob("local.link.txt"))
        self.assertEqual([read(n) for n in notes], [str(self.tmp / "gone")])

    def test_read_only_files_and_folders_removed(self):
        """Simulates Windows, which refuses to delete anything marked read-only."""
        module = self.load()
        folder = self.tmp / "item"
        locked = [write(folder / "sub" / "a.txt", "a"), folder / "sub", folder,
                  write(self.tmp / "single.txt", "s")]
        for path in locked:
            path.chmod(path.stat().st_mode & ~0o222)

        def like_windows(real):
            def call(path, *args, dir_fd=None):
                if not os.stat(path, dir_fd=dir_fd, follow_symlinks=False).st_mode & 0o200:
                    raise PermissionError(13, "read-only", str(path))
                # Only the read-only attribute counts on Windows, not the parent's permissions.
                parent = os.path.dirname(path) if dir_fd is None else None
                mode = os.stat(parent or dir_fd or ".").st_mode
                os.chmod(parent or dir_fd or ".", mode | 0o200)
                try:
                    real(path, *args, dir_fd=dir_fd)
                finally:
                    os.chmod(parent or dir_fd or ".", mode)

            return call

        if os.name == "nt":  # the real thing needs no simulation
            module.remove(folder)
            module.remove(self.tmp / "single.txt")
        else:
            real_unlink, real_path_unlink = os.unlink, Path.unlink
            unlink = like_windows(real_unlink)
            with mock.patch.object(os, "unlink", unlink), \
                    mock.patch.object(os, "rmdir", like_windows(os.rmdir)), \
                    mock.patch.object(Path, "unlink", lambda self: unlink(self)):
                module.remove(folder)
                module.remove(self.tmp / "single.txt")
        self.assertFalse(folder.exists())
        self.assertFalse((self.tmp / "single.txt").exists())

    def test_windows_long_path_prefix(self):
        module = self.load()
        self.assertEqual(module.long_path(r"C:\a\b", windows=True), "\\\\?\\C:\\a\\b")
        self.assertEqual(module.long_path(r"\\srv\share\a", windows=True),
                         "\\\\?\\UNC\\srv\\share\\a")


class GemTests(Temp):
    BOTH = ["gemini-4-neon-medium", "gemini-4-hydrogen-medium", "gemini-4-hydrogen-low",
            "gemini-helium-medium", "gemini-helium-low", "claude-opus-5-5-medium"]

    def setUp(self):
        super().setUp()
        self.bin = self.tmp / "bin"
        script = write(self.bin / "fake_agy.py", FAKE_AGY)
        if os.name == "nt":
            write(self.bin / "agy.cmd", f'@"{sys.executable}" "{script}" %*\n')
        else:
            agy = write(self.bin / "agy", f"#!{sys.executable}\n" + FAKE_AGY)
            agy.chmod(0o755)
        self.work = self.tmp / "work"
        write(self.work / "a.txt", "a\n")
        git(self.work, "init", "-q")
        git(self.work, "add", "-A")
        git(self.work, "commit", "-qm", "init")
        self.configure()

    def configure(self, models=BOTH, **behaviour):
        write(self.bin / "config.json", json.dumps({
            "models": models,
            "behaviour": {name.replace("_", "-"): do for name, do in behaviour.items()}}))

    def gem(self, *args, brief="do the thing"):
        temp = str(self.tmp)
        env = {**os.environ, "PATH": f"{self.bin}{os.pathsep}{os.environ['PATH']}",
               "TMPDIR": temp, "TEMP": temp, "TMP": temp}
        return subprocess.run(
            [sys.executable, str(GEM), "--dir", str(self.work), *args, "-"], input=brief, env=env,
            capture_output=True, text=True, encoding="utf-8")

    def calls(self):
        log = self.bin / "calls.jsonl"
        return [json.loads(line) for line in read(log).splitlines()] if log.exists() else []

    def test_model_choice_prefix_and_cleanup(self):
        result = self.gem(brief="héllo \"$(x)\" %PATH%")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("done", result.stdout)
        call = self.calls()[0]
        self.assertEqual(call["model"], "gemini-helium-medium")
        self.assertIn("accept-edits", call["argv"])
        self.assertNotIn("--dangerously-skip-permissions", call["argv"])
        self.assertIn("Do not delegate", call["brief"])
        self.assertIn("héllo \"$(x)\" %PATH%", call["brief"])
        self.assertNotIn("héllo", " ".join(call["argv"]))
        self.assertEqual(git(self.work, "status", "--porcelain", "-uall"), "")

        self.configure(models=["gemini-4-hydrogen-low"])
        result = self.gem("--effort", "low", "--read-only")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.calls()[1]["model"], "gemini-4-hydrogen-low")
        self.assertIn("plan", self.calls()[1]["argv"])

    def test_reports_changes(self):
        self.configure(gemini_helium_medium={"write": "a.txt"})
        self.assertIn(" M a.txt", self.gem().stdout)

    def test_fallback_to_hydrogen(self):
        self.configure(gemini_helium_medium={"error": "MODEL_UNAVAILABLE"})
        result = self.gem()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual([c["model"] for c in self.calls()],
                         ["gemini-helium-medium", "gemini-4-hydrogen-medium"])

    def test_no_fallback_after_file_changes(self):
        self.configure(gemini_helium_medium={"error": "model is unavailable", "write": "new.txt"})
        result = self.gem()
        self.assertEqual(result.returncode, 1)
        self.assertEqual(len(self.calls()), 1)
        self.assertIn("new.txt", result.stdout)

    def test_no_fallback_on_task_failure(self):
        self.configure(gemini_helium_medium={"error": "tests failed"})
        self.assertEqual(self.gem().returncode, 1)
        self.assertEqual(len(self.calls()), 1)

    def test_quota_exit_75(self):
        self.configure(gemini_helium_medium={"error": "RESOURCE_EXHAUSTED (code 429)"})
        result = self.gem()
        self.assertEqual(result.returncode, 75)
        self.assertEqual(len(self.calls()), 1)
        self.assertIn("Claude should do this task", result.stderr)
        self.assertIn("2026-12-26T21:54:40Z", result.stderr)

    def test_forbidden_model_refused(self):
        for model in ("neon", "carbon", "claude-opus-5-5-medium"):
            self.assertEqual(self.gem("--model", model).returncode, 2, model)
        self.assertEqual(self.gem("--effort", "high").returncode, 2)
        self.configure(models=["gemini-4-neon-medium", "claude-opus-5-5-medium"])
        self.assertEqual(self.gem().returncode, 1)
        self.assertEqual(self.calls(), [])


if __name__ == "__main__":
    unittest.main()
