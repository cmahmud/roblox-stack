#!/usr/bin/env python3
"""Install the Roblox stack for Claude Code and Antigravity. Standard library only.

    python install.py [--dry-run] [--extras] [--skip-packs] [--uninstall] [--home PATH]
"""
from __future__ import annotations

import sys

if sys.version_info < (3, 11):
    sys.exit("Python 3.11 or newer is required.")

import argparse
import datetime
import hashlib
import json
import ntpath
import os
import shutil
import stat
import subprocess
import tempfile
from pathlib import Path, PurePosixPath

REPO = Path(__file__).resolve().parent
BEGIN = "<!-- roblox-stack:begin -->"
END = "<!-- roblox-stack:end -->"
STATE = ".agents/roblox-stack.json"
SKILLS = ".agents/skills"
PACKS = ".agents/skill-packs"
EXPOSE = (".claude/skills", ".gemini/config/skills")
RULES = (("rules/CLAUDE.md", ".claude/CLAUDE.md"), ("rules/AGENTS.md", ".gemini/AGENTS.md"))
BIN = ("tools/gem.py", "tools/new_project.py")
SETTINGS = ".claude/settings.json"
LICENSE_NAMES = ("license", "licence", "notice", "copying")
IGNORED = {"__pycache__", ".DS_Store", ".git"}


class Stop(Exception):
    pass


# ---------------------------------------------------------------- files

def long_path(path: str | Path, windows: bool = os.name == "nt") -> str:
    """Windows needs the \\\\?\\ prefix for paths past 260 characters."""
    if not windows:
        return str(path)
    text = str(path)
    if text.startswith("\\\\?\\"):
        return text
    text = ntpath.abspath(text)
    if text.startswith("\\\\"):
        return "\\\\?\\UNC\\" + text[2:]
    return "\\\\?\\" + text


def short_path(path: str | Path) -> str:
    text = str(path)
    if text.startswith("\\\\?\\UNC\\"):
        return "\\\\" + text[8:]
    return text.removeprefix("\\\\?\\")


def exists(path: Path) -> bool:
    return path.is_symlink() or path.exists()


def retry_writable(function, path, error) -> None:
    """Windows refuses to delete read-only files and folders: clear the attribute, try again."""
    if function not in (os.unlink, os.remove, os.rmdir) or os.path.islink(path):
        raise error if isinstance(error, BaseException) else error[1]  # onexc / onerror
    os.chmod(path, os.stat(path).st_mode | stat.S_IWRITE)
    function(path)


def remove(path: Path) -> None:
    if path.is_symlink():
        path.unlink()
    elif path.is_file():
        try:
            path.unlink()
        except PermissionError as error:
            retry_writable(os.unlink, path, error)
    elif path.is_dir():
        handler = "onexc" if sys.version_info >= (3, 12) else "onerror"
        shutil.rmtree(path, **{handler: retry_writable})


def digest(path: Path) -> str:
    """Content hash of a file or a folder, ignoring caches."""
    total = hashlib.sha256()
    if path.is_file():
        total.update(path.read_bytes())
        return total.hexdigest()
    for file in sorted(path.rglob("*"), key=lambda p: p.relative_to(path).as_posix()):
        relative = file.relative_to(path)
        if IGNORED & set(relative.parts) or file.suffix == ".pyc" or not file.is_file():
            continue
        total.update(relative.as_posix().encode() + b"\0" + hashlib.sha256(file.read_bytes()).digest())
    return total.hexdigest()


def safe_relative(text: str) -> PurePosixPath:
    path = PurePosixPath(text)
    if not text or path.is_absolute() or ".." in path.parts or "\\" in text or ":" in text:
        raise Stop(f"unsafe path in packs.json: {text!r}")
    return path


def is_safe(text: str) -> bool:
    try:
        safe_relative(text)
    except Stop:
        return False
    return True


def inside(path: Path, root: Path) -> bool:
    return Path(short_path(path.resolve())).is_relative_to(short_path(root.resolve()))


def copy_tree(source: Path, dest: Path, root: Path, seen: frozenset = frozenset()) -> None:
    """Copy a file or folder. Symlinks are followed only while they stay inside root."""
    if not inside(source, root):
        if source.is_symlink():
            print(f"  skipped symlink that leaves the source: {source.name}")
            return
        raise Stop(f"path escapes the source: {source.name}")
    if source.is_dir():
        real = source.resolve()
        if real in seen:
            return
        dest.mkdir(parents=True, exist_ok=True)
        for child in source.iterdir():
            if child.name not in IGNORED and child.suffix != ".pyc":
                copy_tree(child, dest / child.name, root, seen | {real})
    elif source.is_file():
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, dest)


