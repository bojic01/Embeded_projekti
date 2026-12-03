`ifndef MAZE_CPU_MEM_AGENT_SV
`define MAZE_CPU_MEM_AGENT_SV

class maze_cpu_mem_agent extends uvm_agent;

  `uvm_component_utils(maze_cpu_mem_agent)

  maze_cpu_mem_driver    driver;
  maze_cpu_mem_sequencer sequencer;
  maze_cpu_mem_monitor   monitor; // Konkretan tip klase

  uvm_analysis_port #(maze_cpu_mem_seq_item) item_collected_port;

  function new(string name = "maze_cpu_mem_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    item_collected_port = new("item_collected_port", this);
    monitor = maze_cpu_mem_monitor::type_id::create("monitor", this);

    if (get_is_active() == UVM_ACTIVE) begin
      driver    = maze_cpu_mem_driver::type_id::create("driver", this);
      sequencer = maze_cpu_mem_sequencer::type_id::create("sequencer", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (get_is_active() == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
    // Prosledjiivanje porta sa monitora na agent
    monitor.item_collected_port.connect(this.item_collected_port);
  endfunction

endclass

`endif