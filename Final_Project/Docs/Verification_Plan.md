# AXI4-Lite verification plan

Apply the shared checks to both designs. The buffered-only checks exercise the AW, W, and B two-entry queues. Record outcomes from fresh runs in the [report template](Results_Report_Template.md).

| Behavior | Simulation | Assertions or formal evidence |
|---|---|---|
| Independent AW and W acceptance | Exercise all three relative arrival orders | Manager stability assumptions, write admission and accounting, arrival covers |
| Ordered write completion | Pair distinct data and addresses. Drain mixed OKAY and SLVERR responses. | Response order and no-unpaired-B assertions |
| Baseline single outstanding write | Observe input backpressure until the B handshake | Write admission and conservation |
| Buffered occupancy and backpressure | Fill each queue, offer a fifth write, then drain. Exercise simultaneous push/pop. | FIFO occupancy, flags, push/pop rules, and saturation/pipeline covers |
| Register byte enables | Write all 16 WSTRB masks, including zero, and check the readback | Register model, read-value assertions, strobe covers |
| Invalid address handling | Check aligned-unmapped and misaligned reads and writes, plus register preservation | Invalid read/response checks and error covers |
| Single outstanding read and collision policy | Exercise AR while R is stalled and sample old data on the commit edge | Read admission, accounting, read-value and collision assertions |
| Stalled responses | Hold BREADY and RREADY low and compare valid and payload on release | Protocol hold assertions and corresponding covers |
| Reset and recovery | Reset with partial writes and B/R pending, then verify fresh traffic. Reset full buffers. | Reset response and FIFO empty checks, warm-reset covers |
| Performance | Compare sustained completion rate under continuous writes with BREADY high | Use identical traffic and clock settings, and report whole-batch cycles and per-write latency |

The UVM coverage subscriber tracks arrivals, response stalls, address classes and mapped words, WSTRB masks, reset and collision scenarios, and buffered queue activity. The goal is at least 95% functional coverage per variant. Review code coverage and protocol assertion activity separately.

Formal FPV constrains the manager to hold request VALID and payload stable when stalled. BREADY and RREADY can stall independently. The formal harness initializes boot reset and leaves warm reset available. Any separate eventual-completion property needs a stated readiness assumption. Cover witnesses demonstrate that the authored scenarios can occur in the model and constraint set.

For the continuous-write benchmark, count a completion at BVALID and BREADY on a rising edge. For additional AW/W-skew and BREADY-stall benchmarks, hold the offered input lists, timing schedules, seed, and measurement window constant across variants. Report these separately from the directed and randomized correctness regressions.

For synthesis, compare the same library and operating corner, clock, input and output settings, and compile command. Report mapped area and setup slack as pre-layout values. Document the reset timing exception. For formal reports, record outcomes, bounds, counterexample or witness locations, and any coverage gaps by app and variant.
