`timescale 1ns/1ps

package axi_lite_types_pkg;
    localparam logic [1:0] OKAY = 2'b00, SLVERR = 2'b10;

    typedef enum bit [1:0] {MAPPED, MISALIGNED, UNMAPPED} addr_class_e;
    typedef enum bit [1:0] {AW_FIRST, W_FIRST, TOGETHER} arrival_e;
    typedef enum bit [2:0] {RESET_IDLE, RESET_AW_ONLY, RESET_W_ONLY,
                            RESET_RESPONSE, READ_WRITE_COLLISION} event_e;

    function automatic addr_class_e classify(input logic [7:0] addr);
        if (addr[1:0] != 0) return MISALIGNED;
        if (addr[7:4] != 0) return UNMAPPED;
        return MAPPED;
    endfunction

    typedef struct packed {
        logic aresetn, awvalid, awready, wvalid, wready, bvalid, bready;
        logic arvalid, arready, rvalid, rready;
        logic [7:0] awaddr, araddr;
        logic [31:0] wdata, rdata;
        logic [3:0] wstrb;
        logic [1:0] bresp, rresp;
    } sample_t;

    typedef struct packed {
        logic [7:0] addr;
        int unsigned cycle;
    } addr_sample_t;

    typedef struct packed {
        logic [31:0] data;
        logic [3:0] strobe;
        int unsigned cycle;
    } data_sample_t;

    typedef struct packed {
        logic [7:0] addr;
        logic [3:0] strobe;
        logic [1:0] resp;
        arrival_e arrival;
    } write_expected_t;

    typedef struct packed {
        logic [7:0] addr;
        logic [31:0] data;
        logic [1:0] resp;
    } read_expected_t;

    typedef enum bit [1:0] {COV_WRITE, COV_READ, COV_SCENARIO, COV_FIFO} coverage_kind_e;

    // Value payload passed over the coverage analysis connection.
    typedef struct packed {
        coverage_kind_e kind;
        logic [7:0] addr;
        logic [3:0] strobe;
        logic [1:0] resp;
        arrival_e arrival;
        bit stalled;
        event_e scenario;
        int unsigned aw_count, w_count, b_count;
        bit aw_swap, w_swap, b_swap;
        bit aw_depth, w_depth, full_stall, full_reset;
    } coverage_sample_t;
endpackage
