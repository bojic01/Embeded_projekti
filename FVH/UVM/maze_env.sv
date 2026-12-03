`ifndef MAZE_ENV_SV
`define MAZE_ENV_SV

class maze_env extends uvm_env;

  `uvm_component_utils(maze_env)

  maze_cpu_mem_agent cpu_mem_ag;
  maze_axi_agent     axi_ag;
  maze_scoreboard    scoreboard;
  maze_env_cfg       cfg;

  function new(string name = "maze_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(maze_env_cfg)::get(//provera da li je maze_env_cfg u config bazi
          this, "", "cfg", cfg
        )) begin
      `uvm_fatal(
        "ENV",
        "Nije moguce ucitati cfg iz config db-a!"
      )
    end

    uvm_config_db#(uvm_active_passive_enum)::set(//provera kakvi su agenti
      this,
      "cpu_mem_ag",
      "is_active",
      cfg.is_active_cpu_mem
    );

    uvm_config_db#(uvm_active_passive_enum)::set(
      this,
      "axi_ag",
      "is_active",
      cfg.is_active_axi
    );

    cpu_mem_ag = maze_cpu_mem_agent::type_id::create(
      "cpu_mem_ag",
      this
    );

    axi_ag = maze_axi_agent::type_id::create(
      "axi_ag",
      this
    );

    scoreboard = maze_scoreboard::type_id::create(
      "scoreboard",
      this
    );
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cpu_mem_ag.get_is_active() == UVM_ACTIVE) begin
      cpu_mem_ag.driver.vif = cfg.cpu_mem_vif;//ovde se povezuju drajver u agenru,sa stavrnim pinovima dut
    end

    cpu_mem_ag.monitor.vif = cfg.cpu_mem_vif;

    if (axi_ag.get_is_active() == UVM_ACTIVE) begin
      axi_ag.driver.vif = cfg.axi_vif;
    end

    axi_ag.monitor.vif = cfg.axi_vif;

    axi_ag.item_collected_port.connect(
      scoreboard.axi_imp   
    );//povezivanje axi agenta sa ulazima scoreboarda

    cpu_mem_ag.item_collected_port.connect(
      scoreboard.cpu_mem_imp
    );//povezivanje cpu_mem agenta
  endfunction

endclass

`endif

