#!/usr/bin/env bash
set -euo pipefail

variant=${1:-buffered}
if [[ "$variant" != baseline && "$variant" != buffered ]]; then
    printf 'Usage: %s [baseline|buffered]\n' "$0" >&2
    exit 2
fi
if ! command -v vcf >/dev/null 2>&1; then
    printf 'Load the PSU Synopsys VC Formal environment first. Missing tool: vcf\n' >&2
    exit 1
fi
export WEEK3_ROOT
WEEK3_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
export WEEK3_VARIANT="$variant"
export WEEK3_FORMAL_LIMIT="${WEEK3_FORMAL_LIMIT:-5M}"
results="$WEEK3_ROOT/Results/FPV/$variant"
mkdir -p "$results"
cd "$results"
vcf -batch -f "$WEEK3_ROOT/Formal/run_fpv.tcl" 2>&1 | tee run.log
if ! grep -q "^WEEK3_FPV_REPORTS_READY$" run.log; then
    printf 'Formal script did not finish. Check %s/run.log\n' "$results" >&2
    exit 1
fi
for report in assertions.rpt reachability.rpt proof_details.rpt coi.rpt proof_core.rpt; do
    if [[ ! -s "$report" ]]; then
        printf 'Missing %s. Check %s/run.log\n' "$report" "$results" >&2
        exit 1
    fi
done
printf 'VC Formal reports are in %s. Inspect the result and depth for each goal.\n' "$results"
