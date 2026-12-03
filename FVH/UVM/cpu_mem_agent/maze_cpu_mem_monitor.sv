`ifndef MAZE_CPU_MEM_MONITOR_SV
`define MAZE_CPU_MEM_MONITOR_SV

class maze_cpu_mem_monitor extends uvm_monitor;

  `uvm_component_utils(maze_cpu_mem_monitor)

  virtual maze_cpu_mem_if vif;
  uvm_analysis_port #(maze_cpu_mem_seq_item) item_collected_port;

  function new(
    string name = "maze_cpu_mem_monitor",
    uvm_component parent = null
  );
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    item_collected_port = new("item_collected_port", this);

    if (!uvm_config_db#(virtual maze_cpu_mem_if)::get(
          this, "", "cpu_mem_vif", vif
        )) begin
      `uvm_fatal(
        "NOVIF",
        {"Virtual interface must be set for: ", get_full_name()}
      )
    end
  endfunction

  task run_phase(uvm_phase phase);
    maze_cpu_mem_seq_item item;

    wait (vif.rst_n === 1'b1);

    forever begin
      // BRAM prihvata zahtev na pozitivnoj ivici.
      do begin
        @(posedge vif.clk);
      end while (vif.en_cpu_axi !== 1'b1);

      item = maze_cpu_mem_seq_item::type_id::create("item");
      item.addr = vif.addr_cpu_axi;
      item.we   = vif.we_cpu_axi;

      //na negativnu ivicu citanje
      @(negedge vif.clk);

      if (!item.we) begin
        item.rdata = vif.do_cpu_axi;
      end

      item_collected_port.write(item);

      // Jedna stavka po aktivaciji EN signala.
      do begin
        @(negedge vif.clk);
      end while (vif.en_cpu_axi === 1'b1);
    end
  endtask

endclass

`endif

