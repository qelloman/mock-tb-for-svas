//=============================================================================
// Error IP Testbench Package
//=============================================================================
package normal_tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  
  import normal_ral_pkg::*;
  
  // Agent components
  `include "apb_seq_item.sv"
  `include "apb_driver.sv"
  `include "apb_monitor.sv"
  `include "apb_sequencer.sv"
  `include "apb_agent.sv"
  `include "apb_adapter.sv"
  
  // Environment
  `include "normal_scoreboard.sv"
  `include "normal_env.sv"
  
  // Test and sequences
  `include "normal_test_seq.sv"
  `include "normal_base_test.sv"
  
endpackage