def substitute(folder: Path) -> None:
    for file in [folder] if folder.is_file() else folder.rglob("*"):
        if file.is_file():
            data = file.read_bytes()
            if b"{{STACK_REPO}}" in data:
                file.write_bytes(data.replace(b"{{STACK_REPO}}", REPO.as_posix().encode()))


# ---------------------------------------------------------------- git

def git(directory: Path, *args: str, stdin: str | None = None) -> str:
    # Git for Windows can reject the \\\\?\\ prefix that our own file operations use.
    command = ["git", "-c", "core.longpaths=true", "-c", "core.symlinks=false",
               "-c", "core.autocrlf=false", "-C", short_path(directory), *args]
    result = subprocess.run(
        command, input=stdin, capture_output=True, text=True, encoding="utf-8", errors="replace",
        env={**os.environ, "GIT_TERMINAL_PROMPT": "0"}, timeout=900,
    )
    if result.returncode != 0:
        raise Stop(f"git {args[0]} failed: {result.stderr.strip()}")
    return result.stdout.strip()


def fetch(repo: str, commit: str, sources: list[str], into: Path) -> Path:
    """Sparse, shallow checkout of one pinned commit. Nothing from it is ever run."""
    into.mkdir()
    git(into, "init", "-q")
    # Persisted too, because the partial clone downloads blobs during checkout.
    for key, value in (("core.longpaths", "true"), ("core.symlinks", "false"),
                       ("core.autocrlf", "false")):
        git(into, "config", key, value)
    git(into, "remote", "add", "origin", repo)
    if "." not in sources:
        patterns = [f"/{source}" for source in sources]
        patterns += ["/LICENSE*", "/LICENCE*", "/NOTICE*", "/COPYING*"]
        git(into, "sparse-checkout", "set", "--no-cone", "--stdin", stdin="\n".join(patterns) + "\n")
    git(into, "fetch", "-q", "--depth", "1", "--filter=blob:none", "origin", commit)
    git(into, "checkout", "-q", "--detach", "FETCH_HEAD")
    head = git(into, "rev-parse", "HEAD")
    if head != commit:
        raise Stop(f"fetched {head}, expected the pinned {commit}")
    return into


# ---------------------------------------------------------------- installer

