library ieee;
use ieee.std_logic_1164.all;
use IEEE.std_logic_arith.all;
use ieee.numeric_std.all;

entity DFS_v1_0 is
	generic (
		-- Users to add parameters here
           WIDTH:positive:=8;
           WIDTH_MAZE:positive:=8;
           WIDTH_STACK:positive:=13;
		-- User parameters ends
		-- Do not modify the parameters beyond this line


		-- Parameters of Axi Slave Bus Interface S00_AXI
		C_S00_AXI_DATA_WIDTH	: integer	:= 32;
		C_S00_AXI_ADDR_WIDTH	: integer	:= 4
	);
	port (
		-- Users to add ports heres
		 
		 --interfejsi ka BRAM MAZE MEMORIJI
		 -- addr_maze_mem:out std_logic_vector((WIDTH_MAZE*4)-1 downto 0);
		  --di_maze_mem:out std_logic_vector(WIDTH-1 downto 0);
		  --we_maze_mem:out std_logic;
		  --en_maze_mem:out std_logic;
         
         -- do_maze_mem:in std_logic_vector(WIDTH-1 downto 0);
          
          --interfejsi ka BRAM STACK MEMORIJI
          --addr_stackX_mem:out std_logic_vector(WIDTH_STACK-1 downto 0);
          --di_stackX_mem:out std_logic_vector(WIDTH-1 downto 0);
          --we_stackX_mem:out std_logic;
          --en_stackX_mem:out std_logic;
         
          --do_stackX_mem:in std_logic_vector(WIDTH-1 downto 0);
          
          
          --addr_stackY_mem:out std_logic_vector(WIDTH_STACK-1 downto 0);
          --di_stackY_mem:out std_logic_vector(WIDTH-1 downto 0);
          --we_stackY_mem:out std_logic;
          --en_stackY_mem:out std_logic;
          
          --do_stackY_mem:in std_logic_vector(WIDTH-1 downto 0);
          
         addr_cpu_axi:in std_logic_vector((WIDTH_MAZE*4)-1 downto 0);
         
          we_cpu_axi:in std_logic;
          en_cpu_axi:in std_logic;
          do_cpu_axi:out std_logic_vector(WIDTH-1 downto 0);
          
          
          
          
		-- User ports ends
		-- Do not modify the ports beyond this line


		-- Ports of Axi Slave Bus Interface S00_AXI
		s00_axi_aclk	: in std_logic;
		s00_axi_aresetn	: in std_logic;
		s00_axi_awaddr	: in std_logic_vector(C_S00_AXI_ADDR_WIDTH-1 downto 0);
		s00_axi_awprot	: in std_logic_vector(2 downto 0);
		s00_axi_awvalid	: in std_logic;
		s00_axi_awready	: out std_logic;
		s00_axi_wdata	: in std_logic_vector(C_S00_AXI_DATA_WIDTH-1 downto 0);
		s00_axi_wstrb	: in std_logic_vector((C_S00_AXI_DATA_WIDTH/8)-1 downto 0);
		s00_axi_wvalid	: in std_logic;
		s00_axi_wready	: out std_logic;
		s00_axi_bresp	: out std_logic_vector(1 downto 0);
		s00_axi_bvalid	: out std_logic;
		s00_axi_bready	: in std_logic;
		s00_axi_araddr	: in std_logic_vector(C_S00_AXI_ADDR_WIDTH-1 downto 0);
		s00_axi_arprot	: in std_logic_vector(2 downto 0);
		s00_axi_arvalid	: in std_logic;
		s00_axi_arready	: out std_logic;
		s00_axi_rdata	: out std_logic_vector(C_S00_AXI_DATA_WIDTH-1 downto 0);
		s00_axi_rresp	: out std_logic_vector(1 downto 0);
		s00_axi_rvalid	: out std_logic;
		s00_axi_rready	: in std_logic
	);
end DFS_v1_0;

