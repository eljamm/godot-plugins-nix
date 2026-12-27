#!/usr/bin/env python3
"""Check a recorded runtime test result."""

from __future__ import annotations

import json
import sys
from pathlib import Path


def main() -> None:
    if len(sys.argv) != 2:
        print(f"usage: {Path(sys.argv[0]).name} <result-dir>", file=sys.stderr)
        raise SystemExit(2)

    result_dir = Path(sys.argv[1])
    try:
        result = json.loads((result_dir / "result.json").read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        print(f"could not read test result: {error}", file=sys.stderr)
        raise SystemExit(1)

    if result.get("status") == "passed":
        return

    print(
        f"{result.get('name', 'unknown')} on Godot "
        f"{result.get('version', 'unknown')} failed "
        f"(exit code {result.get('exitCode', 'unknown')})",
        file=sys.stderr,
    )
    log_path = result_dir / result.get("log", "godot.log")
    if log_path.is_file():
        print(log_path.read_text(encoding="utf-8"), file=sys.stderr)
    raise SystemExit(1)


if __name__ == "__main__":
    main()
