//=============================================================================
// Simple Error IP
// - APB-lite interface
// - Register sub-module with array-based registers
// - Interrupt output based on error_status register
//
// Register Map:
//   0x00: CTRL_REG      - Control register
//   0x04: ERROR_STATUS  - Error status register (bits [1:0] trigger interrupt)
//   0x08: RESERVED_0    - Reserved
//   0x0C: RESERVED_1    - Reserved
//=============================================================================
module simple_error_ip #(
  parameter int NUM_REGS   = 4,
  parameter int DATA_WIDTH = 32,
  parameter int ADDR_WIDTH = 8
)(
  input  logic                    clk,
  input  logic                    rst_n,
  
  // APB Interface
  input  logic [ADDR_WIDTH-1:0]   paddr,
  input  logic [DATA_WIDTH-1:0]   pwdata,
  output logic [DATA_WIDTH-1:0]   prdata,
  input  logic                    pwrite,
  input  logic                    psel,
  input  logic                    penable,
  output logic                    pready,
  
  // Interrupt Output
  output logic                    interrupt
);

  //===========================================================================
  // Internal Signals
  //===========================================================================
  logic                    reg_we;
  logic                    reg_re;
  
  //===========================================================================
  // APB to Register Interface
  //===========================================================================
  assign reg_we = psel & penable & pwrite;
  assign reg_re = psel & penable & ~pwrite;
  assign pready = 1'b1;  // Always ready (no wait states)
  
  //===========================================================================
  // Register File Instantiation
  //===========================================================================
  reg_file #(
    .NUM_REGS   (NUM_REGS),
    .DATA_WIDTH (DATA_WIDTH),
    .ADDR_WIDTH (ADDR_WIDTH)
  ) u_reg_file (
    .clk        (clk),
    .rst_n      (rst_n),
    .reg_we     (reg_we),
    .reg_re     (reg_re),
    .reg_addr   (paddr),
    .reg_wdata  (pwdata),
    .reg_rdata  (prdata)
  );
  
  //===========================================================================
  // Interrupt Logic
  // - Interrupt asserted when any bit in error_status[1:0] is set
  // - error_status is regs[1] (address 0x04)
  //===========================================================================
  assign interrupt = |u_reg_file.regs[1][1:0];

endmodule
