source [file join $::env(FINAL_PROJECT_ROOT) JasperGold Scripts common.tcl]

jg_analyze_rtl
elaborate -top $dut_top
clock aclk

check_cdc -init
check_cdc -clock_domain -clear
check_cdc -signal_config -clear
config_rtlds -reset -async {aresetn} -polarity low

# The AXI manager and every buffered FIFO use aclk.
check_cdc -clock_domain -port {
    awaddr awprot awvalid awready wdata wstrb wvalid wready bresp bvalid bready
    araddr arprot arvalid arready rdata rresp rvalid rready
} -clock_signal aclk

check_cdc -clock_domain -find
check_cdc -pair -find
check_cdc -scheme -find
check_cdc -group -find
check_cdc -reset -find

check_cdc -list domains    -file domains.csv    -force
check_cdc -list pairs      -file pairs.csv      -force
check_cdc -list violations -file violations.csv -force
jg_done CDC
