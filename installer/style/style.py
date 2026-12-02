#!/usr/bin/env python3
"""Check or format the first-party files in an Engine checkout or Meow workspace."""

import argparse
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import re
import shutil
import shlex
import tempfile
import subprocess
import sys

CONFIG = Path(__file__).resolve().parent
ENGINE = CONFIG.parents[1]
NATIVE = {".c", ".cc", ".cpp", ".cxx", ".m", ".mm", ".h", ".hh", ".hpp", ".hxx", ".inl", ".ipp"}
SKIP = {
    ".cache",
    ".git",
    ".github",
    ".idea",
    ".run",
    "__pycache__",
    "build",
    "builds",
    "CMakeFiles",
    "node_modules",
    ".venv",
    "vendor",
}
VERSIONS = {
    "clang-format": "18.1.8",
    "clang-tidy": "18.1.8",
    "cmake-format": "0.6.13",
    "cmake-lint": "0.6.13",
    "ruff": "0.11.13",
    "shfmt": "3.14.1",
    "shellcheck": "0.10.0",
}


def language(path):
    if path.suffix in NATIVE:
        return "native"
    if path.name == "CMakeLists.txt" or path.suffix == ".cmake" or path.name.endswith(".cmake.in"):
        return "cmake"
    if path.suffix == ".py" or path.name == "meow-export":
        return "python"
    if path.suffix == ".sh":
        return "shell"
    return None


def inventory(root):
    files = defaultdict(list)
    for directory, directories, names in os.walk(root):
        base = Path(directory)
        directories[:] = sorted(
            d
            for d in directories
            if d not in SKIP
            and not d.startswith("cmake-build-")
            and not (base / d).is_symlink()
            and base / d not in (ENGINE / "libs", ENGINE / "external_assets")
            and not (base / d / "CMakeCache.txt").exists()
        )
        for name in sorted(names):
            path = base / name
            kind = language(path)
            if kind and not path.is_symlink():
                files[kind].append(path)
    return files


def tool(name, root):
    candidates = [
        root / ".cache/style-tools/bin" / name,
        ENGINE / ".cache/style-tools/bin" / name,
        shutil.which(name),
    ]
    if name.startswith("clang-"):
        candidates.extend(
            [
                Path("/opt/homebrew/opt/llvm@18/bin") / name,
                Path("/usr/local/opt/llvm@18/bin") / name,
                shutil.which(name + "-18"),
            ]
        )
    for candidate in candidates:
        if candidate and Path(candidate).is_file():
            version = subprocess.check_output([candidate, "--version"], text=True)
            if re.search(r"(?<![\d.])" + re.escape(VERSIONS[name]) + r"(?![\d.])", version):
                return str(candidate)
    raise ValueError(f"{name} {VERSIONS[name]} required. See {ENGINE / 'RULES.md'}")


def run_commands(commands):
    passed = True
    for command in commands:
        if subprocess.run(command).returncode:
            passed = False
    return passed


def default_databases(root):
    native = root / ".cache/clion-native"
    if root == ENGINE and not (native / "compile_commands.json").exists():
        native = ENGINE / ".cache/style-native"
    return [
        native,
        ENGINE / ".cache/style-baseline",
        ENGINE / "installer/client/.cache/native",
        ENGINE / ".cache/clion-web",
    ]


def web_database(records, directory):
    # CMake records the Emscripten driver. LibTooling needs its expanded
    # frontend options, particularly the target, sysroot, and SDL port headers.
    known_flags = {}
    output = []
    for record in records:
        args = record.get("arguments") or shlex.split(record["command"])
        driver = Path(args[0])
        settings = tuple(opt for opt in args[1:] if opt.startswith("-s") and "=" in opt
                         and not opt.startswith("-std="))
        key = (driver, settings)
        if key not in known_flags:
            flags = shlex.split(subprocess.check_output([driver, *settings, "--cflags"], text=True))
            frontend = []
            it = iter(flags)
            for flag in it:
                if flag == "-mllvm":
                    next(it)
                else:
                    frontend.append(flag)
            known_flags[key] = frontend
        compiler = "clang++" if driver.name.endswith("++") else "clang"
        arguments = [str(driver.parents[1] / "bin" / compiler), *known_flags[key],
                     *(arg for arg in args[1:] if arg not in settings)]
        output.append({"directory": record["directory"], "file": record["file"], "arguments": arguments})
    directory.mkdir()
    (directory / "compile_commands.json").write_text(json.dumps(output))
    return directory


