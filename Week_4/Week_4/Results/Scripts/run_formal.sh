#!/usr/bin/env bash
set -euo pipefail

tool=${1:-}
variant=${2:-both}
case "$tool" in
    vcf)
        command=(vcf -batch -f)
        reports=(assertions.rpt reachability.rpt proof_details.rpt coi.rpt proof_core.rpt)
        ;;
    jasper)
        if ! jasper_bin=$(command -v jg || command -v jaspergold); then
            printf 'Load the PSU JasperGold environment first.\n' >&2
            exit 1
        fi
        command=("$jasper_bin" -fpv -batch)
        reports=(formal_results.rpt)
        ;;
    *) printf 'Usage: %s {vcf|jasper} [baseline|buffered|both]\n' "$0" >&2; exit 2 ;;
esac
case "$variant" in
    baseline|buffered) variants=("$variant") ;;
    both) variants=(baseline buffered) ;;
    *) printf 'Select baseline, buffered or both.\n' >&2; exit 2 ;;
esac
if ! command -v "${command[0]}" >/dev/null; then
    printf 'Load the PSU VC Formal environment first. Missing tool: %s\n' "${command[0]}" >&2
    exit 1
fi

WEEK4_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
export WEEK4_ROOT
export VCF_PROOF_LIMIT="${VCF_PROOF_LIMIT:-5M}"
export JASPER_PROOF_LIMIT="${JASPER_PROOF_LIMIT:-5m}"
run_tag=$(date +%Y%m%d_%H%M%S)_$$
for design in "${variants[@]}"; do
    output="$WEEK4_ROOT/Results/$tool/$run_tag/$design"
    mkdir -p -- "$(dirname -- "$output")"
    mkdir -- "$output"
    printf 'Running %s for %s. Log: %s/run.log\n' "$tool" "$design" "$output"
    if ! (cd -- "$output" && WEEK4_VARIANT="$design" "${command[@]}" "$WEEK4_ROOT/Scripts/run_$tool.tcl") > "$output/run.log" 2>&1 ||
        ! grep -q "^WEEK4_FPV_REPORTS_READY $tool $design$" "$output/run.log"; then
        tail -40 "$output/run.log" >&2
        exit 1
    fi
    for report in "${reports[@]}"; do
        if [[ ! -s "$output/$report" ]]; then
            printf 'Missing report %s. Check %s/run.log.\n' "$report" "$output" >&2
            exit 1
        fi
    done
    printf 'Reports saved in %s. Review the individual proof and cover statuses.\n' "$output"
done
