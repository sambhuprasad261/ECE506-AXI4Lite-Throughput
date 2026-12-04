#!/usr/bin/env bash
set -euo pipefail

variant=${1:-both}
case "$variant" in
    baseline|buffered) variants=("$variant") ;;
    both) variants=(baseline buffered) ;;
    *) printf 'Usage: %s [baseline|buffered|both]\n' "$0" >&2; exit 2 ;;
esac
if ! dc_bin=$(command -v dc_shell || command -v dcnxt_shell); then
    printf 'Load the PSU Design Compiler environment first.\n' >&2
    exit 1
fi

: "${DC_TARGET_DB:?Set DC_TARGET_DB to your authorized standard-cell .db file}"
: "${DC_CLOCK_PERIOD:?Set DC_CLOCK_PERIOD in the library time unit}"
: "${DC_OUTPUT_LOAD:?Set DC_OUTPUT_LOAD in the library capacitance unit}"
if [[ ! -f "$DC_TARGET_DB" || ! -r "$DC_TARGET_DB" || "$DC_TARGET_DB" != *.db ]]; then
    printf 'Cannot read the standard-cell .db at %s\n' "$DC_TARGET_DB" >&2
    exit 1
fi
if [[ "$DC_TARGET_DB" != /* ]]; then
    DC_TARGET_DB="$PWD/$DC_TARGET_DB"
fi
export DC_TARGET_DB DC_CLOCK_PERIOD DC_OUTPUT_LOAD

WEEK4_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
DC_RUN_TAG=${DC_RUN_TAG:-$(date +%Y%m%d_%H%M%S)_$$}
if [[ ! "$DC_RUN_TAG" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]*$ ]]; then
    printf 'Invalid DC_RUN_TAG. Use letters, digits, dots, underscores or hyphens.\n' >&2
    exit 2
fi
export WEEK4_ROOT DC_RUN_TAG

for design in "${variants[@]}"; do
    output="$WEEK4_ROOT/Results/DC/$DC_RUN_TAG/$design"
    mkdir -p -- "$(dirname -- "$output")"
    if ! mkdir -- "$output"; then
        printf 'Choose a fresh DC_RUN_TAG to keep prior output.\n' >&2
        exit 1
    fi
    printf 'Running Design Compiler for %s. Log: %s/dc.log\n' "$design" "$output"
    if ! (cd -- "$output" && DC_VARIANT="$design" "$dc_bin" -f "$WEEK4_ROOT/Scripts/run_dc.tcl") > "$output/dc.log" 2>&1 ||
        ! grep -q "^WEEK4_DC_COMPLETE $design " "$output/dc.log"; then
        tail -40 "$output/dc.log" >&2
        exit 1
    fi
    printf 'Reports saved in %s\n' "$output"
done
