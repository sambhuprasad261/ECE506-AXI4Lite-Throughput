#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
flow=${1:-}
variant=${2:-baseline}
test=${3:-directed}
seed=${4:-1}
case "$flow:$variant" in
    Smoke_Test:baseline|Directed_Comparison:baseline|Directed_Comparison:buffered|UVM:baseline|UVM:buffered) ;;
    *) printf 'Select Smoke_Test baseline, Directed_Comparison {baseline|buffered}, or UVM {baseline|buffered}.\n' >&2; exit 2 ;;
esac
case "$test" in smoke|directed|random) ;; *) printf 'Select smoke, directed, or random.\n' >&2; exit 2 ;; esac
if [[ ! "$seed" =~ ^[1-9][0-9]{0,9}$ ]] || (( seed > 2147483647 )); then
    printf 'Use a seed from 1 to 2147483647.\n' >&2
    exit 2
fi

if ! vsim_bin=$(command -v "${VSIM_BIN:-vsim}"); then
    printf 'Load Questa or set VSIM_BIN to its executable.\n' >&2
    exit 1
fi
tag=${AXI_RUN_TAG:-$(date +%Y%m%d_%H%M%S)_$$}
if [[ ! "$tag" =~ ^[[:alnum:]][[:alnum:]_.-]*$ ]]; then
    printf 'Invalid run tag.\n' >&2
    exit 2
fi
out="$root/$flow/Results/$variant/$tag"
if [[ "$flow" == UVM ]]; then out="$out/${test}_$seed"; fi
mkdir -p -- "$(dirname -- "$out")"
mkdir -- "$out"
printf 'Results: %s\n' "$out"

flags=(-c)
batch=1
if [[ "${QUESTA_GUI:-0}" == 1 ]]; then
    flags=(-gui)
    batch=0
fi
cd "$out"
FINAL_PROJECT_ROOT="$root" AXI_FLOW="$flow" AXI_BATCH="$batch" AXI_VARIANT="$variant" AXI_TEST="$test" AXI_SEED="$seed" AXI_RUN_TAG="$tag" \
    "$vsim_bin" "${flags[@]}" -l "$out/session.log" \
        -do 'do [file join $::env(FINAL_PROJECT_ROOT) $::env(AXI_FLOW) Scripts run.do]'
grep -Fq "AXI_SIM_COMPLETE $flow $variant" "$out/transcript.log"
if [[ "$flow" == UVM ]]; then test -s "$out/coverage.ucdb"; fi
