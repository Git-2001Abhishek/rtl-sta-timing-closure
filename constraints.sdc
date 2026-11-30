# Timing constraints (same for all three versions)
# Target: 1.1 ns clock = 909 MHz, NanGate 45nm typical corner

create_clock -name clk -period 1.1 [get_ports clk]
set_clock_uncertainty 0.05 [get_clocks clk]

# inputs arrive 0.2 ns after the clock edge, outputs must be ready 0.2 ns before it
set inputs [get_ports {a[*] b[*] c[*] d[*] e[*] f[*] g[*] h[*]}]
set_input_delay  0.2 -clock clk $inputs
set_output_delay 0.2 -clock clk [all_outputs]

set_driving_cell -lib_cell BUF_X1 $inputs
set_load 0.01 [all_outputs]
