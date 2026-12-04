# Synopsys Design Compiler

The checked-in synthesis artifacts are indexed below. The formal launchers use an independent results directory.

| Artifact | Existing location |
|---|---|
| Launcher | [Scripts/run_dc.sh](../Scripts/run_dc.sh) |
| Synthesis Tcl | [Scripts/run_dc.tcl](../Scripts/run_dc.tcl) |
| Course standard-cell library | [osu05_stdcells.db](../osu05_stdcells.db) |
| Synthesized RTL | [RTL/](../RTL/) |
| Baseline run | [Results/DC/20261204_003716_24866/baseline/](../Results/DC/20261204_003716_24866/baseline/) |
| Buffered run | [Results/DC/20261204_003946_27566/buffered/](../Results/DC/20261204_003946_27566/buffered/) |

| Variant | Total cell area in report units | Worst reported setup slack (ns) |
|---|---:|---:|
| Baseline | [475569](../Results/DC/20261204_003716_24866/baseline/area.rpt) | [+6.4147](../Results/DC/20261204_003716_24866/baseline/timing_setup.rpt) |
| Buffered | [638064](../Results/DC/20261204_003946_27566/buffered/area.rpt) | [+5.4544](../Results/DC/20261204_003946_27566/buffered/timing_setup.rpt) |

Both run folders also contain their actual mapped Verilog, SDC, QoR, design/timing checks, setup report, and Design Compiler log.