architecture arch_imp of DFS_v1_0 is
   
       component dfs is
       
       port(
           rows:in std_logic_vector(WIDTH-1 downto 0);
           cols:in std_logic_vector(WIDTH-1 downto 0);
           
           clk:in std_logic;
           rst:in std_logic;
           --komandi i statusni interfejs
           start:in std_logic;
           ready:out std_logic;
           
            --memorijski interfejs za memoriju gde se smesta maze
           addr_maze:out std_logic_vector((WIDTH_MAZE*4)-1 downto 0);
           data_maze:out std_logic_vector(WIDTH-1 downto 0);
           ctrl_maze:out std_logic; --kontorlni signal za write
           
            --memorijski interfejs za memoriju gde se smesta stackX
           addr_stackX:out std_logic_vector(WIDTH_STACK-1 downto 0);
           data_stackX:out std_logic_vector(WIDTH-1 downto 0);--kontorlni signal za write
           ctrl_stackX:out std_logic;
           
            --memorijski interfejs za memoriju gde se smesta stackY
           addr_stackY:out std_logic_vector(WIDTH_STACK-1 downto 0);
           data_stackY:out std_logic_vector(WIDTH-1 downto 0);
           ctrl_stackY:out std_logic;--kontorlni signal za write
           
           --Podaci koji se citaju iz memorija
           data_stackX_in:in std_logic_vector(WIDTH-1 downto 0);--;--podatak koji se procita iz stackX memorije
           data_stackY_in:in std_logic_vector(WIDTH-1 downto 0);--podatak koji se procita iz stackY memorije
           data_maze_in:in std_logic_vector(WIDTH-1 downto 0);--podatak koji se procota iz maze memorije
         
          --enable signali pomocu kojih dfs daje indikator memoriji da li je potrebno citanje sa neke od memorijskih lokacija
           en_maze,en_stackX,en_stackY:out std_logic
           
           );
       
       
       end component;
       

	-- component declaration
	component DFS_v1_0_S00_AXI is
		generic (
		C_S_AXI_DATA_WIDTH	: integer	:= 32;
		
		C_S_AXI_ADDR_WIDTH	: integer	:= 4
		);
		port (
		rows_axi:out std_logic_vector(WIDTH-1 downto 0);
        cols_axi:out std_logic_vector(WIDTH-1 downto 0);
        start_axi:out std_logic;
        ready_axi:in std_logic; 
		S_AXI_ACLK	: in std_logic;
		S_AXI_ARESETN	: in std_logic;
		S_AXI_AWADDR	: in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
		S_AXI_AWPROT	: in std_logic_vector(2 downto 0);
		S_AXI_AWVALID	: in std_logic;
		S_AXI_AWREADY	: out std_logic;
		S_AXI_WDATA	: in std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
		S_AXI_WSTRB	: in std_logic_vector((C_S_AXI_DATA_WIDTH/8)-1 downto 0);
		S_AXI_WVALID	: in std_logic;
		S_AXI_WREADY	: out std_logic;
		S_AXI_BRESP	: out std_logic_vector(1 downto 0);
		S_AXI_BVALID	: out std_logic;
		S_AXI_BREADY	: in std_logic;
		S_AXI_ARADDR	: in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
		S_AXI_ARPROT	: in std_logic_vector(2 downto 0);
		S_AXI_ARVALID	: in std_logic;
		S_AXI_ARREADY	: out std_logic;
		S_AXI_RDATA	: out std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
		S_AXI_RRESP	: out std_logic_vector(1 downto 0);
		S_AXI_RVALID	: out std_logic;
		S_AXI_RREADY	: in std_logic
		);
	end component DFS_v1_0_S00_AXI;
	   signal s_rows_axi_to_rows_dfs:std_logic_vector(WIDTH-1 downto 0);
       signal s_cols_axi_to_cols_dfs:std_logic_vector(WIDTH-1 downto 0);
       signal s_start_axi_to_start_dfs:std_logic;
       signal s_ready_axi_to_ready_dfs:std_logic; 
       
       signal s_addr_maze:std_logic_vector((WIDTH_MAZE*4)-1 downto 0);
       signal s_data_maze:std_logic_vector(WIDTH-1 downto 0);
       signal s_ctrl_maze:std_logic;
       
       signal s_addr_stackX:std_logic_vector(WIDTH_STACK-1 downto 0);
       signal s_data_stackX:std_logic_vector(WIDTH-1 downto 0);
       signal s_ctrl_stackX:std_logic;
       
        signal s_addr_stackY:std_logic_vector(WIDTH_STACK-1 downto 0);
       signal s_data_stackY:std_logic_vector(WIDTH-1 downto 0);
       signal s_ctrl_stackY:std_logic;
       
       signal s_en_maze:std_logic;
       signal s_en_stackX:std_logic;
       signal s_en_stackY:std_logic;
       
       signal s_data_maze_in:std_logic_vector(WIDTH-1 downto 0);
       signal s_data_stackX_in:std_logic_vector(WIDTH-1 downto 0);
       signal s_data_stackY_in:std_logic_vector(WIDTH-1 downto 0);
       
       signal reset_s:std_logic;
  
       
      

begin

   reset_s <= not s00_axi_aresetn;--ovo je dodato zato sto axi_resten radi u inverznoj logici.Tj ono je aktivan kad je 0,a neaktivan kad je 1.DFS se restartuje na 1.
