//=============================================================================
// SVA Module for Normal
// - Binds directly to DUT signals (0 cycle lag)
// - Accesses register array via hierarchical path through bind
// - Includes UVM info messages for assertion pass/fail with timestamps
//=============================================================================
module normal_sva
  import uvm_pkg::*;
#(
  parameter int NUM_REGS   = 4,
  parameter int DATA_WIDTH = 32
)(
  input logic                   clk,
  input logic                   rst_n,
  
  // Register array from reg_file sub-module (directly bound)
  input logic [DATA_WIDTH-1:0]  regs [0:NUM_REGS-1],
  
  // DUT outputs
  input logic                   normal_interrupt
);

  //===========================================================================
  // Local Parameters - Register Indices
  //===========================================================================
  localparam int CTRL_REG_IDX     = 0;
  localparam int ERROR_STATUS_IDX = 1;
  
  // Convenience signals for readability
  wire [DATA_WIDTH-1:0] ctrl_reg     = regs[CTRL_REG_IDX];
  wire [DATA_WIDTH-1:0] error_status = regs[ERROR_STATUS_IDX];
  
  //===========================================================================
  // ASSERTION 1: Error status non-zero implies interrupt
  // When any error bit is set, interrupt must be asserted
  //===========================================================================
  property p_error_implies_interrupt;
    @(posedge clk) disable iff (!rst_n)
      (error_status[1:0] != 2'b00) |-> normal_interrupt;
  endproperty
  
  A1_ERROR_IMPLIES_IRQ: assert property (p_error_implies_interrupt)
    `uvm_info("SVA_A1", $sformatf("PASS: error_status[1:0]=0x%0h, normal_interrupt=%b", 
              error_status[1:0], normal_interrupt), UVM_HIGH)
    else
    `uvm_error("SVA_A1", $sformatf("FAIL: error_status[1:0]=0x%0h but normal_interrupt=%b", 
               error_status[1:0], normal_interrupt))
  
  //===========================================================================
  // ASSERTION 2: No error means no interrupt
  // When all error bits are clear, interrupt must be deasserted
  //===========================================================================
  property p_no_error_no_interrupt;
    @(posedge clk) disable iff (!rst_n)
      (error_status[1:0] == 2'b00) |-> !normal_interrupt;
  endproperty
  
  A2_NO_ERROR_NO_IRQ: assert property (p_no_error_no_interrupt)
    `uvm_info("SVA_A2", $sformatf("PASS: error_status[1:0]=0x%0h, normal_interrupt=%b", 
              error_status[1:0], normal_interrupt), UVM_HIGH)
    else
    `uvm_error("SVA_A2", $sformatf("FAIL: error_status[1:0]=0 but normal_interrupt=%b", normal_interrupt))
  
  //===========================================================================
  // ASSERTION 3: Error bit 0 rising edge implies interrupt
  //===========================================================================
  property p_error_bit0_rise_irq;
    @(posedge clk) disable iff (!rst_n)
      $rose(error_status[0]) |-> normal_interrupt;
  endproperty
  
  A3_ERROR_BIT0_IRQ: assert property (p_error_bit0_rise_irq)
    `uvm_info("SVA_A3", $sformatf("PASS: error_status[0] rose, normal_interrupt=%b", normal_interrupt), UVM_MEDIUM)
    else
    `uvm_error("SVA_A3", $sformatf("FAIL: error_status[0] rose but normal_interrupt=%b", normal_interrupt))
  
  //===========================================================================
  // ASSERTION 4: Error bit 1 rising edge implies interrupt
  //===========================================================================
  property p_error_bit1_rise_irq;
    @(posedge clk) disable iff (!rst_n)
      $rose(error_status[1]) |-> normal_interrupt;
  endproperty
  
  A4_ERROR_BIT1_IRQ: assert property (p_error_bit1_rise_irq)
    `uvm_info("SVA_A4", $sformatf("PASS: error_status[1] rose, normal_interrupt=%b", normal_interrupt), UVM_MEDIUM)
    else
    `uvm_error("SVA_A4", $sformatf("FAIL: error_status[1] rose but normal_interrupt=%b", normal_interrupt))
  
  //===========================================================================
  // COVER POINTS
  //===========================================================================
  
  // C1: Error bit 0 set
  C1_ERROR_BIT0: cover property (
    @(posedge clk) disable iff (!rst_n) $rose(error_status[0])
  ) `uvm_info("SVA_C1", "COVERED: error_status[0] rose", UVM_MEDIUM);
  
  // C2: Error bit 1 set
  C2_ERROR_BIT1: cover property (
    @(posedge clk) disable iff (!rst_n) $rose(error_status[1])
  ) `uvm_info("SVA_C2", "COVERED: error_status[1] rose", UVM_MEDIUM);
  
  // C3: Both error bits set simultaneously
  C3_BOTH_ERRORS: cover property (
    @(posedge clk) disable iff (!rst_n) (error_status[1:0] == 2'b11)
  ) `uvm_info("SVA_C3", "COVERED: both error bits set (0x3)", UVM_MEDIUM);
  
  // C4: Interrupt asserted
  C4_IRQ_ASSERT: cover property (
    @(posedge clk) disable iff (!rst_n) $rose(normal_interrupt)
  ) `uvm_info("SVA_C4", "COVERED: normal_interrupt rose", UVM_MEDIUM);
  
  // C5: Interrupt deasserted
  C5_IRQ_DEASSERT: cover property (
    @(posedge clk) disable iff (!rst_n) $fell(normal_interrupt)
  ) `uvm_info("SVA_C5", "COVERED: normal_interrupt fell", UVM_MEDIUM);

endmodule


//=============================================================================
// Bind Statement - Connects SVA module to DUT
// Placed in same file to keep all SVA-related code together
//=============================================================================
bind normal normal_sva #(
  .NUM_REGS   (NUM_REGS),
  .DATA_WIDTH (DATA_WIDTH)
) u_sva (
  .clk       (clk),
  .rst_n     (rst_n),
  .regs             (u_reg_file.regs),
  .normal_interrupt (normal_interrupt)
);
