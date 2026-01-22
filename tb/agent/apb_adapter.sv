//=============================================================================
// APB RAL Adapter
//=============================================================================
class apb_adapter extends uvm_reg_adapter;
  `uvm_object_utils(apb_adapter)
  
  function new(string name = "apb_adapter");
    super.new(name);
    supports_byte_enable = 0;
    provides_responses   = 0;
  endfunction
  
  virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
    apb_seq_item item = apb_seq_item::type_id::create("item");
    item.addr  = rw.addr;
    item.write = (rw.kind == UVM_WRITE);
    item.data  = rw.data;
    return item;
  endfunction
  
  virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
    apb_seq_item item;
    if (!$cast(item, bus_item)) begin
      `uvm_fatal("CAST_FAIL", "Failed to cast bus_item to apb_seq_item")
    end
    rw.addr   = item.addr;
    rw.data   = item.write ? item.data : item.rdata;
    rw.kind   = item.write ? UVM_WRITE : UVM_READ;
    rw.status = UVM_IS_OK;
  endfunction
endclass
