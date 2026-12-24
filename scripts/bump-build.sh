#!/usr/bin/env bash
# bump-build.sh — increment CURRENT_PROJECT_VERSION by one
#
# The build number is a plain counter: 1, 2, 3, … It only ever goes up by one per
# bump and is identical on every target (app + tests) and configuration.
# MARKETING_VERSION is edited by hand for releases (see RELEASE.md); this script
# never touches it.
#
# Usage:
#   ./scripts/bump-build.sh          # increment and print the new number
#   ./scripts/bump-build.sh --show   # print the current number, change nothing
#   ./scripts/bump-build.sh --set N  # force a specific number (rare)
#
# Commit the pbxproj change together with the build it describes.

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PBX="$PROJECT_ROOT/wthrr.xcodeproj/project.pbxproj"

current=$(grep -m1 'CURRENT_PROJECT_VERSION' "$PBX" | sed -E 's/.*= *([0-9]+);.*/\1/')
[[ -n "$current" ]] || { echo "No CURRENT_PROJECT_VERSION in $PBX" >&2; exit 1; }

case "${1:-}" in
    --show) echo "$current"; exit 0 ;;
    --set)  next="${2:?--set needs a number}"; [[ "$next" =~ ^[0-9]+$ ]] || { echo "Not a number: $next" >&2; exit 1; } ;;
    "")     next=$(( current + 1 )) ;;
    *)      echo "Unknown flag: $1" >&2; exit 1 ;;
esac

sed -i '' -E "s/(CURRENT_PROJECT_VERSION = )[0-9]+;/\1${next};/" "$PBX"
echo "$next"
