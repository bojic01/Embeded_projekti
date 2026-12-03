`ifndef MAZE_CPU_MEM_READ_SEQ_SV
`define MAZE_CPU_MEM_READ_SEQ_SV

class maze_cpu_mem_read_seq extends
  uvm_sequence #(maze_cpu_mem_seq_item);

  `uvm_object_utils(maze_cpu_mem_read_seq)

  int unsigned cell_count = 16;

  function new(string name = "maze_cpu_mem_read_seq");
    super.new(name);
  endfunction

  task body();
    for (int unsigned index = 0;
         index < cell_count;
         index++) begin

      req = maze_cpu_mem_seq_item::type_id::create("req");

      start_item(req);
      req.addr = index * 4;
      req.we   = 1'b0;
      finish_item(req);

      `uvm_info(
        "CPU_READ_SEQ",
        $sformatf(
          "Celija[%0d], BRAM adresa 0x%0h = 0x%0h",
          index,
          req.addr,
          req.rdata
        ),
        UVM_LOW
      )
    end
  endtask

endclass

`endif
