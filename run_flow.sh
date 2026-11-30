#!/bin/bash
# Synthesize each version with Yosys, then run OpenSTA on the netlist.
# Needs yosys and sta (OpenSTA) on PATH, and the library in lib/ (bash get_lib.sh).
set -e
LIB=lib/NangateOpenCellLibrary_typical.lib
STA=${STA:-sta}
PERIOD=$(awk '/^create_clock/ {for (i = 1; i < NF; i++) if ($i == "-period") print $(i+1)}' constraints.sdc)
mkdir -p netlist reports

row() { printf "%-8s %10s %10s %11s %11s %7s %8s\n" "$@" >> reports/summary.txt; }
: > reports/summary.txt
row version "setup WNS" "setup TNS" "worst setup" "worst hold" "Fmax" "area"
row ""      "(ns)"      "(ns)"      "slack (ns)"  "slack (ns)" "(MHz)" "(um^2)"

for top in mac_v1 mac_v2 mac_v3; do
    # -noalumacc keeps the adders as written in the RTL (otherwise Yosys
    # merges the whole sum of products into one block)
    yosys -q -l reports/${top}_synth.log -p "
        read_verilog -sv rtl/$top.sv
        synth -top $top -flatten -noalumacc
        dfflibmap -liberty $LIB
        abc -liberty $LIB
        opt_clean
        tee -q -o reports/${top}_area.rpt stat -liberty $LIB
        write_verilog -noattr netlist/$top.v"

    TOP=$top $STA -no_init -exit sta.tcl > reports/${top}_timing.rpt
    cat reports/${top}_timing.rpt

    area=$(awk  '/Chip area/        {print $NF}' reports/${top}_area.rpt)
    wns=$(awk   '/^wns/             {print $NF}' reports/${top}_timing.rpt)
    tns=$(awk   '/^tns/             {print $NF}' reports/${top}_timing.rpt)
    setup=$(awk '/^worst slack max/ {print $NF}' reports/${top}_timing.rpt)
    hold=$(awk  '/^worst slack min/ {print $NF}' reports/${top}_timing.rpt)
    # Fmax = 1 / (clock period - worst setup slack)
    fmax=$(awk -v p=$PERIOD -v s=$setup 'BEGIN {printf "%.0f", 1000 / (p - s)}')
    row $top "$wns" "$tns" "$setup" "$hold" "$fmax" "$area"
done

echo "clock period = $PERIOD ns" >> reports/summary.txt
cat reports/summary.txt
