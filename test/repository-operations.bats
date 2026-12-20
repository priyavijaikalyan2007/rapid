#!/usr/bin/env bats
# SPDX-FileCopyrightText: 2026 Outcrop Inc, WA, USA.
# SPDX-License-Identifier: GPL-3.0-or-later
# Repository: rapid
# File GUID: 6e94cd72-7dfd-47ce-9ed4-96f017e02475
# Created: 2026
# AGENT: Exercises root command contracts against isolated component stubs.
# Bats requires each @test opening brace on the declaration line.

setup()
{
    repository_root="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    fixture="$BATS_TEST_TMPDIR/repository with spaces [qa]"
    mkdir -p "$fixture/src/cropprint/scripts" "$fixture/src/web" "$fixture/src/composure" "$fixture/bin"
    mkdir -p "$fixture/src/monoleaf" "$fixture/test"
    touch "$fixture/test/test_active.py" "$fixture/test/active.bats" \
        "$fixture/test/test_composure_example.py" "$fixture/test/composure-scripts.bats"
    export CALL_LOG="$fixture/calls"
    export BATS_BIN="$fixture/bin/bats"
    export PATH="$fixture/bin:$PATH"
    for operation in build clean test package; do
        if [[ -f "$repository_root/$operation.sh" ]]; then
            cp "$repository_root/$operation.sh" "$fixture/$operation.sh"
        fi
    done
    for target in configure.sh src/cropprint/build.sh src/cropprint/scripts/package-unsigned.sh \
        src/web/build.sh src/web/clean.sh src/monoleaf/build.sh src/cropprint/clean.sh \
        src/composure/build.sh src/composure/clean.sh bin/python3 bin/bats; do
        cat > "$fixture/$target" <<'STUB'
#!/usr/bin/env bash
case "$0" in
    */src/composure/*|*/src/web/*) echo "Unexpected component" >> "$CALL_LOG"; exit 99 ;;
esac
printf '%s' "${0##*/}" >> "$CALL_LOG"
printf ' <%s>' "$@" >> "$CALL_LOG"
printf '\n' >> "$CALL_LOG"
exit "${STUB_STATUS:-0}"
STUB
        chmod +x "$fixture/$target"
    done
}

@test "retired website modes cannot start a component" {
    for operation in build test; do
        run bash "$fixture/$operation.sh" web
        [[ "$status" -eq 2 ]]
        [[ ! -e "$CALL_LOG" ]]
    done
}

@test "root scripts and CI have no website commands" {
    # The configurator can create an empty run script during a later setup.
    run grep -En 'src/web/|src/web$|wrangler' "$repository_root"/*.sh "$repository_root/.github/workflows/build.yml"
    [[ "$status" -eq 1 ]]
}

@test "default tests validate repository contracts and only active components" {
    run bash "$fixture/test.sh"
    [[ "$status" -eq 0 ]]
    [[ "$(cat "$CALL_LOG")" == *$'build.sh <test>\nbuild.sh <test>' ]]
    [[ "$(cat "$CALL_LOG")" == *'python3 <-m> <unittest>'* ]]
    [[ "$(cat "$CALL_LOG")" == *'bats <'* ]]
}

@test "repository tests exclude paused Python and Bats files before discovery" {
    run bash "$fixture/test.sh" repository
    [[ "$status" -eq 0 ]]
    local calls
    calls="$(cat "$CALL_LOG")"
    [[ "$calls" == *"test_active.py"* ]]
    [[ "$calls" == *"active.bats"* ]]
    [[ "$calls" != *"composure"* ]]
}

@test "the paused test selector cannot start a component" {
    run bash "$fixture/test.sh" composure
    [[ "$status" -eq 2 ]]
    [[ ! -e "$CALL_LOG" ]]
}

@test "root builds skip the paused component and a leftover website in every shared mode" {
    for mode in all test macos ios; do
        run /bin/bash "$fixture/build.sh" "$mode"
        [[ "$status" -eq 0 ]]
        [[ "$output" == *"Building cropprint"* ]]
        [[ "$output" == *"Building monoleaf"* ]]
        [[ "$output" != *"Building composure"* ]]
    done
}

@test "root cleanup preserves paused and external files" {
    touch "$fixture/src/web/.DS_Store" "$fixture/src/composure/.DS_Store" "$fixture/src/cropprint/.DS_Store"
    run /bin/bash "$fixture/clean.sh"
    [[ "$status" -eq 0 ]]
    [[ "$(cat "$CALL_LOG")" == "clean.sh <>" ]]
    [[ -f "$fixture/src/composure/.DS_Store" ]]
    [[ -f "$fixture/src/web/.DS_Store" ]]
    [[ ! -e "$fixture/src/cropprint/.DS_Store" ]]
}

@test "unknown test mode cannot run a component" {
    run bash "$fixture/test.sh" unknown
    [[ "$status" -eq 2 ]]
    [[ ! -e "$CALL_LOG" ]]
}

@test "test failures preserve their exit status" {
    run env STUB_STATUS=7 bash "$fixture/test.sh" cropprint
    [[ "$status" -eq 7 ]]
}

@test "unsigned packaging uses only the macOS development packager" {
    run bash "$fixture/package.sh" macos
    [[ "$status" -eq 0 ]]
    [[ "$(cat "$CALL_LOG")" == 'package-unsigned.sh <>' ]]
}

@test "package cannot select App Store publishing" {
    run bash "$fixture/package.sh" app-store
    [[ "$status" -eq 2 ]]
    [[ ! -e "$CALL_LOG" ]]
}

@test "help for each command has no component side effects" {
    for operation in build clean test package; do
        run bash "$fixture/$operation.sh" --help
        [[ "$status" -eq 0 ]]
    done
    [[ ! -e "$CALL_LOG" ]]
}

@test "extra arguments cannot reach a component" {
    for operation in build clean test package; do
        run bash "$fixture/$operation.sh" test unexpected
        [[ "$status" -eq 2 ]]
    done
    [[ ! -e "$CALL_LOG" ]]
}
