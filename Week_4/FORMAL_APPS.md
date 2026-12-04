# Week 4 synthesis and formal verification

The ECE 506 AXI4-Lite project compares a single-outstanding peripheral with a buffered peripheral. The formal apps use the same RTL files that Design Compiler used.

| Location | Contents |
|---|---|
| [DC_Compiler/](DC_Compiler/README.md) | Index to the existing synthesis scripts, library, constraints, netlists, and reports |
| [VC_Formal/](VC_Formal/README.md) | FPV, AEP, SEQ, COV, and FXP, each with its own `run.tcl` |
| [JasperGold/](JasperGold/README.md) | FPV, SEC, COV, XPROP, Superlint, and CDC, each with its own `run.tcl` |
| `Formal_Apps/` | Launcher, shared source list, end-to-end assertions, and independent reference model |
| `Results/Formal_Apps/` | Generated logs and reports, grouped by tool, app, variant, and run |

## Run on PSU Linux

From the repository root, start with a single formal run. Load the corresponding PSU tool environment first.

```bash
command -v vcf
command -v jg || command -v jaspergold

bash Week_4/Formal_Apps/run.sh vcf FPV baseline
bash Week_4/Formal_Apps/run.sh jasper FPV buffered
```

Select `baseline`, `buffered`, or `both`. The launcher defaults to batch mode and prints the absolute log path before starting. Use this GUI command to inspect witnesses, counterexamples, and coverage interactively.

```bash
FORMAL_GUI=1 bash Week_4/Formal_Apps/run.sh jasper COV buffered
```

Use `VCF_BIN` or `JASPER_BIN` if your tool is available through an absolute path. Formal proof time limits default to five minutes where the app accepts a proof limit. Set `VCF_PROOF_LIMIT` or `JASPER_PROOF_LIMIT` when a run needs more time. Launch each app separately on machines with limited license seats.

## End-to-end verification scope

The FPV harness leaves warm reset and response backpressure free after boot reset. The three AXI request channels assume the master holds VALID and payload stable while stalled. The model advances from its own handshakes and keeps an independent register image and ordered write queues. Both DUTs are checked for response timing, order and codes, read data, invalid addresses, request accounting, and old-data behavior on a same-edge read/write collision. Bound FIFO assertions check each of the three buffered FIFO instances. Cover goals exercise all 16 strobe masks, all four register readbacks, both AW/W arrival orders, stalls, collisions, and reset during activity. Additional buffered covers exercise queue capacity and simultaneous pipeline activity.

FPV proves safety properties under those assumptions. A master can hold BREADY or RREADY low indefinitely, so a guarantee that every response eventually handshakes would require an additional fairness assumption. The same-architecture SEQ and SEC runs compare each implementation with its corresponding model at the interface. Baseline and buffered use different READY and response timing, so they have separate equivalence targets.

## Record new results

For each app and DUT, retain the tool version, run path, reports, goal counts and statuses, runtime or depth, and supporting waveforms. Inspect inconclusive or bounded results separately from full proofs. Capture failing assertion counterexamples and distinguish uncovered coverage, proven unreachability, and coverage measured for the current property set. A report-completion message confirms output generation. Review the goals and reports for the verification outcome.

The licensed VC Formal and JasperGold sessions are pending on PSU Linux.
