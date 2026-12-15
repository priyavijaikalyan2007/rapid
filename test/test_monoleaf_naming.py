#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Outcrop Inc
# SPDX-License-Identifier: GPL-3.0-or-later
# File GUID: f309f75e-46ec-461c-ae83-f4f4b12f68bb
# COMPONENT: Canonical Monoleaf project contracts
# PURPOSE: Keep source discovery, native targets and the published identity consistent after the move.
import json
from pathlib import Path
import subprocess
import unittest


ROOT = Path(__file__).resolve().parents[1]
COMPONENT = ROOT / "src/monoleaf"


class MonoleafNamingTests(unittest.TestCase):
    """Verify real project and command boundaries instead of duplicating implementation details."""

    def project(self):
        result = subprocess.run(
            ["plutil", "-convert", "json", "-o", "-", str(COMPONENT / "apple/Monoleaf.xcodeproj/project.pbxproj")],
            check=True, text=True, capture_output=True,
        )
        return json.loads(result.stdout)["objects"]

    def test_source_is_a_direct_peer_of_the_other_apps(self):
        self.assertTrue((COMPONENT / "Package.swift").is_file())
        self.assertTrue((COMPONENT / "build.sh").is_file())
        self.assertFalse((ROOT / "src/app/monomark").exists())

    def test_native_targets_have_canonical_names(self):
        names = {value["name"] for value in self.project().values()
                 if value.get("isa") == "PBXNativeTarget"}
        self.assertEqual(
            names, {"Monoleaf", "MonoleafMobile", "MonoleafShare", "MonoleafUITests", "MonoleafMobileUITests"}
        )

    def test_share_identifier_extends_the_published_mobile_identifier(self):
        objects = self.project()
        target = next(value for value in objects.values()
                      if value.get("isa") == "PBXNativeTarget" and value["name"] == "MonoleafShare")
        for config in objects[target["buildConfigurationList"]]["buildConfigurations"]:
            settings = objects[config]["buildSettings"]
            self.assertEqual(settings["PRODUCT_BUNDLE_IDENTIFIER"], "us.outcrop.MonoMark.Share")
            self.assertEqual(settings["APPLICATION_EXTENSION_API_ONLY"], "YES")

    def test_main_app_targets_keep_the_published_bundle_identifier(self):
        objects = self.project()
        for target in objects.values():
            if target.get("isa") != "PBXNativeTarget" or target["name"] not in {"Monoleaf", "MonoleafMobile"}:
                continue
            configurations = objects[target["buildConfigurationList"]]["buildConfigurations"]
            for config in configurations:
                self.assertEqual(objects[config]["buildSettings"]["PRODUCT_BUNDLE_IDENTIFIER"], "us.outcrop.MonoMark")

    def test_authored_native_resources_resolve_from_the_moved_project(self):
        missing = []
        for value in self.project().values():
            if value.get("isa") != "PBXFileReference" or value.get("sourceTree") != "<group>":
                continue
            path = value.get("path")
            # Generated resources are created by the build, so clean checkouts must not require them.
            if path and not path.startswith("../build/") and not (COMPONENT / "apple" / path).exists():
                missing.append(path)
        self.assertEqual(missing, [])

    def test_repository_test_help_exposes_the_canonical_component(self):
        result = subprocess.run(["bash", str(ROOT / "test.sh"), "--help"],
                                check=True, text=True, capture_output=True)
        self.assertIn("monoleaf", result.stdout)
        self.assertNotIn("monomark", result.stdout)


if __name__ == "__main__":
    unittest.main()
