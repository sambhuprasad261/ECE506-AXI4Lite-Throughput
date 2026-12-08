# Improving AXI4-Lite Write Throughput

ECE 506 final project by Sambhu Prasad Gangapatnam. The design compares a single-outstanding AXI4-Lite register peripheral with a buffered implementation using separate two-entry AW, W, and B FIFOs. Both use the same four-register map and read behavior.

| Folder | Contents |
|---|---|
| [RTL](RTL/) | Baseline, buffered design, and two-entry FIFO shared by every flow |
| [Smoke_Test](Smoke_Test/) | Baseline write/readback, protocol checks, and continuous-write benchmark |
| [Directed_Comparison](Directed_Comparison/) | Shared directed checks and benchmark for both designs |
| [UVM](UVM/) | Smoke, directed, and constrained-random regression plus functional, code, and assertion coverage |
| [Assertions](Assertions/) | Shared protocol and FIFO checks and the DUT selector |
| [Verification_Models](Verification_Models/) | Independent reference model and end-to-end formal harness |
| [DC_Compiler](DC_Compiler/) | Synthesis scripts and the AMI 0.5 µm standard-cell library |
| [VC_Formal](VC_Formal/) | FPV, AEP, SEQ, COV, and FXP, each with its own script and results directory |
| [JasperGold](JasperGold/) | FPV, SEC, COV, XPROP, Superlint, and CDC, each with its own script and results directory |
| [Docs](Docs/) | Proposal, design and UVM notes, run guide, verification plan, and report template |

## Run in order

Use a PSU Linux terminal with the required EDA tools loaded. Run the commands from this directory, or call any launcher by its path. See the [run guide](Docs/Run_Guide.md) for GUI commands, individual formal apps, and how to rerun SEQ against a fresh mapped netlist.

```bash
bash Smoke_Test/Scripts/run.sh
bash Directed_Comparison/Scripts/run.sh baseline
bash Directed_Comparison/Scripts/run.sh buffered
bash UVM/Scripts/regression.sh both
bash DC_Compiler/Scripts/run.sh both
bash VC_Formal/Scripts/run.sh FPV both
bash JasperGold/Scripts/run.sh FPV both
```

Each command prints its output location. For example, Questa writes into `Directed_Comparison/Results/buffered/<run>/`, and Synopsys AEP writes into `VC_Formal/AEP/Results/buffered/<run>/`. The archive starts with empty result destinations. Fresh simulator work libraries and formal tool projects are created inside the corresponding run directory.

The integrated source is based on [GitHub commit 23cb299](https://github.com/sambhuprasad261/ECE506-AXI4Lite-Throughput/tree/23cb299). The OSU library attribution is in the two Library folders.
