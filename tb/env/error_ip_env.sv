//=============================================================================
// Error IP Environment
//=============================================================================
class error_ip_env extends uvm_env;
  `uvm_component_utils(error_ip_env)
  
  apb_agent           agent;
  error_ip_scoreboard scoreboard;
  error_ip_reg_block  reg_model;
  apb_adapter         adapter;
  uvm_reg_predictor #(apb_seq_item) predictor;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    // Create agent and scoreboard
    agent      = apb_agent::type_id::create("agent", this);
    scoreboard = error_ip_scoreboard::type_id::create("scoreboard", this);
    
    // Create and configure RAL model
    reg_model = error_ip_reg_block::type_id::create("reg_model");
    reg_model.build();
    reg_model.reset();
    
    // Create adapter and predictor
    adapter   = apb_adapter::type_id::create("adapter");
    predictor = uvm_reg_predictor #(apb_seq_item)::type_id::create("predictor", this);
    
    // Share RAL model via config_db
    uvm_config_db#(error_ip_reg_block)::set(this, "scoreboard", "reg_model", reg_model);
  endfunction
  
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    
    // Connect RAL to sequencer
    reg_model.default_map.set_sequencer(agent.sequencer, adapter);
    reg_model.default_map.set_auto_predict(0);
    
    // Connect predictor
    predictor.map     = reg_model.default_map;
    predictor.adapter = adapter;
    agent.monitor.ap.connect(predictor.bus_in);
    
    // Connect scoreboard
    agent.monitor.ap.connect(scoreboard.ap_export);
  endfunction
endclass
