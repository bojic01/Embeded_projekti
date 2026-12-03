`ifndef MAZE_CPU_MEM_SEQ_ITEM_SV
`define MAZE_CPU_MEM_SEQ_ITEM_SV

class maze_cpu_mem_seq_item extends uvm_sequence_item;

  rand bit [31:0] addr;//adrsa
  rand bit [7:0]  wdata;//upisan pidatka
       bit [7:0]  rdata;//procitan podatak
  rand bit        we;//dozvola citanje(=0)/pisanje(=1)

  `uvm_object_utils_begin(maze_cpu_mem_seq_item)
    `uvm_field_int(addr,  UVM_DEFAULT)
    `uvm_field_int(wdata, UVM_DEFAULT)
    `uvm_field_int(rdata, UVM_DEFAULT)
    `uvm_field_int(we,    UVM_DEFAULT)
  `uvm_object_utils_end

  function new(string name = "maze_cpu_mem_seq_item");
    super.new(name);
  endfunction

endclass

`endif