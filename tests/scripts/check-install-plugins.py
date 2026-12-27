#!/usr/bin/env python3
"""End-to-end test for install-plugins.

Reads an expected plugin spec as JSON, installs all listed plugins into a
temporary git project, and checks the copied addon directories and output.
"""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path


def fail(message: str, log: str) -> None:
    print(f"install-plugins e2e failed: {message}", file=sys.stderr)
    if log:
        print(log.rstrip(), file=sys.stderr)
    raise SystemExit(1)


def format_versions(versions: list[str]) -> str:
    return ", ".join(versions) or "none"


def expected_usage_line(spec: dict) -> str:
    return (
        f"  - {spec['name']} ({spec['version']}; "
        f"Godot {format_versions(spec['godotVersions'])})"
    )


def expected_install_line(spec: dict) -> str:
    return (
        f"install-plugins: installing {spec['name']} "
        f"(Godot {format_versions(spec['godotVersions'])})"
    )


def run(command: list[str], **kwargs) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        command,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        check=False,
        **kwargs,
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--installer", required=True, type=Path)
    parser.add_argument("--spec", required=True, type=Path)
    args = parser.parse_args()

    with args.spec.open(encoding="utf-8") as spec_file:
        specs = json.load(spec_file)

    work_base = os.environ.get("NIX_BUILD_TOP") or os.environ.get("TMPDIR") or "/tmp"
    with tempfile.TemporaryDirectory(
        prefix="install-plugins-e2e.", dir=work_base
    ) as work_dir_name:
        work_dir = Path(work_dir_name)
        repo = work_dir / "project"
        repo.mkdir()

        init = run(["git", "-C", str(repo), "init", "-q"])
        if init.returncode != 0:
            fail("git init failed", init.stdout)

        installer = str(args.installer)

        usage = run([installer])
        usage_log = usage.stdout
        if usage.returncode != 2:
            fail(
                f"expected usage exit status 2, got {usage.returncode}",
                usage_log,
            )

        for spec in specs:
            line = expected_usage_line(spec)
            if line not in usage_log:
                fail(f"usage output missing: {line}", usage_log)

        install = run(
            [installer, *(spec["name"] for spec in specs)],
            cwd=repo,
        )
        install_log = install.stdout
        if install.returncode != 0:
            fail(
                f"install command failed with status {install.returncode}",
                install_log,
            )

        for spec in specs:
            addon_dir = repo / "addons" / spec["pname"]
            if not addon_dir.is_dir():
                fail(
                    f"missing installed addon directory for {spec['name']}: {addon_dir}",
                    install_log,
                )

            line = expected_install_line(spec)
            if line not in install_log:
                fail(f"install output missing: {line}", install_log)


if __name__ == "__main__":
    main()
