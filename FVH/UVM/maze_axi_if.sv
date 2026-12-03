interface maze_axi_if (input logic clk, input logic rst_n);

  parameter C_S_AXI_DATA_WIDTH = 32;
  parameter C_S_AXI_ADDR_WIDTH = 4;

  // Write address channel
  logic [C_S_AXI_ADDR_WIDTH-1:0] awaddr;
  logic [2:0]                    awprot;
  logic                          awvalid;
  logic                          awready;

  // Write data channel
  logic [C_S_AXI_DATA_WIDTH-1:0]     wdata;
  logic [(C_S_AXI_DATA_WIDTH/8)-1:0] wstrb;
  logic                              wvalid;
  logic                              wready;

  // Write response channel
  logic [1:0]                   bresp;
  logic                         bvalid;
  logic                         bready;

  // Read address channel
  logic [C_S_AXI_ADDR_WIDTH-1:0] araddr;
  logic [2:0]                    arprot;
  logic                          arvalid;
  logic                          arready;

  // Read data channel
  logic [C_S_AXI_DATA_WIDTH-1:0] rdata;
  logic [1:0]                    rresp;
  logic                          rvalid;
  logic                          rready;

endinterface