// Purely combinational control unit
module control_unit (
    input  [6:0] opcode,
    input  [2:0] funct3,
    input        funct7_5,        // instr[30]
    output reg   reg_write,
    output reg [1:0] a_sel,       // 0:rs1 1:pc 2:zero
    output reg   b_sel,           // 0:rs2 1:imm
    output reg [3:0] alu_ctrl,
    output reg [2:0] imm_sel,
    output reg   mem_read,
    output reg   mem_write,
    output reg [1:0] wb_sel,      // 0:alu 1:mem 2:pc+4
    output reg   branch,
    output reg   jal,
    output reg   jalr,
    output reg   trap,            // ECALL/EBREAK/CSR (SYSTEM)
    output reg   illegal
);
    localparam OP_R=7'b0110011, OP_I=7'b0010011, OP_LOAD=7'b0000011, OP_STORE=7'b0100011,
               OP_BR=7'b1100011, OP_JAL=7'b1101111, OP_JALR=7'b1100111, OP_LUI=7'b0110111,
               OP_AUIPC=7'b0010111, OP_FENCE=7'b0001111, OP_SYS=7'b1110011;

    localparam ALU_ADD=4'd0, ALU_SUB=4'd1, ALU_SLL=4'd2, ALU_SLT=4'd3, ALU_SLTU=4'd4,
               ALU_XOR=4'd5, ALU_SRL=4'd6, ALU_SRA=4'd7, ALU_OR=4'd8, ALU_AND=4'd9;

    // ALU op from funct3 (R / I type)
    reg [3:0] f3_op;
    always @(*) begin
        case (funct3)
            3'b000: f3_op = ALU_ADD;                       // sub handled separately
            3'b001: f3_op = ALU_SLL;
            3'b010: f3_op = ALU_SLT;
            3'b011: f3_op = ALU_SLTU;
            3'b100: f3_op = ALU_XOR;
            3'b101: f3_op = funct7_5 ? ALU_SRA : ALU_SRL;
            3'b110: f3_op = ALU_OR;
            default:f3_op = ALU_AND;
        endcase
    end

    always @(*) begin
        // defaults (NOP-like)
        reg_write = 1'b0; a_sel = 2'd0; b_sel = 1'b0; alu_ctrl = ALU_ADD; imm_sel = 3'd0;
        mem_read = 1'b0; mem_write = 1'b0; wb_sel = 2'd0;
        branch = 1'b0; jal = 1'b0; jalr = 1'b0; trap = 1'b0; illegal = 1'b0;

        case (opcode)
            OP_R: begin
                reg_write = 1'b1;
                alu_ctrl  = (funct3 == 3'b000 && funct7_5) ? ALU_SUB : f3_op;
            end
            OP_I: begin
                reg_write = 1'b1; b_sel = 1'b1; imm_sel = 3'd0;
                alu_ctrl  = f3_op;                         // addi never subtracts
            end
            OP_LOAD: begin
                reg_write = 1'b1; b_sel = 1'b1; imm_sel = 3'd0;
                mem_read = 1'b1; wb_sel = 2'd1; alu_ctrl = ALU_ADD;
                if (funct3 == 3'b011 || funct3[2:0] == 3'b110 || funct3 == 3'b111) begin
                    illegal = 1'b1; reg_write = 1'b0; mem_read = 1'b0;
                end
            end
            OP_STORE: begin
                b_sel = 1'b1; imm_sel = 3'd1; mem_write = 1'b1; alu_ctrl = ALU_ADD;
                if (funct3 > 3'b010) begin illegal = 1'b1; mem_write = 1'b0; end
            end
            OP_BR: begin
                imm_sel = 3'd2; branch = 1'b1;
                if (funct3 == 3'b010 || funct3 == 3'b011) begin illegal = 1'b1; branch = 1'b0; end
            end
            OP_JAL: begin
                reg_write = 1'b1; imm_sel = 3'd4; jal = 1'b1; wb_sel = 2'd2;
            end
            OP_JALR: begin
                reg_write = 1'b1; b_sel = 1'b1; imm_sel = 3'd0; jalr = 1'b1; wb_sel = 2'd2;
                alu_ctrl = ALU_ADD;
            end
            OP_LUI: begin
                reg_write = 1'b1; a_sel = 2'd2; b_sel = 1'b1; imm_sel = 3'd3; alu_ctrl = ALU_ADD;
            end
            OP_AUIPC: begin
                reg_write = 1'b1; a_sel = 2'd1; b_sel = 1'b1; imm_sel = 3'd3; alu_ctrl = ALU_ADD;
            end
            OP_FENCE: begin
                // FENCE / FENCE.I implemented as NOP
            end
            OP_SYS: begin
                trap = 1'b1;   // ECALL / EBREAK / CSR* -> single SYSTEM trap
            end
            default: illegal = 1'b1;
        endcase
    end
endmodule
