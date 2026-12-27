#!/usr/bin/env python3
"""Collect runtime test results into JSON and Markdown reports."""

from __future__ import annotations

import argparse
import json
import shutil
from pathlib import Path


def format_versions(versions: list[str]) -> str:
    return ", ".join(versions) or "none"


def read_results(result_dirs: list[Path]) -> dict[tuple[str, str], tuple[Path, dict]]:
    results: dict[tuple[str, str], tuple[Path, dict]] = {}
    for result_dir in result_dirs:
        result_path = result_dir / "result.json"
        with result_path.open(encoding="utf-8") as result_file:
            result = json.load(result_file)
        key = (result["name"], result["version"])
        if key in results:
            raise SystemExit(
                f"duplicate test result for {result['name']} on Godot {result['version']}"
            )
        results[key] = (result_dir, result)
    return results


def log_name(name: str, version: str) -> str:
    return f"{name}-godot-{version.replace('.', '_')}.log"


def plugin_status(broken: bool, results: list[dict]) -> str:
    if broken:
        return "broken"
    if not results:
        return "untested"
    if any(result["status"] != "passed" for result in results):
        return "failed"
    return "passed"


def render_markdown(report: dict) -> str:
    lines = ["# Godot plugin test report"]

    for name, plugin in report.items():
        lines.extend(
            [
                "",
                f"## {name}",
                "",
                f"- **Status**: {plugin['status']}",
                f"- **Supported Godot versions**: {format_versions(plugin['supported'])}",
            ]
        )

        if plugin["broken"]:
            lines.append("- **Runtime tests**: skipped")
        else:
            lines.append("- **Test results**:")
            if plugin["results"]:
                for result in plugin["results"]:
                    lines.append(
                        f"  - **Godot {result['version']}**: {result['status']} "
                        f"([log]({result['log']}))"
                    )
            else:
                lines.append("  - none")

        lines.append("- **Skipped Godot versions**:")
        if plugin["skipped"]:
            for skipped in plugin["skipped"]:
                lines.append(f"  - {skipped['version']} ({skipped['reason']})")
        else:
            lines.append("  - none")

    return "\n".join(lines) + "\n"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--spec", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--result", action="append", default=[], type=Path)
    args = parser.parse_args()

    with args.spec.open(encoding="utf-8") as spec_file:
        specs = json.load(spec_file)

    result_map = read_results(args.result)
    logs_dir = args.output / "logs"
    logs_dir.mkdir(parents=True)

    report: dict = {}
    for spec in specs:
        name = spec["name"]
        results = []

        for version in spec["expected"]:
            key = (name, version)
            if key not in result_map:
                raise SystemExit(f"missing test result for {name} on Godot {version}")

            result_dir, result = result_map[key]
            output_log = log_name(name, version)
            shutil.copyfile(result_dir / result["log"], logs_dir / output_log)
            results.append(
                {
                    "version": version,
                    "status": result["status"],
                    "log": f"logs/{output_log}",
                }
            )

        report[name] = {
            "status": plugin_status(spec["broken"], results),
            "broken": spec["broken"],
            "supported": spec["supported"],
            "results": results,
            "skipped": spec["skipped"],
        }

    with (args.output / "report.json").open("w", encoding="utf-8") as report_file:
        json.dump(report, report_file, indent=2, ensure_ascii=False)
        report_file.write("\n")

    (args.output / "report.md").write_text(render_markdown(report), encoding="utf-8")


if __name__ == "__main__":
    main()
