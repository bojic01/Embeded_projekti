----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 02/24/2025 01:45:11 PM
-- Design Name: 
-- Module Name: dfs_top - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity dfs_top is
 generic(
    WIDTH:positive:=8
 );
 Port ( 
          rows:in std_logic_vector(WIDTH-1 downto 0);
          cols:in std_logic_vector(WIDTH-1 downto 0);
          start:in std_logic;
          clk:in std_logic;
          rst:in std_logic;
          ready:out std_logic;
          maze_out:out std_logic_vector(WIDTH-1 downto 0);
         -- stackX_out:out std_logic_vector(WIDTH-1 downto 0);
         -- stackY_out:out std_logic_vector(WIDTH-1 downto 0);
          addr_maze_dfs_to_bram_maze:out std_logic_vector((WIDTH*4)-1 downto 0);
         -- addr_stackXX_dfs_to_bram_stackX,addr_stackYY_dfs_to_bram_stackY:out std_logic_vector((WIDTH+5)-1 downto 0);
         -- data_maze_dfs_to_bram_maze,data_stackXX_dfs_to_bram_stackX,data_stackYY_dfs_to_bram_stackY:out std_logic_vector(WIDTH-1 downto 0);
         data_maze_dfs_to_bram_maze:out std_logic_vector(WIDTH-1 downto 0);
         -- maze_ctrl_dfs_to_bram_maze,stackX_ctrl_dfs_to_bram_stackX,stackY_ctrl_dfs_to_bram_stackY:out std_logic;
          maze_ctrl_dfs_to_bram_maze:out std_logic;
         -- en_stackX,en_stackY:out std_logic;
          en_maze:out std_logic;
          
         addr_cpu_top:in std_logic_vector((WIDTH*4)-1 downto 0);
          we_cpu_top:in std_logic;
          en_cpu_top:in std_logic;
          do_cpu_top:out std_logic_vector(WIDTH-1 downto 0)
          
          
         -- random_path:out std_logic_vector(WIDTH-7 downto 0);
         -- trigger_dfs_to_lfsr:out std_logic;
          
         --  done_interrupt:out std_logic
          
 );         
end dfs_top;

architecture Behavioral of dfs_top is
      --signal s1,s6,s10:std_logic_vector(2*WIDTH-1 downto 0);
      signal s1:std_logic_vector((WIDTH*4)-1 downto 0);
      signal s6,s10:std_logic_vector((WIDTH+5)-1 downto 0);
      signal s2,s7,s11,s9,s17,s5:std_logic_vector(WIDTH-1 downto 0);
      signal s3,s8,s12,s4,s13,s14,s18,s15:std_logic;
      signal s19:std_logic_vector(1 downto 0);
    
      
      
      
       
begin



dfs:entity work.dfs(Behavioral)
port map(
       rows=>rows,
       cols=>cols,
       start=>start,
       clk=>clk,
       rst=>rst,
       addr_maze=>s1,
       data_maze=>s2,
       ctrl_maze=>s3,
       addr_stackX=>s6,
       data_stackX=>s7,
       ctrl_stackX=>s8,
       addr_stackY=>s10,
       data_stackY=>s11,
       ctrl_stackY=>s12,
       en_maze=>s4,
       en_stackX=>s13,
       en_stackY=>s14,
       ready=>ready,
       data_stackX_in=>s9,
       data_stackY_in=>s17,
       data_maze_in=>s5
       --done_interrupt=>done_interrupt,
       --lfsr_input=>s19,
       --trigger_lfsr=>s18

);



mem_maze:entity work.mem_maze(Behavioral)
port map(
       addr_maze=>s1,
       di_maze=>s2,
       we_maze=>s3,
       en_maze=>s4,
       clk_maze=>clk,
       do_maze=>s5,
       
      addr_cpu=>addr_cpu_top,
       di_cpu=>(others=>'0'),
       we_cpu=>we_cpu_top,
       en_cpu=>en_cpu_top,
       clk_cpu=>clk,
       do_cpu=>do_cpu_top

);

mem_stack:entity work.mem_stackX_stackY(Behavioral)
port map(
         addr_stackX=>s6,
         addr_stackY=>s10,
         we_stackX=>s8,
         we_stackY=>s12,
         en_stackX=>s13,
         en_stackY=>s14,
         di_stackX=>s7,
         di_stackY=>s11,
         clk_stackX=>clk,
         clk_stackY=>clk,
         do_stackX=>s9,
         do_stackY=>s17

);


--lfsr:entity work.LFSR_REG(Behavioral)
--port map(
  --     clk=>clk,
    --   reset=>rst,
     --  en_pin=>s18,
       --random=>s19
--);







addr_maze_dfs_to_bram_maze<=s1;

--addr_stackXX_dfs_to_bram_stackX<=open;
--addr_stackYY_dfs_to_bram_stackY<=s10;

data_maze_dfs_to_bram_maze<=s2;

--data_stackXX_dfs_to_bram_stackX<=s7;
--data_stackYY_dfs_to_bram_stackY<=s11;


maze_ctrl_dfs_to_bram_maze<=s3;

--stackX_ctrl_dfs_to_bram_stackX<=s8;
--stackY_ctrl_dfs_to_bram_stackY<=s12;

--random_path<=s19;

--trigger_dfs_to_lfsr<=s18;

--en_stackX<=s13;
--en_stackY<=s14;
en_maze<=s4;




maze_out<=s5;

--stackX_out<=s9;      
--stackY_out<=s17;
















end Behavioral;