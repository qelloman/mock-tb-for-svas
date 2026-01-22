//=============================================================================
// Error IP Base Test
//=============================================================================
class error_ip_base_test extends uvm_test;
  `uvm_component_utils(error_ip_base_test)
  
  error_ip_env env;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = error_ip_env::type_id::create("env", this);
  endfunction
  
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction
  
  task run_phase(uvm_phase phase);
    error_ip_test_seq seq;
    
    phase.raise_objection(this);
    
    `uvm_info("TEST", "Starting test...", UVM_MEDIUM)
    
    seq = error_ip_test_seq::type_id::create("seq");
    seq.reg_model = env.reg_model;
    seq.start(env.agent.sequencer);
    
    #100ns;
    
    `uvm_info("TEST", "Test complete, dropping objection", UVM_MEDIUM)
    phase.drop_objection(this);
  endtask
  
  function void report_phase(uvm_phase phase);
    uvm_report_server svr = uvm_report_server::get_server();
    
    `uvm_info("TEST", "========================================", UVM_NONE)
    if (svr.get_severity_count(UVM_ERROR) > 0 || svr.get_severity_count(UVM_FATAL) > 0) begin
      `uvm_info("TEST", "************ TEST FAILED ************", UVM_NONE)
    end else begin
      `uvm_info("TEST", "************ TEST PASSED ************", UVM_NONE)
    end
    `uvm_info("TEST", "========================================", UVM_NONE)
  endfunction
endclass
