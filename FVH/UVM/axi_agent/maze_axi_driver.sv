`ifndef MAZE_AXI_DRIVER_SV
`define MAZE_AXI_DRIVER_SV

class maze_axi_driver extends uvm_driver #(maze_axi_seq_item);

  `uvm_component_utils(maze_axi_driver)

  virtual maze_axi_if vif;

  function new(string name = "maze_axi_driver",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual maze_axi_if)::get(
          this, "", "axi_vif", vif)) begin
      `uvm_fatal("NOVIF", "maze_axi_if nije konfigurisan")
    end
  endfunction

  task run_phase(uvm_phase phase);
    vif.awaddr  <= '0;
    vif.awprot  <= '0;
    vif.awvalid <= 1'b0;
    vif.wdata   <= '0;
    vif.wstrb   <= '1;
    vif.wvalid  <= 1'b0;
    vif.bready  <= 1'b0;

    vif.araddr  <= '0;
    vif.arprot  <= '0;
    vif.arvalid <= 1'b0;
    vif.rready  <= 1'b0;

    wait (vif.rst_n === 1'b1);

    forever begin
      seq_item_port.get_next_item(req);

      case (req.op)
        AXI_WRITE: axi_write(req.addr, req.data);
        AXI_READ:  axi_read(req.addr, req.data);
        default:
          `uvm_error("AXI_DRIVER", "Nepoznata AXI operacija")
      endcase

      seq_item_port.item_done();
    end
  endtask

  task axi_write(bit [3:0] addr, bit [31:0] data);
    @(negedge vif.clk);
    vif.awaddr  <= addr;
    vif.awvalid <= 1'b1;
    vif.wdata   <= data;
    vif.wstrb   <= '1;
    vif.wvalid  <= 1'b1;

    fork
      begin
        do @(posedge vif.clk);
        while (!(vif.awvalid === 1'b1 &&
                 vif.awready === 1'b1));

        @(negedge vif.clk);
        vif.awvalid <= 1'b0;
      end

      begin
        do @(posedge vif.clk);
        while (!(vif.wvalid === 1'b1 &&
                 vif.wready === 1'b1));

        @(negedge vif.clk);
        vif.wvalid <= 1'b0;
      end
    join

    while (vif.bvalid !== 1'b1)
      @(negedge vif.clk);

    if (vif.bresp !== 2'b00) begin
      `uvm_error(
        "AXI_WRITE",
        $sformatf("BRESP=%0b na adresi 0x%0h",
                  vif.bresp, addr)
      )
    end

    vif.bready <= 1'b1;
    @(posedge vif.clk);
    @(negedge vif.clk);
    vif.bready <= 1'b0;
  endtask

  task axi_read(bit [3:0] addr, output bit [31:0] data);
    @(negedge vif.clk);
    vif.araddr  <= addr;
    vif.arvalid <= 1'b1;

    do @(posedge vif.clk);
    while (!(vif.arvalid === 1'b1 &&
             vif.arready === 1'b1));

    @(negedge vif.clk);
    vif.arvalid <= 1'b0;

    while (vif.rvalid !== 1'b1)
      @(negedge vif.clk);

    data = vif.rdata;

    if (vif.rresp !== 2'b00) begin
      `uvm_error(
        "AXI_READ",
        $sformatf("RRESP=%0b na adresi 0x%0h",
                  vif.rresp, addr)
      )
    end

    vif.rready <= 1'b1;
    @(posedge vif.clk);
    @(negedge vif.clk);
    vif.rready <= 1'b0;
  endtask

endclass

`endif
