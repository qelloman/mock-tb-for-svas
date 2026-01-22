//=============================================================================
// Error IP Scoreboard
//=============================================================================
class error_ip_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(error_ip_scoreboard)
  
  uvm_analysis_export #(apb_seq_item) ap_export;
  uvm_tlm_analysis_fifo #(apb_seq_item) fifo;
  
  error_ip_reg_block reg_model;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap_export = new("ap_export", this);
    fifo      = new("fifo", this);
    
    if (!uvm_config_db#(error_ip_reg_block)::get(this, "", "reg_model", reg_model))
      `uvm_fatal("NO_RAL", "Could not get reg_model")
  endfunction
  
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    ap_export.connect(fifo.analysis_export);
  endfunction
  
  task run_phase(uvm_phase phase);
    apb_seq_item item;
    
    forever begin
      fifo.get(item);
      check_transaction(item);
    end
  endtask
  
  function void check_transaction(apb_seq_item item);
    `uvm_info("SCOREBOARD", $sformatf("Observed: %s", item.convert2string()), UVM_HIGH)
  endfunction
endclass
