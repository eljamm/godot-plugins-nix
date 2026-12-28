#!/usr/bin/env python3
"""Validate a JUnit XML report produced by a Godot test framework."""

from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from pathlib import Path


def fail(message: str) -> None:
    print(f"JUnit check failed: {message}", file=sys.stderr)
    raise SystemExit(1)


def find_report(path: Path) -> Path:
    if path.is_file():
        return path
    if not path.is_dir():
        fail(f"report path does not exist: {path}")

    reports = sorted(path.rglob("*.xml"))
    if len(reports) != 1:
        fail(f"expected one XML report under {path}, found {reports}")
    return reports[0]


def main() -> None:
    if len(sys.argv) < 4:
        fail("usage: check-junit.py REPORT FAILURES TEST_NAME [TEST_NAME ...]")

    report = find_report(Path(sys.argv[1]))
    expected_failures = int(sys.argv[2])
    expected_tests = sys.argv[3:]

    try:
        root = ET.parse(report).getroot()
    except (OSError, ET.ParseError) as error:
        fail(f"could not read JUnit report {report}: {error}")

    if root.tag not in {"testsuites", "testsuite"}:
        fail(f"expected a testsuites or testsuite root element, got {root.tag}")

    try:
        tests = int(root.attrib.get("tests", "-1"))
        failures = int(root.attrib.get("failures", "-1"))
    except ValueError as error:
        fail(f"invalid test count in {report}: {error}")

    cases = list(root.iter("testcase"))
    test_names = [case.attrib.get("name") for case in cases]

    if tests != len(expected_tests):
        fail(f"expected {len(expected_tests)} test(s) in {report}, got {tests}")
    if failures != expected_failures:
        fail(f"expected {expected_failures} failure(s) in {report}, got {failures}")
    if sorted(test_names) != sorted(expected_tests):
        fail(f"expected tests {expected_tests} in {report}, got {test_names}")

    case_failures = sum(len(case.findall("failure")) for case in cases)
    if case_failures != expected_failures:
        fail(
            f"expected {expected_failures} failure element(s) in {report}, "
            f"got {case_failures}"
        )


if __name__ == "__main__":
    main()
