# 1. SETUP
set_app_var search_path .
set TECH_FILE "/data/synopsys/lib/saed32nm/ref/tech/saed32nm_1p9m.tf"
set REF_LIBS { \
    /data/synopsys/lib/saed32nm/ref/CLIBs/saed32_hvt.ndm \
    /data/synopsys/lib/saed32nm/ref/CLIBs/saed32_lvt.ndm \
}

if {[file exists switch.dlib]} { file delete -force switch.dlib }
create_lib -technology $TECH_FILE -ref_libs $REF_LIBS switch.dlib

# 2. READ RTL
read_parasitic_tech -tlu /data/synopsys/lib/saed32nm/ref/tech/saed32nm_1p9m_Cmax.lv.tluplus -name Cmax
read_parasitic_tech -tlu /data/synopsys/lib/saed32nm/ref/tech/saed32nm_1p9m_Cmin.lv.tluplus -name Cmin

analyze -format sverilog { \
    port_if.sv packet_parser.sv input_buffer.sv fifo_unit.sv \
    switch_port.sv router.sv arbiter_rr.sv output_mux.sv switch_4port.sv \
}
elaborate switch_4port
set_top_module switch_4port

# 3. CONSTRAINTS
remove_corners -all; remove_modes -all; remove_scenarios -all
create_corner Fast; create_corner Slow
set_parasitics_parameters -early_spec Cmin -late_spec Cmin -corners {Fast}
set_parasitics_parameters -early_spec Cmax -late_spec Cmax -corners {Slow}
create_mode FUNC; current_mode FUNC
create_scenario -mode FUNC -corner Fast -name FUNC_Fast
create_scenario -mode FUNC -corner Slow -name FUNC_Slow

create_clock -name "clk" -period 10 [get_ports clk]
set_clock_uncertainty 0.5 [get_clocks clk]
set_ideal_network [get_ports rst_n]
set_input_delay -max 2.0 -clock clk [all_inputs]
set_output_delay -max 2.0 -clock clk [all_outputs]
set_load 0.05 [all_outputs]

# 4. SYNTHESIS (FORCE CLOCK GATING OFF)

puts "STATUS: Attempting to disable clock gating..."

set_app_options -name opt.power.mode -value none
catch { set_clock_gating_options -minimum_bitwidth 1000000 -max_fanout 1000000 }
catch { set_clock_gating_style -minimum_bitwidth 1000000 -max_fanout 1000000 }
catch { set_clock_gating_registers -exclude [all_registers] }

compile_fusion

# 5. VERIFICATION & OUTPUTS
change_names -rules verilog -hierarchy
write_verilog -hierarchy all switch_4port_netlist_no_cg.v
write_sdf switch_4port_no_cg.sdf
redirect -file report_area_no_cg.txt { report_area }
redirect -file report_timing_no_cg.txt { report_timing }
redirect -file report_power_no_cg.txt { report_power }

puts "------------------------------------------------------------"
puts "CHECKING FOR CLOCK GATING CELLS..."
set cg_cells [get_cells -hier -filter "ref_name =~ *CGL* || ref_name =~ *ICG*"]
set cg_count [sizeof_collection $cg_cells]

if {$cg_count == 0} {
    puts "SUCCESS: No clock gating cells found. (Count: $cg_count)"
} else {
    puts "WARNING: Clock gating cells STILL found! (Count: $cg_count)"
}
puts "------------------------------------------------------------"
exit