
`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"
import maze_verif_pkg::*;

module maze_tb_top;

  //Generisanje takta i reseta
  logic clk;
  logic rst_n;

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  initial begin
    rst_n = 0;
    #50 rst_n = 1;
  end

  //Instanciranje interfejsa
  maze_axi_if     axi_vif     (.clk(clk), .rst_n(rst_n));
  maze_cpu_mem_if cpu_mem_vif (.clk(clk), .rst_n(rst_n));

  // Instanciranje VHDL DUT-a
  DFS_v1_0 DUT (
    // CPU Mem interfejs
    .addr_cpu_axi    (cpu_mem_vif.addr_cpu_axi),
    .we_cpu_axi      (cpu_mem_vif.we_cpu_axi),
    .en_cpu_axi      (cpu_mem_vif.en_cpu_axi),
    .do_cpu_axi      (cpu_mem_vif.do_cpu_axi),

    // AXI4-Lite interfejs
    .s00_axi_aclk    (clk),
    .s00_axi_aresetn (rst_n),
    .s00_axi_awaddr  (axi_vif.awaddr),
    .s00_axi_awprot  (axi_vif.awprot),
    .s00_axi_awvalid (axi_vif.awvalid),
    .s00_axi_awready (axi_vif.awready),
    .s00_axi_wdata   (axi_vif.wdata),
    .s00_axi_wstrb   (axi_vif.wstrb),
    .s00_axi_wvalid  (axi_vif.wvalid),
    .s00_axi_wready  (axi_vif.wready),
    .s00_axi_bresp   (axi_vif.bresp),
    .s00_axi_bvalid  (axi_vif.bvalid),
    .s00_axi_bready  (axi_vif.bready),
    .s00_axi_araddr  (axi_vif.araddr),
    .s00_axi_arprot  (axi_vif.arprot),
    .s00_axi_arvalid (axi_vif.arvalid),
    .s00_axi_arready (axi_vif.arready),
    .s00_axi_rdata   (axi_vif.rdata),
    .s00_axi_rresp   (axi_vif.rresp),
    .s00_axi_rvalid  (axi_vif.rvalid),
    .s00_axi_rready  (axi_vif.rready)
  );

  //Registracija interfejsa u UVM bazu i pokretanje testa
  initial begin
    uvm_config_db#(virtual maze_axi_if)::set(null, "*", "axi_vif", axi_vif);
    uvm_config_db#(virtual maze_cpu_mem_if)::set(null, "*", "cpu_mem_vif", cpu_mem_vif);

    run_test();
  end

endmodule