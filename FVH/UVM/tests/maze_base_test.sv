// Inicijalizuje verifikaciono okruzenje (maze_env) i konfiguracione objekte.
//Upravlja baznom logikom objections-a i simualcionim tajmautima.
`ifndef MAZE_BASE_TEST_SV
`define MAZE_BASE_TEST_SV

class maze_base_test extends uvm_test;

  `uvm_component_utils(maze_base_test)

  maze_env     env;
  maze_env_cfg cfg;

  function new(string name = "maze_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    cfg = maze_env_cfg::type_id::create("cfg");

    if (!uvm_config_db#(virtual maze_axi_if)::get(this, "", "axi_vif", cfg.axi_vif))
      `uvm_fatal("BASE_TEST", "Nije moguce ucitati axi_vif iz config db-a!")

    if (!uvm_config_db#(virtual maze_cpu_mem_if)::get(this, "", "cpu_mem_vif", cfg.cpu_mem_vif))
      `uvm_fatal("BASE_TEST", "Nije moguce ucitati cpu_mem_vif iz config db-a!")

    uvm_config_db#(maze_env_cfg)::set(this, "env*", "cfg", cfg);

    env = maze_env::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    `uvm_info("BASE_TEST", "Okruzenje uspesno kreirano i povezano!", UVM_LOW)
    #100ns;//dajemo vremena DUT da zavris proracuen
    phase.drop_objection(this);
  endtask

endclass

`endif