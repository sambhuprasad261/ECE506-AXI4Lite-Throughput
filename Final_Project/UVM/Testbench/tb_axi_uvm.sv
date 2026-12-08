`timescale 1ns/1ps

module tb_axi_uvm #(parameter bit USE_BUFFERED = 1);
    import uvm_pkg::*;
    import axi_uvm_smoke_pkg::axi_uvm_smoke;
    import axi_uvm_directed_pkg::axi_uvm_directed;
    import axi_uvm_random_pkg::axi_uvm_random;

    logic aclk = 0;
    bit uvm_passed = 0;
    always #5 aclk = ~aclk;

    axi_lite_if bus(aclk);
    axi_lite_dut #(.USE_BUFFERED(USE_BUFFERED)) dut (
        .aclk(aclk), .aresetn(bus.aresetn),
        .awaddr(bus.awaddr), .awprot(bus.awprot), .awvalid(bus.awvalid), .awready(bus.awready),
        .wdata(bus.wdata), .wstrb(bus.wstrb), .wvalid(bus.wvalid), .wready(bus.wready),
        .bresp(bus.bresp), .bvalid(bus.bvalid), .bready(bus.bready),
        .araddr(bus.araddr), .arprot(bus.arprot), .arvalid(bus.arvalid), .arready(bus.arready),
        .rdata(bus.rdata), .rresp(bus.rresp), .rvalid(bus.rvalid), .rready(bus.rready)
    );

    axi_lite_protocol_sva protocol_checks (
        .aclk(aclk), .aresetn(bus.aresetn),
        .awaddr(bus.awaddr), .awprot(bus.awprot), .awvalid(bus.awvalid), .awready(bus.awready),
        .wdata(bus.wdata), .wstrb(bus.wstrb), .wvalid(bus.wvalid), .wready(bus.wready),
        .bresp(bus.bresp), .bvalid(bus.bvalid), .bready(bus.bready),
        .araddr(bus.araddr), .arprot(bus.arprot), .arvalid(bus.arvalid), .arready(bus.arready),
        .rdata(bus.rdata), .rresp(bus.rresp), .rvalid(bus.rvalid), .rready(bus.rready)
    );

    initial begin
        uvm_root root;
        uvm_report_server server;
        string test_name;
        root = uvm_root::get();
        root.finish_on_completion = 0;
        // Keep all named tests available to the UVM factory after optimization.
        void'(axi_uvm_smoke::get_type());
        void'(axi_uvm_directed::get_type());
        void'(axi_uvm_random::get_type());
        uvm_config_db#(virtual axi_lite_if)::set(null, "uvm_test_top.env.agent.*", "vif", bus);
        uvm_config_db#(bit)::set(null, "uvm_test_top", "buffered", USE_BUFFERED);
        uvm_config_db#(bit)::set(null, "uvm_test_top.env.*", "buffered", USE_BUFFERED);
        if (!$value$plusargs("UVM_TESTNAME=%s", test_name)) test_name = "axi_uvm_smoke";
        $display("UVM_DESIGN %s TEST %s", USE_BUFFERED ? "buffered" : "baseline", test_name);
        run_test(test_name);
        server = uvm_report_server::get_server();
        if (server.get_severity_count(UVM_ERROR) != 0 ||
            server.get_severity_count(UVM_FATAL) != 0)
            $fatal(1, "UVM regression failed with UVM errors");
        uvm_passed = 1;
        $display("UVM_REGRESSION_PASS");
        $finish;
    end

    initial begin
        #1000000;
        $fatal(1, "UVM regression simulation watchdog expired");
    end
endmodule
