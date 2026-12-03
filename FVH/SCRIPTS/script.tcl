cd ..
set root_dir [pwd]
cd scripts
set resultDir ../uvm_project1

file mkdir $resultDir

# Odabir čipa: provera da li postoji Zybo, ako ne - uzima se prvi dostupan
set target_part "xc7z010clg400-1"
if {[llength [get_parts $target_part]] == 0} {
    set target_part [lindex [get_parts] 0]
    puts "UPOZORENJE: Target part nije pronađen. Koristi se instalirani part: $target_part"
} else {
    catch {set_property board_part digilentinc.com:zybo:part0:2.0 [current_project]}
}

# Kreiranje projekta sa izabranim čipom
create_project uvm_project $resultDir -part $target_part -force

# ===================================================================================
# Uključivanje svih RTL fajlova
# ===================================================================================
add_files -norecurse ../Dut/dfs.vhd
add_files -norecurse ../Dut/mem_maze.vhd
add_files -norecurse ../Dut/mem_stackX_stackY.vhd
add_files -norecurse ../Dut/DFS_v1_0_S00_AXI.vhd
add_files -norecurse ../Dut/DFS_v1_0.vhd
add_files -norecurse ../Dut/LFSR_REG.vhd

update_compile_order -fileset sources_1

# ===================================================================================
# Uključivanje verifikacionih SystemVerilog fajlova 
# ===================================================================================
set_property SOURCE_SET sources_1 [get_filesets sim_1]

add_files -fileset sim_1 -norecurse ../verif/maze_axi_if.sv
add_files -fileset sim_1 -norecurse ../verif/maze_cpu_mem_if.sv
add_files -fileset sim_1 -norecurse ../verif/maze_axi_agent_pkg.sv
add_files -fileset sim_1 -norecurse ../verif/maze_cpu_mem_agent_pkg.sv
add_files -fileset sim_1 -norecurse ../verif/maze_verif_pkg.sv
add_files -fileset sim_1 -norecurse ../verif/maze_tb_top.sv

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# Postavljanje top-level testbench modula za simulaciju
set_property top maze_tb_top [get_filesets sim_1]
set_property top_lib xil_defaultlib [get_filesets sim_1]

# ===================================================================================
# Uključivanje UVM biblioteke i opcije simulacije 
# ===================================================================================
set_property -name {xsim.compile.xvlog.more_options} -value {-L uvm} -objects [get_filesets sim_1]
set_property -name {xsim.elaborate.xelab.more_options} -value {-L uvm} -objects [get_filesets sim_1]

# Podešavanje podrazumevanog UVM testa i verbosity nivoa
set_property -name {xsim.simulate.xsim.more_options} -value {-testplusarg UVM_TESTNAME=maze_random_test -testplusarg UVM_VERBOSITY=UVM_LOW} -objects [get_filesets sim_1]

set_property target_language VHDL [current_project]
set_property -name {xsim.simulate.runtime} -value {10 ms} -objects [get_filesets sim_1]