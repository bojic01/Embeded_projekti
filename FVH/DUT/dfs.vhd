
----------------------------------------------------------------------------------
-- Company:
-- Engineer:
-- 
-- Create Date: 02/24/2025 12:18:42 PM
-- Design Name:
-- Module Name: dfs - Behavioral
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

entity dfs is
generic(
          WIDTH:positive:=8;
          WIDTH_MAZE:positive:=32;
          WIDTH_STACK:positive:=13
 );
  Port (
           rows:in std_logic_vector(WIDTH-1 downto 0);
           cols:in std_logic_vector(WIDTH-1 downto 0);
           
           clk:in std_logic;
           rst:in std_logic;
           --komandi i statusni interfejs
           start:in std_logic;
           ready:out std_logic;
           
            --memorijski interfejs za memoriju gde se smesta maze
           addr_maze:out std_logic_vector(WIDTH_MAZE-1 downto 0);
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
end dfs;
 
architecture Behavioral of dfs is

type stanja_fsm is(idle,rows_init,cols_init,write_both_memory,dfs_start,lfsr_start,
choose_path_after_mix,calc_new_cord,
break_wall_current_and_new_cord,
new_coord_is_maze,push_stack,take_current_and_rnd_path,swap_current_and_rnd_path,
check_cord_in_range,calc_cord_cell_between_current_next_cell,delay_state,delay_state1);--enumeracija  
signal state_reg,state_next:stanja_fsm;


signal stackTop_reg,stackTop_next:signed(WIDTH_STACK-1 downto 0);
-------------------------------------------------------------
signal pravac_x_dole_reg,pravac_x_dole_next:signed(WIDTH-7 downto 0);
signal pravac_y_dole_reg,pravac_y_dole_next:signed(WIDTH-7 downto 0);
-----------------------------------------------------------------------
signal pravac_x_gore_reg,pravac_x_gore_next:signed(WIDTH-7 downto 0);
signal pravac_y_gore_reg,pravac_y_gore_next:signed(WIDTH-7 downto 0);
--------------------------------------------------------------------------
signal pravac_x_desno_reg,pravac_x_desno_next:signed(WIDTH-7 downto 0);
signal pravac_y_desno_reg,pravac_y_desno_next:signed(WIDTH-7 downto 0);
------------------------------------------------------------------------
signal pravac_x_levo_reg,pravac_x_levo_next:signed(WIDTH-7 downto 0);
signal pravac_y_levo_reg,pravac_y_levo_next:signed(WIDTH-7 downto 0);
------------------------------------------------------------------------
signal i_reg,i_next:unsigned(WIDTH-1 downto 0);
signal j_reg,j_next:unsigned(WIDTH-1 downto 0);
--------------------------------------------------------------------------
signal trenutnoX_reg,trenutnoX_next:unsigned(WIDTH-1 downto 0);
signal trenutnoY_reg,trenutnoY_next:unsigned(WIDTH-1 downto 0);
------------------------------------------------------------------
signal trenutniPravac_reg,trenutniPravac_next:unsigned(2 downto 0);
-------------------------------------------------------------------------
signal novoX_reg,novoX_next:signed(WIDTH-1 downto 0);
signal novoY_reg,novoY_next:signed(WIDTH-1 downto 0);
---------------------------------------------------------------------
signal slucajniPravac_reg,slucajniPravac_next:unsigned(WIDTH-7 downto 0);
-------------------------------------------------------------------------
signal tmpPravacX_reg,tmpPravacX_next:signed(WIDTH-7 downto 0);
signal tmpPravacY_reg,tmpPravacY_next:signed(WIDTH-7 downto 0);
-------------------------------------------------------------------------
signal randomX_reg,randomX_next:signed(WIDTH-7 downto 0);
signal randomY_reg,randomY_next:signed(WIDTH-7 downto 0);
-------------------------------------------------------------
signal px_reg,px_next:signed(WIDTH-7 downto 0);
signal py_reg,py_next:signed(WIDTH-7 downto 0);
--------------------------------------------------------------

---------------------------------------------------------------------------
signal tmp_reg_data_mem_maze,tmp_reg_data_mem_maze_next:unsigned(WIDTH-1 downto 0);--priveremni registar za smestanje podatka koji se procita iz memorije maze
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------
signal coord_X_reg,coord_X_next:signed(WIDTH-1 downto 0);
signal coord_Y_reg,coord_Y_next:signed(WIDTH-1 downto 0);

------------------------------------------------------------------------

   --enable signal koji ce da probdi lfsr,tj da mu da komadnu da pocne da radi
        signal trigger_lfsr:std_logic;          
           
           --ulazni signal od lfsr,tj signal kojim ce lfsr dati podatak dfs na koriscenje(obradu)
        signal lfsr_input:std_logic_vector(WIDTH-7 downto 0);



begin

        

LOGIKA_NAREDNO_STANJA_MEMORISJKI_EL:process(clk,rst)
begin
   if(rst='1')then
     state_reg<=idle;
       
      stackTop_reg<=(others=>'0');
      ------------------------------------
       pravac_x_dole_reg<=(others=>'0');
       pravac_y_dole_reg<=(others=>'0');
       -------------------------
       pravac_x_gore_reg<=(others=>'0');
       pravac_y_gore_reg<=(others=>'0');
       -------------------------
       pravac_x_desno_reg<=(others=>'0');
       pravac_y_desno_reg<=(others=>'0');
       -------------------------
       pravac_x_levo_reg<=(others=>'0');
       pravac_y_levo_reg<=(others=>'0');
       ----------------------------------
       i_reg<=(others=>'0');
       j_reg<=(others=>'0');
       ------------------------------
         trenutnoX_reg<=(others=>'0');
         trenutnoY_reg<=(others=>'0');
      ----------------------------------
          trenutniPravac_reg<=(others=>'0');
       --------------------------------------
           novoX_reg<=(others=>'0');
           novoY_reg<=(others=>'0');
      ---------------------------------------
            slucajniPravac_reg<=(others=>'0');
            --------------------------------
        tmpPravacX_reg<=(others=>'0');
        tmpPravacY_reg<=(others=>'0');
-----------------------------------------
         randomX_reg<=(others=>'0');
         randomY_reg<=(others=>'0');  
       -----------------------------------
           px_reg<=(others=>'0');
           py_reg<=(others=>'0');
       ----------------------------------
       tmp_reg_data_mem_maze<=(others=>'0');
       --------------------------------------
       coord_X_reg<=(others=>'0');
       coord_Y_reg<=(others=>'0');
       ---------------------------------------
           
           
           
   elsif(rising_edge(clk))then
     state_reg<=state_next;
     
     stackTop_reg<=stackTop_next;
      ------------------------------------
       pravac_x_dole_reg<=pravac_x_dole_next;
       pravac_y_dole_reg<=pravac_y_dole_next;
       -------------------------
       pravac_x_gore_reg<=pravac_x_gore_next;
       pravac_y_gore_reg<=pravac_y_gore_next;
       -------------------------
       pravac_x_desno_reg<=pravac_x_desno_next;
       pravac_y_desno_reg<=pravac_y_desno_next;
       -------------------------
       pravac_x_levo_reg<=pravac_x_levo_next;
       pravac_y_levo_reg<=pravac_y_levo_next;
       ----------------------------------
       i_reg<=i_next;
       j_reg<=j_next;
       ------------------------------
         trenutnoX_reg<=trenutnoX_next;
         trenutnoY_reg<=trenutnoY_next;
      ----------------------------------
          trenutniPravac_reg<=trenutniPravac_next;
       --------------------------------------
           novoX_reg<=novoX_next;
           novoY_reg<=novoY_next;
      ---------------------------------------
            slucajniPravac_reg<=slucajniPravac_next;
            --------------------------------
        tmpPravacX_reg<=tmpPravacX_next;
        tmpPravacY_reg<=tmpPravacY_next;
-----------------------------------------
         randomX_reg<=randomX_next;
         randomY_reg<=randomY_next;  
       -----------------------------------
           px_reg<=px_next;
           py_reg<=py_next;
       ----------------------------------
       tmp_reg_data_mem_maze<=tmp_reg_data_mem_maze_next;
       ------------------------------------
       coord_X_reg<=coord_X_next;
       coord_Y_reg<=coord_Y_next;
       ------------------------------------------
           
     

   end if;

end process;



komvinaciona_logika:process(
           stackTop_reg,stackTop_next,
      ------------------------------------
       pravac_x_dole_reg,pravac_x_dole_next,
       pravac_y_dole_reg,pravac_y_dole_next,
       -------------------------
       pravac_x_gore_reg,pravac_x_gore_next,
       pravac_y_gore_reg,pravac_y_gore_next,
       -------------------------
       pravac_x_desno_reg,pravac_x_desno_next,
       pravac_y_desno_reg,pravac_y_desno_next,
       -------------------------
       pravac_x_levo_reg,pravac_x_levo_next,
       pravac_y_levo_reg,pravac_y_levo_next,
       ----------------------------------
       i_reg,i_next,
       j_reg,j_next,
       ------------------------------
         trenutnoX_reg,trenutnoX_next,
         trenutnoY_reg,trenutnoY_next,
      ----------------------------------
          trenutniPravac_reg,trenutniPravac_next,
       --------------------------------------
           novoX_reg,novoX_next,
           novoY_reg,novoY_next,
      ---------------------------------------
            slucajniPravac_reg,slucajniPravac_next,
            --------------------------------
        tmpPravacX_reg,tmpPravacX_next,
        tmpPravacY_reg,tmpPravacY_next,
-----------------------------------------
         randomX_reg,randomX_next,
         randomY_reg,randomY_next,  
       -----------------------------------
           px_reg,px_next,
           py_reg,py_next,
       ----------------------------------
           
            rows,cols,
            data_stackX_in,
            data_stackY_in,
            data_maze_in,lfsr_input,state_reg,start,tmp_reg_data_mem_maze,tmp_reg_data_mem_maze_next,coord_X_reg,coord_X_next,
       coord_Y_reg,coord_Y_next
             

)
begin

           --defaul assigments,sprecava latch efekte,tj efekte neodredjenosti
           stackTop_next<=stackTop_reg;
      ------------------------------------
       pravac_x_dole_next<=pravac_x_dole_reg;
       pravac_y_dole_next<=pravac_y_dole_reg;
       -------------------------
       pravac_x_gore_next<=pravac_x_gore_reg;
       pravac_y_gore_next<=pravac_y_gore_reg;
       -------------------------
       pravac_x_desno_next<=pravac_x_desno_reg;
       pravac_y_desno_next<=pravac_y_desno_reg;
       -------------------------
       pravac_x_levo_next<=pravac_x_levo_reg;
       pravac_y_levo_next<=pravac_y_levo_reg;
       ----------------------------------
       i_next<=i_reg;
       j_next<=j_reg;
       ------------------------------
         trenutnoX_next<=trenutnoX_reg;
         trenutnoY_next<=trenutnoY_reg;
      ----------------------------------
          trenutniPravac_next<=trenutniPravac_reg;
       --------------------------------------
           novoX_next<=novoX_reg;
           novoY_next<=novoY_reg;
      ---------------------------------------
            slucajniPravac_next<=slucajniPravac_reg;
            --------------------------------
        tmpPravacX_next<=tmpPravacX_reg;
        tmpPravacY_next<=tmpPravacY_reg;
-----------------------------------------
         randomX_next<=randomX_reg;
         randomY_next<=randomY_reg;  
       -----------------------------------
           px_next<=px_reg;
           py_next<=py_reg;
           --------------------------------
          tmp_reg_data_mem_maze_next<=tmp_reg_data_mem_maze;
       ----------------------------------
       coord_X_next<=coord_X_reg;
       coord_Y_next<=coord_Y_reg;
       -------------------------------------------
            

    ------------------------------------------------
      addr_maze<=(others=>'0');
      data_maze<=(others=>'0');
       ctrl_maze<='0';
        en_maze<='0';
       ---------------------------
       addr_stackX<=(others=>'0');
       data_stackX<=(others=>'0');
       ctrl_stackX<='0';
       en_stackX<='0';
       ------------------------------
        addr_stackY<=(others=>'0');
        data_stackY<=(others=>'0');
       ctrl_stackY<='0';
       en_stackY<='0';
       
    -------------------
    trigger_lfsr<='0';
    --------------------------
    ready<='0';




   case(state_reg)is
   
      when idle=>
               ready<='1';
                 
                  if(start='1')then
                     
                         stackTop_next<=TO_SIGNED(-1,WIDTH_STACK);
                         --------------------------------------
                         pravac_x_dole_next<=TO_SIGNED(0,WIDTH-6);
                         pravac_y_dole_next<=TO_SIGNED(1,WIDTH-6);
                         --------------------------------------------
                         pravac_x_gore_next<=TO_SIGNED(0,WIDTH-6);
                         pravac_y_gore_next<=TO_SIGNED(-1,WIDTH-6);
                       ------------------------------------------------
                         pravac_x_desno_next<=TO_SIGNED(1,WIDTH-6);
                         pravac_y_desno_next<=TO_SIGNED(0,WIDTH-6);
                     -----------------------------------------------
                         pravac_x_levo_next<=TO_SIGNED(-1,WIDTH-6);
                         pravac_y_levo_next<=TO_SIGNED(0,WIDTH-6);
                      -----------------------------------------------
                            i_next<=TO_UNSIGNED(0,WIDTH);
                           
                     state_next<=rows_init;
                  else
                       state_next<=idle;
                 
                  end if;
               
         
   when rows_init=>
         
             if(i_reg<unsigned(rows))then
                     
                     j_next<=TO_UNSIGNED(0,WIDTH);
                    state_next<=cols_init;
             else
                  stackTop_next<=stackTop_reg + TO_SIGNED(1, WIDTH_STACK);
                  state_next<=write_both_memory;
             
             end if;
   
   
     when cols_init=>
             
                if(j_reg<unsigned(cols))then
               
                      addr_maze<=std_logic_vector(RESIZE((i_reg*unsigned(cols)+j_reg)*4,WIDTH_MAZE));
                      ctrl_maze<='1';
                      en_maze<='1';
                      data_maze<=std_logic_vector(TO_UNSIGNED(1,WIDTH));
                      j_next<=j_reg+1;
                      state_next<=cols_init; 
               else
                      i_next<=i_reg+1;
                      state_next<=rows_init;
                 
               
                end if;



        when write_both_memory=>
                addr_stackX<=std_logic_vector(RESIZE(unsigned(stackTop_reg),WIDTH+5));
                ctrl_stackX<='1';
                en_stackX<='1';
                data_stackX<=std_logic_vector(TO_UNSIGNED(0,WIDTH));

                addr_stackY<=std_logic_vector(RESIZE(unsigned(rows)*unsigned(cols)+unsigned(stackTop_reg),WIDTH+5));
                ctrl_stackY<='1';
                en_stackY<='1';
                data_stackY<=std_logic_vector(TO_UNSIGNED(0,WIDTH));
 
               addr_maze<=std_logic_vector(TO_UNSIGNED(0,WIDTH_MAZE));
               ctrl_maze<='1';
               en_maze<='1';
               data_maze<=std_logic_vector(TO_UNSIGNED(0,WIDTH));
               
               state_next<=dfs_start;
             
         when dfs_start=>
             
             report"DFS_START:STACKTOP_REG="&integer'image(TO_INTEGER(stackTop_reg))severity note;
         
                    if(stackTop_reg>=to_signed(0,WIDTH_STACK))then
                       
                   addr_stackX<=std_logic_vector(RESIZE(unsigned(stackTop_reg),WIDTH_STACK));
                   en_stackX<='1';
                   ctrl_stackX<='0';
                  -- trenutnoX_next<=unsigned(data_stackX_in);
                --report"READ_MEM_STACK:trenutnoX_next="&integer'image(TO_INTEGER(trenutnoX_next))severity note;
                   
                   
                   addr_stackY<=std_logic_vector(RESIZE(unsigned(rows)*unsigned(cols)+unsigned(stackTop_reg),WIDTH_STACK));
                   en_stackY<='1';
                   ctrl_stackY<='0';
                   --trenutnoY_next<=unsigned(data_stackY_in);
                   --report"READ_MEM_STACK:trenutnoY_next="&integer'image(TO_INTEGER(trenutnoY_next))severity note;
                   
    --report"READ_MEM_STACK:TRENUTNOX_NEXT="&integer'image(TO_INTEGER(trenutnoX_next))&",TRENUTNOY_NEXT="&integer'image(TO_INTEGER(trenutnoY_next))severity note;              
                   
                  --stackTop_next<=stackTop_reg-1;
                   ---trenutniPravac_next<=TO_UNSIGNED(0,WIDTH-5);
             
               --   state_next<=lfsr_start; 
               state_next<=delay_state1;   
                      
                      
                   else
                        state_next<=idle;  
                   
                    end if;    
             
             when delay_state1=>
             
             trenutnoX_next<=unsigned(data_stackX_in);
             trenutnoY_next<=unsigned(data_stackY_in);
             stackTop_next<=stackTop_reg - TO_SIGNED(1, WIDTH_STACK);
             trenutniPravac_next<=TO_UNSIGNED(0,WIDTH-5);
         
                      state_next<=lfsr_start;
         
        when lfsr_start=>
                     
             report"LFSR_START:TRENUTNIPRAVAC_REG="&integer'image(TO_INTEGER(trenutniPravac_reg))severity note;
                      if(trenutniPravac_reg<to_unsigned(4,WIDTH-5))then
                           trigger_lfsr<='1';
                           slucajniPravac_next<=unsigned(lfsr_input);
                           state_next<=take_current_and_rnd_path;
                     
                     
                      else
                             trenutniPravac_next<=TO_UNSIGNED(0,WIDTH-5);
                             state_next<=choose_path_after_mix;
                     
                     
                      end if;
                     
         
         when take_current_and_rnd_path=>
                     
                      if(trenutniPravac_reg=TO_UNSIGNED(0,WIDTH-5))then
                     
                      tmpPravacX_next<=pravac_x_dole_reg;
                      tmpPravacY_next<=pravac_y_dole_reg;
                   
                     elsif(trenutniPravac_reg=TO_UNSIGNED(1,WIDTH-5))then
                         
                      tmpPravacX_next<=pravac_x_gore_reg;
                      tmpPravacY_next<=pravac_y_gore_reg;  
                     
                     elsif(trenutniPravac_reg=TO_UNSIGNED(2,WIDTH-5))then
                     
                     tmpPravacX_next<=pravac_x_desno_reg;
                     tmpPravacY_next<=pravac_y_desno_reg;
                     
                     else
                     
                      tmpPravacX_next<=pravac_x_levo_reg;
                      tmpPravacY_next<=pravac_y_levo_reg;
                     
                      end if;
                       
                   
         
         
                      if(slucajniPravac_reg=TO_UNSIGNED(0,WIDTH-6))then
                         
                          randomX_next<=pravac_x_dole_reg;
                          randomY_next<=pravac_y_dole_reg;
                         
                     
                      elsif(slucajniPravac_reg=TO_UNSIGNED(1,WIDTH-6))then
                         
                          randomX_next<=pravac_x_gore_reg;
                          randomY_next<=pravac_y_gore_reg;
                         
                     
                     elsif(slucajniPravac_reg=TO_UNSIGNED(2,WIDTH-6))then
                           
                          randomX_next<=pravac_x_desno_reg;
                          randomY_next<=pravac_y_desno_reg;
                               
                         
                     else
                          randomX_next<=pravac_x_levo_reg;
                          randomY_next<=pravac_y_levo_reg;

                      end if;
                     
                          state_next<=swap_current_and_rnd_path;
             
     
      when swap_current_and_rnd_path=>
                     
                      if(trenutniPravac_reg=TO_UNSIGNED(0,WIDTH- 5))then
                             
                             pravac_x_dole_next<=randomX_reg;
                             pravac_y_dole_next<=randomY_reg;
                           
                     elsif(trenutniPravac_reg=TO_UNSIGNED(1,WIDTH-5))then
                     
                             pravac_x_gore_next<=randomX_reg;
                             pravac_y_gore_next<=randomY_reg;
                         
                    elsif(trenutniPravac_reg=TO_UNSIGNED(2,WIDTH-5))then
                     
                             pravac_x_desno_next<=randomX_reg;
                             pravac_y_desno_next<=randomY_reg;        
                             
                    else
                             pravac_x_levo_next<=randomX_reg;
                             pravac_y_levo_next<=randomY_reg;  
                     
                     
                      end if;
                             
                 
                 if(slucajniPravac_reg=TO_UNSIGNED(0,WIDTH-6))then
                             
                             pravac_x_dole_next<=tmpPravacX_reg;
                             pravac_y_dole_next<=tmpPravacY_reg;
                              --      state_next<=trenutniPravca_plus;
                           
                     elsif(slucajniPravac_reg=TO_UNSIGNED(1,WIDTH-6))then
                     
                             pravac_x_gore_next<=tmpPravacX_reg;
                             pravac_y_gore_next<=tmpPravacY_reg;
                       --      state_next<=trenutniPravca_plus;
                         
                    elsif(slucajniPravac_reg=TO_UNSIGNED(2,WIDTH-6))then
                     
                             pravac_x_desno_next<=tmpPravacX_reg;
                             pravac_y_desno_next<=tmpPravacY_reg;
                     --        state_next<=trenutniPravca_plus;        
                             
                    else
                             pravac_x_levo_next<=tmpPravacX_reg;
                             pravac_y_levo_next<=tmpPravacY_reg;
                       --      state_next<=trenutniPravca_plus;  
                     
                     
                      end if;
     
                   trenutniPravac_next<=trenutniPravac_reg+TO_UNSIGNED(1,WIDTH-5);
                   state_next<=lfsr_start;  
                 
        
           
         
       
          when choose_path_after_mix=>
                 
                  report"POSLE_MIX:PRAVC_X_DOLE_REG="&integer'image(TO_INTEGER(pravac_x_dole_reg))severity note;
                  report"POSLE_MIX:PRAVC_Y_DOLE_REG="&integer'image(TO_INTEGER(pravac_y_dole_reg))severity note;      
                 
                 report"POSLE_MIX:PRAVC_X_GORE_REG="&integer'image(TO_INTEGER(pravac_x_gore_reg))severity note;
                 report"POSLE_MIX:PRAVC_Y_GORE_REG="&integer'image(TO_INTEGER(pravac_y_gore_reg))severity note;
                 
                 report"POSLE_MIX:PRAVC_X_DESNO_REG="&integer'image(TO_INTEGER(pravac_x_desno_reg))severity note;
                 report"POSLE_MIX:PRAVC_Y_DESNO_REG="&integer'image(TO_INTEGER(pravac_y_desno_reg))severity note;
                 
                 report"POSLE_MIX:PRAVC_X_LEVO_REG="&integer'image(TO_INTEGER(pravac_x_levo_reg))severity note;
                 report"POSLE_MIX:PRAVC_Y_LEVO_REG="&integer'image(TO_INTEGER(pravac_y_levo_reg))severity note;
                 
                 report"choose_path_after_mix:TRENUTNIPRAVAC_REG="&integer'image(TO_INTEGER(trenutniPravac_reg))severity note;
                 
                 if(trenutniPravac_reg<TO_UNSIGNED(4,WIDTH-5))then
                           
                       if(trenutniPravac_reg=TO_UNSIGNED(0,WIDTH-5))then
                     
                      px_next<=pravac_x_dole_reg;
                      py_next<=pravac_y_dole_reg;
                      state_next<=calc_new_cord;
                   
                     elsif(trenutniPravac_reg=TO_UNSIGNED(1,WIDTH-5))then
                         
                      px_next<=pravac_x_gore_reg;
                      py_next<=pravac_y_gore_reg;
                      state_next<=calc_new_cord; 
                     
                     elsif(trenutniPravac_reg=TO_UNSIGNED(2,WIDTH-5))then
                     
                     px_next<=pravac_x_desno_reg;
                     py_next<=pravac_y_desno_reg;
                     state_next<=calc_new_cord;
                     
                     else
                     
                      px_next<=pravac_x_levo_reg;
                      py_next<=pravac_y_levo_reg;
                     state_next<=calc_new_cord;
                     
                      end if;
                       
             
             else
                       state_next<=dfs_start;
   
                 
                 end if;
                 
                 
                 
      when calc_new_cord=>
             
       report"CALC_CORD:PX_REG="&integer'image(TO_INTEGER(px_reg))&",PY_REG="&integer'image(TO_INTEGER(py_reg))severity note;
       report"CALC_CORD:TRENUTNOX_REG="&integer'image(TO_INTEGER(trenutnoX_reg))&",TRENUTNOY_REG="&integer'image(TO_INTEGER(trenutnoY_reg))severity note;                          
            novoX_next<=RESIZE(TO_SIGNED(TO_INTEGER(trenutnoX_reg),WIDTH)+TO_SIGNED(2,WIDTH)*px_reg,WIDTH);
            novoY_next<=RESIZE(TO_SIGNED(TO_INTEGER(trenutnoY_reg),WIDTH)+TO_SIGNED(2,WIDTH)*py_reg,WIDTH);    
            report"CALC_NEW_CORD:NOVOX_NEXT="&integer'image(TO_INTEGER(novoX_next))&",NOVO_Y_NEXT="&integer'image(TO_INTEGER(novoY_next))severity note;  
            
         
       state_next<=calc_cord_cell_between_current_next_cell;
           
        when calc_cord_cell_between_current_next_cell=>
       report"calc_cord_cell_between_current_next_cell:PX_REG="&integer'image(TO_INTEGER(px_reg))&",PY_REG="&integer'image(TO_INTEGER(py_reg))severity note;  
       report"calc_cord_cell_between_current_next_cell:NOVOX_REG="&integer'image(TO_INTEGER(novoX_reg))&",NOVO_Y_REG="&integer'image(TO_INTEGER(novoY_reg))severity note;  
               
               coord_X_next<=novoX_reg-px_reg;          
               coord_Y_next<=novoY_reg-py_reg;
      report"calc_cord_cell_between_current_next_cell:COORD_X_NEXT="&integer'image(TO_INTEGER(coord_X_next))&",COORD_Y_NEXT="&integer'image(TO_INTEGER(coord_Y_next))severity note;  
       state_next<=check_cord_in_range;
               
     
         when check_cord_in_range=>
      if(novoX_reg>=TO_SIGNED(0,WIDTH) and novoX_reg<signed(rows) and novoY_reg>=TO_SIGNED(0,WIDTH) and novoY_reg<signed(cols) and coord_X_reg>=TO_SIGNED(0,WIDTH)
                 and coord_X_reg<signed(rows) and coord_Y_reg>=TO_SIGNED(0,WIDTH) and coord_Y_reg<signed(cols))then
                 
                addr_maze<=std_logic_vector(RESIZE((TO_UNSIGNED(TO_INTEGER(novoX_reg),WIDTH)*unsigned(cols)+TO_UNSIGNED(TO_INTEGER(novoY_reg),WIDTH))*4,WIDTH_MAZE));

                   en_maze<='1';
                   ctrl_maze<='0';
                   
                  state_next<=delay_state;
                 else
                          trenutniPravac_next<=trenutniPravac_reg+TO_UNSIGNED(1,WIDTH-5);
                        state_next<=choose_path_after_mix;   
                 
                 
                 
                 end if;                    
                             
      when delay_state=>
                tmp_reg_data_mem_maze_next<=unsigned(data_maze_in);
                state_next<=break_wall_current_and_new_cord;
      
               
       when break_wall_current_and_new_cord=>--stanje koje povezuje put izmedju trenutne i nove koordinate
                   
                    if(tmp_reg_data_mem_maze=TO_UNSIGNED(1,WIDTH))then
                    
                        addr_maze<=std_logic_vector(RESIZE((TO_UNSIGNED(TO_INTEGER(coord_X_reg),WIDTH)*unsigned(cols)+TO_UNSIGNED(TO_INTEGER(coord_Y_reg),WIDTH))*4,WIDTH_MAZE));
                        ctrl_maze<='1';
                        en_maze<='1';
                        data_maze<="00000000";
                          state_next<=new_coord_is_maze;
                             
                        else
                              trenutniPravac_next<=trenutniPravac_reg+TO_UNSIGNED(1,WIDTH-5);
                              state_next<=choose_path_after_mix;                   
                   
                    end if;
                         
         
                       
          when new_coord_is_maze=>
                
        
                        addr_maze<=std_logic_vector(RESIZE((TO_UNSIGNED(TO_INTEGER(novoX_reg),WIDTH)*unsigned(cols)+TO_UNSIGNED(TO_INTEGER(novoY_reg),WIDTH))*4,WIDTH_MAZE));
                        ctrl_maze<='1';
                        en_maze<='1';
                        data_maze<="00000000";      
             
                       stackTop_next<=stackTop_reg+TO_SIGNED(1,WIDTH_STACK);
                            state_next<=push_stack;
                       
               
            when push_stack=>
                        addr_stackX<=std_logic_vector(RESIZE(TO_UNSIGNED(TO_INTEGER(stackTop_reg),WIDTH),WIDTH+5));
                        ctrl_stackX<='1';
                        en_stackX<='1';
                        data_stackX<=std_logic_vector(novoX_reg);
                           
                        addr_stackY<=std_logic_vector(RESIZE(unsigned(rows)*unsigned(cols)+TO_UNSIGNED(TO_INTEGER(stackTop_reg),WIDTH),WIDTH+5));
                        ctrl_stackY<='1';
                        en_stackY<='1';
                        data_stackY<=std_logic_vector(novoY_reg); 
                         
                       trenutniPravac_next<=trenutniPravac_reg+TO_UNSIGNED(1,WIDTH-5);
                       state_next<=choose_path_after_mix;   
                 
                 
      
  
end case;




end process;





LFSR_REG:entity work.LFSR_REG(Behavioral)
port map(
       clk=>clk,
       reset=>rst,
       en_pin=>trigger_lfsr,
       random=>lfsr_input
 

);

    


             











end Behavioral;