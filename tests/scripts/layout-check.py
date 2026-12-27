#!/usr/bin/env python3
"""Validate the installed layout of a Godot plugin.

Checks that the plugin has a loadable entry point (plugin.cfg or GDExtension),
that referenced scripts/libraries exist, and that the platform library has no
unresolved shared-library dependencies.
"""

from __future__ import annotations

import argparse
import configparser
import platform
import subprocess
import sys
from pathlib import Path

GODOT_ARCH = {
    "x86_64": "x86_64",
    "aarch64": "arm64",
    "armv7l": "arm32",
}

ERROR_PATTERN = "not found"


def fail(message: str) -> None:
    print(f"plugin layout check failed: {message}", file=sys.stderr)
    raise SystemExit(1)


def indent_multiline_quoted_values(text: str) -> str:
    """Indent continuation lines inside double-quoted values for configparser."""
    lines = []
    in_quote = False
    for line in text.splitlines():
        lines.append("    " + line if in_quote else line)
        escaped = False
        for char in line:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == '"':
                in_quote = not in_quote
    return "\n".join(lines) + "\n"


def read_config(path: Path) -> configparser.ConfigParser:
    config = configparser.ConfigParser(interpolation=None, strict=False)
    config.optionxform = lambda optionstr: optionstr  # disable lowercase conversion
    try:
        text = path.read_text(encoding="utf-8")
        config.read_string(indent_multiline_quoted_values(text), source=str(path))
    except (OSError, configparser.Error) as error:
        fail(f"could not parse {path.name}: {error}")
    return config


def unquote(value: str) -> str:
    return value.strip().strip('"').strip()


def check_plugin_cfg(root: Path) -> bool:
    path = root / "plugin.cfg"
    if not path.is_file():
        return False

    config = read_config(path)
    name = unquote(config.get("plugin", "name", fallback=""))
    if not name:
        fail("plugin.cfg has no name")

    script = unquote(config.get("plugin", "script", fallback="")).replace("\r", "")
    if not script:
        fail("plugin.cfg has no script")
    if not (root / script).is_file():
        fail(f"plugin.cfg script '{script}' does not exist")

    return True


def editor_library(config: configparser.ConfigParser, arch: str) -> str | None:
    if not config.has_section("libraries"):
        return None

    allowed_tags = {"linux", arch, "editor", "debug", "release"}
    preferences = (
        {"linux", arch, "editor"},
        {"linux", arch, "debug"},
        {"linux", arch, "release"},
        {"linux", arch},
    )
    candidates: list[tuple[int, str]] = []
    for key, value in config.items("libraries"):
        tags = set(key.split("."))
        if not tags <= allowed_tags or "linux" not in tags or arch not in tags:
            continue
        priority = preferences.index(tags) if tags in preferences else len(preferences)
        candidates.append((priority, unquote(value)))
    if not candidates:
        return None
    return min(candidates, key=lambda candidate: candidate[0])[1]


def resolve_library(root: Path, library: str, pname: str | None) -> Path:
    if not library.startswith("res://"):
        return root / library

    relative = library.removeprefix("res://")
    if pname is None:
        fail(f"cannot resolve res:// library '{library}' without --pname")
    prefix = f"addons/{pname}/"
    if not relative.startswith(prefix):
        fail(f"res:// library '{library}' is outside res://addons/{pname}/")
    return root / relative.removeprefix(prefix)


def check_gdextension(root: Path, path: Path, arch: str, pname: str | None) -> None:
    config = read_config(path)
    library = editor_library(config, arch)
    relative_path = path.relative_to(root)
    if library is None:
        fail(f"{relative_path} has no linux library for {arch}")

    library_path = resolve_library(root, library, pname)
    if not library_path.is_file():
        fail(f"{relative_path} references missing library '{library}'")

    try:
        result = subprocess.run(
            ["ldd", str(library_path)],
            capture_output=True,
            text=True,
            check=False,
        )
    except OSError as error:
        fail(f"could not inspect '{library}': {error}")

    output = result.stdout + result.stderr
    if ERROR_PATTERN in output or result.returncode != 0:
        fail(
            f"{library} has unresolved or unreadable shared libraries "
            f"(ldd exit {result.returncode}):\n{output.rstrip()}"
        )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("plugin", type=Path)
    parser.add_argument(
        "--pname",
        help="addon directory name used to resolve res://addons/<pname>/ paths",
    )
    args = parser.parse_args()

    root = args.plugin
    if not root.is_dir():
        fail(f"plugin path '{root}' is not a directory")

    has_plugin_cfg = check_plugin_cfg(root)
    gdextensions = sorted(root.rglob("*.gdextension"))
    if not has_plugin_cfg and not gdextensions:
        fail("neither plugin.cfg nor a .gdextension file found")

    arch = GODOT_ARCH.get(platform.machine(), platform.machine())
    for gdextension in gdextensions:
        check_gdextension(root, gdextension, arch, args.pname)


if __name__ == "__main__":
    main()
