
`ifndef MAZE_AXI_CFG_SEQ_SV
`define MAZE_AXI_CFG_SEQ_SV

class maze_axi_cfg_seq extends uvm_sequence #(maze_axi_seq_item);

  `uvm_object_utils(maze_axi_cfg_seq)

  rand bit [31:0] rows;
  rand bit [31:0] cols;

  constraint valid_dims_c {
    rows inside {[32'd3:32'd30]};
    cols == rows;
  }

  function new(string name = "maze_axi_cfg_seq");
    super.new(name);
  endfunction

  task body();
    `uvm_info(
      "AXI_CFG",
      $sformatf(
        "Izabrana velicina lavirinta: %0dx%0d",
        rows,
        cols
      ),
      UVM_LOW
    )

    write_reg(4'h0, rows);
   
    write_reg(4'h4, cols);
    write_reg(4'h8, 32'h1);
    write_reg(4'h8, 32'h0);
  endtask

  task write_reg(bit [3:0] addr, bit [31:0] data);
    req = maze_axi_seq_item::type_id::create("req");
   
    start_item(req);
    req.op   = AXI_WRITE;
    req.addr = addr;
    req.data = data;
    finish_item(req);
  endtask

endclass

`endif