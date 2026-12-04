# Week 4 JasperGold

Run from the AXI4-Lite repository root. In the PSU VNC terminal, confirm the tool is on PATH.

```bash
command -v jg || command -v jaspergold
FORMAL_GUI=1 bash Week_4/Formal_Apps/run.sh jasper FPV buffered
FORMAL_GUI=1 bash Week_4/Formal_Apps/run.sh jasper COV buffered
```

Run one GUI command at a time. Replace `buffered` with `baseline` for the single-outstanding design. For batch operation omit `FORMAL_GUI=1`. Each invocation prints the path to a fresh `run.log` in `Week_4/Results/Formal_Apps/JasperGold/<app>/<variant>/<run>/`.

## Apps and evidence

| App | Setup and checks | Review |
|---|---|---|
| [FPV](FPV/run.tcl) | Shared AXI register model, SVA and authored covers. Boot reset initializes the DUT. Warm reset stays symbolic. The FIFO bind is loaded on buffered only. | Assertion status, witness results and assertion instances for AW, W and B |
| [COV](COV/run.tcl) | Initialize coverage before elaborating the same harness. Generate related precondition and witness covers, wait for proof, then measure cone of influence, stimuli, proof and bound. | Unfiltered `check_cov -report` output in `run.log`. Record the actual coverage model, metrics and scope before comparing with another tool. |
| [SEC](SEC/run.tcl) | Analyze and elaborate spec and implementation separately. Compare each DUT with its own cycle-accurate reference through the same interface wrapper. Both sides mask B/R payload outside valid cycles. | Verify the map includes clock, reset, and all eight output groups before interpreting the summary. |
| [XPROP](XPROP/run.tcl) | Native XPROP task for clocks/resets, control, data, index, outputs and resettable flops. | Source categories and traces. Keep precondition cover status separate from XPROP safety results. |
| [Superlint](Superlint/run.tcl) | Enable selected synthesis and automatic-formal rule categories, then extract and prove checks. | Rule inventory, structural messages and proof statuses in the GUI and transcript |
| [CDC](CDC/run.tcl) | Assign AXI ports and FIFOs to `aclk`, declare `aresetn` active-low asynchronous, and run structural and reset analysis. | `domains.csv`, `pairs.csv`, and `violations.csv`. Inspect reported reset observations with the system integration contract. |

The five proof-oriented scripts wait for their proof jobs before reporting. Their `formal_results.rpt` contains the exported property results if supported by the installed release. The native output remains in the session log. Coverage and proof outputs can include unresolved or bounded goals. The completion marker records script completion.

The launcher supplies the absolute `WEEK4_ROOT` path so the GUI can find `common.tcl`. It uses `jg -tcl` for FPV and Superlint and adds `-cov`, `-sec`, `-xprop` or `-cdc` for the corresponding app. For a direct `jg -tcl` invocation, set `WEEK4_ROOT` to the absolute Week_4 directory and `WEEK4_VARIANT` to the selected variant. Set `JASPER_BIN` to override the executable. `JASPER_PROOF_LIMIT` controls the FPV/COV proof time setting (default `5m`), and `JASPER_COV_LIMIT` controls the additional COV measurement setting (default `120s`).

The AXI-Lite design has one clock and one reset input. CDC/RDC runs use the real `aclk` and `aresetn` ports. Review findings individually before any waiver.

## Remaining GUI commands

```bash
FORMAL_GUI=1 bash Week_4/Formal_Apps/run.sh jasper SEC buffered
FORMAL_GUI=1 bash Week_4/Formal_Apps/run.sh jasper XPROP buffered
FORMAL_GUI=1 bash Week_4/Formal_Apps/run.sh jasper Superlint buffered
FORMAL_GUI=1 bash Week_4/Formal_Apps/run.sh jasper CDC buffered
```
