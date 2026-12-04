#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"
for tool in vsim vcover; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf 'Load the PSU Questa environment. Missing tool: %s\n' "$tool" >&2
        exit 1
    fi
done
mkdir -p Results

run_case() {
    local variant=$1 test=$2 seed=$3
    local result="Results/questa_${variant}_${test}_${seed}"
    WEEK3_BATCH=1 WEEK3_VARIANT="$variant" WEEK3_TEST="$test" WEEK3_SEED="$seed" \
        vsim -c -l "${result}_session.log" -do 'do Scripts/run.do'
    if [[ ! -s "$result.ucdb" ]] || ! grep -q 'WEEK3_PASS' "$result.log"; then
        printf 'Missing pass marker or coverage database for %s\n' "$result" >&2
        exit 1
    fi
}

for variant in baseline buffered; do
    run_case "$variant" smoke 1
    run_case "$variant" directed 1
    inputs=("Results/questa_${variant}_smoke_1.ucdb"
            "Results/questa_${variant}_directed_1.ucdb")
    for seed in 11 29 47; do
        run_case "$variant" random "$seed"
        inputs+=("Results/questa_${variant}_random_$seed.ucdb")
    done
    output="Results/questa_$variant"
    vcover merge "${output}_merged.ucdb" "${inputs[@]}"
    vcover report -cvg -details -output "${output}_functional.txt" "${output}_merged.ucdb"
    vcover report -codeAll -details -output "${output}_code.txt" "${output}_merged.ucdb"
    vcover report -assert -details -output "${output}_assertions.txt" "${output}_merged.ucdb"
done
printf 'Week 3 regression complete. Results are in %s/Results\n' "$root"
