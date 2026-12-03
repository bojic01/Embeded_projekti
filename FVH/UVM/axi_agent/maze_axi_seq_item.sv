`ifndef MAZE_AXI_SEQ_ITEM_SV
`define MAZE_AXI_SEQ_ITEM_SV

typedef enum logic { AXI_READ = 1'b0, AXI_WRITE = 1'b1 } axi_op_e;

class maze_axi_seq_item extends uvm_sequence_item;

  rand bit [3:0]  addr;//adresa 
  rand bit [31:0] data;//podaci
  rand axi_op_e   op; //operacaija READ ILI WIRTE,odnosno ibor operacija izmedju pomenute dve

  `uvm_object_utils_begin(maze_axi_seq_item)
    `uvm_field_int(addr, UVM_DEFAULT)
    `uvm_field_int(data, UVM_DEFAULT)
    `uvm_field_enum(axi_op_e, op, UVM_DEFAULT)
  `uvm_object_utils_end

  function new(string name = "maze_axi_seq_item");
    super.new(name);
  endfunction

endclass

`endif