class Installer:
    def __init__(self, home: Path, dry_run: bool):
        self.home = Path(long_path(home.resolve()))
        self.dry = dry_run
        self.stamp = datetime.datetime.now(datetime.UTC).strftime("%Y%m%dT%H%M%S%fZ")
        self.changes: list[str] = []
        self.kept: list[str] = []
        self.failures: list[str] = []
        state_file = self.home / STATE
        self.state = {"items": {}, "blocks": {}}
        if state_file.exists():
            try:
                self.state.update(json.loads(state_file.read_text(encoding="utf-8")))
            except (ValueError, TypeError) as error:
                raise Stop(f"{short_path(state_file)} is damaged ({error}); nothing changed")

    def change(self, verb: str, what: str) -> None:
        self.changes.append(what)
        print(f"  {'would ' if self.dry else ''}{verb} {what}")

    def keep(self, rel: str) -> None:
        self.kept.append(rel)
        print(f"  kept existing {rel} (not installed by this script)")

    def save(self) -> None:
        if self.dry:
            return
        path = self.home / STATE
        path.parent.mkdir(parents=True, exist_ok=True)
        temporary = path.with_suffix(".tmp")
        temporary.write_text(json.dumps(self.state, indent=2) + "\n", encoding="utf-8")
        os.replace(temporary, path)

    def backup(self, path: Path) -> None:
        if self.dry or not exists(path):
            return
        target = self.home / ".agents" / "backups" / self.stamp / path.relative_to(self.home)
        target.parent.mkdir(parents=True, exist_ok=True)

        def note(link: Path, at: Path) -> None:
            # A note survives where creating a second symlink might not be permitted.
            at.parent.mkdir(parents=True, exist_ok=True)
            at.with_name(at.name + ".link.txt").write_text(
                short_path(os.readlink(link)), encoding="utf-8")

        if path.is_symlink():
            note(path, target)
            if path.is_file():  # rules and settings are written through the link: keep the text
                shutil.copy2(path, target)
        elif path.is_dir():
            links: list[Path] = []

            def skip_links(folder: str, names: list[str]) -> list[str]:
                found = [n for n in names if os.path.islink(os.path.join(folder, n))]
                links.extend(Path(folder) / n for n in found)
                return found

            shutil.copytree(path, target, ignore=skip_links)
            for link in links:
                note(link, target / link.relative_to(path))
        else:
            shutil.copy2(path, target)

    def place(self, rel: str, key: str, stage, replace_foreign: bool = False) -> None:
        """Put stage() at home/rel unless the same source is already there."""
        dest = self.home / rel
        record = self.state["items"].get(rel)
        if exists(dest):
            if record and record["key"] == key:
                return
            if not record and not replace_foreign:
                self.keep(rel)
                return
        verb = "update" if exists(dest) else "install"
        if self.dry:
            self.change(verb, rel)
            return
        (self.home / ".agents").mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=self.home / ".agents") as temporary:
            staged = Path(temporary) / "item"
            stage(staged)
            new_hash = digest(staged)
            if not record and exists(dest) and dest.is_file() and digest(dest) == new_hash:
                return  # already identical and not ours to claim
            self.backup(dest)
            if exists(dest):
                remove(dest)
            dest.parent.mkdir(parents=True, exist_ok=True)
            os.replace(staged, dest)
        self.state["items"][rel] = {"key": key, "hash": new_hash}
        self.save()
        self.change(verb, rel)

    # -- sources

    def place_local(self, source: Path, rel: str, replace_foreign: bool = False) -> None:
        def stage(staged: Path) -> None:
            copy_tree(source, staged, REPO)
            substitute(staged)

        with tempfile.TemporaryDirectory() as temporary:
            probe = Path(long_path(temporary)) / "item"
            stage(probe)
            key = "local:" + digest(probe)
        self.place(rel, key, stage, replace_foreign)

    def install_packs(self, entries: list[dict]) -> None:
        with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as temporary:
            checkouts: dict[tuple[str, str], Path | Exception] = {}
            for entry in entries:
                name = entry.get("name", "?")
                try:
                    self.install_pack(entry, entries, checkouts, Path(long_path(temporary)))
                except (Stop, OSError, subprocess.TimeoutExpired, KeyError) as error:
                    self.failures.append(name)
                    print(f"  FAILED {name}: {error}", file=sys.stderr)

    def install_pack(self, entry: dict, entries: list[dict], checkouts: dict, temporary: Path) -> None:
        name = safe_relative(entry["name"])
        if len(name.parts) != 1:
            raise Stop(f"unsafe pack name: {entry['name']!r}")
        rel = f"{SKILLS if entry['kind'] == 'skill' else PACKS}/{name}"
        overlay = REPO / "overlays" / str(name)
        spec = [entry["repo"], entry["commit"], entry["copy"],
                digest(overlay) if overlay.is_dir() else "", REPO.as_posix()]
        key = "pack:" + hashlib.sha256(json.dumps(spec).encode()).hexdigest()
        record = self.state["items"].get(rel)
        dest = self.home / rel
        if self.dry or (exists(dest) and (not record or record["key"] == key)):
            self.place(rel, key, lambda staged: None)  # reports kept / would install, no download
            return
        pairs = [(safe_relative(c["from"]), safe_relative(c["to"])) for c in entry["copy"]]

        source = (entry["repo"], entry["commit"])
        if source not in checkouts:
            wanted = sorted({c["from"] for e in entries
                             if (e.get("repo"), e.get("commit")) == source for c in e["copy"]
                             if is_safe(c["from"])})  # unsafe entries fail on their own
            try:
                checkouts[source] = fetch(*source, wanted, temporary / f"r{len(checkouts)}")
            except (Stop, OSError, subprocess.TimeoutExpired) as error:
                checkouts[source] = error
        checkout = checkouts[source]
        if isinstance(checkout, Exception):
            raise Stop(str(checkout))

        def stage(staged: Path) -> None:
            staged.mkdir()
            for origin, target in pairs:
                path = checkout / origin
                if not exists(path):
                    raise Stop(f"'{origin}' does not exist at the pinned commit")
                copy_tree(path, staged / target, checkout)
            for path in checkout.iterdir():
                if path.is_file() and path.name.lower().startswith(LICENSE_NAMES):
                    target = staged / path.name
                    if target.exists() and target.read_bytes() != path.read_bytes():
                        target = staged / f"UPSTREAM-{path.name}"
                    copy_tree(path, target, checkout)
            if overlay.is_dir():
                copy_tree(overlay, staged, overlay)
                substitute(staged)

        self.place(rel, key, stage)

    # -- exposure, rules, settings

    def expose(self, name: str) -> None:
        source = self.home / SKILLS / name
        source_record = self.state["items"].get(f"{SKILLS}/{name}")
        for folder in EXPOSE:
            rel = f"{folder}/{name}"
            dest = self.home / rel
            record = self.state["items"].get(rel)
            if exists(dest):
                if source.exists() and dest.exists() and os.path.samefile(dest, source):
                    continue
                if not record:
                    self.keep(rel)
                    continue
                if record.get("copy") and source_record and record["key"] == source_record["key"]:
                    continue
            if self.dry:
                self.change("link", rel)
                continue
            self.backup(dest)
            if exists(dest):
                remove(dest)
            dest.parent.mkdir(parents=True, exist_ok=True)
            item = {"key": source_record["key"]}
            try:
                dest.symlink_to(short_path(source), target_is_directory=True)
            except OSError:  # Windows without Developer Mode
                shutil.copytree(source, dest)
                item.update(copy=True, hash=digest(dest))
            self.state["items"][rel] = item
            self.save()
            self.change("copy" if item.get("copy") else "link", rel)

    def read_rules(self, rel: str) -> str:
        path = self.home / rel
        if not path.exists():
            return ""
        try:
            text = path.read_bytes().decode("utf-8")
        except UnicodeDecodeError:
            raise Stop(f"{short_path(path)} is not UTF-8; nothing changed")
        start, end = text.find(BEGIN), text.find(END)
        if (start < 0) != (end < 0) or end < start:
            raise Stop(f"{short_path(path)} has a broken roblox-stack marker; fix it first. "
                       "Nothing changed")
        return text

    def install_rules(self, source: Path, rel: str) -> None:
        if not source.is_file():
            self.failures.append(source.relative_to(REPO).as_posix())
            print(f"  FAILED: {source} is missing", file=sys.stderr)
            return
        old = self.read_rules(rel)
        newline = "\r\n" if "\r\n" in old else "\n"
        body = source.read_text(encoding="utf-8-sig").replace("{{STACK_REPO}}", REPO.as_posix())
        block = newline.join([BEGIN, *body.strip().splitlines(), END])
        if BEGIN in old:
            new = old[: old.index(BEGIN)] + block + old[old.index(END) + len(END):]
        else:
            prefix = old
            if prefix and not prefix.endswith(newline):
                prefix += newline
            new = prefix + (newline if prefix else "") + block + newline
        if new == old:
            return
        path = self.home / rel
        if not self.dry:
            self.state["blocks"].setdefault(rel, {"created": not path.exists()})
            self.backup(path)
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(new.encode("utf-8"))
            self.save()
        self.change("write rules block in", rel)

    def read_settings(self) -> dict:
        path = self.home / SETTINGS
        if not path.exists():
            return {}
        try:
            data = json.loads(path.read_text(encoding="utf-8-sig"))
            if not isinstance(data, dict):
                raise ValueError("the top level is not an object")
        except ValueError as error:
            raise Stop(f"{short_path(path)} is not valid JSON ({error}); fix it and rerun. "
                       "Nothing changed")
        return data

    def write_settings(self, data: dict) -> None:
        path = self.home / SETTINGS
        self.backup(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    def install_settings(self) -> None:
        data = self.read_settings()
        if "model" in data:
            return
        if not self.dry:
            self.state["settings"] = {"created": not (self.home / SETTINGS).exists()}
            self.write_settings({**data, "model": "opusplan"})
            self.save()
        self.change('set "model": "opusplan" in', SETTINGS)

    # -- commands

    def install(self, extras: bool, skip_packs: bool) -> None:
        # Check everything that could make us stop before the first write.
        self.read_settings()
        for _, rel in RULES:
            self.read_rules(rel)
        entries = json.loads((REPO / "packs.json").read_text(encoding="utf-8"))
        entries = [] if skip_packs else [e for e in entries if extras or not e.get("extra")]

        local = sorted(p for p in (REPO / "skills").iterdir() if p.is_dir())
        for skill in local:
            self.place_local(skill, f"{SKILLS}/{skill.name}")
        self.install_packs(entries)

        names = {rel.rsplit("/", 1)[1] for rel in self.state["items"] if rel.startswith(SKILLS + "/")}
        if self.dry:
            planned = [p.name for p in local] + [e["name"] for e in entries if e["kind"] == "skill"]
            names |= {n for n in planned if f"{SKILLS}/{n}" not in self.kept}
        for name in sorted(names):
            if self.dry or (self.home / SKILLS / name).is_dir():
                self.expose(name)

        for source, rel in RULES:
            self.install_rules(REPO / source, rel)
        self.install_settings()
        for source in BIN:
            self.place_local(REPO / source, f".agents/bin/{Path(source).name}", replace_foreign=True)

    def uninstall(self) -> None:
        for _, rel in RULES:
            self.read_rules(rel)
        settings = self.read_settings() if "settings" in self.state else None

        items = self.state["items"]
        # Claude/Antigravity links first, then what they point to.
        for rel in sorted(items, key=lambda r: (not r.startswith(EXPOSE), r)):
            dest = self.home / safe_relative(rel)
            if exists(dest):
                self.change("remove", rel)
                if not self.dry:
                    saved = items[rel].get("hash")
                    if not dest.is_symlink() and saved and digest(dest) != saved:
                        self.backup(dest)  # edited since we installed it
                    remove(dest)

        for rel, info in self.state["blocks"].items():
            text = self.read_rules(rel)
            if BEGIN not in text:
                continue
            newline = "\r\n" if "\r\n" in text else "\n"
            before = text[: text.index(BEGIN)]
            after = text[text.index(END) + len(END):].removeprefix(newline)
            if before.endswith(newline * 2):
                before = before[: -len(newline)]
            self.change("remove rules block from", rel)
            if not self.dry:
                path = self.home / rel
                self.backup(path)
                if info.get("created") and not before + after:
                    path.unlink()
                else:
                    path.write_bytes((before + after).encode("utf-8"))

        if settings and settings.get("model") == "opusplan":
            self.change('remove "model" from', SETTINGS)
            if not self.dry:
                del settings["model"]
                if self.state["settings"].get("created") and not settings:
                    self.backup(self.home / SETTINGS)
                    (self.home / SETTINGS).unlink()
                else:
                    self.write_settings(settings)

        if not self.dry:
            (self.home / STATE).unlink(missing_ok=True)


# ---------------------------------------------------------------- doctor

def app_found(mac_name: str, windows_patterns: list[str]) -> bool:
    if sys.platform == "darwin":
        return any((base / f"{mac_name}.app").exists()
                   for base in (Path("/Applications"), Path.home() / "Applications"))
    local = os.environ.get("LOCALAPPDATA")
    return bool(local) and any(any(Path(local).glob(p)) for p in windows_patterns)


def doctor() -> None:
    windows = os.name == "nt"
    checks = [
        ("git", shutil.which("git"),
         "winget install Git.Git" if windows else "xcode-select --install"),
        ("python", sys.executable, "https://www.python.org/downloads/"),
        ("claude", shutil.which("claude"), "https://code.claude.com/docs/en/setup"),
        ("agy", shutil.which("agy"), "https://antigravity.google/download"),
        ("rokit", shutil.which("rokit"), "https://github.com/rojo-rbx/rokit#installation"),
        ("Roblox Studio",
         app_found("RobloxStudio", ["Roblox/Versions/*/RobloxStudioBeta.exe"]),
         "https://create.roblox.com/docs/studio/setup"),
        ("Obsidian", app_found("Obsidian", ["Programs/Obsidian/Obsidian.exe",
                                            "Obsidian/Obsidian.exe"]),
         "https://obsidian.md/download"),
    ]
    print("\nDoctor:")
    for name, found, hint in checks:
        print(f"  found    {name}" if found else f"  missing  {name}  ->  {hint}")


def main(argv: list[str] | None = None) -> int:
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="replace")
    parser = argparse.ArgumentParser(description="Install the Roblox stack.")
    parser.add_argument("--dry-run", action="store_true", help="show changes without making them")
    parser.add_argument("--extras", action="store_true", help="also install the optional skills")
    parser.add_argument("--skip-packs", action="store_true", help="do not download anything")
    parser.add_argument("--uninstall", action="store_true")
    parser.add_argument("--home", type=Path, default=Path.home(), help="install under this folder")
    args = parser.parse_args(argv)

    try:
        installer = Installer(args.home, args.dry_run)
        if args.uninstall:
            installer.uninstall()
        else:
            if not shutil.which("git") and not args.skip_packs:
                raise Stop("git is required to download the packs (or use --skip-packs)")
            installer.install(args.extras, args.skip_packs)
    except (Stop, OSError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1

    if not installer.changes:
        print("No changes.")
    else:
        print(f"{len(installer.changes)} change(s){' planned' if args.dry_run else ''}.")
    if not args.uninstall:
        doctor()
    if installer.failures:
        print(f"\nFailed: {', '.join(installer.failures)}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
