// =============================================================================
// Opis fajla:
//   Inicijalizaciona sekvenca za BRAM (maze_cpu_mem_init_seq).
//   Randomizuje vrednosti polja (0 ili 1) i upisuje ih redom na sve adrese
//   BRAM memorije kako bi se formirao nasumični lavirint.
// =============================================================================

`ifndef MAZE_CPU_MEM_INIT_SEQ_SV
`define MAZE_CPU_MEM_INIT_SEQ_SV

class maze_cpu_mem_init_seq extends uvm_sequence #(maze_cpu_mem_seq_item);

  `uvm_object_utils(maze_cpu_mem_init_seq)

  function new(string name = "maze_cpu_mem_init_seq");
    super.new(name);
  endfunction

  task body();
    // Upisujemo 16 lokacija (4x4 matrica) sa nasumičnim vrednostima 0 ili 1
    for (int i = 0; i < 16; i++) begin
      req = maze_cpu_mem_seq_item::type_id::create("req");
      start_item(req);

      // Randomizujemo transakciju sa ograničenjem na upis i odgovarajuću adresu
      if (!req.randomize() with {
        we    == 1'b1;
        addr  == i;
        wdata dist { 8'h00 := 70, 8'h01 := 30 }; // 70% prolaz (0), 30% zid (1)
      }) begin
        `uvm_fatal("CPU_MEM_SEQ", "Randomizacija req objekta nije uspela!")
      end

      finish_item(req);
    end
  endtask

endclass

`endif