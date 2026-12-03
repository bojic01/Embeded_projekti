`ifndef MAZE_VERIF_PKG_SV
`define MAZE_VERIF_PKG_SV

package maze_verif_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // 1. Config & Items
  `include "maze_env_cfg.sv"
  `include "axi_agent/maze_axi_seq_item.sv"
  `include "cpu_mem_agent/maze_cpu_mem_seq_item.sv"

  // 2. Sekvence
  `include "cpu_mem_agent/maze_cpu_mem_read_seq.sv"
  `include "axi_agent/maze_axi_cfg_seq.sv"   // poziva se prva
  `include "axi_agent/maze_axi_poll_seq.sv"  // Poziva se druga

  // 3. AXI Agent
  `include "axi_agent/maze_axi_driver.sv"
  `include "axi_agent/maze_axi_monitor.sv"
  `include "axi_agent/maze_axi_sequencer.sv"
  `include "axi_agent/maze_axi_agent.sv"

  // 4. CPU Mem Agent
  `include "cpu_mem_agent/maze_cpu_mem_driver.sv"
  `include "cpu_mem_agent/maze_cpu_mem_monitor.sv"
  `include "cpu_mem_agent/maze_cpu_mem_sequencer.sv"
  `include "cpu_mem_agent/maze_cpu_mem_agent.sv"

  // 5. Env & Scoreboard
  `include "maze_scoreboard.sv"
  `include "maze_env.sv"

  // 6. Testovi
  `include "tests/maze_base_test.sv"
  `include "tests/maze_random_test.sv"

endpackage

`endif