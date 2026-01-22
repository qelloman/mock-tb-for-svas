//=============================================================================
// APB Driver
//=============================================================================
class apb_driver extends uvm_driver #(apb_seq_item);
  `uvm_component_utils(apb_driver)
  
  virtual apb_if vif;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", "Could not get vif from config_db")
  endfunction
  
  task run_phase(uvm_phase phase);
    // Initialize signals
    vif.psel    <= 0;
    vif.penable <= 0;
    vif.pwrite  <= 0;
    vif.paddr   <= 0;
    vif.pwdata  <= 0;
    
    // Wait for reset
    @(posedge vif.rst_n);
    @(posedge vif.clk);
    
    forever begin
      seq_item_port.get_next_item(req);
      drive_transfer(req);
      seq_item_port.item_done();
    end
  endtask
  
  task drive_transfer(apb_seq_item item);
    // Setup phase
    @(posedge vif.clk);
    vif.psel   <= 1;
    vif.paddr  <= item.addr[7:0];
    vif.pwrite <= item.write;
    if (item.write)
      vif.pwdata <= item.data;
    
    // Access phase
    @(posedge vif.clk);
    vif.penable <= 1;
    
    // Wait for ready
    @(posedge vif.clk);
    while (!vif.pready) @(posedge vif.clk);
    
    // Capture read data
    if (!item.write)
      item.rdata = vif.prdata;
    
    // End transfer
    vif.psel    <= 0;
    vif.penable <= 0;
  endtask
endclass
