
// konfiguracioni objekri okrizenja
`ifndef MAZE_ENV_CFG_SV
`define MAZE_ENV_CFG_SV

class maze_env_cfg extends uvm_object;

  `uvm_object_utils(maze_env_cfg)
   //vif-ovi za povezivanje
  virtual maze_axi_if     axi_vif;
  virtual maze_cpu_mem_if cpu_mem_vif;

  uvm_active_passive_enum is_active_axi     = UVM_ACTIVE;//konfiguracioni parmateti za agente
  uvm_active_passive_enum is_active_cpu_mem = UVM_ACTIVE;

  function new(string name = "maze_env_cfg");
    super.new(name);
  endfunction

endclass

`endif