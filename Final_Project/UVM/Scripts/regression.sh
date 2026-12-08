#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
selection=${1:-both}
case "$selection" in
    baseline|buffered) variants=("$selection") ;;
    both) variants=(baseline buffered) ;;
    *) printf 'Select baseline, buffered, or both.\n' >&2; exit 2 ;;
esac
if ! vcover_bin=$(command -v "${VCOVER_BIN:-vcover}"); then
    printf 'Load Questa or set VCOVER_BIN to its vcover executable.\n' >&2
    exit 1
fi
export QUESTA_GUI=0
export AXI_RUN_TAG=${AXI_RUN_TAG:-$(date +%Y%m%d_%H%M%S)_$$}
runner="$root/Tools/Questa/run_case.sh"
for variant in "${variants[@]}"; do
    result="$root/UVM/Results/$variant/$AXI_RUN_TAG"
    bash "$runner" UVM "$variant" smoke 1
    bash "$runner" UVM "$variant" directed 1
    inputs=("$result/smoke_1/coverage.ucdb" "$result/directed_1/coverage.ucdb")
    for seed in 11 29 47; do
        bash "$runner" UVM "$variant" random "$seed"
        inputs+=("$result/random_$seed/coverage.ucdb")
    done
    "$vcover_bin" merge "$result/merged.ucdb" "${inputs[@]}"
    "$vcover_bin" report -cvg -details -output "$result/functional_coverage.txt" "$result/merged.ucdb"
    "$vcover_bin" report -codeAll -details -output "$result/code_coverage.txt" "$result/merged.ucdb"
    "$vcover_bin" report -assert -details -output "$result/assertion_coverage.txt" "$result/merged.ucdb"
    printf 'Merged reports: %s\n' "$result"
done