def check_tidy(root, databases, files, jobs):
    native_tool = tool("clang-tidy", root)
    work = []
    with tempfile.TemporaryDirectory(prefix="meow-tidy-") as temp:
        for index, directory in enumerate(databases or default_databases(root)):
            database = directory.resolve() / "compile_commands.json"
            if not database.is_file():
                raise ValueError(f"Missing {database}. Configure with CMAKE_EXPORT_COMPILE_COMMANDS=ON (see RULES.md)")
            records = [r for r in json.loads(database.read_text())
                       if (Path(r["directory"]) / r["file"]).resolve() in files]
            if not records:
                raise ValueError(f"{database} contains no first-party translation units")
            command = records[0].get("arguments") or shlex.split(records[0]["command"])
            analyzer = native_tool
            if Path(command[0]).name in ("em++", "emcc"):
                directory = web_database(records, Path(temp) / str(index))
                analyzer = os.environ.get("MEOW_WEB_CLANG_TIDY",
                    "/Applications/CLion.app/Contents/bin/clang/mac/aarch64/bin/clang-tidy")
                version = subprocess.check_output([analyzer, "--version"], text=True)
                if "22.0.0git" not in version:
                    raise ValueError("The Emscripten 6 SDK check requires the verified CLion LLVM 22.0.0git analyzer")
            units = sorted({(Path(r["directory"]) / r["file"]).resolve() for r in records})
            print(f"clang-tidy: {len(units)} translation units from {database.parent}", flush=True)
            for source in units:
                work.append([analyzer, "--quiet", "--warnings-as-errors=*", "-p", str(directory),
                             "--config-file=" + str(ENGINE / ".clang-tidy"), str(source)])
        with ThreadPoolExecutor(max_workers=jobs) as pool:
            return all(status == 0 for status in list(pool.map(run_tidy, work)))


def run_tidy(command):
    result = subprocess.run(command, capture_output=True, text=True)
    if result.returncode:
        sys.stderr.write(result.stdout + result.stderr)
    return result.returncode


def check_names(paths):
    passed = True
    for path in paths:
        if not re.fullmatch(r"[A-Z][A-Za-z0-9]*", path.stem):
            print(f"{path}: native source basenames use PascalCase", file=sys.stderr)
            passed = False
    return passed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    executable = Path(sys.argv[0]).absolute()
    parser.add_argument("--root", type=Path, default=executable.parent)
    parser.add_argument(
        "--action",
        choices=["check", "format"],
        default="format" if executable.name == "style-format" else "check",
    )
    parser.add_argument("--database", action="append", type=Path, default=[])
    parser.add_argument(
        "--format-only", action="store_true", help="Check mechanical formatting only"
    )
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    root = args.root.resolve()
    if root != ENGINE and (root / "meowengine").resolve() != ENGINE:
        parser.error("Select the workspace root or the standalone Engine checkout")
    if args.jobs < 1:
        parser.error("--jobs must be positive")
    files = inventory(root)
    write = args.action == "format"
    for kind, paths in sorted(files.items()):
        print(f"{kind}: {len(paths)} files", flush=True)
    commands = []
    if files["native"]:
        commands.append(
            [
                tool("clang-format", root),
                "--style=file:" + str(ENGINE / ".clang-format"),
                *(["-i"] if write else ["--dry-run", "--Werror", "--ferror-limit=1"]),
                *files["native"],
            ]
        )
    if files["cmake"]:
        commands.append(
            [
                tool("cmake-format", root),
                "-c",
                CONFIG / "cmake-format.json",
                "-i" if write else "--check",
                *files["cmake"],
            ]
        )
    if files["python"]:
        commands.append(
            [
                tool("ruff", root),
                "format",
                "--no-cache",
                "--config",
                CONFIG / "ruff.toml",
                *([] if write else ["--check"]),
                *files["python"],
            ]
        )
    if files["shell"]:
        commands.append(
            [tool("shfmt", root), "-i", "4", "-ci", "-w" if write else "-d", *files["shell"]]
        )
    if not (write or args.format_only):
        commands.extend(
            [
                [
                    tool("ruff", root),
                    "check",
                    "--no-cache",
                    "--config",
                    CONFIG / "ruff.toml",
                    *files["python"],
                ],
                [
                    tool("cmake-lint", root),
                    "-c",
                    CONFIG / "cmake-format.json",
                    "--",
                    *files["cmake"],
                ],
                [tool("shellcheck", root), "-x", "-P", "SCRIPTDIR", *files["shell"]],
            ]
        )
    passed = run_commands(commands)
    if not (write or args.format_only):
        passed = check_names(files["native"]) and passed
        passed = check_tidy(root, args.database, set(files["native"]), args.jobs) and passed
    return 0 if passed else 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(str(error))
