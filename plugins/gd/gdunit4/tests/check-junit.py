#!/usr/bin/env python3
"""Validate that a GdUnit4 JUnit report contains the expected single test result."""

from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from pathlib import Path


def fail(message: str) -> None:
    print(f"GdUnit4 CLI check failed: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    if len(sys.argv) != 4:
        fail("usage: check-junit.py REPORT_DIRECTORY FAILURES TEST_NAME")
    report_directory = Path(sys.argv[1])
    expected_failures = int(sys.argv[2])
    expected_test = sys.argv[3]

    reports = list(report_directory.rglob("results.xml"))
    if len(reports) != 1:
        fail(f"expected one results.xml under {report_directory}, found {reports}")

    try:
        root = ET.parse(reports[0]).getroot()
    except (OSError, ET.ParseError) as error:
        fail(f"could not read JUnit report {reports[0]}: {error}")

    if root.tag != "testsuites":
        fail(f"expected a testsuites root element, got {root.tag}")

    tests = int(root.attrib.get("tests", "-1"))
    failures = int(root.attrib.get("failures", "-1"))
    cases = list(root.iter("testcase"))
    test_names = [case.attrib.get("name") for case in cases]

    if tests != 1:
        fail(f"expected 1 test in {reports[0]}, got {tests}")
    if failures != expected_failures:
        fail(f"expected {expected_failures} failure(s) in {reports[0]}, got {failures}")
    if test_names != [expected_test]:
        fail(f"expected tests {[expected_test]} in {reports[0]}, got {test_names}")

    case_failures = list(cases[0].findall("failure"))
    if len(case_failures) != expected_failures:
        fail(
            f"expected {expected_failures} failure element(s) in {reports[0]}, "
            f"got {len(case_failures)}"
        )


if __name__ == "__main__":
    main()
