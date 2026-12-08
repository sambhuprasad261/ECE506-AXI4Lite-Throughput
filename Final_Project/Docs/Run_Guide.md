# Reproduce the AXI4-Lite project

All commands below start from `Final_Project`. Load the installed tools on PSU Linux. For GUI mode, use a VNC terminal with an active display. Each batch or GUI invocation prints the directory where it keeps its scripts' outputs.

## Questa simulation

Use `VSIM_BIN` if `vsim` is available by full path. The UVM regression also needs `vcover` on PATH or in `VCOVER_BIN`. Set `UVM_HOME` to a matching UVM installation if Questa cannot resolve `uvm_macros.svh`. The Tcl scripts use the installation's `mtiUvm` library.

| Flow | Command | Results |
|---|---|---|
| Baseline smoke | `bash Smoke_Test/Scripts/run.sh` | `Smoke_Test/Results/baseline/<run>/` |
| Shared directed tests | `bash Directed_Comparison/Scripts/run.sh baseline` and `bash Directed_Comparison/Scripts/run.sh buffered` | `Directed_Comparison/Results/<variant>/<run>/` |
| Complete UVM regression | `bash UVM/Scripts/regression.sh both` | `UVM/Results/<variant>/<run>/` |
| One UVM case | `bash Tools/Questa/run_case.sh UVM buffered directed 1` | The `directed_1` case folder in the variant and run path |

The smoke and comparison folders write `transcript.log`, `simulation.vcd`, and `simulation.wlf`. The UVM regression runs smoke and directed with seed 1 and constrained-random with seeds 11, 29, and 47 for each variant. Each case has its own transcript, waveform and UCDB. The variant run folder has the merged UCDB and functional, code, and assertion reports. The Tcl uses the pass indicator from the simulated top to check each run before declaring success.

For a waveform window, use the same single-run commands with `QUESTA_GUI=1`.

```bash
QUESTA_GUI=1 bash Smoke_Test/Scripts/run.sh
QUESTA_GUI=1 bash Directed_Comparison/Scripts/run.sh buffered
QUESTA_GUI=1 bash Tools/Questa/run_case.sh UVM buffered directed 1
```

In the Questa Transcript, start from `Final_Project` and set its absolute path once. Use this path for each macro because Questa stays in the results folder after loading the design.

```tcl
set ::env(FINAL_PROJECT_ROOT) [file normalize [pwd]]
do [file join $::env(FINAL_PROJECT_ROOT) Smoke_Test Scripts run.do]

set axi_variant baseline
do [file join $::env(FINAL_PROJECT_ROOT) Directed_Comparison Scripts run.do]
set axi_variant buffered
do [file join $::env(FINAL_PROJECT_ROOT) Directed_Comparison Scripts run.do]

set axi_variant buffered
set axi_test directed
set axi_seed 1
do [file join $::env(FINAL_PROJECT_ROOT) UVM Scripts run.do]
```

Enter the `bash` commands in the PSU Linux terminal and the `do` commands in the Questa Transcript.

You can use native Icarus Verilog for the directed flows.

```bash
bash Tools/Icarus/run.sh Smoke_Test baseline
bash Tools/Icarus/run.sh Directed_Comparison baseline
bash Tools/Icarus/run.sh Directed_Comparison buffered
```

## Synopsys Design Compiler

```bash
command -v dc_shell || command -v dcnxt_shell
bash DC_Compiler/Scripts/run.sh both
```

The launcher uses `DC_Compiler/Library/osu05_stdcells.db` by default. The default clock period is 10 ns and the output load is 0.01 pF. Set `DC_TARGET_DB`, `DC_CLOCK_PERIOD`, or `DC_OUTPUT_LOAD` to override those settings. The Tcl expresses clock, delay and load settings in the selected library's units. Use the same settings for the comparison.

Mapped Verilog, generated SDC, setup and timing checks, area, QoR, and the Design Compiler transcript are written to `DC_Compiler/Results/<variant>/<run>/`. Set `DC_RUN_TAG` to a fresh descriptive tag to make the netlist path predictable.

```bash
DC_RUN_TAG=matched_10ns bash DC_Compiler/Scripts/run.sh both
```

