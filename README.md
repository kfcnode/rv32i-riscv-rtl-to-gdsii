# RV32I Single-Cycle RISC-V Core: RTL to GDS-II (90 nm)

A 32-bit single-cycle RISC-V (RV32I) processor taken from Verilog all the way to a GDS-II layout with the
Cadence flow (Xcelium, Genus, Innovus) on a 90 nm standard-cell kit. Based on the IIT Patna paper
*"Single Cycle RISC-V Micro Architecture Processor and its FPGA Prototype"* (ISED 2017).

Course AAT for **Physical Design (23EC7PE3PD)**, Dept. of ECE, B.M.S. College of Engineering, Bengaluru, 2024-25.

![Final routed layout](docs/images/04_final_routed_layout.png)

## Results

| Stage | Result |
|---|---|
| RTL simulation | PASS: 65 cycles, `dmem[0] = 210 (0xD2)`, `trap = 1`, `illegal = 0` |
| Synthesis (Genus, slow corner, 10 ns clock) | 4,516 cells (1,024 sequential), area 41,332 um^2, slack +0.5 ps, 0 violations |
| Clock tree (CCOpt) | 16 clock buffers, 1,024 sinks, skew 0.021 ns |
| Hold repair after CTS | 1,627 delay cells added |
| Routing | 0 DRC and 0 antenna violations (router checks), connectivity clean |
| Post-route timing, before closure (9 Nov) | setup WNS -0.107 ns (2 I/O paths), hold WNS -0.004 ns (7 register-file paths) of 3,111 |
| Post-route timing, after closure (12 Nov) | setup WNS +0.257 ns, hold WNS +0.134 ns, 0 of 3,111 paths violating |
| Gate-level simulation (final netlist) | PASS, 65 cycles, `dmem[0] = 210` (functional, no SDF) |
| GDS-II | 274.63 x 271.44 um, 6,383 instances, 82,131 nets, final core density about 84% |

### How timing was closed (read this before quoting the numbers)

Closure used constraint changes as well as cell changes:

1. Clock uncertainty split into **0.2 ns for setup and 0.05 ns for hold** (it was a single 0.2 ns).
2. `set_output_delay` relaxed from **2.0 ns to 1.5 ns** (a 90 nm SRAM interface budget).
3. Two cells upsized on the worst paths (NOR2X1 to NOR2X2, CLKINVX1 to CLKINVX2), then post-route
   optimisation and ecoRoute.

The 10 ns clock and the I/O delays are assumptions for this core, not a qualified specification.

### Limitations

- No signoff DRC or LVS. The zero-violation results are Innovus' own `verify_drc` and `verifyConnectivity`.
- Gate-level simulation is functional only (no SDF back-annotation).
- One RC corner table was used, so min/max RC scaling is not qualified.
- Memories are external to the core (behavioural models in simulation). A real chip needs SRAM macros.

## Architecture

![Datapath](docs/images/00_datapath_block_diagram.png)

38 hardware instructions: the 37 functional RV32I instructions plus one merged SYSTEM trap
(`ecall`/`ebreak`/CSR raise `trap` and freeze the PC). `fence` is a NOP. Aligned memory access only,
byte strobes on stores, a dedicated branch comparator, active-low asynchronous reset.

| File | Role |
|---|---|
| `rtl/riscv_core.v` | Top of the core: PC, next-PC logic, datapath (the module taken through physical design) |
| `rtl/control_unit.v` | Combinational decoder |
| `rtl/imm_gen.v` | I/S/B/U/J immediates |
| `rtl/regfile.v` | 31 x 32-bit registers, 2 async read ports, 1 sync write port |
| `rtl/alu.v`, `rtl/branch_cmp.v` | ALU and branch comparator |
| `rtl/load_unit.v`, `rtl/store_unit.v` | Byte/halfword extract and byte-strobe generation |
| `rtl/imem.v`, `rtl/dmem.v`, `rtl/riscv_top.v` | **Simulation only**: memories and wrapper |

## Test program

`tb/program.hex` sums 1 to 20 in a loop, stores the result to `dmem[0]`, reads it back into `x3` and ends with `ecall`.

```
addi x1,x0,20 / addi x2,x0,0 / add x2,x2,x1 / addi x1,x1,-1 / bne x1,x0,loop / sw x2,0(x0) / lw x3,0(x0) / ecall
```

## Repository layout

```
rtl/          Verilog source (8 synthesizable files + 3 simulation-only)
tb/           tb_riscv.v and program.hex
constraints/  riscv_core.sdc and riscv_core.view (MMMC analysis views)
netlist/      Genus netlist and its SDC
scripts/      genus_synth.tcl, innovus_flow.tcl, run_rtl_sim.sh
reports/      Genus reports, placement/pin checks, pre-CTS timing summaries
logs/         Genus log, Innovus session log, Xcelium RTL-sim log
docs/images/  Layout and waveform screenshots from the lab run
```

## Reproducing the flow

Needs Cadence Xcelium 20.09, Genus 20.11 and Innovus 20.14 plus the 90 nm `gsclib090` kit
(licensed, not included). Paths in the scripts point at the lab machine (`/opt/PDKs/digital/90nm/dig`); edit them.

```
sh scripts/run_rtl_sim.sh                      # RTL simulation
genus -f scripts/genus_synth.tcl               # synthesis -> netlist/riscv_core_netlist.v
innovus                                        # then source scripts/innovus_flow.tcl stage by stage
```

Notes from the real run: the separate tech + macro LEF pair failed to import, so the combined
`gsclib090_translated.lef` is used. Post-route `timeDesign` needs `setAnalysisMode -analysisType onChipVariation`.
The CTS slew target had to be set to 0.12 ns because the SDC's 0.1 ns is below what the clock cells can reach.
The GDS layer map was hand-built from the PDK's own layer numbers because Innovus' default numbering did not match.

## What is in this repo snapshot

The files here are from the lab project folder at the **end of the pre-CTS stage** (placement checkpoint), so the
post-route files are not included: the final netlist, final GDS, gate-level testbench `tb_gls.v`, the post-route
timing reports and the updated SDCs from the closure run. The numbers above for those stages come from the project report.
`constraints/riscv_core.sdc` is the original starter version (2.0 ns output delay, single 0.2 ns uncertainty).

## Authors

Dhyan Raju Poojary, Shreeya Uppal, Shreya R K. Instructor: Dr. Suprith Kumar, Dept. of ECE, BMSCE.

## Reference

D. K. Dennis, A. Priyam, S. S. Virk, S. Agrawal, T. Sharma, A. Mondal, K. C. Ray, "Single Cycle RISC-V Micro
Architecture Processor and its FPGA Prototype," 2017 Seventh International Symposium on Embedded Computing and
System Design (ISED), IIT Patna.

## License

MIT, see `LICENSE`.
