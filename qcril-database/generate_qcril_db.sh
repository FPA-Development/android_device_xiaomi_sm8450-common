#!/bin/sh
#
# SPDX-FileCopyrightText: 2025 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

set -eu

SQLITE3="$1"
OUT="$2"
shift 2

rm -f "$OUT"

OTHER_FILES=""
CONFIG_FILES=""

for f in "$@"; do
    base="$(basename "$f")"
    case "$base" in
        *_config.sql)
            CONFIG_FILES="${CONFIG_FILES}${base}|${f}
"
            ;;
        *)
            OTHER_FILES="${OTHER_FILES}${base}|${f}
"
            ;;
    esac
done

run_sorted() {
    [ -n "$1" ] || return 0
    printf "%s" "$1" | sort -t '|' -k1,1V | while IFS='|' read -r _base path; do
        [ -n "$path" ] || continue
        "$SQLITE3" "$OUT" < "$path"
    done
}

run_sorted "$OTHER_FILES"
run_sorted "$CONFIG_FILES"
