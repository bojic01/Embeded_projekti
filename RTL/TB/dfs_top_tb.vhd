library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use std.textio.all;
use ieee.std_logic_textio.all;



entity dfs_top_tb is
end dfs_top_tb;

architecture Behavioral of dfs_top_tb is
  constant WIDTH:positive:=8;
   constant CLK_PERIOD:time:=5.304ns;
  constant MAZE_SIZE:positive:=5;
 
  
  signal s_rows:std_logic_vector(WIDTH-1 downto 0);
  signal s_cols:std_logic_vector(WIDTH-1 downto 0);
  signal s_start:std_logic;
  signal s_clk:std_logic;
  signal s_rst:std_logic;
  signal s_ready:std_logic;
  signal s_maze_out:std_logic_vector(WIDTH-1 downto 0);
  signal s_addr_maze_dfs_to_bram_maze:std_logic_vector((WIDTH*4)-1 downto 0);
 -- signal s_addr_stackXX_dfs_to_bram_stackX,s_addr_stackYY_dfs_to_bram_stackY:std_logic_vector((WIDTH+5)-1 downto 0);
  signal s_data_maze_dfs_to_bram_maze:std_logic_vector(WIDTH-1 downto 0);
  signal s_maze_ctrl_dfs_to_bram_maze:std_logic;
 -- signal s_data_maze_dfs_to_bram_maze,s_data_stackXX_dfs_to_bram_stackX,s_data_stackYY_dfs_to_bram_stackY:std_logic_vector(WIDTH-1 downto 0);
 -- signal s_maze_ctrl_dfs_to_bram_maze,s_stackX_ctrl_dfs_to_bram_stackX,s_stackY_ctrl_dfs_to_bram_stackY:std_logic;
  --signal s_en_maze,s_en_stackX,s_en_stackY: std_logic:='0';
  signal s_en_maze: std_logic:='0';
  --signal s_stackX_out:std_logic_vector(WIDTH-1 downto 0);
  --signal s_stackY_out:std_logic_vector(WIDTH-1 downto 0);
  --signal s_done_interrupt:std_logic;
  --signal random_path:std_logic_vector(WIDTH-7 downto 0);
  --signal trigger_dfs_to_lfsr:std_logic;
 
  signal s_addr_cpu:std_logic_vector((WIDTH*4)-1 downto 0);
  signal s_we_cpu:std_logic;
  signal s_en_cpu:std_logic;
  signal s_do_cpu:std_logic_vector(WIDTH-1 downto 0);
 
  


  
begin

dut:entity work.dfs_top(Behavioral)
port map(
      rows=>s_rows,
      cols=>s_cols,
      start=>s_start,
      clk=>s_clk,
      rst=>s_rst,
      ready=>s_ready,
      maze_out=>s_maze_out,
      addr_maze_dfs_to_bram_maze=>s_addr_maze_dfs_to_bram_maze,
      --addr_stackXX_dfs_to_bram_stackX=>s_addr_stackXX_dfs_to_bram_stackX,
     -- addr_stackYY_dfs_to_bram_stackY=>s_addr_stackYY_dfs_to_bram_stackY,
      data_maze_dfs_to_bram_maze=>s_data_maze_dfs_to_bram_maze,
     -- data_stackXX_dfs_to_bram_stackX=>s_data_stackXX_dfs_to_bram_stackX,
      --data_stackYY_dfs_to_bram_stackY=>s_data_stackYY_dfs_to_bram_stackY,
      maze_ctrl_dfs_to_bram_maze=>s_maze_ctrl_dfs_to_bram_maze,
      --stackX_ctrl_dfs_to_bram_stackX=>s_stackX_ctrl_dfs_to_bram_stackX,
      --stackY_ctrl_dfs_to_bram_stackY=>s_stackY_ctrl_dfs_to_bram_stackY,
      en_maze=>s_en_maze,
      
     addr_cpu_top=>s_addr_cpu,
     we_cpu_top=>s_we_cpu,
     en_cpu_top=>s_en_cpu,
     do_cpu_top=>s_do_cpu
      
      --en_stackX=>s_en_stackX,
      --en_stackY=>s_en_stackY,
      --stackX_out=>s_stackX_out,
      --stackY_out=>s_stackY_out,
      --done_interrupt=>s_done_interrupt,
      --random_path=>random_path,
      --trigger_dfs_to_lfsr=>trigger_dfs_to_lfsr
);

clk_gen:process
begin
   
 s_clk<='0';
   wait for CLK_PERIOD/2;
   s_clk<='1';
   wait for CLK_PERIOD/2;

end process;


stimulis:process
              
   
begin
    -- Initialize inputs
       
           
        s_rst<='1';
       s_start<='0';
       report"RESET U TOKU...";
       wait for 2*CLK_PERIOD;
       s_rst<='0';
       report"RESET ZAVRSEN";
       wait for CLK_PERIOD;
       
          s_rows<=std_logic_vector(TO_UNSIGNED(MAZE_SIZE,WIDTH));
          s_cols<=std_logic_vector(TO_UNSIGNED(MAZE_SIZE,WIDTH));
        wait for CLK_PERIOD;   
          
        
          
          s_start<='1';
          
          report"DFS START";
          wait for 2*CLK_PERIOD;
          s_start<='0'; 
           
         
           wait until s_ready='1';
           
          report"DFS GENERISANJE JE ZAVRSENO";
          wait for 50ns;
      
          
          report"CPU ZAPOCINJE RAD"severity note;
          
          
                  s_en_cpu<='1';
                  s_we_cpu<='0';
      
          
          for k in 0 to TO_INTEGER(unsigned(s_rows))*(TO_INTEGER(unsigned(s_cols))) loop
                  wait until falling_edge(s_clk); 
                
                 s_addr_cpu<=std_logic_vector(TO_UNSIGNED(k*4,(WIDTH*4)));
                 wait until falling_edge(s_clk);
                 report"Sa adrese "&integer'image(4*k)&",procitan je podatak "&integer'image(TO_INTEGER(unsigned(s_do_cpu)));
                
          end loop;
             s_en_cpu<='0';
             report"KRAJ CPU"severity note;
          
          
          
          
           
   
  wait;
end process;


MENSURE_LATENCY:process
variable start_time:time:=0ns;
variable end_time:time:=0ns;
variable latency:time;

begin
    
     wait until s_start='1';
     start_time:=now;--radi kao stamp funkcija u systemC-u
     wait until s_ready='1';
     end_time:=now;
     
     latency:=end_time-start_time;
     report"LATENCIJA IZNOSI="&time'image(latency);
     
       
wait;
end process;

















end Behavioral;