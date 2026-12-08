# Improving AXI4-Lite Write Throughput

Record the source revision, tool versions, run directory, units, and workload for each result. Include a representative waveform and one debug example in the final report.

## Simulation and performance

| Measurement | Baseline | Buffered | Evidence path |
|---|---|---|---|
| Continuous writes per measured cycle | | | |
| Whole-batch cycles | | | |
| Write latency min, mean, and max | | | |
| Matched AW/W-skew performance | | | |
| Matched periodic and seeded BREADY-stall performance | | | |
| UVM smoke, directed, and random outcomes | | | |
| Functional bins hit and total | | | |
| DUT statement, branch, expression, toggle, and applicable FSM coverage | | | |
| Protocol and FIFO assertion results | | | |

Count BVALID and BREADY handshakes on rising edges. Record batch cycles and latency from the later AW/W acceptance to its B handshake. The checked-in benchmark uses 400 writes, a 20-cycle warm-up, and a 300-cycle measurement window. Additional performance experiments should use matched offered request and BREADY schedules.

## Synthesis

| Metric | Baseline | Buffered | Evidence path |
|---|---|---|---|
| Tool, library, corner, and constraints | | | |
| Total mapped cell area and units | | | |
| Worst setup slack and path endpoints | | | |
| Timing warnings and constraint scope | | | |
| Relative throughput and area changes | | | |

## Formal verification

For each app, record separately the baseline and buffered design, source and tool version, proof and coverage outcomes, any depth or witness, and the path to the evidence. Record the analytic scope and denominator for coverage numbers. Explain inconclusive goals, uncovered logic, and the disposition of counterexamples or reset-domain findings.

| App | Baseline | Buffered | Evidence and disposition |
|---|---|---|---|
| VC Formal FPV | | | |
| VC Formal AEP | | | |
| VC Formal SEQ | | | |
| VC Formal COV | | | |
| VC Formal FXP | | | |
| JasperGold FPV | | | |
| JasperGold SEC | | | |
| JasperGold COV | | | |
| JasperGold XPROP | | | |
| JasperGold Superlint | | | |
| JasperGold CDC/RDC | | | |