## Synopsys VC Formal

```bash
command -v vcf
bash VC_Formal/Scripts/run.sh FPV both
bash VC_Formal/Scripts/run.sh AEP both
bash VC_Formal/Scripts/run.sh SEQ both
bash VC_Formal/Scripts/run.sh COV both
bash VC_Formal/Scripts/run.sh FXP both
```

Replace `both` with `baseline` or `buffered` for a single design. Set `FORMAL_GUI=1` to open Verdi, `VCF_BIN` to specify the executable, or `VCF_PROOF_LIMIT` to change the proof limit. Each app runs in `VC_Formal/<app>/Results/<variant>/<run>/`.

| App | Purpose | Main output |
|---|---|---|
| FPV | Compare AXI behavior against the independent model and check safety and reachability | `assertions.rpt`, `reachability.rpt`, `proof_details.rpt`, and available COI/proof-core reports |
| AEP | Prove extracted RTL properties | `aep_results.rpt` |
| SEQ | Compare the selected RTL with its model, or compare RTL with its mapped netlist | `seq_mappings.rpt`, `seq_results.rpt` |
| COV | Measure line and condition reachability after reset | `cov_reachability.rpt` |
| FXP | Check X propagation from internal sources and idle request payloads | `fxp_results.rpt` |

FPV saves proof and reachability reports before attempting optional coverage exports. If an installed command rejects a reporting option, read the corresponding `*.error.txt` diagnostic. `FPV_HARNESS=pin_model` selects the earlier interface-driven harness for a reproduction run. The default reference-model harness uses its own handshakes.

### VC Formal SEQ with a mapped netlist

Run Design Compiler first. Then point SEQ at the new mapped Verilog for the same DUT.

```bash
SEQ_NETLIST=DC_Compiler/Results/baseline/matched_10ns/axi_lite_baseline_mapped.v \
  bash VC_Formal/Scripts/run.sh SEQ baseline

SEQ_NETLIST=DC_Compiler/Results/buffered/matched_10ns/axi_lite_buffered_mapped.v \
  bash VC_Formal/Scripts/run.sh SEQ buffered
```

The launcher loads `VC_Formal/SEQ/Library/osu05_stdcells.v` by default. Set `SEQ_CELLS` if you synthesized using a different library and have its matching Verilog models. Gate-level and reference-model SEQ runs use different directory prefixes for easy comparison. Review the mapping and all five comparison properties, which cover ready, valid, and valid-qualified payloads.

## Cadence JasperGold

```bash
command -v jg || command -v jaspergold
bash JasperGold/Scripts/run.sh FPV both
bash JasperGold/Scripts/run.sh SEC both
bash JasperGold/Scripts/run.sh COV both
bash JasperGold/Scripts/run.sh XPROP both
bash JasperGold/Scripts/run.sh Superlint both
bash JasperGold/Scripts/run.sh CDC both
```

For GUI, prefix a command with `FORMAL_GUI=1`, such as `FORMAL_GUI=1 bash JasperGold/Scripts/run.sh FPV buffered`. Use `JASPER_BIN` for a specific executable. Proof and coverage time settings can be overridden with `JASPER_PROOF_LIMIT` and `JASPER_COV_LIMIT`. The app session and exported reports go in `JasperGold/<app>/Results/<variant>/<run>/`. For GUI review, confirm the intended DUT appears in the hierarchy. Back up the selected session or text reports after each run.

| App | Outputs and review |
|---|---|
| FPV | Property results and reachability witnesses |
| SEC | Equivalent interface mapping and per-property results for the selected DUT and reference |
| COV | Coverage GUI metrics for COI, stimuli, proof and bound, plus the property report |
| XPROP | Native X-propagation checks and any precondition witnesses |
| Superlint | Structural and automatic formal checks. Review default-case traces in the FIFO against intended idle and simultaneous-transfer behavior. |
| CDC | `domains.csv`, `pairs.csv`, and `violations.csv`. Review reset-domain findings and reset release separately from the clock-domain crossing count. |

The completion file records that the app script reached the reporting step. Determine proof outcomes and unresolved properties from the actual result report or application session log.
