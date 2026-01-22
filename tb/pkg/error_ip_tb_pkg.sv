//=============================================================================
// Error IP Testbench Package
//=============================================================================
package error_ip_tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  
  import error_ip_ral_pkg::*;
  
  // Agent components
  `include "apb_seq_item.sv"
  `include "apb_driver.sv"
  `include "apb_monitor.sv"
  `include "apb_sequencer.sv"
  `include "apb_agent.sv"
  `include "apb_adapter.sv"
  
  // Environment
  `include "error_ip_scoreboard.sv"
  `include "error_ip_env.sv"
  
  // Test and sequences
  `include "error_ip_test_seq.sv"
  `include "error_ip_base_test.sv"
  
endpackage
