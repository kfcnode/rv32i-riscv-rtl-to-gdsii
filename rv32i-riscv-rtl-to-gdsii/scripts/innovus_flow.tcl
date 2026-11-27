# Innovus flow for riscv_core, reconstructed from the command record of the 9 Nov 2026 lab session.
# Innovus 20.14, 90 nm gsclib090. Run from the repo root; run it stage by stage in the GUI the first
# time (that is how it was run). Not re-executed as a single batch script.
set init_lef_file {/opt/PDKs/digital/90nm/dig/lef/gsclib090_translated.lef}
set init_lib_file {/opt/PDKs/digital/90nm/dig/lib/slow.lib /opt/PDKs/digital/90nm/dig/lib/fast.lib}
set init_verilog netlist/riscv_core_netlist.v
set init_top_cell riscv_core
set init_pwr_net VDD
set init_gnd_net VSS
set init_mmmc_file constraints/riscv_core.view
init_design

# floorplan + power
globalNetConnect VDD -type pgpin -pin VDD -all -verbose
globalNetConnect VSS -type pgpin -pin VSS -all -verbose
floorPlan -site gsclib090site -r 1.0 0.6 5 5 5 5
addRing -type core_rings -around default_power_domain -nets {VDD VSS} -width 1 -spacing 0.5 -offset 1 -layer {top Metal1 bottom Metal1 left Metal2 right Metal2}
sroute -connect {corePin} -nets {VDD VSS}
saveDesign riscv_core_pg.enc

# placement + pins
place_design
assignIoPins
checkPlace checkplace.rpt
saveDesign riscv_core_placed.enc

# pre-CTS timing and DRV fix
timeDesign -preCTS -prefix preCTS_setup -outDir reports
optDesign -preCTS -setup -prefix preCTS_opt -outDir reports
saveDesign riscv_core_resume.enc

# clock tree
set_ccopt_property buffer_cells   {CLKBUFX2 CLKBUFX4 CLKBUFX8 CLKBUFX12 CLKBUFX16 CLKBUFX20}
set_ccopt_property inverter_cells {CLKINVX2 CLKINVX4 CLKINVX8 CLKINVX12 CLKINVX16 CLKINVX20}
set_ccopt_property target_max_trans_sdc 0.12   ;# SDC clock transition 0.1 ns is below what the clock cells can reach
ccopt_design
optDesign -postCTS -hold
saveDesign riscv_core_postCTS.enc

# route + post-route timing (OCV is mandatory for post-route timeDesign)
setDesignMode -process 90
routeDesign -globalDetail -placementCheck
setAnalysisMode -analysisType onChipVariation -cppr both
timeDesign -postRoute -prefix postRoute_setup -outDir reports
timeDesign -postRoute -hold  -prefix postRoute_hold  -outDir reports
optDesign -postRoute -setup
optDesign -postRoute -hold
saveDesign riscv_core_postroute_opt.enc

# final checks + export (see docs/streamout_riscv.map note in README)
verify_drc -check_only all -report reports/final_drc.rpt
verifyConnectivity -type all -allPGPinPort -report reports/final_connectivity.rpt
saveNetlist netlist/riscv_core_final.v -removePowerGround
# streamOut riscv_core_final.gds -mapFile streamout_riscv.map -merge $cell_gds -structureName riscv_core -units 2000 -reportFile reports/streamout_final.rpt
