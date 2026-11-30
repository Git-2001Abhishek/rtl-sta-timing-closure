# RTL Design, Synthesis and Static Timing Analysis

A small arithmetic datapath, `y = a*b + c*d + e*f + g*h` (8-bit inputs, 18-bit output), written in SystemVerilog in three versions. Each version is synthesized with **Yosys** to the NanGate 45nm cell library and timed with **OpenSTA**.

```
rtl/mac_v1.sv       baseline: adder chain
rtl/mac_v2.sv       logic restructuring: balanced adder tree
rtl/mac_v3.sv       pipelined: register after the multipliers
tb/tb_mac.sv        self-checking testbench (all three versions)
constraints.sdc     clock and I/O constraints
run_flow.sh         Yosys synthesis + OpenSTA for each version
sta.tcl             OpenSTA script
netlist/            synthesized gate-level netlists
reports/            timing and area reports, summary.txt
```

## The three versions

```
v1  regs -> [4 multipliers] -> ((p0 + p1) + p2) + p3 -> reg          multiplier + 3 adders
v2  regs -> [4 multipliers] -> (p0 + p1) + (p2 + p3) -> reg          multiplier + 2 adders
v3  regs -> [4 multipliers] -> reg -> (p0 + p1) + (p2 + p3) -> reg   stage 1: multiplier
                                                                     stage 2: 2 adders
```

- **v1 (baseline):** all inputs are registered. The products are summed in a chain, so the last adder waits for the two before it.
- **v2 (restructuring):** the function is the same, but `p0+p1` and `p2+p3` are computed in parallel, which removes one adder from the critical path. Latency and area do not change.
- **v3 (pipelining):** a register stage after the multipliers splits the long path in two. This costs 64 extra flip-flops and one more cycle of latency.

## Constraints (`constraints.sdc`)

- Clock period **1.1 ns** (909 MHz target), 0.05 ns clock uncertainty
- Input delay 0.2 ns, output delay 0.2 ns, inputs driven by `BUF_X1`, 0.01 pF output load

## Results (NanGate45 typical corner, from `reports/summary.txt`)

| Version | Setup WNS (ns) | Setup TNS (ns) | Worst hold slack (ns) | Fmax (MHz) | Area (µm²) | Flip-flops |
|---|---|---|---|---|---|---|
| v1 baseline | **-0.320** | -1.919 | 0.080 | 704 | 2063 | 82 |
| v2 restructured | **-0.190** | -0.869 | 0.126 | 775 | 2058 | 82 |
| v3 pipelined | **0.000** (slack +0.068) | 0.000 | 0.075 | 969 | 2375 | 146 |

`Fmax = 1 / (period - worst setup slack)`

- **v1** misses the 1.1 ns target by 0.32 ns. Its critical path runs from an input register through a multiplier and all three adders.
- **v2**'s adder tree cuts the critical-path delay by 0.13 ns (Fmax +10%) at no area cost. That still isn't enough to meet timing.
- **v3** meets timing. Its critical path is now stage 1, from input register `ra` through the multiplier into `p0`. The next step would be to speed up or pipeline the multiplier itself.
- **Hold:** no violations in any version. The shortest register-to-register paths are still longer than hold time plus clock uncertainty.

The full setup and hold paths are in `reports/mac_v*_timing.rpt`.

## Run

Simulation (Icarus Verilog):

```
iverilog -g2012 -o sim.vvp rtl/*.sv tb/tb_mac.sv
vvp sim.vvp          # -> TEST PASSED
```

Synthesis and STA (needs `yosys` and `sta` on PATH):

```
bash get_lib.sh      # downloads the NanGate45 liberty file into lib/
bash run_flow.sh
```

GitHub Actions runs the same flow on every push (`.github/workflows/flow.yml`), using the OpenROAD Docker image, which includes Yosys and OpenSTA.

Note: `synth -noalumacc` is used so that Yosys keeps the adder structure written in the RTL. Without it, Yosys merges the whole sum of products into one block, and v1 and v2 would synthesize to the same circuit.
