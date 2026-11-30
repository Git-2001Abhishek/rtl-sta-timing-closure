# OpenSTA script. The design name comes from the TOP environment variable.
set top $::env(TOP)

read_liberty lib/NangateOpenCellLibrary_typical.lib
# OpenROAD (which contains OpenSTA) also needs the LEF files; plain sta does not
if {[info exists ::env(LEF_DIR)]} {
    read_lef $::env(LEF_DIR)/NangateOpenCellLibrary.tech.lef
    read_lef $::env(LEF_DIR)/NangateOpenCellLibrary.macro.mod.lef
}
read_verilog netlist/$top.v
link_design  $top
read_sdc     constraints.sdc

puts "==================== $top ===================="
puts "---- worst setup path ----"
report_checks -path_delay max -fields {fanout cap slew} -digits 3
puts "---- worst hold path ----"
report_checks -path_delay min -digits 3
puts "---- violations ----"
report_check_types -max_delay -min_delay -violators
report_wns -digits 3
report_tns -digits 3
report_worst_slack -max -digits 3
report_worst_slack -min -digits 3
