# Week 4 · AXI4-Lite synthesis and formal verification

The ECE 506 project Improving AXI4-Lite Write Throughput compares a single-outstanding baseline with a buffered peripheral. Week 4 uses the Week 3 RTL for a matched Design Compiler synthesis comparison and checks both variants with the same formal properties in VC Formal and JasperGold.

## Files in this folder

| Folder or file | Purpose |
|---|---|
| `RTL/axi_lite_baseline.sv` | Single-outstanding baseline top `axi_lite_baseline` |
| `RTL/axi_lite_buffered.sv` and `RTL/fifo2.sv` | Buffered top `axi_lite_buffered` and its two-entry FIFO |
| `Assertions/` | DUT selection wrapper, AXI4-Lite protocol checks and FIFO checks |
| `Formal/axi_lite_fpv.sv` | Shared formal top, reference model, assertions and cover properties |
| `Scripts/run_dc.sh` and `Scripts/run_dc.tcl` | Launch Design Compiler and synthesize the selected variant |
| `Scripts/run_formal.sh` and `Scripts/formal_sources.tcl` | Select the formal tool and variant and compile the shared source set |
| `Scripts/run_vcf.tcl` and `Scripts/run_jasper.tcl` | Set up clocks and reset, run analysis and write tool-specific reports |
| `Docs/RESULTS_TEMPLATE.md` | Record area, timing and formal findings |
| `Results/` | Directory for outputs from local tool runs |

Place `Week_4` alongside `Week_1`, `Week_2` and `Week_3`. The scripts use the RTL and formal sources included here. The three RTL files, formal harness and assertion files match the Week 3 project.

## Start with Design Compiler

1. Open the PSU Linux terminal and load Design Compiler. Verify `command -v dc_shell` or `command -v dcnxt_shell`.
2. Locate the standard-cell `.db` authorized for your course and confirm its time unit, capacitance unit and operating corner.
3. From the repository root, set the file path and values in library units. The example uses a 10 ns clock and 10 fF load with a library that uses ns and pF.

```bash
export DC_TARGET_DB="/actual/path/to/your_standard_cell_corner.db"
export DC_CLOCK_PERIOD=10
export DC_OUTPUT_LOAD=0.01
bash Week_4/Scripts/run_dc.sh baseline
```

After inspecting the baseline pilot, freeze the clock and run `bash Week_4/Scripts/run_dc.sh both` with the final settings. The script starts a fresh Design Compiler session for each design and saves reports under `Results/DC/<run-tag>/{baseline,buffered}/`. Use `setup.rpt` to check the selected library and constraints, `check_timing.rpt` to check timing setup, `area.rpt` for total cell area and `timing_setup.rpt` for setup slack and path endpoints. The mapped Verilog, SDC and session log are also saved. The setup comparison excludes timing from the asynchronous reset input.

## Formal checks when the corresponding tool is loaded

```bash
bash Week_4/Scripts/run_formal.sh vcf both
bash Week_4/Scripts/run_formal.sh jasper both
```

Use `baseline` or `buffered` in place of `both` to start with a single design. The launchers use `vcf` for VC Formal and `jg` or `jaspergold` for JasperGold. Both tools use top `axi_lite_fpv`. Boot reset initializes the design. Warm reset remains available during checking. AXI request fields are assumed stable when their channel is stalled. B and R response backpressure remain free inputs.

- VC Formal writes assertion statuses, reachability statuses, detailed proof results, structural cone of influence (COI), and the union of the formal cores for proven assertions. The default `VCF_PROOF_LIMIT` is `5M`.
- JasperGold writes the result report and session log. The default `JASPER_PROOF_LIMIT` is `5m`. Save COI and proof-core evidence from the coverage view when that app is available in your installation. Use the chosen DUT instance in the coverage view.

The wrapper prints a completion marker after creating reports. Read the individual results for proven, falsified and inconclusive assertions, plus reached, unreachable and inconclusive cover goals. The three buffered FIFO assertion instances and the buffered-only cover goals should be present in each buffered proof session. Record depth when the tool provides it and preserve counterexamples and representative witnesses.

## Validation status

The folder was checked with both formal variants elaborated locally and with Tcl launch tests. Actual synthesis numbers, proofs and coverage reports require the licensed tools.

## Tool references

- [Synopsys Design Compiler](https://www.synopsys.com/implementation-and-signoff/rtl-synthesis-test/design-compiler.html)
- [Synopsys VC Formal](https://www.synopsys.com/verification/static-and-formal-verification/vc-formal.html)
- [Cadence Jasper Formal Fundamentals](https://www.cadence.com/en_US/home/training/all-courses/86361.html)
