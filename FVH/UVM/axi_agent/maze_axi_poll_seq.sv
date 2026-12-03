
// Nakon START impulsa ova sekvenca periodicno cita registar 0xC
// DUT daje: 
//   ready=1 dok je u idle
//   ready=0 tokom generisanja
//   ready=1 kada se vrati u idle
// Zbog toga se sekvenca ne zavrsava na prvo ready=1. Ona mora prvo videti ready=0,
// a zatim novi ready=1.
// Maksimalni broj polling transakcija specava beskonacno cekanje ako se DUT zaglavi

`ifndef MAZE_AXI_POLL_SEQ_SV
`define MAZE_AXI_POLL_SEQ_SV

class maze_axi_poll_seq extends uvm_sequence #(maze_axi_seq_item);

  `uvm_object_utils(maze_axi_poll_seq)

  int unsigned max_poll_count = 200000;

  function new(string name = "maze_axi_poll_seq");
    super.new(name);
  endfunction

  task body();
    bit          busy_seen;
    bit          done;
    int unsigned poll_count;

    busy_seen  = 1'b0;
    done       = 1'b0;
    poll_count = 0;

    while (!done && poll_count < max_poll_count) begin
      req = maze_axi_seq_item::type_id::create("req");

      start_item(req);
      req.op   = AXI_READ;
      req.addr = 4'hC;
      finish_item(req);

      poll_count++;

      if (req.data[0] == 1'b0) begin
        busy_seen = 1'b1;
      end
      else if (busy_seen) begin
        done = 1'b1;
      end

      if (!done) begin
        #20ns;
      end
    end

    if (!done) begin
      `uvm_fatal(
        "AXI_POLL_TIMEOUT",
        $sformatf(
          "DFS nije zavrsio nakon %0d polling transakcija.",
          max_poll_count
        )
      )
    end

    `uvm_info(
      "AXI_POLL",
      $sformatf(
        "DFS zavrsen nakon %0d polling transakcija.",
        poll_count
      ),
      UVM_LOW
    )
  endtask

endclass

`endif

