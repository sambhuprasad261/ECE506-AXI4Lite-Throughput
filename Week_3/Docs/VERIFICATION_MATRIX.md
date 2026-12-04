# Week 3 behavior-to-check matrix

The directed tests use one register model and check both designs. Buffered-only scenarios apply to the design with two-entry AW, W, and B queues. Local simulation status records the tests run while preparing the package. Fill the last two columns with the PSU run evidence.

| Behavior | Simulation check | Assertion or formal cover | Local run | PSU Questa | VC Formal |
|---|---|---|---|---|---|
| AW first, W first, or accepted together | order_and_response_stall and arrival bins | a_write_accounting, c_aw_first, c_w_first, c_together | PASS | Pending | Pending |
| One B response per accepted AW/W pair | Cycle-by-cycle BVALID and B response queue checks, then drain check | a_write_accounting, a_write_response_order | PASS | Pending | Pending |
| Baseline admits one write until the B handshake | Baseline readiness model during stalls and overlapping_writes | a_write_admission | PASS | Pending | Pending |
| Buffered AW and W pair in acceptance order | two_aw_first, two_w_first, mixed response sequence, and readback | a_write_response_order, a_read_value, c_two_aw_first, c_two_w_first | PASS | Pending | Pending |
| Buffered AW, W, and B FIFO capacity, full stall, and simultaneous push/pop | saturate_and_drain, overlapping_writes, occupancy and swap bins | FIFO a_occupancy, a_no_overflow, a_no_underflow, a_push_only, a_pop_only, a_count_hold; c_full, c_pipeline | PASS | Pending | Pending |
| All four registers and 16 byte masks, including zero strobe | masks_and_errors plus readback after each mask | a_read_value | PASS | Pending | Pending |
| Invalid and misaligned writes respond SLVERR and preserve registers | mixed_response_order plus readback of all registers | a_write_response_order, a_read_value, c_invalid_write | PASS | Pending | Pending |
| Reads sample on AR and invalid reads respond SLVERR | Register readbacks and invalid address reads | a_read_value, c_invalid_read | PASS | Pending | Pending |
| Exactly one outstanding read and one R response per accepted AR | AR admission, R reference queue, and end-of-test drain | a_read_admission, a_read_accounting | PASS | Pending | Pending |
| Same-edge same-register read returns the pre-write value | read_on_write_commit and follow-up readback | a_read_value, c_collision | PASS | Pending | Pending |
| B and R hold valid and payload through stalls | Directed B and R stalls plus cycle-level payload comparison | a_b_hold, a_r_hold, c_b_stall_release, c_r_stall_release | PASS | Pending | Pending |
| Reset discards partial writes and pending B/R and permits new transactions | reset_scenarios, post-reset readback and smoke | a_reset_ready, a_reset_responses, a_read_value, c_reset_busy | PASS | Pending | Pending |
| Buffered reset discards work at full occupancy | reset_saturated, post-reset readback and further writes | FIFO a_reset_empty, a_write_accounting, c_reset_full | PASS | Pending | Pending |
| Protection inputs do not change peripheral behavior | Local FPV-harness simulation varies AWPROT and ARPROT | a_write_admission, a_write_response_order, a_read_value | PASS in harness simulation | Pending | Pending |

## Coverage to record

| Design | Functional coverage | DUT statement / branch / toggle / applicable FSM | Assertion failures | COI | Proof core |
|---|---|---|---|---|---|
| Baseline | Pending | Pending | Pending | Pending | Pending |
| Buffered | Pending | Pending | Pending | Pending | Pending |

Functional coverage samples completed transactions and specific cycle-level events. It includes AW/W acceptance order with B stalls, mapped words, address class with response, each WSTRB, R stalls, reset and collision events, and buffered FIFO activity. The write response cross ignores invalid address with OKAY and mapped address with SLVERR because those combinations violate the spec.

Use the corresponding DUT instance in the formal structural density report. The proof-core report lists the union for proven assertions and can include harness logic. When calculating a DUT-only percentage, filter the reported objects to the selected DUT instance and use the same object type in both the numerator and denominator. Retain the raw reports and note the denominator used.

For assertions, record **proven**, **failed** with counterexample, or **inconclusive** with explored bound where available. A bounded result can be recorded as inconclusive with the bound shown. For covers, record **reached** with witness depth, **unreachable** if proven, or **inconclusive** with available depth. A regression PASS describes the simulations that ran.
