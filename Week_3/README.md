# ECE 506 Week 3 · AXI4-Lite verification

Week 3 verifies the baseline and buffered AXI4-Lite register interfaces with a shared UVM regression, SystemVerilog assertions, and a separate VC Formal harness. The three files in RTL are exact copies of the Week 2 designs. Extract the entire Week_3 folder alongside Week_2. It is self-contained.

| Folder | Contents |
|---|---|
| RTL | Baseline, buffered design, and two-entry FIFO |
| Testbench | AXI4-Lite interface, modular UVM agent, scoreboard, coverage subscriber, and three tests with separate sequences |
| Assertions | DUT selector, shared protocol SVA, and assertions bound to each FIFO |
| Formal | Independent shift-queue reference model, formal properties and witnesses, and VC Formal Tcl |
| Scripts | Questa GUI and batch regression commands and VC Formal batch command |
| Docs | UVM architecture, verification matrix, and coverage instructions |
| Results | Local validation summary and destination for your PSU tool results |

See the [UVM architecture](Docs/UVM_ARCHITECTURE.md) for the hierarchy, TLM connections, and AXI4-Lite handshakes. Each UVM class has its own SystemVerilog source file. Read requests, write requests, and batches are separate factory-registered sequence-item objects. The Questa script uses the ordered list in Testbench/questa_sources.f and compiles each source as a separate compilation unit.

## 1. Run the Questa regression on PSU Linux

Load the same PSU Questa environment you used in Week 2. In the Linux terminal, change to your extracted folder and run:

~~~bash
cd ~/Documents/ECE506-AXI4Lite-Throughput/Week_3
bash Scripts/regression.sh
~~~

The regression runs smoke and directed tests with seed 1 and constrained-random tests with seeds 11, 29, and 47 for each DUT. Every successful run prints **WEEK3_PASS**. The script merges the UCDBs separately for each variant and writes three text reports per variant under Results. The code and assertion reports contain DUT instrumentation and active assertions respectively. The functional reports contain the UVM covergroups.

| Result | Where to look |
|---|---|
| Simulation transcript | Results/questa_VARIANT_TEST_SEED.log |
| Compile and simulator startup messages | Results/questa_VARIANT_TEST_SEED_session.log |
| Wave database | Results/questa_VARIANT_TEST_SEED.wlf |
| Merged functional coverage | Results/questa_VARIANT_functional.txt |
| Merged DUT code coverage | Results/questa_VARIANT_code.txt |
| Merged assertion activity | Results/questa_VARIANT_assertions.txt |

The script uses the installation's precompiled UVM library, mtiUvm. If the tool cannot find uvm_macros.svh, set UVM_HOME to the UVM directory that contains src/uvm_macros.svh, using the same version as the mapped library.

### Run one test in the GUI

In the Questa Transcript, run:

~~~tcl
cd /u/sambhup/Documents/ECE506-AXI4Lite-Throughput/Week_3
set week3_variant buffered
set week3_test directed
set week3_seed 1
do Scripts/run.do
~~~

Use baseline for the comparison DUT and smoke, directed, or random for the test. The script displays the waveform and saves the transcript and UCDB. The expected stop is the call to $finish after WEEK3_PASS. Look for week3_passed rising at the end.

## 2. Run VC Formal on both designs

In the Linux terminal, load the PSU VC Formal environment and run:

~~~bash
bash Scripts/run_formal.sh baseline
bash Scripts/run_formal.sh buffered
~~~

These commands run separately in Results/FPV/baseline and Results/FPV/buffered. Each run writes assertions.rpt, reachability.rpt, proof_details.rpt, coi.rpt, proof_core.rpt and run.log. The per-goal time limit defaults to 5M and can be set with WEEK3_FORMAL_LIMIT.

The FPV harness uses boot_resetn for initialization. The independent warm_resetn input remains available in proofs and witnesses. Manager assumptions hold AW, W, and AR valid and stable under stalls. BREADY and RREADY remain unconstrained. The assertions compare the observable behavior of the selected RTL with a separately implemented reference model. The reachability covers exercise the important antecedents and states. Use proof_details.rpt to record depth for bounded or inconclusive outcomes.

## 3. Record and submit the Week 3 evidence

1. Confirm each test printed WEEK3_PASS in the Questa logs. Record functional and DUT code coverage separately for both variants. Compare functional coverage to the proposal's 95% goal and explain any missing bins.
2. Use the behavior matrix in Docs to enter the Questa and VC Formal results. Record assertion status and cover status with the applicable depth. Include both structural COI and proof-core coverage.
3. Commit Week_3 source, the updated matrix, the text reports, and selected waveform evidence. Include a short note on what was tested, the coverage gaps, and the proof results or bounds.

The included local checks are described in [Results/LOCAL_VALIDATION.md](Results/LOCAL_VALIDATION.md). Your university runs produce the Questa UCDB and VC Formal proof reports.

## Tool references

- Accellera, [UVM 1.2 User's Guide](https://www.accellera.org/images/downloads/standards/uvm/uvm_users_guide_1.2.pdf).
- Siemens, [Questa SIM User's Manual](https://ww1.microchip.com/downloads/aemDocuments/documents/FPGA/swdocs/questasim/questa_sim_user_2024_2.pdf), code coverage and precompiled UVM.
- Siemens, [Questa SIM Command Reference Manual](https://ww1.microchip.com/downloads/aemDocuments/documents/FPGA/swdocs/questasim/questa_sim_ref_2024_2.pdf), coverage save and vcover report.
- Synopsys, VC Formal Verification User Guide, S-2021.09, Formal Property Verification and Obtaining Formal Signoff. See the installed tool help for the matching PSU release.
