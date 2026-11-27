# Genus synthesis script for riscv_core (from the genus.cmd log of the 9 Nov 2026 session).
# Run from the repo root:  genus -f scripts/genus_synth.tcl   (Cadence Genus 20.11, 90 nm gsclib090 slow.lib)

set LIBFILE /opt/PDKs/digital/90nm/dig/lib/slow.lib
set_db init_lib_search_path [file dirname $LIBFILE]
set_db library [file tail $LIBFILE]
read_hdl -v2001 rtl/alu.v
read_hdl -v2001 rtl/branch_cmp.v
read_hdl -v2001 rtl/control_unit.v
read_hdl -v2001 rtl/imm_gen.v
read_hdl -v2001 rtl/load_unit.v
read_hdl -v2001 rtl/regfile.v
read_hdl -v2001 rtl/store_unit.v
read_hdl -v2001 rtl/riscv_core.v
elaborate riscv_core
check_design -unresolved
read_sdc constraints/riscv_core.sdc
set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium
syn_generic
syn_map
syn_opt
report_timing > reports/syn_timing.rpt
report_area > reports/syn_area.rpt
report_power > reports/syn_power.rpt
report_qor > reports/syn_qor.rpt
write_hdl > netlist/riscv_core_netlist.v
write_sdc > netlist/riscv_core_out.sdc
