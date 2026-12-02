
#AUTOMATSKI PRONALAZAK GDE SE NALAZI PSDS_PROJEKAT FOLDER
set script_dir [file normalize [info script]]              
set base_dir [file dirname [file dirname $script_dir]]      

set ipDir "$base_dir/result/dfs_ip"
set resultDir "$base_dir/result/dfs_design"
set releaseDir "$base_dir/release/dfs"

set ipRepoDir "$base_dir/result/ip_repo"


file mkdir $ipDir
file mkdir $resultDir
file mkdir $releaseDir
file mkdir $ipRepoDir

#KREIRANJE PROJEKTA
create_project dfs_ip $ipDir -part xc7z010clg400-1
set_property board_part digilentinc.com:zybo:part0:1.0 [current_project]
set_property target_language VHDL [current_project]
set_property simulator_language VHDL [current_project]

#DODAVANJE SVIH POTRBNIH HDL FAJLOVA
add_files -norecurse "$base_dir/HDL/dfs.vhd"
add_files -norecurse "$base_dir/HDL/LFSR_REG.vhd"
add_files -norecurse "$base_dir/HDL/mem_maze.vhd"
add_files -norecurse "$base_dir/HDL/mem_stackX_stackY.vhd"
add_files -norecurse "$base_dir/HDL/DFS_v1_0.vhd"
add_files -norecurse "$base_dir/HDL/DFS_v1_0_S00_AXI.vhd"

puts "Uspesno dodavanje HDL fajlova u projekat"

update_compile_order -fileset sources_1

puts "Pocinjem proces pakovanja IP jezgra"

ipx::package_project -root_dir $ipRepoDir -vendor xilinx.com -library user -taxonomy /UserIP -import_files -set_current false
ipx::unload_core "$ipRepoDir/component.xml"
ipx::edit_ip_in_project -upgrade true -name DFS_ip -directory $ipRepoDir "$ipRepoDir/component.xml"
update_compile_order -fileset sources_1

set_property vendor FTN [ipx::current_core]
set_property name DFS [ipx::current_core]
set_property display_name DFS_v1_0 [ipx::current_core]
set_property description {Module for genration maze using DFS alghorithm} [ipx::current_core]
set_property vendor_display_name FTN [ipx::current_core]
set_property supported_families {zynq Production} [ipx::current_core]

set_property core_revision 1 [ipx::current_core]
ipx::update_source_project_archive -component [ipx::current_core]
ipx::create_xgui_files [ipx::current_core]
ipx::update_checksums [ipx::current_core]
ipx::check_integrity [ipx::current_core]
ipx::save_core [ipx::current_core]
set_property  ip_repo_paths $ipRepoDir [current_project]
update_ip_catalog
ipx::check_integrity -quiet [ipx::current_core]

update_compile_order -fileset sources_1
close_project

puts "Zavrsio sam sa pakovanjem IP jezgra"

puts "POCINJEM SA PROCESOM KRERIANJA BLOCK DESIGNE-A"

create_project dfs_design $resultDir -part xc7z010clg400-1
set_property board_part digilentinc.com:zybo:part0:1.0 [current_project]
set_property target_language VHDL [current_project]
set_property simulator_language VHDL [current_project]

set_property  ip_repo_paths $ipRepoDir [current_project]
update_ip_catalog
create_bd_design dfs
update_compile_order -fileset sources_1

#ZYNQ DODAVANJE
startgroup
create_bd_cell -type ip -vlnv xilinx.com:ip:processing_system7:5.5 processing_system7_0
endgroup
apply_bd_automation -rule xilinx.com:bd_rule:processing_system7 -config {make_external "FIXED_IO, DDR" apply_board_preset "1" Master "Disable" Slave "Disable" }  [get_bd_cells processing_system7_0]
set_property -dict [list CONFIG.PCW_QSPI_PERIPHERAL_ENABLE {1} CONFIG.PCW_ENET0_PERIPHERAL_ENABLE {1} CONFIG.PCW_SD0_PERIPHERAL_ENABLE {1} CONFIG.PCW_UART1_PERIPHERAL_ENABLE {1} CONFIG.PCW_SPI0_PERIPHERAL_ENABLE {1} CONFIG.PCW_USB0_PERIPHERAL_ENABLE {1} CONFIG.PCW_I2C0_PERIPHERAL_ENABLE {1} CONFIG.PCW_GPIO_MIO_GPIO_ENABLE {1}] [get_bd_cells processing_system7_0]
set_property -dict [list CONFIG.PCW_FPGA0_PERIPHERAL_FREQMHZ {100}] [get_bd_cells processing_system7_0]

