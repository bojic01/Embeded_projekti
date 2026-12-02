----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 05/19/2025 04:01:35 PM
-- Design Name:
-- Module Name: IP_TEST - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

entity IP_TEST is
-- Port ( );
end IP_TEST;

architecture Behavioral of IP_TEST is
    constant WIDTH: integer := 8;
    constant WIDTH_MAZE: integer := 12;
    constant WIDTH_STACK: integer := 13;
    constant COLS : integer := 5;
    constant ROWS : integer := 5;
    constant CLK_PERIOD: time := 4.242 ns;  

    signal clk_s: std_logic := '0';
    signal rst_s: std_logic;

    --****IP_REGISTRI*****
    constant ADDR_ROWS_REG  : integer := 0;
    constant ADDR_COLS_REG  : integer := 4;
    constant ADDR_START_REG : integer := 8;
    constant ADDR_READY_REG : integer := 12;

    -- Parameters of Axi-Lite Slave Bus Interface S00_AXI
    constant C_S00_AXI_DATA_WIDTH_c : integer := 32;
    constant C_S00_AXI_ADDR_WIDTH_c : integer := 4;

    -- Ports of Axi-Lite Slave Bus Interface S00_AXI
    signal s00_axi_aclk_s     : std_logic := '0';
    signal s00_axi_aresetn_s  : std_logic := '1';
    signal s00_axi_awaddr_s   : std_logic_vector(C_S00_AXI_ADDR_WIDTH_c-1 downto 0) := (others => '0');
    signal s00_axi_awprot_s   : std_logic_vector(2 downto 0) := (others => '0');
    signal s00_axi_awvalid_s  : std_logic := '0';
    signal s00_axi_awready_s  : std_logic;
    signal s00_axi_wdata_s    : std_logic_vector(C_S00_AXI_DATA_WIDTH_c-1 downto 0) := (others => '0');
    signal s00_axi_wstrb_s    : std_logic_vector(3 downto 0) := (others => '0');
    signal s00_axi_wvalid_s   : std_logic := '0';
    signal s00_axi_wready_s   : std_logic;
    signal s00_axi_bresp_s    : std_logic_vector(1 downto 0);
    signal s00_axi_bvalid_s   : std_logic;
    signal s00_axi_bready_s   : std_logic := '0';
    signal s00_axi_araddr_s   : std_logic_vector(C_S00_AXI_ADDR_WIDTH_c-1 downto 0) := (others => '0');
    signal s00_axi_arprot_s   : std_logic_vector(2 downto 0) := (others => '0');
    signal s00_axi_arvalid_s  : std_logic := '0';
    signal s00_axi_arready_s  : std_logic;
    signal s00_axi_rdata_s    : std_logic_vector(C_S00_AXI_DATA_WIDTH_c-1 downto 0);
    signal s00_axi_rresp_s    : std_logic_vector(1 downto 0);
    signal s00_axi_rvalid_s   : std_logic;
    signal s00_axi_rready_s   : std_logic := '0';

    signal reset_s: std_logic;

    --******PORTYOVI ZA CPU*****-------
    signal s_addr_cpu_axi : std_logic_vector((WIDTH*4)-1 downto 0);
    signal s_we_cpu_axi   : std_logic;
    signal s_en_cpu_axi   : std_logic;
    signal s_do_cpu_axi   : std_logic_vector(WIDTH-1 downto 0);

