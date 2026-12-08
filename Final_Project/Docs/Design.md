# Baseline AXI4-Lite design

The baseline is a single-outstanding AXI4-Lite register peripheral. It
uses a 32-bit data bus, an 8-bit byte address and one clock. The mapped
words are 0x00, 0x04, 0x08 and 0x0C. Mapped accesses return OKAY.
Unmapped or misaligned accesses return SLVERR. Invalid reads return zero,
and invalid writes leave the registers untouched. AWPROT and ARPROT are
present at the interface and do not affect this peripheral's behavior.

## Write and read timing

The RTL samples AW and W independently on rising-edge handshakes. The
address and the data with its byte strobes go into separate holding
registers. A write commits on the rising edge after both holding registers
are full. The response becomes valid after commit and stays valid until
accepted. The baseline can accept the next write on the rising edge after
the prior B handshake. A zero WSTRB is a successful no-op for mapped
addresses.

The table shows a simultaneous AW/W transfer with no response stall.

| Rising edge | Event sampled at the edge |
| --- | --- |
| 1 | Accept address and data. |
| 2 | Commit the write and register the response. |
| 3 | Accept the B response when BREADY is high. |
| 4 | Accept the following address and data if the manager is offering them. |

The read path samples the register on the AR handshake and retains the
response through any R stall. If AR and a write commit target the same word
on the same edge, the read returns the old value. Active-low reset clears
the registers, holding state and response valid bits.

## Baseline measurement

The benchmark offers 400 valid writes with AW and W driven independently.
It holds BREADY high, skips 20 cycles, and counts B handshakes through
the next 300 cycles. It also reports whole-batch cycles, including the
first offer and last completion edges. The cycle table predicts one
completed write per three cycles under this workload. Use the new run logs for the measured values.


## Buffered AXI4-Lite design

The buffered peripheral has the same ports and register behavior as the
single-outstanding baseline. It adds two registered entries each for AW, W, and B.
A write commits when the oldest AW and W entries are available and the
B FIFO has space. AW and W are removed together at commit. The response
is enqueued at the same edge and completed on a rising edge with both
BVALID and BREADY high.

| Queue | Entry | Push | Pop |
| --- | --- | --- | --- |
| AW | 8-bit byte address | AW handshake | Write commit |
| W | 32-bit data and four byte enables | W handshake | Write commit |
| B | 2-bit response | Write commit | B handshake |

AWREADY and WREADY depend on registered FIFO occupancy and reset.
A FIFO that begins an edge full must pop before accepting a new push.
When a FIFO holds one entry, a push and pop can happen on the same edge
without changing occupancy. After the pipeline fills with BREADY high,
acceptance, commit, and completion can overlap for different writes.

The register map is 0x00, 0x04, 0x08, and 0x0C. Invalid or misaligned
addresses return SLVERR. Writes to those addresses leave the registers
intact. Reads sample the addressed register at the AR handshake and
return its pre-update value if a write commits on that same edge.
Reset clears the registers and pending transactions.

