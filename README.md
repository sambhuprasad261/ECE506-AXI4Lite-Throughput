# Improving AXI4-Lite Write Throughput

ECE 506 final project by Sambhu Prasad Gangapatnam. This guide reproduces the PSU Linux runs for the baseline and FIFO-buffered register interfaces. It covers the live Questa demo, the complete simulation regression, Design Compiler, VC Formal, and JasperGold.

## 1. Start in Final_Project

Run the Bash blocks in a **PSU Linux terminal**. Use a terminal inside **PSU VNC** for the GUI blocks. Run Tcl blocks in the **Questa Transcript** panel.

```bash
cd "$HOME/Documents/ECE506-AXI4Lite-Throughput/Final_Project"
pwd

questa_bin=/pkgs/mentor/questa/2021.3_1/questasim/bin
export VSIM_BIN="$questa_bin/vsim"
export VCOVER_BIN="$questa_bin/vcover"
"$VSIM_BIN" -version
```

If your checkout or extracted archive is elsewhere, change the `cd` path so that `RTL/`, `Smoke_Test/`, and `Directed_Comparison/` are directly under the working directory. If Questa is already on your PATH, you can set `VSIM_BIN=$(command -v vsim)` and `VCOVER_BIN=$(command -v vcover)` instead, and export both variables.

