//=============================================================================
// Normal Test Sequence
//=============================================================================
class normal_test_seq extends uvm_sequence #(apb_seq_item);
  `uvm_object_utils(normal_test_seq)
  
  normal_reg_block reg_model;
  
  function new(string name = "normal_test_seq");
    super.new(name);
  endfunction
  
  task body();
    uvm_status_e status;
    uvm_reg_data_t value;
    
    `uvm_info("SEQ", "========================================", UVM_MEDIUM)
    `uvm_info("SEQ", "Starting Normal Test Sequence", UVM_MEDIUM)
    `uvm_info("SEQ", "========================================", UVM_MEDIUM)
    
    //=========================================================================
    // Test 1: Read initial values (should be 0)
    //=========================================================================
    `uvm_info("SEQ", "Test 1: Read initial register values", UVM_MEDIUM)
    reg_model.NORMAL_CTRL.read(status, value);
    `uvm_info("SEQ", $sformatf("  NORMAL_CTRL = 0x%0h (expected 0x0)", value), UVM_MEDIUM)
    
    reg_model.NORMAL_ERR.read(status, value);
    `uvm_info("SEQ", $sformatf("  NORMAL_ERR = 0x%0h (expected 0x0)", value), UVM_MEDIUM)
    
    #50ns;
    
    //=========================================================================
    // Test 2: Write to NORMAL_CTRL (frontdoor)
    //=========================================================================
    `uvm_info("SEQ", "Test 2: Write NORMAL_CTRL = 0x07 (frontdoor)", UVM_MEDIUM)
    reg_model.NORMAL_CTRL.write(status, 32'h07);
    
    reg_model.NORMAL_CTRL.read(status, value);
    `uvm_info("SEQ", $sformatf("  NORMAL_CTRL read back = 0x%0h (expected 0x7)", value), UVM_MEDIUM)
    
    #50ns;
    
    //=========================================================================
    // Test 3: Set error bit 0 - should trigger interrupt
    //=========================================================================
    `uvm_info("SEQ", "Test 3: Set NORMAL_ERR.IVLDMOD = 1 (should trigger interrupt)", UVM_MEDIUM)
    reg_model.NORMAL_ERR.write(status, 32'h01);
    #20ns;
    
    //=========================================================================
    // Test 4: Clear error, set bit 1
    //=========================================================================
    `uvm_info("SEQ", "Test 4: Set NORMAL_ERR = 0x02 (INVDVAL only)", UVM_MEDIUM)
    reg_model.NORMAL_ERR.write(status, 32'h02);
    #20ns;
    
    //=========================================================================
    // Test 5: Set both error bits
    //=========================================================================
    `uvm_info("SEQ", "Test 5: Set NORMAL_ERR = 0x03 (IVLDMOD + INVDVAL)", UVM_MEDIUM)
    reg_model.NORMAL_ERR.write(status, 32'h03);
    #20ns;
    
    //=========================================================================
    // Test 6: Clear all errors - interrupt should deassert
    //=========================================================================
    `uvm_info("SEQ", "Test 6: Clear NORMAL_ERR = 0x00 (interrupt should deassert)", UVM_MEDIUM)
    reg_model.NORMAL_ERR.write(status, 32'h00);
    #20ns;
    
    //=========================================================================
    // Test 7: Backdoor write test
    //=========================================================================
    `uvm_info("SEQ", "Test 7: Backdoor poke NORMAL_ERR = 0x01", UVM_MEDIUM)
    reg_model.NORMAL_ERR.poke(status, 32'h01);
    #20ns;
    
    // Backdoor read
    reg_model.NORMAL_ERR.peek(status, value);
    `uvm_info("SEQ", $sformatf("  Backdoor peek NORMAL_ERR = 0x%0h", value), UVM_MEDIUM)
    
    // Clear via backdoor
    `uvm_info("SEQ", "Test 8: Backdoor poke NORMAL_ERR = 0x00 (clear)", UVM_MEDIUM)
    reg_model.NORMAL_ERR.poke(status, 32'h00);
    #20ns;
    
    //=========================================================================
    // Test 9: Rapid toggle to exercise assertions
    //=========================================================================
    `uvm_info("SEQ", "Test 9: Rapid NORMAL_ERR toggle", UVM_MEDIUM)
    for (int i = 0; i < 5; i++) begin
      reg_model.NORMAL_ERR.write(status, 32'h01);
      #10ns;
      reg_model.NORMAL_ERR.write(status, 32'h00);
      #10ns;
    end
    
    `uvm_info("SEQ", "========================================", UVM_MEDIUM)
    `uvm_info("SEQ", "Test Sequence Complete", UVM_MEDIUM)
    `uvm_info("SEQ", "========================================", UVM_MEDIUM)
  endtask
endclass
