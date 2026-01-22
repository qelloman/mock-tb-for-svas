//=============================================================================
// Register File Sub-module
// - Registers stored as array: regs[0:NUM_REGS-1]
// - Simple register interface for read/write
//=============================================================================
module reg_file #(
  parameter int NUM_REGS   = 4,
  parameter int DATA_WIDTH = 32,
  parameter int ADDR_WIDTH = 8
)(
  input  logic                    clk,
  input  logic                    rst_n,
  
  // Register interface
  input  logic                    reg_we,
  input  logic                    reg_re,
  input  logic [ADDR_WIDTH-1:0]   reg_addr,
  input  logic [DATA_WIDTH-1:0]   reg_wdata,
  output logic [DATA_WIDTH-1:0]   reg_rdata
);

  //===========================================================================
  // Register Array
  //===========================================================================
  logic [DATA_WIDTH-1:0] regs [0:NUM_REGS-1];
  
  //===========================================================================
  // Write Logic
  //===========================================================================
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (int i = 0; i < NUM_REGS; i++) begin
        regs[i] <= '0;
      end
    end else if (reg_we) begin
      // Convert byte address to register index (divide by 4)
      if ((reg_addr >> 2) < NUM_REGS) begin
        regs[reg_addr >> 2] <= reg_wdata;
      end
    end
  end
  
  //===========================================================================
  // Read Logic
  //===========================================================================
  always_comb begin
    if ((reg_addr >> 2) < NUM_REGS) begin
      reg_rdata = regs[reg_addr >> 2];
    end else begin
      reg_rdata = '0;
    end
  end

endmodule
