// Single-cycle RV32I core (38 hardware instructions). Memories are external -> synthesize/PD this module.
module riscv_core (
    input         clk,
    input         rst_n,
    // instruction memory (async read)
    output [31:0] imem_addr,
    input  [31:0] imem_rdata,
    // data memory (async read, sync write with byte strobes)
    output [31:0] dmem_addr,
    output [31:0] dmem_wdata,
    output [3:0]  dmem_wstrb,
    output        dmem_re,
    input  [31:0] dmem_rdata,
    // status
    output        trap,
    output        illegal
);
    reg  [31:0] pc;
    wire [31:0] instr = imem_rdata;
    assign imem_addr = pc;

    wire [6:0] opcode = instr[6:0];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1_a  = instr[19:15];
    wire [4:0] rs2_a  = instr[24:20];
    wire [4:0] rd_a   = instr[11:7];

    // control
    wire reg_write, b_sel, mem_read, mem_write, branch, jal, jalr;
    wire [1:0] a_sel, wb_sel;
    wire [3:0] alu_ctrl;
    wire [2:0] imm_sel;
    control_unit u_cu (
        .opcode(opcode), .funct3(funct3), .funct7_5(instr[30]),
        .reg_write(reg_write), .a_sel(a_sel), .b_sel(b_sel), .alu_ctrl(alu_ctrl),
        .imm_sel(imm_sel), .mem_read(mem_read), .mem_write(mem_write), .wb_sel(wb_sel),
        .branch(branch), .jal(jal), .jalr(jalr), .trap(trap), .illegal(illegal)
    );

    // immediate
    wire [31:0] imm;
    imm_gen u_imm (.instr(instr), .imm_sel(imm_sel), .imm(imm));

    // register file
    wire [31:0] rs1_d, rs2_d, wb_data;
    regfile u_rf (
        .clk(clk), .we(reg_write), .rs1_addr(rs1_a), .rs2_addr(rs2_a),
        .rd_addr(rd_a), .rd_data(wb_data), .rs1_data(rs1_d), .rs2_data(rs2_d)
    );

    // ALU
    wire [31:0] alu_a = (a_sel == 2'd0) ? rs1_d : (a_sel == 2'd1) ? pc : 32'b0;
    wire [31:0] alu_b = b_sel ? imm : rs2_d;
    wire [31:0] alu_y;
    alu u_alu (.a(alu_a), .b(alu_b), .alu_ctrl(alu_ctrl), .y(alu_y));

    // branch
    wire br_taken;
    branch_cmp u_bcmp (.rs1(rs1_d), .rs2(rs2_d), .funct3(funct3), .taken(br_taken));

    // PC logic (dedicated adders as in the paper)
    wire [31:0] pc_plus4  = pc + 32'd4;
    wire [31:0] pc_target = pc + imm;
    wire [31:0] pc_next   = jalr                     ? {alu_y[31:1], 1'b0} :
                            (jal | (branch & br_taken)) ? pc_target : pc_plus4;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)      pc <= 32'b0;
        else if (!trap)  pc <= pc_next;      // freeze on SYSTEM trap
    end

    // data memory interface
    assign dmem_addr = alu_y;
    assign dmem_re   = mem_read;
    store_unit u_st (.wdata_in(rs2_d), .addr_lsb(alu_y[1:0]), .funct3(funct3),
                     .we(mem_write), .wdata(dmem_wdata), .wstrb(dmem_wstrb));

    wire [31:0] load_data;
    load_unit u_ld (.rdata(dmem_rdata), .addr_lsb(alu_y[1:0]), .funct3(funct3), .data(load_data));

    // write-back
    assign wb_data = (wb_sel == 2'd0) ? alu_y :
                     (wb_sel == 2'd1) ? load_data : pc_plus4;
endmodule
