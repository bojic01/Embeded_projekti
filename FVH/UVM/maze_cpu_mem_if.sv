
interface maze_cpu_mem_if (input logic clk, input logic rst_n);

  parameter WIDTH = 8;
  parameter WIDTH_MAZE = 8;

  logic [(WIDTH_MAZE*4)-1:0] addr_cpu_axi; // addr
  logic                      we_cpu_axi;   // Biraj izmedju read-a i write-a
  logic                      en_cpu_axi;   // BRAM enable
  logic [WIDTH-1:0]          do_cpu_axi;   // Data output (znaci vraceni podaci sa adrese addr_cpu_axi iz BRAM-a -> predstavljaju procitanu "celiju" iz lavirinta)

endinterface