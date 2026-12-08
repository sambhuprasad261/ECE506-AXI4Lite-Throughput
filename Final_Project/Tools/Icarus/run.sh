#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
flow=${1:-Smoke_Test}
variant=${2:-baseline}
case "$flow:$variant" in
    Smoke_Test:baseline)
        top=tb_smoke
        parameters=()
        sources=("$root/RTL/axi_lite_baseline.sv")
        marker=BASELINE_SMOKE_PASS
        ;;
    Directed_Comparison:baseline|Directed_Comparison:buffered)
        top=tb_directed_comparison
        flag=0
        if [[ "$variant" == buffered ]]; then flag=1; fi
        parameters=(-P "$top.USE_BUFFERED=$flag")
        sources=("$root/RTL/fifo2.sv" "$root/RTL/axi_lite_baseline.sv" "$root/RTL/axi_lite_buffered.sv")
        marker=DIRECTED_COMPARISON_PASS
        ;;
    *) printf 'Select Smoke_Test baseline or Directed_Comparison {baseline|buffered}.\n' >&2; exit 2 ;;
esac
command -v iverilog >/dev/null
command -v vvp >/dev/null
parent="$root/$flow/Results/$variant"
mkdir -p -- "$parent"
out=$(mktemp -d "$parent/icarus_XXXXXXXX")
cd "$out"
iverilog -g2012 -s "$top" "${parameters[@]}" -o simulation.vvp "${sources[@]}" \
    "$root/$flow/Testbench/$top.sv" 2>&1 | tee compile.log
mkdir Results
vvp simulation.vvp +VCD 2>&1 | tee transcript.log
grep -Fxq "$marker" transcript.log
waveform=(Results/*.vcd)
mv -- "${waveform[0]}" simulation.vcd
rmdir Results
printf 'Results: %s\n' "$out"
