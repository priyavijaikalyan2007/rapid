#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Outcrop Inc
# SPDX-License-Identifier: GPL-3.0-or-later
# File GUID: 2db0658a-347b-495b-94d6-cd182a24caa8
# COMPONENT: Workflow authorization policy checks
# PURPOSE: Prevent broad repository tokens and preserve only the explicit release publication grant.
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


def permission_maps(path):
    """Read explicit block maps and indentation without interpreting workflow expressions or YAML tags."""
    lines = path.read_text().splitlines()
    found = []
    for index, line in enumerate(lines):
        match = re.fullmatch(r"( *)permissions:\s*(?:#.*)?", line)
        if not match:
            continue
        indent = len(match[1])
        values = {}
        for child in lines[index + 1:]:
            if not child.strip() or child.lstrip().startswith("#"):
                continue
            if len(child) - len(child.lstrip()) <= indent:
                break
            entry = re.fullmatch(r" +([a-z-]+): +(read|write|none)\s*(?:#.*)?", child)
            if not entry:
                raise AssertionError("Permissions must use an explicit scope/access block")
            values[entry[1]] = entry[2]
        found.append((indent, values))
    return found


class WorkflowPermissionsTests(unittest.TestCase):
    def test_validation_and_store_workflows_have_only_read_access(self):
        for name in ["build.yml", "app-store.yml"]:
            with self.subTest(workflow=name):
                self.assertEqual(permission_maps(ROOT / ".github/workflows" / name),
                                 [(0, {"contents": "read"})])

    def test_release_publication_has_the_only_scoped_write_grant(self):
        self.assertEqual(permission_maps(ROOT / ".github/workflows/release.yml"),
                         [(0, {"contents": "read"}), (4, {"contents": "write"})])


if __name__ == "__main__":
    unittest.main()
