`ifndef MAZE_AXI_AGENT_SV
`define MAZE_AXI_AGENT_SV

class maze_axi_agent extends uvm_agent;

  `uvm_component_utils(maze_axi_agent)

  maze_axi_driver    driver;
  maze_axi_sequencer sequencer;
  maze_axi_monitor   monitor; // Konkretan tip klase

  uvm_analysis_port #(maze_axi_seq_item) item_collected_port;//izlazni port agenta ka scoreboardu

  function new(string name = "maze_axi_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    item_collected_port = new("item_collected_port", this);
    monitor = maze_axi_monitor::type_id::create("monitor", this);

    if (get_is_active() == UVM_ACTIVE) begin
      driver    = maze_axi_driver::type_id::create("driver", this);
      sequencer = maze_axi_sequencer::type_id::create("sequencer", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (get_is_active() == UVM_ACTIVE) begin
      
     driver.seq_item_port.connect(sequencer.seq_item_export);//TLM POVEZIVANEJ DRAJVERA I SEKVENCERA
    //preko ovog porta drjaver trazi transakciu
    end
    
    // Prosledjivanje porta sa monitora na agent
    monitor.item_collected_port.connect(this.item_collected_port);
  endfunction

endclass

`endif