If you just extracted the original `Final_Project.zip`, apply the [one-time launcher repair](#8-repair-older-questa-launchers) before starting the batch runs. The PSU copy that produced the successful `uvm_fixed_20261207_175317` run already had the completion-marker fix.

## 2. Run the live Questa demo

Use **two PSU VNC terminal tabs**, each in `Final_Project` with the Questa variables above set.

**Tab 1: baseline**

```bash
QUESTA_GUI=1 bash Directed_Comparison/Scripts/run.sh baseline
```

**Tab 2: buffered**

```bash
QUESTA_GUI=1 bash Directed_Comparison/Scripts/run.sh buffered
```

Each launcher runs the complete directed test, prints its results directory, and leaves Questa open. Look for `DIRECTED_COMPARISON_PASS` and `METRIC` in the console or transcript. A stop at the testbench’s `$finish` after the pass marker is expected.

### Show only the DUT signals

In the **baseline** Questa Transcript, paste this block after the test finishes. For the **buffered** GUI, paste the same block with the first line changed to `set variant buffered`.

```tcl
set variant baseline
set dut sim:/tb_directed_comparison/$variant/dut
if {[catch {examine ${dut}/aclk}]} {
    error "Check that the selected variant matches the loaded directed comparison."
}

view wave
catch {delete wave *}

foreach sig {aclk bvalid bready commit_write} {
    add wave -label $sig ${dut}/$sig
}

if {$variant eq "buffered"} {
    foreach fifo {aw_fifo w_fifo b_fifo} {
        add wave -label ${fifo}_count -radix unsigned ${dut}/${fifo}/count
    }
    wave zoom range 4615ns 4715ns
} else {
    add wave -label aw_pending ${dut}/aw_pending
    add wave -label w_pending ${dut}/w_pending
    wave zoom range 3495ns 3595ns
}
```

Count a completed write at a rising `aclk` edge with `bvalid` and `bready` high.

| GUI | Marked B transfers in the submitted run | Spacing |
|---|---|---|
| Baseline | 3515, 3545, 3575 ns | 30 ns, or three clocks |
| Buffered | 4635, 4645, 4655 ns | 10 ns, or one clock |

To inspect the write address, data, strobes and response code too, use this **in the same Transcript** after setting `dut` above.

```tcl
foreach sig {aresetn awvalid awready wvalid wready} {
    add wave -label $sig ${dut}/$sig
}
foreach sig {awaddr wdata wstrb bresp} {
    add wave -label $sig -radix hexadecimal ${dut}/$sig
}
```

### Read the submitted benchmark logs

Run this in **Bash**. If you just ran a new pair, use its tag from Section 3. For individually launched GUI runs with different tags, use the two transcript paths printed by those launchers.

```bash
sim_tag=report_20261207_173138
grep -H -E 'METRIC|LATENCY|DIRECTED_COMPARISON_PASS' \
  Directed_Comparison/Results/{baseline,buffered}/"$sim_tag"/transcript.log
```

| Directed metric | Baseline | Buffered |
|---|---:|---:|
| B transfers in 300 measured cycles | 100 | 300 |
| Writes per cycle | 0.333333 | 1.000000 |
| Cycles for all 400 writes | 1200 | 402 |
| Latency min / mean / max, cycles | 2 / 2.000 / 2 | 2 / 2.000 / 2 |

Both runs report `DIRECTED_COMPARISON_PASS`. This benchmark holds `bready` high and uses a 10 ns clock.

## 3. Run smoke and directed tests in batch

Start a fresh tag for each pair. The launchers create a results directory for each invocation.

```bash
bash Smoke_Test/Scripts/run.sh

sim_tag="report_$(date +%Y%m%d_%H%M%S)_$$"
AXI_RUN_TAG="$sim_tag" bash Directed_Comparison/Scripts/run.sh baseline &&
AXI_RUN_TAG="$sim_tag" bash Directed_Comparison/Scripts/run.sh buffered &&
grep -H -E 'METRIC|LATENCY|DIRECTED_COMPARISON_PASS' \
  Directed_Comparison/Results/{baseline,buffered}/"$sim_tag"/transcript.log
```

The smoke test is baseline only. Its expected marker is `BASELINE_SMOKE_PASS`. For the smoke GUI, run `QUESTA_GUI=1 bash Smoke_Test/Scripts/run.sh` in a VNC terminal. The smoke DUT is `sim:/tb_smoke/dut`. Each smoke or directed run writes `transcript.log`, `simulation.wlf`, and `simulation.vcd`.

To reopen an existing directed waveform after the simulator has closed, set `sim_tag` to the folder name printed for that run and use one of these commands. Select the recorded signals from the Objects panel.

```bash
"$VSIM_BIN" -gui -view "Directed_Comparison/Results/baseline/$sim_tag/simulation.wlf"
# Or open the buffered run.
"$VSIM_BIN" -gui -view "Directed_Comparison/Results/buffered/$sim_tag/simulation.wlf"
```

If you prefer to run the macros inside Questa, open a blank GUI from `Final_Project` with `"$VSIM_BIN" -gui` in Bash. In its **Transcript**, run the first line once and then choose one macro. If an old design is loaded and you need to change directory, run `quit -sim` before `cd`.

```tcl
set ::env(FINAL_PROJECT_ROOT) [file normalize [pwd]]

# Smoke test
do [file join $::env(FINAL_PROJECT_ROOT) Smoke_Test Scripts run.do]

# Directed comparison. Change baseline to buffered for the other design.
set axi_variant baseline
do [file join $::env(FINAL_PROJECT_ROOT) Directed_Comparison Scripts run.do]

# One buffered UVM directed test
set axi_variant buffered
set axi_test directed
set axi_seed 1
do [file join $::env(FINAL_PROJECT_ROOT) UVM Scripts run.do]
```

### Optional Icarus simulation

On a system with `iverilog` and `vvp`, these run the smoke and directed SystemVerilog tests and save a VCD.

```bash
bash Tools/Icarus/run.sh Smoke_Test baseline
bash Tools/Icarus/run.sh Directed_Comparison baseline
bash Tools/Icarus/run.sh Directed_Comparison buffered
```

## 4. Run the complete UVM regression

### Run all ten cases and merge coverage

```bash
uvm_tag="uvm_report_$(date +%Y%m%d_%H%M%S)_$$"
AXI_RUN_TAG="$uvm_tag" bash UVM/Scripts/regression.sh both
```

For each variant, the regression runs `smoke_1`, `directed_1`, `random_11`, `random_29`, and `random_47`. It writes `merged.ucdb`, `functional_coverage.txt`, `code_coverage.txt`, and `assertion_coverage.txt` under `UVM/Results/<variant>/<run-tag>/`.

If a passing smoke run is followed by a return to the shell and the remaining cases are missing, use [Section 8](#8-repair-older-questa-launchers), then repeat the regression with a **new** tag.

### Check and package the results

Use the `uvm_tag` from the successful run. Use `uvm_fixed_20261207_175317` to inspect the submitted run if its files are already present.

```bash
grep -H -E 'UVM_(ERROR|FATAL)[[:space:]]*:' \
  UVM/Results/{baseline,buffered}/"$uvm_tag"/{smoke_1,directed_1,random_11,random_29,random_47}/transcript.log

grep -H -i 'coverage' \
  UVM/Results/{baseline,buffered}/"$uvm_tag"/functional_coverage.txt | head -20
```

The submitted regression had five cases per design, zero UVM errors and fatals, and 55/55 baseline versus 71/71 buffered functional bins. The runner checks that each case produced a nonempty coverage database. When using the repaired launcher, find `AXI_SIM_COMPLETE UVM` in the case’s `console.log` as well.

After the regression succeeds, archive the ten case transcripts and six coverage reports.

```bash
tar -czf "${uvm_tag}.tar.gz" \
  UVM/Results/{baseline,buffered}/"$uvm_tag"/{functional_coverage.txt,code_coverage.txt,assertion_coverage.txt} \
  UVM/Results/{baseline,buffered}/"$uvm_tag"/{smoke_1,directed_1,random_11,random_29,random_47}/transcript.log

tar -tzf "${uvm_tag}.tar.gz"
```

### Run a single UVM case

Use one command at a time. Add `QUESTA_GUI=1` for the GUI. The DUT variant, test, and seed are the last three arguments.

```bash
bash Tools/Questa/run_case.sh UVM baseline smoke 1
bash Tools/Questa/run_case.sh UVM buffered directed 1
bash Tools/Questa/run_case.sh UVM buffered random 47

QUESTA_GUI=1 bash Tools/Questa/run_case.sh UVM buffered directed 1
```

If Questa cannot find `uvm_macros.svh`, set `UVM_HOME` to a matching UVM installation containing `src/uvm_macros.svh`. The launcher links Questa’s `mtiUvm` library.

## 5. Synthesize both designs with Design Compiler

Run this in Bash after loading the PSU Design Compiler environment.

```bash
command -v dc_shell || command -v dcnxt_shell

dc_tag="matched_10ns_$(date +%Y%m%d_%H%M%S)_$$"
DC_RUN_TAG="$dc_tag" DC_CLOCK_PERIOD=10 DC_OUTPUT_LOAD=0.01 \
  bash DC_Compiler/Scripts/run.sh both
```

The launcher defaults to `DC_Compiler/Library/osu05_stdcells.db`. Collect `area.rpt`, `qor.rpt`, `setup.rpt`, `timing_setup.rpt`, and the mapped netlist under `DC_Compiler/Results/<variant>/$dc_tag/`.

```bash
grep -H -E 'Total cell area' \
  DC_Compiler/Results/{baseline,buffered}/"$dc_tag"/area.rpt
grep -H -E 'slack \(' \
  DC_Compiler/Results/{baseline,buffered}/"$dc_tag"/timing_setup.rpt | head -24
```

For the submitted matched run, set `dc_tag=matched_10ns_20261207_180011` if those reports are present. The reported mapped cell areas were 475,569 and 638,064 library units. The FPV and RTL-to-reference SEQ commands below can run without a synthesis result.

## 6. Run Synopsys VC Formal

### Batch runs for both variants

```bash
command -v vcf

bash VC_Formal/Scripts/run.sh FPV both
bash VC_Formal/Scripts/run.sh AEP both
bash VC_Formal/Scripts/run.sh COV both
bash VC_Formal/Scripts/run.sh FXP both
env -u SEQ_NETLIST bash VC_Formal/Scripts/run.sh SEQ both
```

The final command explicitly selects the default RTL-to-reference SEQ flow by clearing any inherited mapped netlist setting. Replace `both` with `baseline` or `buffered` to run only one design.

### GUI in Verdi

Run one app at a time in PSU VNC. For example, open buffered FPV for the presentation.

```bash
FORMAL_GUI=1 bash VC_Formal/Scripts/run.sh FPV buffered
```

Use the same command with `AEP`, `COV`, `FXP`, or `SEQ` and the desired variant. If the tool is outside your PATH, set and export `VCF_BIN` to its full executable path. The GUI launcher keeps running while Verdi is open.

| App | Reports to review under `VC_Formal/<app>/Results/<variant>/<run>/` |
|---|---|
| FPV | `assertions.rpt`, `reachability.rpt`, `proof_details.rpt` |
| AEP | `aep_results.rpt` |
| COV | `cov_reachability.rpt` |
| FXP | `fxp_results.rpt` |
| SEQ | `seq_mappings.rpt`, `seq_results.rpt` |

### Optional RTL-to-mapped-netlist SEQ

Run Section 5 first. Keep `dc_tag` set to the corresponding synthesis tag. Run one mapped comparison per variant. The bundled cell models are in `VC_Formal/SEQ/Library/osu05_stdcells.v`.

```bash
SEQ_NETLIST="DC_Compiler/Results/baseline/$dc_tag/axi_lite_baseline_mapped.v" \
  bash VC_Formal/Scripts/run.sh SEQ baseline

SEQ_NETLIST="DC_Compiler/Results/buffered/$dc_tag/axi_lite_buffered_mapped.v" \
  bash VC_Formal/Scripts/run.sh SEQ buffered
```

Check each mapping and property in the `rtl_to_netlist_*` directory. The submitted SEQ screenshots show RTL-to-reference results. A completed mapped-netlist proof requires its own result.

## 7. Run Cadence JasperGold

### Batch runs for both variants

```bash
command -v jg || command -v jaspergold

bash JasperGold/Scripts/run.sh FPV both
bash JasperGold/Scripts/run.sh SEC both
bash JasperGold/Scripts/run.sh COV both
bash JasperGold/Scripts/run.sh XPROP both
bash JasperGold/Scripts/run.sh Superlint both
bash JasperGold/Scripts/run.sh CDC both
```

### GUI

Run one app at a time in PSU VNC. Use this command and change the app or variant as needed.

```bash
FORMAL_GUI=1 bash JasperGold/Scripts/run.sh COV buffered
```

Set and export `JASPER_BIN` to the full executable path if neither default name is on PATH. Reports and the GUI session are in `JasperGold/<app>/Results/<variant>/<run>/`. Check `formal_results.rpt` when available, or open the session and inspect `run.log`. For CDC/RDC, check `domains.csv`, `pairs.csv`, and `violations.csv`. A `run.complete` marker in either formal tool indicates that reporting finished. Review individual properties before reporting a proof result.

## 8. Repair older Questa launchers

Run this **once from Final_Project** if your copy of `Tools/Questa/run_case.sh` checks `AXI_SIM_COMPLETE` only in `transcript.log`, or if the old shared Tcl macro tries to restore the working directory while the GUI still has a loaded design. The smoke test in the submitted first UVM attempt passed, but the message landed on the console and the regression stopped before case two. This update preserves the simulator exit-status check and the UCDB check. It keeps a backup of any file it edits.

```bash
python3 - <<'PY'
from pathlib import Path

runner = Path("Tools/Questa/run_case.sh")
macro = Path("Tools/Questa/run.tcl")
runner_text = runner.read_text()
macro_text = macro.read_text()

marker = 'grep -Fq "AXI_SIM_COMPLETE $flow $variant"'
old_check = marker + ' "$out/transcript.log"'
launch_end = """-do 'do [file join $::env(FINAL_PROJECT_ROOT) $::env(AXI_FLOW) Scripts run.do]'"""
console_capture = '2>&1 | tee "$out/console.log"'
new_check = (
    'if ! ' + marker + ' "$out/console.log" &&\n'
    '   ! ' + old_check + '; then\n'
    '    printf "Questa completion marker missing. See %s/console.log\\n" "$out" >&2\n'
    '    exit 1\n'
    'fi'
)

updated_runner = runner_text
if old_check in runner_text.splitlines():
    if console_capture not in runner_text:
        if runner_text.count(launch_end + "\n") != 1:
            raise SystemExit("Unknown Questa launcher layout. Inspect run_case.sh before editing.")
        updated_runner = updated_runner.replace(
            launch_end + "\n", launch_end + " " + console_capture + "\n", 1
        )
    updated_runner = updated_runner.replace("\n" + old_check + "\n", "\n" + new_check + "\n", 1)

old_cwd = (
    "    set cwd [pwd]\n"
    "    set failed [catch {axi_run $root $flow $batch} message options]\n"
    "    cd $cwd\n"
)
updated_macro = macro_text.replace(old_cwd, "    set failed [catch {axi_run $root $flow $batch} message options]\n", 1)

for path, original, updated in (
    (runner, runner_text, updated_runner),
    (macro, macro_text, updated_macro),
):
    if updated == original:
        print("No matching legacy code in " + str(path))
        continue
    backup = path.with_name(path.name + ".before_questa_fix")
    if not backup.exists():
        backup.write_text(original)
    path.write_text(updated)
    print("Updated " + str(path) + ". Backup: " + str(backup))
PY

bash -n Tools/Questa/run_case.sh
```

Use a fresh tag when you rerun. For the demo, keep the loaded GUI’s working directory in its run folder and use a PSU Linux terminal tab for the separate Bash launchers.

## References

- [Project repository](https://github.com/sambhuprasad261/ECE506-AXI4Lite-Throughput)
- [Design notes](Docs/Design.md), [UVM architecture](Docs/UVM_Architecture.md), and [original run guide](Docs/Run_Guide.md)
- [Questa SIM Command Reference, Wave zoom](https://ww1.microchip.com/downloads/aemDocuments/documents/FPGA/swdocs/questasim/questa_sim_ref_2024_2.pdf#page=1108) and [saved WLF viewing](https://ww1.microchip.com/downloads/aemDocuments/documents/FPGA/swdocs/questasim/questa_sim_ref_2024_2.pdf#page=1061)
