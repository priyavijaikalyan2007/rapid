#!/bin/bash
# SPDX-FileCopyrightText: 2026 Outcrop Inc
# SPDX-License-Identifier: GPL-3.0-or-later
# Repository: rapid
# File GUID: dfe132a6-5c03-4e4b-94c9-3db74956a865
# Created: 2026
# COMPONENT: Repository build routing
# PURPOSE: Forward the requested mode to active components only.

set -euo pipefail

repository_root="$(cd "$(dirname "$0")" && pwd)"
if [[ $# -eq 1 && ("$1" == --help || "$1" == -h) ]]; then
    printf '%s\n' 'Usage: ./build.sh [all|test|macos|ios]'
    exit 0
fi
if [[ $# -gt 1 || ! "${1:-all}" =~ ^(all|test|macos|ios)$ ]]; then
    printf '%s\n' 'Usage: ./build.sh [all|test|macos|ios]' >&2
    exit 2
fi

# Composure is paused. Only the two active apps use the older flat layout.
shopt -s nullglob
app_builders=("$repository_root"/src/{cropprint,monoleaf}/build.sh "$repository_root"/src/app/*/build.sh)
built=false
for builder in "${app_builders[@]}"; do
    [[ -f "$builder" ]] || continue
    echo "Building $(basename "$(dirname "$builder")")"
    "$builder" "$@"
    built=true
done
if [[ "$built" == false ]]; then
    echo "No application build scripts were found under $repository_root/src." >&2
    exit 1
fi
echo "Repository build complete."
