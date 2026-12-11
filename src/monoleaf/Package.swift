// swift-tools-version: 6.0
// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: d634aba2-b83e-4220-b133-6fcb4077abb1
// Created: 2026
// COMPONENT: Monoleaf native core package
// PURPOSE: Monoleaf native core package.
// RELATES: specs/monoleaf.implementation.md
// FLOW: Input -> validated processing -> result.

import PackageDescription
let package = Package(
    name: "MonoleafCore",
    platforms: [.macOS(.v15), .iOS(.v18)],
    products: [.library(name: "MonoleafCore", targets: ["MonoleafCore"])],
    targets: [
        .target(name: "MonoleafCore", path: "apple/Core", linkerSettings: [.linkedLibrary("sqlite3")]),
        .testTarget(name: "MonoleafCoreTests", dependencies: ["MonoleafCore"], path: "apple/Tests")
    ]
)
