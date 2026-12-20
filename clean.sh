#!/bin/bash
# SPDX-FileCopyrightText: 2026 Outcrop Inc
# SPDX-License-Identifier: GPL-3.0-or-later
# File GUID: 3d6423f9-63b1-4cc7-a851-e69984428437
# COMPONENT: Repository cleanup routing
# PURPOSE: Validate the request before invoking component-owned output cleanup.

set -euo pipefail

if [[ $# -eq 1 && ("$1" == --help || "$1" == -h) ]]; then
    printf '%s\n' 'Usage: clean.sh'
    exit 0
fi
if [[ $# -gt 0 ]]; then
    printf '%s\n' 'Usage: clean.sh' >&2
    exit 2
fi

repository_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
shopt -s nullglob
# Composure is paused. Keep cleanup inside active application directories.
app_cleaners=("$repository_root"/src/{cropprint,monoleaf}/clean.sh "$repository_root"/src/app/*/clean.sh)
for cleaner in "${app_cleaners[@]}"; do
    [[ -f "$cleaner" ]] || continue
    app_directory="$(dirname -- "$cleaner")"
    echo "Cleaning $(basename -- "$app_directory")"
    "$cleaner"
    find "$app_directory" -name '.DS_Store' -type f -exec rm -f -- {} +
done

rm -f -- "$repository_root/src/.DS_Store" "$repository_root/.DS_Store"
echo "Repository cleanup complete."
