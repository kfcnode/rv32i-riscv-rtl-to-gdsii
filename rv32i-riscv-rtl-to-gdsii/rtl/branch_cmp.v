// Branch comparator
module branch_cmp (
    input  [31:0] rs1,
    input  [31:0] rs2,
    input  [2:0]  funct3,
    output reg    taken
);
    wire eq  = (rs1 == rs2);
    wire lt  = ($signed(rs1) < $signed(rs2));
    wire ltu = (rs1 < rs2);
    always @(*) begin
        case (funct3)
            3'b000: taken = eq;     // beq
            3'b001: taken = ~eq;    // bne
            3'b100: taken = lt;     // blt
            3'b101: taken = ~lt;    // bge
            3'b110: taken = ltu;    // bltu
            3'b111: taken = ~ltu;   // bgeu
            default: taken = 1'b0;
        endcase
    end
endmodule
