//=============================================================================
// APB Interface
//=============================================================================
interface apb_if #(
  parameter int ADDR_WIDTH = 8,
  parameter int DATA_WIDTH = 32
)(
  input logic clk,
  input logic rst_n
);

  logic [ADDR_WIDTH-1:0] paddr;
  logic [DATA_WIDTH-1:0] pwdata;
  logic [DATA_WIDTH-1:0] prdata;
  logic                  pwrite;
  logic                  psel;
  logic                  penable;
  logic                  pready;
  
  // Additional signals for monitoring
  logic                  interrupt;
  
  //===========================================================================
  // Clocking Blocks
  //===========================================================================
  clocking drv_cb @(posedge clk);
    default input #1step output #1;
    output paddr, pwdata, pwrite, psel, penable;
    input  prdata, pready;
  endclocking
  
  clocking mon_cb @(posedge clk);
    default input #1step;
    input paddr, pwdata, pwrite, psel, penable;
    input prdata, pready;
    input interrupt;
  endclocking
  
  //===========================================================================
  // Modports
  //===========================================================================
  modport driver  (clocking drv_cb, input clk, rst_n);
  modport monitor (clocking mon_cb, input clk, rst_n);

endinterface
