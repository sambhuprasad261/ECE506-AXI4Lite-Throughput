# AXI4-Lite UVM architecture

The UVM testbench runs the same tests against the single-outstanding baseline and the buffered design. The static SystemVerilog top instantiates the clock, shared interface, DUT wrapper, and protocol assertions. The UVM test builds the verification environment and starts its sequence on the agent's sequencer.

~~~mermaid
flowchart TB
    Top["tb_axi_uvm"] --> Bus["axi_lite_if"]
    Top --> Dut["AXI4-Lite DUT"]
    Top --> Sva["Protocol assertions"]
    Top -->|"run_test()"| Test["Selected UVM test"]
    Test --> Seq["Smoke, directed, or random sequence"]
    Test --> Env["axi_uvm_env"]
    Env --> Agent["axi_lite_agent"]
    Env --> Score["axi_lite_scoreboard"]
    Env --> Cov["axi_lite_coverage"]
    Agent --> Sqr["Sequencer"]
    Agent --> Drv["Driver"]
    Agent --> Mon["Monitor"]
~~~

## Components and files

| Component | Source | Responsibility |
|---|---|---|
| Static top | UVM/Testbench/tb_axi_uvm.sv | Connects the interface to the DUT, configures the virtual interface, selects the variant through USE_BUFFERED, and starts UVM. |
| Interface | UVM/Testbench/axi_lite_if.sv | Carries the five AXI4-Lite channels. The driver clocking block drives on falling edges. The monitor clocking block samples rising-edge transfer values with input skew #1step. |
| Write item | UVM/Testbench/axi_lite_write_item.sv | Factory-registered UVM object that stores the address, data, byte strobes, and independent AW/W release cycles. |
| Read item | UVM/Testbench/axi_lite_read_item.sv | Factory-registered UVM object that stores the address and AR release cycle. |
| Plan item | UVM/Testbench/axi_lite_plan.sv | Factory-registered batch object holding write and read item handles, response backpressure schedules, and an optional reset point. |
| Smoke sequence | UVM/Testbench/axi_uvm_smoke_seq.sv | Writes and reads back a known value. |
| Directed sequence | UVM/Testbench/axi_uvm_directed_seq.sv | Exercises channel ordering, byte strobes, errors, reset, and FIFO corner cases. |
| Random sequence | UVM/Testbench/axi_uvm_random_seq.sv | Randomizes fresh read and write objects and response backpressure with a simulator seed. |
| Base sequence | UVM/Testbench/axi_uvm_base_seq.sv | Provides common smoke, register-readback, and plan submission methods. |
| Tests | UVM/Testbench/axi_uvm_base_test.sv, axi_uvm_smoke.sv, axi_uvm_directed.sv, axi_uvm_random.sv | Construct the environment, start the selected sequence, hold the run-phase objection, and check directed scenarios. |
| Agent | UVM/Testbench/axi_lite_agent.sv | Constructs the monitor and adds a sequencer and driver in active mode. |
| Sequencer | UVM/Testbench/axi_lite_sequencer.sv | Arbitrates plan items for the driver. |
| Driver | UVM/Testbench/axi_lite_driver.sv | Translates each plan into pin-level activity, advances AW, W and AR independently, and applies B/R backpressure. |
| Monitor | UVM/Testbench/axi_lite_monitor.sv | Broadcasts one immutable-by-copy bus sample per rising clock edge. This preserves stalled and idle cycles for checking. |
| Scoreboard | UVM/Testbench/axi_lite_scoreboard.sv | Models registers and pending requests from pin-level handshakes, checks expected READY/VALID behavior and payloads, and publishes classified coverage observations. |
| Coverage subscriber | UVM/Testbench/axi_lite_coverage.sv | Collects write, read and scenario bins. The buffered instance also collects model-derived FIFO occupancy, simultaneous push/pop, and saturation events. |
| Environment | UVM/Testbench/axi_lite_env.sv | Builds the agent, scoreboard, and coverage subscriber and connects the analysis endpoints. |
| Shared types | UVM/Testbench/axi_lite_types_pkg.sv | Defines pin snapshots, coverage events, and expected response records passed between components. |
| Compile order | UVM/Testbench/questa_sources.f | Lists each SystemVerilog source in dependency order. |

## Separate source files

Each UVM component, sequence, and sequence item is a class in its own SystemVerilog source file. Each class has a small package that names its compilation scope. The RTL and test top are modules, and the bus is a SystemVerilog interface. Questa compiles the ordered sources in single-file compilation-unit mode. The plan keeps a separate object for every read and write, so queuing a new request preserves the fields of earlier requests. A plan can schedule multiple outstanding writes for the buffered DUT.

## Connections and lifecycle

| Connection | Producer and consumer | Behavior |
|---|---|---|
| Sequence to sequencer | The test calls seq.start(env.agent.sequencer). The sequence uses start_item(plan) and finish_item(plan). | The sequencer arbitrates sequence items. The plan can contain multiple overlapping AXI writes. |
| Sequencer to driver | driver.seq_item_port connects to sequencer.seq_item_export. | The driver pulls each plan with get_next_item(plan) and calls item_done() once the plan has drained or completed its planned reset. |
| Monitor to scoreboard | agent.monitor.samples is a uvm_analysis_port of sample_t. scoreboard.samples is a uvm_analysis_imp of sample_t. | A monitor write invokes the scoreboard's write function. The analysis call does not advance simulation time. |
| Scoreboard to coverage | scoreboard.coverage_events is a uvm_analysis_port of coverage_sample_t. coverage.analysis_export is the subscriber endpoint. | The scoreboard publishes sampled handshakes and classified events without sharing a mutable transaction handle. The subscriber owns all covergroup sampling. |
| Signal-level interface | The driver and monitor receive the same virtual interface through uvm_config_db. | The interface connects to the physical RTL ports and distinguishes pin-level signal activity from transaction-level communication. |

The build phase creates the components. The connect phase wires the ports. During run_phase, the test holds an objection while its sequence runs. The scoreboard's check_phase verifies that outstanding queues drained and that it checked both B and R responses. The report phase prints the scoreboard totals and functional coverage.

## AXI4-Lite transfers

A channel transfers on a rising edge when its own VALID and READY are both high. AW carries the address, W carries data and WSTRB, and B carries the write response. AR carries the read address and R returns the read data and response. Each source must hold VALID and its payload stable while waiting for READY. The driver advances each request channel only after that channel's transfer. The scoreboard pairs accepted AW and W in order. It compares BRESP and RRESP/RDATA with the register model and handles reset by clearing outstanding work. A same-edge read and write commit uses the pre-write value for that read.

The UVM item handshake and the AXI4-Lite bus handshakes occur at different levels. One item_done() can acknowledge a plan with many AW/W/B and AR/R transfers. The protocol assertions check signal-level stability independently. In passive use, an external driver must supply both traffic and reset.
