
# 1. SETUP LIBRARIES & TECH FILES

set_app_var search_path .

# 1a. Technology File
set TECH_FILE "/data/synopsys/lib/saed32nm/ref/tech/saed32nm_1p9m.tf"

# 1b. Reference Libraries (NDM) - RVT REMOVED due to missing simulation file
set REF_LIBS { \
    /data/synopsys/lib/saed32nm/ref/CLIBs/saed32_hvt.ndm \
    /data/synopsys/lib/saed32nm/ref/CLIBs/saed32_lvt.ndm \
}

# 1c. Create Design Library
if {[file exists switch.dlib]} {
    file delete -force switch.dlib
}
create_lib -technology $TECH_FILE -ref_libs $REF_LIBS switch.dlib

# 2. SETUP PARASITICS

read_parasitic_tech -tlu /data/synopsys/lib/saed32nm/ref/tech/saed32nm_1p9m_Cmax.lv.tluplus -name Cmax
read_parasitic_tech -tlu /data/synopsys/lib/saed32nm/ref/tech/saed32nm_1p9m_Cmin.lv.tluplus -name Cmin

==
# 3. READ RTL FILES

analyze -format sverilog { \
    port_if.sv \
    packet_parser.sv \
    input_buffer.sv \
    fifo_unit.sv \
    switch_port.sv \
    router.sv \
    arbiter_rr.sv \
    output_mux.sv \
    switch_4port.sv \
}

elaborate switch_4port
set_top_module switch_4port


# 4. DEFINE CORNERS & MODES
remove_corners -all
remove_modes -all
remove_scenarios -all

create_corner Fast
create_corner Slow

set_parasitics_parameters -early_spec Cmin -late_spec Cmin -corners {Fast}
set_parasitics_parameters -early_spec Cmax -late_spec Cmax -corners {Slow}

create_mode FUNC
current_mode FUNC

create_scenario -mode FUNC -corner Fast -name FUNC_Fast
create_scenario -mode FUNC -corner Slow -name FUNC_Slow


# 5. APPLY CONSTRAINTS

current_scenario FUNC_Fast
read_sdc switch_4port.sdc

current_scenario FUNC_Slow
read_sdc switch_4port.sdc

current_scenario FUNC_Slow

# 6. SYNTHESIS

compile_fusion

# 7. GENERATE OUTPUTS
change_names -rules verilog -hierarchy

# Save Netlist and SDF
write_verilog -hierarchy all switch_4port_netlist.v
write_sdf switch_4port.sdf

# Save Reports
redirect -file report_area.txt { report_area }
redirect -file report_timing.txt { report_timing }
redirect -file report_power.txt { report_power }
redirect -file report_check.txt { check_design }

exit