#DFS IP CORE
startgroup
create_bd_cell -type ip -vlnv FTN:user:DFS:1.0 DFS_0
endgroup

#AXI BRAM CONTOLLER
  set axi_bram_ctrl_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_bram_ctrl:4.1 axi_bram_ctrl_0 ]
  set_property -dict [ list \
   CONFIG.ECC_TYPE {0} \
   CONFIG.PROTOCOL {AXI4LITE} \
   CONFIG.SINGLE_PORT_BRAM {1} \
 ] $axi_bram_ctrl_0
 
 set ps7_0_axi_periph [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 ps7_0_axi_periph ]
  set_property -dict [ list \
   CONFIG.NUM_MI {2} \
 ] $ps7_0_axi_periph

  # Create instance: rst_ps7_0_100M, and set properties
  set rst_ps7_0_100M [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_ps7_0_100M ]

  # Create instance: xlconcat_0, and set properties
  set xlconcat_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_0 ]
  set_property -dict [ list \
   CONFIG.IN0_WIDTH {13} \
   CONFIG.IN1_WIDTH {19} \
 ] $xlconcat_0

  # Create instance: xlconcat_1, and set properties
  set xlconcat_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_1 ]
  set_property -dict [ list \
   CONFIG.IN0_WIDTH {8} \
   CONFIG.IN1_WIDTH {24} \
 ] $xlconcat_1

  # Create instance: xlconstant_0, and set properties
  set xlconstant_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0 ]
  set_property -dict [ list \
   CONFIG.CONST_VAL {0} \
   CONFIG.CONST_WIDTH {19} \
 ] $xlconstant_0

  # Create instance: xlconstant_1, and set properties
  set xlconstant_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_1 ]
  set_property -dict [ list \
   CONFIG.CONST_VAL {0} \
   CONFIG.CONST_WIDTH {24} \
 ] $xlconstant_1

  # Create instance: xlslice_0, and set properties
  set xlslice_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 xlslice_0 ]
  set_property -dict [ list \
   CONFIG.DIN_WIDTH {4} \
   CONFIG.DOUT_WIDTH {0} \
 ] $xlslice_0


 connect_bd_intf_net -intf_net processing_system7_0_DDR [get_bd_intf_ports DDR] [get_bd_intf_pins processing_system7_0/DDR]
  connect_bd_intf_net -intf_net processing_system7_0_FIXED_IO [get_bd_intf_ports FIXED_IO] [get_bd_intf_pins processing_system7_0/FIXED_IO]
  connect_bd_intf_net -intf_net processing_system7_0_M_AXI_GP0 [get_bd_intf_pins processing_system7_0/M_AXI_GP0] [get_bd_intf_pins ps7_0_axi_periph/S00_AXI]
  connect_bd_intf_net -intf_net ps7_0_axi_periph_M00_AXI [get_bd_intf_pins DFS_0/S00_AXI] [get_bd_intf_pins ps7_0_axi_periph/M00_AXI]
  connect_bd_intf_net -intf_net ps7_0_axi_periph_M01_AXI [get_bd_intf_pins axi_bram_ctrl_0/S_AXI] [get_bd_intf_pins ps7_0_axi_periph/M01_AXI]

  # Create port connections
  connect_bd_net -net DFS_0_do_cpu_axi [get_bd_pins DFS_0/do_cpu_axi] [get_bd_pins xlconcat_1/In0]
  connect_bd_net -net axi_bram_ctrl_0_bram_addr_a [get_bd_pins axi_bram_ctrl_0/bram_addr_a] [get_bd_pins xlconcat_0/In0]
  connect_bd_net -net axi_bram_ctrl_0_bram_en_a [get_bd_pins DFS_0/en_cpu_axi] [get_bd_pins axi_bram_ctrl_0/bram_en_a]
  connect_bd_net -net axi_bram_ctrl_0_bram_we_a [get_bd_pins axi_bram_ctrl_0/bram_we_a] [get_bd_pins xlslice_0/Din]
  connect_bd_net -net processing_system7_0_FCLK_CLK0 [get_bd_pins DFS_0/s00_axi_aclk] [get_bd_pins axi_bram_ctrl_0/s_axi_aclk] [get_bd_pins processing_system7_0/FCLK_CLK0] [get_bd_pins processing_system7_0/M_AXI_GP0_ACLK] [get_bd_pins ps7_0_axi_periph/ACLK] [get_bd_pins ps7_0_axi_periph/M00_ACLK] [get_bd_pins ps7_0_axi_periph/M01_ACLK] [get_bd_pins ps7_0_axi_periph/S00_ACLK] [get_bd_pins rst_ps7_0_100M/slowest_sync_clk]
  connect_bd_net -net processing_system7_0_FCLK_RESET0_N [get_bd_pins processing_system7_0/FCLK_RESET0_N] [get_bd_pins rst_ps7_0_100M/ext_reset_in]
  connect_bd_net -net rst_ps7_0_100M_peripheral_aresetn [get_bd_pins DFS_0/s00_axi_aresetn] [get_bd_pins axi_bram_ctrl_0/s_axi_aresetn] [get_bd_pins ps7_0_axi_periph/ARESETN] [get_bd_pins ps7_0_axi_periph/M00_ARESETN] [get_bd_pins ps7_0_axi_periph/M01_ARESETN] [get_bd_pins ps7_0_axi_periph/S00_ARESETN] [get_bd_pins rst_ps7_0_100M/peripheral_aresetn]
  connect_bd_net -net xlconcat_0_dout [get_bd_pins DFS_0/addr_cpu_axi] [get_bd_pins xlconcat_0/dout]
  connect_bd_net -net xlconcat_1_dout [get_bd_pins axi_bram_ctrl_0/bram_rddata_a] [get_bd_pins xlconcat_1/dout]
  connect_bd_net -net xlconstant_0_dout [get_bd_pins xlconcat_0/In1] [get_bd_pins xlconstant_0/dout]
  connect_bd_net -net xlconstant_1_dout [get_bd_pins xlconcat_1/In1] [get_bd_pins xlconstant_1/dout]
  connect_bd_net -net xlslice_0_Dout [get_bd_pins DFS_0/we_cpu_axi] [get_bd_pins xlslice_0/Dout]
  
  assign_bd_address
 validate_bd_design
 regenerate_bd_layout
  
  save_bd_design
  
  puts "Kreiranje blok dizajna uspesno izvrseno"
  
  puts "Prelazim na kreiranje wrapper-a"
         make_wrapper -files [get_files *.bd] -top -import

         update_compile_order -fileset sources_1

puts "Proces kreiranja wrapper-a zavrsen"


puts "Pokretanje generisanja bitstream-a (uz podrazumevanu sintezu i implementaciju)"
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
puts "Zavrsio sam sa sintezom,impleemntacijom,bitstream"


puts "Eksportovanje hardvera"
write_hw_platform -fixed -force  -include_bit -file dfs_bd_wrapper.xsa

puts "Kopiranje .xsa fajla u folder vitis"

file copy -force dfs_bd_wrapper.xsa ../vitis/dfs_bd_wrapper.xsa
file copy -force dfs_design/dfs_design.runs/impl_1/dfs_bd_wrapper.bit ../vitis/dfs_bd_wrapper.bit

puts "Zavrsio sam sa radom"
















