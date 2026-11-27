`timescale 1ns/1ps
module tb_riscv;
    reg clk = 0, rst_n = 0;
    wire trap, illegal;
    riscv_top #(.INIT_FILE("tb/program.hex")) dut (.clk(clk), .rst_n(rst_n), .trap(trap), .illegal(illegal));

    always #5 clk = ~clk;

    integer cycles = 0;
    initial begin
        #22 rst_n = 1;
        while (!trap && cycles < 1000) begin @(posedge clk); cycles = cycles + 1; end
        #1;
        $display("cycles=%0d  x2=%0d  x3=%0d  dmem[0]=%0d",
                 cycles, dut.u_core.u_rf.regs[2], dut.u_core.u_rf.regs[3], dut.u_dmem.mem[0]);
        if (dut.u_core.u_rf.regs[3] == 210 && dut.u_dmem.mem[0] == 210) $display("PASS");
        else $display("FAIL");
        $finish;
    end
    initial begin $dumpfile("tb_riscv.vcd"); $dumpvars(0, tb_riscv); end
endmodule
