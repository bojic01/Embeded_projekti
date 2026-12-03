`ifndef MAZE_AXI_MONITOR_SV
`define MAZE_AXI_MONITOR_SV

class maze_axi_monitor extends uvm_monitor;

  `uvm_component_utils(maze_axi_monitor)

  virtual maze_axi_if vif;
  uvm_analysis_port #(maze_axi_seq_item) item_collected_port;//port monitroa preko kojeg izbacuje podatek

  function new(string name = "maze_axi_monitor",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    item_collected_port = new("item_collected_port", this);

    if (!uvm_config_db#(virtual maze_axi_if)::get(
          this, "", "axi_vif", vif)) begin
      `uvm_fatal("NOVIF", "maze_axi_if nije konfigurisan")
    end
  endfunction

  task run_phase(uvm_phase phase);
    wait (vif.rst_n === 1'b1);

    fork
      monitor_writes();
      monitor_reads();
    join
  endtask

  task monitor_writes();
    bit [3:0]  address;
    bit [31:0] data;
    bit address_received;
    bit data_received;
    maze_axi_seq_item item;

    forever begin
      @(posedge vif.clk);
//address_received zastavica nam osigurava da monitor spremi adresu i ne prebriše je na slede?em taktu dok ne stigne odgovaraju?i podatak za upis.
      if (!address_received &&
          vif.awvalid === 1'b1 &&
          vif.awready === 1'b1) begin
        address = vif.awaddr;
        address_received = 1'b1;
      end

      if (!data_received &&
          vif.wvalid === 1'b1 &&
          vif.wready === 1'b1) begin
        data = vif.wdata;
        data_received = 1'b1;
      end

      if (address_received && data_received) begin
        item = maze_axi_seq_item::type_id::create("write_item");
        item.op   = AXI_WRITE;
        item.addr = address;
        item.data = data;
        item_collected_port.write(item);//zapakvoani upisani podaci se izbacuju kroz port monitroa

        address_received = 1'b0;
        data_received = 1'b0;
      end
    end
  endtask

  task monitor_reads();
    bit [3:0] address;
    maze_axi_seq_item item;

    forever begin
      do @(posedge vif.clk);
      while (!(vif.arvalid === 1'b1 &&
               vif.arready === 1'b1));

      address = vif.araddr;

      do @(posedge vif.clk);
      while (!(vif.rvalid === 1'b1 &&
               vif.rready === 1'b1));

      item = maze_axi_seq_item::type_id::create("read_item");
      item.op   = AXI_READ;
      item.addr = address;
      item.data = vif.rdata;
      item_collected_port.write(item);//zapakovani procitani podaci se salju dalje
    end
  endtask

endclass

`endif
