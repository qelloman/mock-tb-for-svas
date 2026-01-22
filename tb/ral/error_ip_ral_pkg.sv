//=============================================================================
// RAL Model Package for Error IP
//=============================================================================
package error_ip_ral_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  
  //===========================================================================
  // CTRL_REG Register (Address 0x00)
  //===========================================================================
  class ctrl_reg_c extends uvm_reg;
    `uvm_object_utils(ctrl_reg_c)
    
    rand uvm_reg_field enable;
    rand uvm_reg_field mode;
    rand uvm_reg_field reserved;
    
    function new(string name = "ctrl_reg_c");
      super.new(name, 32, UVM_NO_COVERAGE);
    endfunction
    
    virtual function void build();
      enable = uvm_reg_field::type_id::create("enable");
      enable.configure(this, 1, 0, "RW", 0, 1'b0, 1, 1, 1);
      
      mode = uvm_reg_field::type_id::create("mode");
      mode.configure(this, 2, 1, "RW", 0, 2'b00, 1, 1, 1);
      
      reserved = uvm_reg_field::type_id::create("reserved");
      reserved.configure(this, 29, 3, "RO", 0, 29'h0, 1, 0, 1);
    endfunction
  endclass
  
  //===========================================================================
  // ERROR_STATUS Register (Address 0x04)
  //===========================================================================
  class error_status_reg_c extends uvm_reg;
    `uvm_object_utils(error_status_reg_c)
    
    rand uvm_reg_field error_0;
    rand uvm_reg_field error_1;
    rand uvm_reg_field reserved;
    
    function new(string name = "error_status_reg_c");
      super.new(name, 32, UVM_NO_COVERAGE);
    endfunction
    
    virtual function void build();
      error_0 = uvm_reg_field::type_id::create("error_0");
      error_0.configure(this, 1, 0, "RW", 0, 1'b0, 1, 1, 1);
      
      error_1 = uvm_reg_field::type_id::create("error_1");
      error_1.configure(this, 1, 1, "RW", 0, 1'b0, 1, 1, 1);
      
      reserved = uvm_reg_field::type_id::create("reserved");
      reserved.configure(this, 30, 2, "RO", 0, 30'h0, 1, 0, 1);
    endfunction
  endclass
  
  //===========================================================================
  // Register Block
  //===========================================================================
  class error_ip_reg_block extends uvm_reg_block;
    `uvm_object_utils(error_ip_reg_block)
    
    rand ctrl_reg_c         ctrl_reg;
    rand error_status_reg_c error_status;
    
    uvm_reg_map default_map;
    
    function new(string name = "error_ip_reg_block");
      super.new(name, UVM_NO_COVERAGE);
    endfunction
    
    virtual function void build();
      // Create registers
      ctrl_reg = ctrl_reg_c::type_id::create("ctrl_reg");
      ctrl_reg.configure(this, null, "");
      ctrl_reg.build();
      
      error_status = error_status_reg_c::type_id::create("error_status");
      error_status.configure(this, null, "");
      error_status.build();
      
      // Create address map
      default_map = create_map("default_map", 'h0, 4, UVM_LITTLE_ENDIAN);
      
      // Add registers to map
      default_map.add_reg(ctrl_reg,     'h00, "RW");
      default_map.add_reg(error_status, 'h04, "RW");
      
      // Add HDL paths for backdoor access
      // Points to register array in reg_file sub-module
      add_hdl_path("tb_top.u_dut.u_reg_file");
      
      // HDL path slices for each register (array index based)
      ctrl_reg.add_hdl_path_slice("regs[0]", 0, 32);
      error_status.add_hdl_path_slice("regs[1]", 0, 32);
      
      lock_model();
    endfunction
  endclass

endpackage
