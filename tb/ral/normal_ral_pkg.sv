//=============================================================================
// RAL Model Package for Normal
//=============================================================================
package normal_ral_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  
  //===========================================================================
  // NORMAL_CTRL Register (Address 0x00)
  //===========================================================================
  class normal_ctrl_reg extends uvm_reg;
    `uvm_object_utils(normal_ctrl_reg)
    
    rand uvm_reg_field ENABLE;
    rand uvm_reg_field MODE;
    rand uvm_reg_field RESERVED;
    
    function new(string name = "normal_ctrl_reg");
      super.new(name, 32, UVM_NO_COVERAGE);
    endfunction
    
    virtual function void build();
      ENABLE = uvm_reg_field::type_id::create("ENABLE");
      ENABLE.configure(this, 1, 0, "RW", 0, 1'b0, 1, 1, 1);
      
      MODE = uvm_reg_field::type_id::create("MODE");
      MODE.configure(this, 2, 1, "RW", 0, 2'b00, 1, 1, 1);
      
      RESERVED = uvm_reg_field::type_id::create("RESERVED");
      RESERVED.configure(this, 29, 3, "RO", 0, 29'h0, 1, 0, 1);
    endfunction
  endclass
  
  //===========================================================================
  // NORMAL_ERR Register (Address 0x04)
  //===========================================================================
  class normal_err_reg extends uvm_reg;
    `uvm_object_utils(normal_err_reg)
    
    rand uvm_reg_field IVLDMOD;
    rand uvm_reg_field INVDVAL;
    rand uvm_reg_field RESERVED;
    
    function new(string name = "normal_err_reg");
      super.new(name, 32, UVM_NO_COVERAGE);
    endfunction
    
    virtual function void build();
      IVLDMOD = uvm_reg_field::type_id::create("IVLDMOD");
      IVLDMOD.configure(this, 1, 0, "RW", 0, 1'b0, 1, 1, 1);
      
      INVDVAL = uvm_reg_field::type_id::create("INVDVAL");
      INVDVAL.configure(this, 1, 1, "RW", 0, 1'b0, 1, 1, 1);
      
      RESERVED = uvm_reg_field::type_id::create("RESERVED");
      RESERVED.configure(this, 30, 2, "RO", 0, 30'h0, 1, 0, 1);
    endfunction
  endclass
  
  //===========================================================================
  // Register Block
  //===========================================================================
  class normal_reg_block extends uvm_reg_block;
    `uvm_object_utils(normal_reg_block)
    
    rand normal_ctrl_reg NORMAL_CTRL;
    rand normal_err_reg  NORMAL_ERR;
    
    uvm_reg_map default_map;
    
    function new(string name = "normal_reg_block");
      super.new(name, UVM_NO_COVERAGE);
    endfunction
    
    virtual function void build();
      // Create registers
      NORMAL_CTRL = normal_ctrl_reg::type_id::create("NORMAL_CTRL");
      NORMAL_CTRL.configure(this, null, "");
      NORMAL_CTRL.build();
      
      NORMAL_ERR = normal_err_reg::type_id::create("NORMAL_ERR");
      NORMAL_ERR.configure(this, null, "");
      NORMAL_ERR.build();
      
      // Create address map
      default_map = create_map("default_map", 'h0, 4, UVM_LITTLE_ENDIAN);
      
      // Add registers to map
      default_map.add_reg(NORMAL_CTRL, 'h00, "RW");
      default_map.add_reg(NORMAL_ERR,  'h04, "RW");
      
      // Add HDL paths for backdoor access
      // Points to register array in reg_file sub-module
      add_hdl_path("tb_top.u_dut.u_reg_file");
      
      // HDL path slices for each register (array index based)
      NORMAL_CTRL.add_hdl_path_slice("regs[0]", 0, 32);
      NORMAL_ERR.add_hdl_path_slice("regs[1]", 0, 32);
      
      lock_model();
    endfunction
  endclass

endpackage
