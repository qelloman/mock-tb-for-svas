//=============================================================================
// Error IP Test Sequence
//=============================================================================
class error_ip_test_seq extends uvm_sequence #(apb_seq_item);
  `uvm_object_utils(error_ip_test_seq)
  
  error_ip_reg_block reg_model;
  
  function new(string name = "error_ip_test_seq");
    super.new(name);
  endfunction
  
  task body();
    uvm_status_e status;
    uvm_reg_data_t value;
    
    `uvm_info("SEQ", "========================================", UVM_MEDIUM)
    `uvm_info("SEQ", "Starting Error IP Test Sequence", UVM_MEDIUM)
    `uvm_info("SEQ", "========================================", UVM_MEDIUM)
    
    //=========================================================================
    // Test 1: Read initial values (should be 0)
    //=========================================================================
    `uvm_info("SEQ", "Test 1: Read initial register values", UVM_MEDIUM)
    reg_model.ctrl_reg.read(status, value);
    `uvm_info("SEQ", $sformatf("  CTRL_REG = 0x%0h (expected 0x0)", value), UVM_MEDIUM)
    
    reg_model.error_status.read(status, value);
    `uvm_info("SEQ", $sformatf("  ERROR_STATUS = 0x%0h (expected 0x0)", value), UVM_MEDIUM)
    
    #50ns;
    
    //=========================================================================
    // Test 2: Write to CTRL_REG (frontdoor)
    //=========================================================================
    `uvm_info("SEQ", "Test 2: Write CTRL_REG = 0x07 (frontdoor)", UVM_MEDIUM)
    reg_model.ctrl_reg.write(status, 32'h07);
    
    reg_model.ctrl_reg.read(status, value);
    `uvm_info("SEQ", $sformatf("  CTRL_REG read back = 0x%0h (expected 0x7)", value), UVM_MEDIUM)
    
    #50ns;
    
    //=========================================================================
    // Test 3: Set error bit 0 - should trigger interrupt
    //=========================================================================
    `uvm_info("SEQ", "Test 3: Set ERROR_STATUS[0] = 1 (should trigger interrupt)", UVM_MEDIUM)
    reg_model.error_status.write(status, 32'h01);
    #20ns;
    
    //=========================================================================
    // Test 4: Clear error, set bit 1
    //=========================================================================
    `uvm_info("SEQ", "Test 4: Set ERROR_STATUS = 0x02 (bit 1 only)", UVM_MEDIUM)
    reg_model.error_status.write(status, 32'h02);
    #20ns;
    
    //=========================================================================
    // Test 5: Set both error bits
    //=========================================================================
    `uvm_info("SEQ", "Test 5: Set ERROR_STATUS = 0x03 (both bits)", UVM_MEDIUM)
    reg_model.error_status.write(status, 32'h03);
    #20ns;
    
    //=========================================================================
    // Test 6: Clear all errors - interrupt should deassert
    //=========================================================================
    `uvm_info("SEQ", "Test 6: Clear ERROR_STATUS = 0x00 (interrupt should deassert)", UVM_MEDIUM)
    reg_model.error_status.write(status, 32'h00);
    #20ns;
    
    //=========================================================================
    // Test 7: Backdoor write test
    //=========================================================================
    `uvm_info("SEQ", "Test 7: Backdoor poke ERROR_STATUS = 0x01", UVM_MEDIUM)
    reg_model.error_status.poke(status, 32'h01);
    #20ns;
    
    // Backdoor read
    reg_model.error_status.peek(status, value);
    `uvm_info("SEQ", $sformatf("  Backdoor peek ERROR_STATUS = 0x%0h", value), UVM_MEDIUM)
    
    // Clear via backdoor
    `uvm_info("SEQ", "Test 8: Backdoor poke ERROR_STATUS = 0x00 (clear)", UVM_MEDIUM)
    reg_model.error_status.poke(status, 32'h00);
    #20ns;
    
    //=========================================================================
    // Test 9: Rapid toggle to exercise assertions
    //=========================================================================
    `uvm_info("SEQ", "Test 9: Rapid error bit toggle", UVM_MEDIUM)
    for (int i = 0; i < 5; i++) begin
      reg_model.error_status.write(status, 32'h01);
      #10ns;
      reg_model.error_status.write(status, 32'h00);
      #10ns;
    end
    
    `uvm_info("SEQ", "========================================", UVM_MEDIUM)
    `uvm_info("SEQ", "Test Sequence Complete", UVM_MEDIUM)
    `uvm_info("SEQ", "========================================", UVM_MEDIUM)
  endtask
endclass
