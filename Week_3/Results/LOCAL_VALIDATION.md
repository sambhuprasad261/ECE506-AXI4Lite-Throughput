# Local validation

The separately compiled Week 3 testbench ran with Verilator and Accellera UVM 1.2. Slang elaborated both DUT variants in single-file compilation-unit mode against the same ordered source list.

| DUT | Test | Seed | Checked write responses | Checked read responses | Reset episodes |
|---|---|---:|---:|---:|---:|
| baseline | smoke | 1 | 1 | 5 | 1 |
| baseline | directed | 1 | 69 | 50 | 4 |
| baseline | random | 11 | 193 | 173 | 1 |
| baseline | random | 29 | 193 | 173 | 1 |
| baseline | random | 47 | 193 | 173 | 1 |
| buffered | smoke | 1 | 1 | 5 | 1 |
| buffered | directed | 1 | 78 | 66 | 5 |
| buffered | random | 11 | 193 | 173 | 1 |
| buffered | random | 29 | 193 | 173 | 1 |
| buffered | random | 47 | 193 | 173 | 1 |

All ten UVM runs completed with WEEK3_PASS and zero UVM errors and fatals.

The Questa Tcl and shell flows were checked with test commands in place of the simulator. Those checks exercised the explicit file order, single-file units, variant selection, coverage file arguments, and nonzero batch exit on test failure.

The existing formal harness and RTL are unchanged. The earlier harness simulations recorded these active cycles and completed responses.

| DUT | Active cycles | Completed B | Completed R | Warm-reset cycles |
|---|---:|---:|---:|---:|
| baseline | 11774 | 3258 | 4608 | 226 |
| buffered | 11807 | 7222 | 4639 | 193 |

A temporary buffered RTL copy with byte enables disabled triggered the formal harness read-value assertion in simulation. The delivered RTL matches the Week 2 files byte for byte.

Questa functional and code coverage, plus VC Formal proof reports, remain pending the PSU runs. Verilator ran the testbench and assertions, but its covergroup implementation did not measure the delivered bins and crosses.
