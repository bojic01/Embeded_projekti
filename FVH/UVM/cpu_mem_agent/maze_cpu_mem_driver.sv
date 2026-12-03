`ifndef MAZE_CPU_MEM_DRIVER_SV
`define MAZE_CPU_MEM_DRIVER_SV

class maze_cpu_mem_driver extends uvm_driver #(
  maze_cpu_mem_seq_item
);

  `uvm_component_utils(maze_cpu_mem_driver)

  virtual maze_cpu_mem_if vif;

  function new(
    string name = "maze_cpu_mem_driver",
    uvm_component parent = null
  );
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (vif == null) begin
      void'(uvm_config_db#(
        virtual maze_cpu_mem_if
      )::get(
        this,
        "",
        "cpu_mem_vif",
        vif
      ));
    end
  endfunction

  task run_phase(uvm_phase phase);
    if (vif == null) begin
      `uvm_fatal(
        "NOVIF",
        {"Virtual interface is NULL in ", get_full_name()}
      )
    end

    vif.en_cpu_axi   <= 1'b0;
    vif.we_cpu_axi   <= 1'b0;
    vif.addr_cpu_axi <= '0;

    wait (vif.rst_n === 1'b1);

    forever begin
      seq_item_port.get_next_item(req);
         
      // Signali se postavljaju van aktivne DUT ivice.
      @(negedge vif.clk);
      vif.en_cpu_axi   <= 1'b1;
      vif.we_cpu_axi   <= req.we;
      vif.addr_cpu_axi <= req.addr;

      // BRAM prihvata zahtev na pozitivnoj ivici.
      @(posedge vif.clk);

      // Do negativne ivice BRAM izlaz je stabilan.
      @(negedge vif.clk);

      if (!req.we) begin
        req.rdata = vif.do_cpu_axi;
      end

      vif.en_cpu_axi <= 1'b0;
      vif.we_cpu_axi <= 1'b0;

      seq_item_port.item_done();
    end
  endtask

endclass

`endif

