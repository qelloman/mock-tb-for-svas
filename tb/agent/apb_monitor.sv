//=============================================================================
// APB Monitor
//=============================================================================
class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)
  
  virtual apb_if vif;
  uvm_analysis_port #(apb_seq_item) ap;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", "Could not get vif from config_db")
  endfunction
  
  task run_phase(uvm_phase phase);
    @(posedge vif.rst_n);
    
    forever begin
      apb_seq_item item = apb_seq_item::type_id::create("item");
      
      // Wait for valid transfer (psel & penable & pready)
      @(posedge vif.clk);
      while (!(vif.psel && vif.penable && vif.pready)) @(posedge vif.clk);
      
      // Capture transaction
      item.addr  = {24'h0, vif.paddr};
      item.write = vif.pwrite;
      item.data  = vif.pwdata;
      item.rdata = vif.prdata;
      
      `uvm_info("APB_MON", item.convert2string(), UVM_HIGH)
      ap.write(item);
    end
  endtask
endclass
