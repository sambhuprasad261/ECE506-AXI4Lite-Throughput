#!/usr/bin/env bash
set -euo pipefail

family=${1:-}
app=${2:-}
selection=${3:-both}
if [[ $# -lt 2 || $# -gt 3 ]]; then
    printf 'Usage: run.sh APP [baseline|buffered|both]\n' >&2
    exit 2
fi
app=${app^^}
case "$selection" in
    baseline|buffered) variants=("$selection") ;;
    both) variants=(baseline buffered) ;;
    *) printf 'Select baseline, buffered, or both.\n' >&2; exit 2 ;;
esac

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
export FINAL_PROJECT_ROOT="$root"
export VCF_PROOF_LIMIT="${VCF_PROOF_LIMIT:-5M}"
export JASPER_PROOF_LIMIT="${JASPER_PROOF_LIMIT:-5m}"
export JASPER_COV_LIMIT="${JASPER_COV_LIMIT:-120s}"
flags=()
reports=()
prefix=
case "$family:$app" in
    VC_Formal:FPV)
        reports=(assertions.rpt reachability.rpt proof_details.rpt)
        case "${FPV_HARNESS:-reference}" in
            reference) ;;
            pin_model) prefix=pin_model_ ;;
            *) printf 'FPV_HARNESS must be reference or pin_model.\n' >&2; exit 2 ;;
        esac
        ;;
    VC_Formal:AEP) reports=(aep_results.rpt aep_details.rpt) ;;
    VC_Formal:SEQ)
        reports=(seq_results.rpt seq_details.rpt seq_mappings.rpt)
        prefix=rtl_to_reference_
        if [[ -n "${SEQ_NETLIST:-}" ]]; then
            if [[ "$selection" == both || ! -s "$SEQ_NETLIST" ]]; then
                printf 'For mapped SEQ, supply a nonempty SEQ_NETLIST and select one DUT.\n' >&2
                exit 2
            fi
            SEQ_NETLIST=$(realpath -- "$SEQ_NETLIST")
            SEQ_CELLS=${SEQ_CELLS:-$root/VC_Formal/SEQ/Library/osu05_stdcells.v}
            if [[ ! -s "$SEQ_CELLS" ]]; then
                printf 'Missing standard-cell Verilog model: %s\n' "$SEQ_CELLS" >&2
                exit 2
            fi
            SEQ_CELLS=$(realpath -- "$SEQ_CELLS")
            export SEQ_NETLIST SEQ_CELLS
            prefix=rtl_to_netlist_
        fi
        ;;
    VC_Formal:COV) reports=(cov_reachability.rpt cov_details.rpt) ;;
    VC_Formal:FXP) reports=(fxp_results.rpt fxp_details.rpt) ;;
    JasperGold:FPV) ;;
    JasperGold:SEC) flags=(-sec) ;;
    JasperGold:COV) flags=(-cov) ;;
    JasperGold:XPROP) flags=(-xprop) ;;
    JasperGold:SUPERLINT) app=Superlint ;;
    JasperGold:CDC)
        flags=(-cdc)
        reports=(domains.csv pairs.csv violations.csv)
        ;;
    *)
        printf 'VC Formal apps: FPV AEP SEQ COV FXP. JasperGold apps: FPV SEC COV XPROP Superlint CDC.\n' >&2
        exit 2
        ;;
esac

if [[ "$family" == VC_Formal ]]; then
    if ! tool=$(command -v "${VCF_BIN:-vcf}"); then
        printf 'Load VC Formal or set VCF_BIN to its executable.\n' >&2
        exit 1
    fi
    flags=(-batch -f)
    if [[ "${FORMAL_GUI:-0}" == 1 ]]; then flags=(-verdi -f); fi
else
    if ! tool=$(command -v "${JASPER_BIN:-jg}" || { [[ -z "${JASPER_BIN:-}" ]] && command -v jaspergold; }); then
        printf 'Load JasperGold or set JASPER_BIN to its executable.\n' >&2
        exit 1
    fi
    if [[ "${FORMAL_GUI:-0}" == 1 ]]; then flags+=(-tcl); else flags+=(-batch); fi
fi
script="$root/$family/$app/Scripts/run.tcl"
test -f "$script"
for variant in "${variants[@]}"; do
    parent="$root/$family/$app/Results/$variant"
    mkdir -p -- "$parent"
    output=$(mktemp -d "$parent/$prefix$(date +%Y%m%d_%H%M%S)_XXXXXXXX")
    printf 'Running %s %s for %s\nResults: %s\n' "$family" "$app" "$variant" "$output"
    if ! (cd -- "$output" && FINAL_VARIANT="$variant" FORMAL_RUN_DIR="$output" "$tool" "${flags[@]}" "$script") > "$output/run.log" 2>&1 ||
       ! grep -Fqx "FORMAL_REPORTS_READY $app $variant" "$output/run.complete" 2>/dev/null; then
        tail -30 "$output/run.log" >&2
        printf 'Run did not complete. Check %s/run.log and the app session log.\n' "$output" >&2
        exit 1
    fi
    for report in "${reports[@]}"; do
        if [[ ! -f "$output/$report" || ( "$app" != CDC && ! -s "$output/$report" ) ]]; then
            printf 'Missing report %s in %s\n' "$report" "$output" >&2
            exit 1
        fi
    done
    if [[ "$family" == JasperGold && "$app" != CDC && ! -s "$output/formal_results.rpt" ]]; then
        printf 'Read the app results in the Jasper session log and inspect report_export.error.txt.\n'
    fi
    printf 'App completed. Review individual property statuses in %s\n' "$output"
done
