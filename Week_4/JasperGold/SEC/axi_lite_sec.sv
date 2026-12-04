`timescale 1ns/1ps

// Jasper elaborates this same interface independently on each SEC side.
// A payload is compared only when that side marks the response valid.
module axi_lite_sec (
    input  logic        aclk, aresetn,
    input  logic [7:0]  awaddr, araddr,
    input  logic [2:0]  awprot, arprot,
    input  logic [31:0] wdata,
    input  logic [3:0]  wstrb,
    input  logic        awvalid, wvalid, arvalid, bready, rready,
    output logic        awready, wready, arready, bvalid, rvalid,
    output logic [1:0]  bresp, rresp,
    output logic [31:0] rdata
);
    logic [1:0]  bresp_raw, rresp_raw;
    logic [31:0] rdata_raw;

`ifdef AXI_SEC_SPEC
    axi_lite_reference model (
`elsif AXI_FPV_BUFFERED
    axi_lite_buffered buffered (
`else
    axi_lite_baseline baseline (
`endif
        .aclk, .aresetn, .awaddr, .araddr, .awprot, .arprot, .wdata, .wstrb,
        .awvalid, .wvalid, .arvalid, .bready, .rready,
        .awready, .wready, .arready, .bvalid, .rvalid,
        .bresp(bresp_raw), .rresp(rresp_raw), .rdata(rdata_raw)
`ifdef AXI_SEC_SPEC
        , .aw_count(), .w_count(), .b_count(), .commit(), .commit_hit(),
          .commit_addr(), .commit_data(), .commit_strb(), .read_hit(), .read_word()
`endif
    );

    assign bresp = bvalid ? bresp_raw : '0;
    assign rresp = rvalid ? rresp_raw : '0;
    assign rdata = rvalid ? rdata_raw : '0;
endmodule
