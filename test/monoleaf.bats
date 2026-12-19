#!/usr/bin/env bats
# SPDX-FileCopyrightText: 2026 Outcrop Inc
# SPDX-License-Identifier: GPL-3.0-or-later
# File GUID: 028cfce5-1081-4b17-b7bc-8be72cf35501
# COMPONENT: Monoleaf build contracts
# PURPOSE: Keep unsupported build requests away from native and package tools.

setup() { repository_root="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"; }
@test "Monoleaf rejects unknown modes before tool discovery" {
    run "$repository_root/src/monoleaf/build.sh" unknown
    [ "$status" -eq 2 ]
}
@test "Monoleaf rejects extra build arguments" {
    run "$repository_root/src/monoleaf/build.sh" macos extra
    [ "$status" -eq 2 ]
}
@test "Monoleaf rejects invalid build numbers before starting tools" {
    fake_bin="$BATS_TEST_TMPDIR/build-number-bin"
    mkdir -p "$fake_bin"
    printf '#!/bin/sh\nexit 91\n' > "$fake_bin/npm"
    chmod +x "$fake_bin/npm"
    run env BUILD_NUMBER=invalid PATH="$fake_bin:$PATH" "$repository_root/src/monoleaf/build.sh" macos
    [ "$status" -eq 2 ]
    [[ "$output" == *"build number"* ]]
}
@test "Monoleaf web mode does not run native tools" {
    run "$repository_root/src/monoleaf/build.sh" web
    [ "$status" -eq 0 ]
    [[ "$output" == *"no website"* ]]
}
@test "Monoleaf cleanup rejects arguments before deletion" {
    run "$repository_root/src/monoleaf/clean.sh" extra
    [ "$status" -eq 2 ]
}
@test "root build discovers native apps in the named app folder" {
    fixture="$BATS_TEST_TMPDIR/root-build"
    mkdir -p "$fixture/src/app/fake"
    cp "$repository_root/build.sh" "$fixture/build.sh"
    printf '#!/bin/sh\nprintf "nested app built\\n"\n' > "$fixture/src/app/fake/build.sh"
    chmod +x "$fixture/src/app/fake/build.sh"
    run bash "$fixture/build.sh" macos
    [ "$status" -eq 0 ]
    [[ "$output" == *"nested app built"* ]]
}
@test "root test routes Monoleaf to its owning component" {
    fixture="$BATS_TEST_TMPDIR/root-test"
    mkdir -p "$fixture/src/monoleaf"
    cp "$repository_root/test.sh" "$fixture/test.sh"
    printf '#!/bin/sh\nexit 0\n' > "$fixture/configure.sh"
    printf '#!/bin/sh\nprintf "monoleaf tests\\n"\n' > "$fixture/src/monoleaf/build.sh"
    chmod +x "$fixture/configure.sh" "$fixture/src/monoleaf/build.sh"
    run bash "$fixture/test.sh" monoleaf
    [ "$status" -eq 0 ]
    [[ "$output" == *"monoleaf tests"* ]]
}

@test "Monoleaf archive rejects unsupported arguments before signing" {
    run "$repository_root/src/monoleaf/tools/archive-app-store" upload
    [ "$status" -eq 2 ]
}

@test "Monoleaf archive rejects extra arguments before signing" {
    run "$repository_root/src/monoleaf/tools/archive-app-store" --dry-run extra
    [ "$status" -eq 2 ]
}

@test "Monoleaf archive dry run describes local Mac export only" {
    run "$repository_root/src/monoleaf/tools/archive-app-store" --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"Monoleaf.xcodeproj"* ]]
    [[ "$output" == *"-exportArchive"* ]]
    [[ "$output" != *"CropPrint"* ]]
    [[ "$output" != *"-upload"* ]]
}

@test "Monoleaf archive rejects an uncommitted source tree" {
    fixture="$BATS_TEST_TMPDIR/archive-fixture"
    mkdir -p "$fixture/src/monoleaf/tools" "$fixture/config"
    cp "$repository_root/src/monoleaf/tools/archive-app-store" "$fixture/src/monoleaf/tools/"
    cp "$repository_root/config/apple-developer.env" "$fixture/config/"
    git -C "$fixture" init -q
    git -C "$fixture" -c user.name=Fixture -c user.email=fixture@example.invalid commit --allow-empty -qm baseline
    run "$fixture/src/monoleaf/tools/archive-app-store"
    [ "$status" -ne 0 ]
    [[ "$output" == *"clean Git commit"* ]]
}

@test "Monoleaf archive supports system Bash without API credentials" {
    fixture="$BATS_TEST_TMPDIR/system-bash-fixture"
    fake_bin="$BATS_TEST_TMPDIR/fake-xcode-bin"
    mkdir -p "$fixture/src/monoleaf/tools" "$fixture/config" "$fake_bin"
    for input in tools/{archive-app-store,check-version} apple/{Version.xcconfig,Monoleaf.xcodeproj/project.pbxproj} \
        apple/{Mac,Mobile,Share}/Info.plist AppStore/metadata.json renderer/{package,package-lock}.json; do
        mkdir -p "$fixture/src/monoleaf/${input%/*}"
        cp "$repository_root/src/monoleaf/$input" "$fixture/src/monoleaf/$input"
    done
    cp "$repository_root/config/apple-developer.env" "$fixture/config/"
    git -C "$fixture" init -q
    git -C "$fixture" add .
    git -C "$fixture" -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm baseline
    printf '#!/bin/sh\nprintf "reached-xcodebuild\\n"\nexit 42\n' > "$fake_bin/xcodebuild"
    chmod +x "$fake_bin/xcodebuild"
    run env -u APP_STORE_CONNECT_API_KEY_PATH -u APP_STORE_CONNECT_API_KEY_ID -u APP_STORE_CONNECT_API_ISSUER_ID \
        PATH="$fake_bin:$PATH" /bin/bash "$fixture/src/monoleaf/tools/archive-app-store"
    [ "$status" -eq 42 ]
    [[ "$output" == *"reached-xcodebuild"* ]]
}

@test "Monoleaf launcher opens renamed app through the canonical command name" {
    bundle="$BATS_TEST_TMPDIR/Monoleaf.app"
    mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources/Renderer"
    touch "$bundle/Contents/MacOS/Monoleaf" "$BATS_TEST_TMPDIR/Example.md"
    for command_name in monoleaf; do
        launcher="$bundle/Contents/Resources/Renderer/$command_name"
        cp "$repository_root/src/monoleaf/tools/monoleaf" "$launcher"
        run /bin/bash "$launcher" --dry-run "$BATS_TEST_TMPDIR/Example.md"
        [ "$status" -eq 0 ]
        [[ "$output" == *"Monoleaf.app"* ]]
        [[ "$output" == *"Example.md"* ]]
    done
}
