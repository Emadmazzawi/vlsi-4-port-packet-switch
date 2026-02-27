# 1. Clock
create_clock -name "clk" -period 10 [get_ports clk]
set_clock_uncertainty 0.5 [get_clocks clk]

# 2. Reset
set_ideal_network [get_ports rst_n]

# 3. I/O Delays
# We apply to ALL inputs to avoid syntax errors with filters.
# The tool will just warn about 'clk', which is safe to ignore.
set_input_delay -max 2.0 -clock clk [all_inputs]
set_output_delay -max 2.0 -clock clk [all_outputs]

# 4. Load
set_load 0.05 [all_outputs]