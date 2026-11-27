#!/bin/sh
# RTL simulation with Cadence Xcelium (the tool used in the lab). Run from the repo root.
xrun -access +rwc -timescale 1ns/1ps \
  rtl/riscv_core.v rtl/control_unit.v rtl/imm_gen.v rtl/regfile.v rtl/alu.v rtl/branch_cmp.v \
  rtl/store_unit.v rtl/load_unit.v rtl/imem.v rtl/dmem.v rtl/riscv_top.v tb/tb_riscv.v
# expected: cycles=65  x2=210  x3=210  dmem[0]=210  /  PASS
