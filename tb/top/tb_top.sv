//=============================================================================
// Testbench Top
//=============================================================================
module tb_top;
  import uvm_pkg::*;
  import error_ip_tb_pkg::*;
  
  //===========================================================================
  // Parameters
  //===========================================================================
  parameter int ADDR_WIDTH = 8;
  parameter int DATA_WIDTH = 32;
  parameter int NUM_REGS   = 4;
  
  //===========================================================================
  // Clock and Reset
  //===========================================================================
  logic clk;
  logic rst_n;
  
  initial begin
    clk = 0;
    forever #5 clk = ~clk;  // 100MHz
  end
  
  initial begin
    rst_n = 0;
    repeat(5) @(posedge clk);
    rst_n = 1;
  end
  
  //===========================================================================
  // Interface Instantiation
  //===========================================================================
  apb_if #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) apb_vif (.clk(clk), .rst_n(rst_n));
  
  //===========================================================================
  // DUT Instantiation
  //===========================================================================
  simple_error_ip #(
    .NUM_REGS   (NUM_REGS),
    .DATA_WIDTH (DATA_WIDTH),
    .ADDR_WIDTH (ADDR_WIDTH)
  ) u_dut (
    .clk       (clk),
    .rst_n     (rst_n),
    .paddr     (apb_vif.paddr),
    .pwdata    (apb_vif.pwdata),
    .prdata    (apb_vif.prdata),
    .pwrite    (apb_vif.pwrite),
    .psel      (apb_vif.psel),
    .penable   (apb_vif.penable),
    .pready    (apb_vif.pready),
    .interrupt (apb_vif.interrupt)
  );
  
  //===========================================================================
  // SVA Bind is located in tb/sva/error_ip_sva.sv
  //===========================================================================
  
  //===========================================================================
  // UVM Configuration
  //===========================================================================
  initial begin
    // Pass APB interface to UVM
    uvm_config_db#(virtual apb_if)::set(null, "uvm_test_top.env.agent*", "vif", apb_vif);
    uvm_config_db#(virtual apb_if)::set(null, "uvm_test_top.env*", "vif", apb_vif);
    
    // Start UVM
    run_test();
  end
  
  //===========================================================================
  // Waveform Dump (VCD)
  //===========================================================================
  initial begin
    $dumpfile("waves.vcd");
    $dumpvars(0, tb_top);
  end
  
  //===========================================================================
  // Timeout
  //===========================================================================
  initial begin
    #10000ns;
    `uvm_fatal("TIMEOUT", "Test timed out!")
  end

endmodule
