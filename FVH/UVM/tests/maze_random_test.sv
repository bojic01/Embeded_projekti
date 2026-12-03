`ifndef MAZE_RANDOM_TEST_SV
`define MAZE_RANDOM_TEST_SV

class maze_random_test extends maze_base_test;

  `uvm_component_utils(maze_random_test)

  function new(string name = "maze_random_test",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    maze_axi_cfg_seq      axi_cfg_seq;
    maze_axi_poll_seq     axi_poll_seq;
    maze_cpu_mem_read_seq cpu_read_seq;

    phase.raise_objection(this);

    axi_cfg_seq =
      maze_axi_cfg_seq::type_id::create("axi_cfg_seq");//Pozivom create alocira se potpuno nov, prazan objekat u RAM-u.axi_cfg_seq je pokaziva? na taj objekat, preko kog se popunjava podacima i dalje korsiti u testtu
//u sustini ovo sluzi da omoguci overriden
    if (!axi_cfg_seq.randomize()) begin//privera da li je randomizacija uspela
      `uvm_fatal(
        "RANDOM_TEST",
        "Randomizacija AXI konfiguracije nije uspela"
      )
    end

    axi_cfg_seq.start(env.axi_ag.sequencer);
    

    axi_poll_seq =
      maze_axi_poll_seq::type_id::create("axi_poll_seq");
    axi_poll_seq.start(env.axi_ag.sequencer);
  

    cpu_read_seq =
      maze_cpu_mem_read_seq::type_id::create("cpu_read_seq");

    cpu_read_seq.cell_count =
      axi_cfg_seq.rows * axi_cfg_seq.cols;

    cpu_read_seq.start(env.cpu_mem_ag.sequencer);

    `uvm_info(
      "RANDOM_TEST",
      "Test uspesno zavrsen",
      UVM_LOW
    )

    phase.drop_objection(this);
  endtask

endclass

`endif