-- Instantiation of Axi Bus Interface S00_AXI
DFS_v1_0_S00_AXI_inst : DFS_v1_0_S00_AXI
	generic map (
		C_S_AXI_DATA_WIDTH	=> C_S00_AXI_DATA_WIDTH,
		C_S_AXI_ADDR_WIDTH	=> C_S00_AXI_ADDR_WIDTH
	)
	port map (
	    
	    rows_axi=>s_rows_axi_to_rows_dfs,
        cols_axi=>s_cols_axi_to_cols_dfs,
        start_axi=>s_start_axi_to_start_dfs,
        ready_axi=>s_ready_axi_to_ready_dfs,
		S_AXI_ACLK	=> s00_axi_aclk,
		S_AXI_ARESETN	=> s00_axi_aresetn,
		S_AXI_AWADDR	=> s00_axi_awaddr,
		S_AXI_AWPROT	=> s00_axi_awprot,
		S_AXI_AWVALID	=> s00_axi_awvalid,
		S_AXI_AWREADY	=> s00_axi_awready,
		S_AXI_WDATA	=> s00_axi_wdata,
		S_AXI_WSTRB	=> s00_axi_wstrb,
		S_AXI_WVALID	=> s00_axi_wvalid,
		S_AXI_WREADY	=> s00_axi_wready,
		S_AXI_BRESP	=> s00_axi_bresp,
		S_AXI_BVALID	=> s00_axi_bvalid,
		S_AXI_BREADY	=> s00_axi_bready,
		S_AXI_ARADDR	=> s00_axi_araddr,
		S_AXI_ARPROT	=> s00_axi_arprot,
		S_AXI_ARVALID	=> s00_axi_arvalid,
		S_AXI_ARREADY	=> s00_axi_arready,
		S_AXI_RDATA	=> s00_axi_rdata,
		S_AXI_RRESP	=> s00_axi_rresp,
		S_AXI_RVALID	=> s00_axi_rvalid,
		S_AXI_RREADY	=> s00_axi_rready
	);

	-- Add user logic here

  DFS_INST:dfs
  port map( 
          
           rows=>s_rows_axi_to_rows_dfs,
           cols=>s_cols_axi_to_cols_dfs,
           
           clk=>s00_axi_aclk,
           rst=>reset_s,
         
           start=>s_start_axi_to_start_dfs,
           ready=>s_ready_axi_to_ready_dfs,
           
           --in/out za komunikaciju sa bram_ctrl
          
           addr_maze=>s_addr_maze,
           data_maze=>s_data_maze,
           ctrl_maze=>s_ctrl_maze,
           
          
           addr_stackX=>s_addr_stackX,
           data_stackX=>s_data_stackX,
           ctrl_stackX=>s_ctrl_stackX,
           
        
           addr_stackY=>s_addr_stackY,
           data_stackY=>s_data_stackY,
           ctrl_stackY=>s_ctrl_stackY,
           
           
           data_stackX_in=>s_data_stackX_in,
           data_stackY_in=>s_data_stackY_in,
           data_maze_in=>s_data_maze_in,
         
          
           en_maze=>s_en_maze,
           en_stackX=>s_en_stackX,
           en_stackY=>s_en_stackY
           
  
  
  );



BRAM_MEM:entity work.mem_maze(Behavioral)
port map(
        
        addr_maze=>s_addr_maze,
        di_maze=>s_data_maze,
        we_maze=>s_ctrl_maze,
        en_maze=>s_en_maze,
        clk_maze=>s00_axi_aclk,
        do_maze=>s_data_maze_in,
        addr_cpu=>addr_cpu_axi,
        di_cpu=>(others=>'0'),
        we_cpu=>we_cpu_axi,
        en_cpu=>en_cpu_axi,
        clk_cpu=>s00_axi_aclk,
        do_cpu=>do_cpu_axi
      
);

BRAM_STACK:entity work.mem_stackX_stackY(Behavioral)
port map(
        
        addr_stackX=>s_addr_stackX,
        di_stackX=>s_data_stackX,
        we_stackX=>s_ctrl_stackX,
        en_stackX=>s_en_stackX,
        clk_stackX=>s00_axi_aclk,
        do_stackX=>s_data_stackX_in,
       addr_stackY=>s_addr_stackY,
        di_stackY=>s_data_stackY,
        we_stackY=>s_ctrl_stackY,
        en_stackY=>s_en_stackY,
        clk_stackY=>s00_axi_aclk,
        do_stackY=>s_data_stackY_in
        
      
);







--povezivanje top modela sa DFS IP blokom
    --addr_maze_mem<=s_addr_maze;
    --di_maze_mem<=s_data_maze;
   -- we_maze_mem<=s_ctrl_maze;
   -- en_maze_mem<=s_en_maze;
    
    
    
    --addr_stackX_mem<=s_addr_stackX;
    --di_stackX_mem<=s_data_stackX;
    --we_stackX_mem<=s_ctrl_stackX;
    --en_stackX_mem<=s_en_stackX;
    
    
    
    --addr_stackY_mem<=s_addr_stackY;
    --di_stackY_mem<=s_data_stackY;
    --we_stackY_mem<=s_ctrl_stackY;
    --en_stackY_mem<=s_en_stackY;
    
   
    
  


	-- User logic ends

end arch_imp;