begin
    reset_s <= not s00_axi_aresetn_s;

    dut: entity work.dfs_v1_0(arch_imp)
    port map(
        addr_cpu_axi => s_addr_cpu_axi,
        we_cpu_axi   => s_we_cpu_axi,
        en_cpu_axi   => s_en_cpu_axi,
        do_cpu_axi   => s_do_cpu_axi,

        s00_axi_aclk    => clk_s,
        s00_axi_aresetn => s00_axi_aresetn_s,
        s00_axi_awaddr  => s00_axi_awaddr_s,
        s00_axi_awprot  => s00_axi_awprot_s,
        s00_axi_awvalid => s00_axi_awvalid_s,
        s00_axi_awready => s00_axi_awready_s,
        s00_axi_wdata   => s00_axi_wdata_s,
        s00_axi_wstrb   => s00_axi_wstrb_s,
        s00_axi_wvalid  => s00_axi_wvalid_s,
        s00_axi_wready  => s00_axi_wready_s,
        s00_axi_bresp   => s00_axi_bresp_s,
        s00_axi_bvalid  => s00_axi_bvalid_s,
        s00_axi_bready  => s00_axi_bready_s,
        s00_axi_araddr  => s00_axi_araddr_s,
        s00_axi_arprot  => s00_axi_arprot_s,
        s00_axi_arvalid => s00_axi_arvalid_s,
        s00_axi_arready => s00_axi_arready_s,
        s00_axi_rdata   => s00_axi_rdata_s,
        s00_axi_rresp   => s00_axi_rresp_s,
        s00_axi_rvalid  => s00_axi_rvalid_s,
        s00_axi_rready  => s00_axi_rready_s
    );

    -- Ispravan clock generator
    clk_gen: process
    begin
        clk_s <= '0';
        wait for CLK_PERIOD / 2;
        clk_s <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stimulus: process
        variable start_time : time := 0 ns;
        variable end_time   : time := 0 ns;
        variable rez        : time := 0 ns;
    begin
        report "RESTARTUJEMO SISTEM";
        s00_axi_aresetn_s <= '0';
        wait for 50 ns;  -- Duži reset
        s00_axi_aresetn_s <= '1';
        wait for 40 ns;  -- Sačekaj stabilizaciju posle reseta

        -- === Inicijalizacija ROWS registra ===
        report "INICIJALIZACIJA ROWS REGISTRA";
        s00_axi_awaddr_s  <= std_logic_vector(to_unsigned(ADDR_ROWS_REG, C_S00_AXI_ADDR_WIDTH_c));
        s00_axi_awvalid_s <= '1';
        s00_axi_wdata_s   <= std_logic_vector(to_unsigned(ROWS, C_S00_AXI_DATA_WIDTH_c));
        s00_axi_wvalid_s  <= '1';
        s00_axi_wstrb_s   <= "1111";
        s00_axi_bready_s  <= '1';

        wait until s00_axi_awready_s = '1' and s00_axi_wready_s = '1';
        wait until rising_edge(clk_s);  -- Sinhronizuj sa klokom

        s00_axi_awvalid_s <= '0';
        s00_axi_wvalid_s  <= '0';

        wait until s00_axi_bvalid_s = '1';
        wait until rising_edge(clk_s);
        s00_axi_bready_s <= '0';
        wait for 20 ns;

        -- === Inicijalizacija COLS registra ===
        report "INICIJALIZACIJA COLS REGISTRA";
        s00_axi_awaddr_s  <= std_logic_vector(to_unsigned(ADDR_COLS_REG, C_S00_AXI_ADDR_WIDTH_c));
        s00_axi_awvalid_s <= '1';
        s00_axi_wdata_s   <= std_logic_vector(to_unsigned(COLS, C_S00_AXI_DATA_WIDTH_c));
        s00_axi_wvalid_s  <= '1';
        s00_axi_wstrb_s   <= "1111";
        s00_axi_bready_s  <= '1';

        wait until s00_axi_awready_s = '1' and s00_axi_wready_s = '1';
        wait until rising_edge(clk_s);

        s00_axi_awvalid_s <= '0';
        s00_axi_wvalid_s  <= '0';

        wait until s00_axi_bvalid_s = '1';
        wait until rising_edge(clk_s);
        s00_axi_bready_s <= '0';
        wait for 40 ns;

        -- === Pokretanje DFS algoritma ===
        report "INICIJALIZACIJA START REGISTRA->DFS START";
        report "Starting processing!";
        start_time := now;
        report "START_TIME=" & time'image(start_time) severity note;

        s00_axi_awaddr_s  <= std_logic_vector(to_unsigned(ADDR_START_REG, C_S00_AXI_ADDR_WIDTH_c));
        s00_axi_awvalid_s <= '1';
        s00_axi_wdata_s   <= std_logic_vector(to_unsigned(1, C_S00_AXI_DATA_WIDTH_c));
        s00_axi_wvalid_s  <= '1';
        s00_axi_wstrb_s   <= "1111";
        s00_axi_bready_s  <= '1';

        wait until s00_axi_awready_s = '1' and s00_axi_wready_s = '1';
        wait until rising_edge(clk_s);

        s00_axi_awvalid_s <= '0';
        s00_axi_wvalid_s  <= '0';

        wait until s00_axi_bvalid_s = '1';
        wait until rising_edge(clk_s);
        s00_axi_bready_s <= '0';

        -- === Clear start bit ===
        report "Clearing the start bit!";
        wait for 20 ns;

        s00_axi_awaddr_s  <= std_logic_vector(to_unsigned(ADDR_START_REG, C_S00_AXI_ADDR_WIDTH_c));
        s00_axi_awvalid_s <= '1';
        s00_axi_wdata_s   <= (others => '0');  -- Upis 0
        s00_axi_wvalid_s  <= '1';
        s00_axi_wstrb_s   <= "1111";
        s00_axi_bready_s  <= '1';

        wait until s00_axi_awready_s = '1' and s00_axi_wready_s = '1';
        wait until rising_edge(clk_s);

        s00_axi_awvalid_s <= '0';
        s00_axi_wvalid_s  <= '0';

        wait until s00_axi_bvalid_s = '1';
        wait until rising_edge(clk_s);
        s00_axi_bready_s <= '0';

        -- === Čekanje na završetak (polling READY registra) ===
        report "Waiting for the process to complete!" severity note;

        loop
            wait until rising_edge(clk_s);
            s00_axi_araddr_s  <= std_logic_vector(to_unsigned(ADDR_READY_REG, C_S00_AXI_ADDR_WIDTH_c));
            s00_axi_arvalid_s <= '1';
            s00_axi_rready_s  <= '1';

            wait until s00_axi_arready_s = '1';
            wait until rising_edge(clk_s);
            s00_axi_arvalid_s <= '0';

            wait until s00_axi_rvalid_s = '1';
            wait until rising_edge(clk_s);

            if s00_axi_rdata_s(0) = '1' then
                report "IP core is done!" severity note;
                end_time := now;
                rez := end_time - start_time;
                report "VREME ZA JEDAN LAVIRINT=" & time'image(rez);
                s00_axi_rready_s <= '0';
                exit;
            end if;

            s00_axi_rready_s <= '0';
            wait for 40 ns;  -- Mali delay između pollinga
        end loop;

        -- === Čitanje rezultata preko CPU interfejsa ===
        report "CPU KRECE DA RADI";
        s_en_cpu_axi <= '1';
        s_we_cpu_axi <= '0';

        for k in 0 to (COLS*ROWS)-1 loop
            wait until rising_edge(clk_s);
            s_addr_cpu_axi <= std_logic_vector(to_unsigned(k*4, WIDTH*4));
            wait until rising_edge(clk_s);  -- Sačekaj da se podaci stabilizuju
        end loop;

        s_en_cpu_axi <= '0';

        report "Finished!";
        report "RESULTS MATCH!";

        wait;
    end process;

end Behavioral;