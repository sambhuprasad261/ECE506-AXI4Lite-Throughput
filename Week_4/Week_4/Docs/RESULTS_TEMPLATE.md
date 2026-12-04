# Week 4 results · AXI4-Lite throughput

## Synthesis configuration

| Setting | Record from the final matched runs |
|---|---|
| RTL commit or snapshot | Pending |
| Design Compiler version and compile command | Pending |
| Standard-cell library and operating corner | Pending |
| Time, capacitance and area units | Pending |
| Clock period, I/O delays, input transition and output load | Pending |
| Reset timing exception | Async reset input excluded from datapath timing |
| Timing-model notes | Pending |

## Baseline and buffered comparison

| Metric | Baseline | Buffered |
|---|---:|---:|
| Sustained throughput from the Week 2 continuous-write test | 0.333333 writes/cycle | 1.000000 writes/cycle |
| Mapped total cell area | Pending | Pending |
| Worst setup slack at the shared clock period | Pending | Pending |
| Setup timing met | Pending | Pending |
| Critical path startpoint and endpoint | Pending | Pending |

Area change (%) equals 100 × (buffered area − baseline area) ÷ baseline area. Record the results as pre-layout synthesis estimates. Keep the tool’s signed worst setup slack and note any unresolved constraint gaps.

## Formal status

| Tool | DUT | Proven / falsified / inconclusive assertions | Reached / unreachable / inconclusive covers | COI and proof core |
|---|---|---|---|---|
| VC Formal | Baseline | Pending | Pending | Pending |
| VC Formal | Buffered | Pending | Pending | Pending |
| JasperGold | Baseline | Pending | Pending | Pending |
| JasperGold | Buffered | Pending | Pending | Pending |

Record each tool version, proof limit, DUT hierarchy and exported report filenames. For an inconclusive assertion, record the deepest checked bound the tool reports. For a reached cover, record the witness depth when reported. For a falsified assertion, record the property name, counterexample path and disposition. For coverage percentages, record the scope, object type and counts used.

## Behavior and evidence

| Behavior | Check or witness to locate in the tool run |
|---|---|
| Independent AW and W accept and ordered B responses | `a_write_admission`, `a_write_accounting`, `a_write_response_order`, all arrival-order covers |
| Read admission, readback, byte masks and address errors | `a_read_admission`, `a_read_accounting`, `a_read_value`, invalid-access covers |
| Stalled responses and reset recovery | Protocol hold/reset checks, stalled-response release and busy-reset covers |
| Read/write collision | `a_read_value` and `c_collision` |
| Buffered FIFO flags, capacity, order and reset | FIFO assertions on the AW, W and B instances, plus buffered saturation, pipeline and reset cover goals |
