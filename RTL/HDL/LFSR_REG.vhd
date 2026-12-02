----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/10/2025 05:45:21 PM
-- Design Name: 
-- Module Name: LFSR_REG - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity LFSR_REG is
 Port (
 
           clk      : in  STD_LOGIC;
        reset    : in  STD_LOGIC;
        en_pin:in std_logic;
        random   : out STD_LOGIC_VECTOR(1 downto 0) 
 
  );
end LFSR_REG;

architecture Behavioral of LFSR_REG is
     signal lfsr_reg : STD_LOGIC_VECTOR(2 downto 0) := "001";--pocetna vrednsot(seed)
     
     
begin



lfsr_process:process(clk,reset)
begin

        if(reset='1')then
        
              lfsr_reg<="001";
              
         elsif(rising_edge(clk))then
                
                if(en_pin='1')then
                 
                 lfsr_reg<=lfsr_reg(1 downto 0)&(lfsr_reg(2) xor lfsr_reg(1));--dva donja bita sojena sa izlazom xor kola  
                   
                    
                end if;
                   
         
        
        end if;



end process;


random<=lfsr_reg(1 downto 0) when en_pin='1' else "ZZ";--kao izlaz uzimamo samo dva donja bita jer su ona dovoljna za genrisanje brojevea 0,1,2,3





end Behavioral;