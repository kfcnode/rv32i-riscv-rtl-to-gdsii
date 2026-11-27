// Simulation wrapper: core + behavioral memories
module riscv_top #(parameter INIT_FILE = "program.hex") (
    input  clk,
    input  rst_n,
    output trap,
    output illegal
);
    wire [31:0] imem_addr, imem_rdata, dmem_addr, dmem_wdata, dmem_rdata;
    wire [3:0]  dmem_wstrb;
    wire        dmem_re;

    riscv_core u_core (.clk(clk), .rst_n(rst_n),
        .imem_addr(imem_addr), .imem_rdata(imem_rdata),
        .dmem_addr(dmem_addr), .dmem_wdata(dmem_wdata), .dmem_wstrb(dmem_wstrb),
        .dmem_re(dmem_re), .dmem_rdata(dmem_rdata), .trap(trap), .illegal(illegal));

    imem #(.INIT_FILE(INIT_FILE)) u_imem (.addr(imem_addr), .rdata(imem_rdata));
    dmem u_dmem (.clk(clk), .addr(dmem_addr), .wdata(dmem_wdata), .wstrb(dmem_wstrb),
                 .re(dmem_re), .rdata(dmem_rdata));
endmodule
