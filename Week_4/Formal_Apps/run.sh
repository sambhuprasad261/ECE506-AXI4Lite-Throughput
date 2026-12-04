#!/usr/bin/env bash
set -euo pipefail

family=${1:-}
app=${2:-}
variant=${3:-both}
if [[ $# -lt 2 || $# -gt 3 ]]; then
    printf 'Usage: %s {vcf|jasper} APP [baseline|buffered|both]\n' "$0" >&2
    exit 2
fi
app=$(printf '%s' "$app" | tr '[:lower:]' '[:upper:]')
case "$variant" in
    baseline|buffered) variants=("$variant") ;;
    both) variants=(baseline buffered) ;;
    *) printf 'Select baseline, buffered or both.\n' >&2; exit 2 ;;
esac

case "$family:$app" in
    vcf:FPV) reports=(assertions.rpt reachability.rpt proof_details.rpt) ;;
    vcf:AEP) reports=(aep_results.rpt aep_details.rpt) ;;
    vcf:SEQ) reports=(seq_results.rpt seq_details.rpt seq_mappings.rpt) ;;
    vcf:COV) reports=(cov_reachability.rpt cov_details.rpt) ;;
    vcf:FXP) reports=(fxp_results.rpt fxp_details.rpt) ;;
    jasper:FPV|jasper:SEC|jasper:COV|jasper:XPROP|jasper:SUPERLINT)
        reports=()
        ;;
    jasper:CDC) reports=(domains.csv pairs.csv violations.csv) ;;
    *)
        printf 'VC Formal apps: FPV AEP SEQ COV FXP. JasperGold apps: FPV SEC COV XPROP Superlint CDC.\n' >&2
        exit 2
        ;;
esac

if [[ "$family" == vcf ]]; then
    directory=VC_Formal
    if ! tool=$(command -v "${VCF_BIN:-vcf}"); then
        printf 'Load the PSU VC Formal environment or set VCF_BIN.\n' >&2
        exit 1
    fi
    flags=(-batch -f)
    if [[ "${FORMAL_GUI:-0}" == 1 ]]; then flags=(-verdi -f); fi
else
    directory=JasperGold
    flags=()
    case "$app" in
        COV) flags=(-cov) ;;
        SEC) flags=(-sec) ;;
        XPROP) flags=(-xprop) ;;
        CDC) flags=(-cdc) ;;
        SUPERLINT) app=Superlint ;;
    esac
    if ! tool=$(command -v "${JASPER_BIN:-jg}" || { [[ -z "${JASPER_BIN:-}" ]] && command -v jaspergold; }); then
        printf 'Load the PSU JasperGold environment or set JASPER_BIN.\n' >&2
        exit 1
    fi
    if [[ "${FORMAL_GUI:-0}" == 1 ]]; then
        flags+=(-tcl)
    else
        flags+=(-batch)
    fi
fi

WEEK4_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
export WEEK4_ROOT
export VCF_PROOF_LIMIT="${VCF_PROOF_LIMIT:-5M}"
export JASPER_PROOF_LIMIT="${JASPER_PROOF_LIMIT:-5m}"
script="$WEEK4_ROOT/$directory/$app/run.tcl"

for design in "${variants[@]}"; do
    parent="$WEEK4_ROOT/Results/Formal_Apps/$directory/$app/$design"
    mkdir -p -- "$parent"
    output=$(mktemp -d "$parent/$(date +%Y%m%d_%H%M%S)_XXXXXX")
    printf 'Running %s %s for %s\nLog: %s/run.log\n' "$directory" "$app" "$design" "$output"
    if ! (cd -- "$output" && WEEK4_VARIANT="$design" "$tool" "${flags[@]}" "$script") > "$output/run.log" 2>&1 ||
        ! grep -Fqx "WEEK4_FORMAL_REPORTS_READY $app $design" "$output/run.log"; then
        tail -40 "$output/run.log" >&2
        printf 'Run did not complete. See %s/run.log\n' "$output" >&2
        exit 1
    fi
    for report_file in "${reports[@]}"; do
        if [[ ! -f "$output/$report_file" || ("$app" != CDC && ! -s "$output/$report_file") ]]; then
            printf 'Missing or incomplete report %s. See %s/run.log\n' "$report_file" "$output" >&2
            exit 1
        fi
    done
    if [[ "$family:$app" == vcf:FPV ]]; then
        for diagnostic in setup.error.txt coi.error.txt proof_core.error.txt; do
            if [[ -s "$output/$diagnostic" ]]; then
                printf 'Optional FPV report incomplete. See %s/%s\n' "$output" "$diagnostic" >&2
            fi
        done
    fi
    if [[ "$family" == jasper && "$app" != CDC && ! -s "$output/formal_results.rpt" ]]; then
        printf 'Check the native output in %s/run.log. The separate result report is unavailable.\n' "$output" >&2
    else
        printf 'Reports saved in %s. Review the individual goal statuses.\n' "$output"
    fi
done
