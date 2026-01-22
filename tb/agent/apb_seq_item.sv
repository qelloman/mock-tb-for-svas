//=============================================================================
// APB Sequence Item
//=============================================================================
class apb_seq_item extends uvm_sequence_item;
  `uvm_object_utils(apb_seq_item)
  
  rand bit [31:0] addr;
  rand bit [31:0] data;
  rand bit        write;
  
  bit [31:0]      rdata;  // Response data
  
  constraint addr_align_c { addr[1:0] == 2'b00; }  // Word aligned
  constraint addr_range_c { addr < 32'h10; }       // Valid register range
  
  function new(string name = "apb_seq_item");
    super.new(name);
  endfunction
  
  function string convert2string();
    return $sformatf("%s: addr=0x%0h data=0x%0h rdata=0x%0h", 
                     write ? "WRITE" : "READ", addr, data, rdata);
  endfunction
  
  function void do_copy(uvm_object rhs);
    apb_seq_item rhs_;
    super.do_copy(rhs);
    $cast(rhs_, rhs);
    addr  = rhs_.addr;
    data  = rhs_.data;
    write = rhs_.write;
    rdata = rhs_.rdata;
  endfunction
endclass
