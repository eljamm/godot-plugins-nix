#!/usr/bin/env python3
"""Validate that a GUT JUnit report contains the expected single test result."""

from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from pathlib import Path


def fail(message: str) -> None:
    print(f"GUT CLI check failed: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    if len(sys.argv) != 4:
        fail("usage: check-gut-junit.py REPORT FAILURES TEST_NAME")
    report = Path(sys.argv[1])
    expected_failures = int(sys.argv[2])
    expected_test = sys.argv[3]

    try:
        root = ET.parse(report).getroot()
    except (OSError, ET.ParseError) as error:
        fail(f"could not read JUnit report {report}: {error}")

    tests = int(root.attrib.get("tests", "-1"))
    failures = int(root.attrib.get("failures", "-1"))
    test_names = [case.attrib.get("name") for case in root.iter("testcase")]

    if tests != 1:
        fail(f"expected 1 test in {report}, got {tests}")
    if failures != expected_failures:
        fail(f"expected {expected_failures} failure(s) in {report}, got {failures}")
    if test_names != [expected_test]:
        fail(f"expected tests {[expected_test]} in {report}, got {test_names}")


if __name__ == "__main__":
    main()
