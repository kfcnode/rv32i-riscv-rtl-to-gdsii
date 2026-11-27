// Load block: byte/half select, sign/zero extend (aligned accesses)
module load_unit (
    input  [31:0] rdata,        // word from data memory
    input  [1:0]  addr_lsb,
    input  [2:0]  funct3,
    output reg [31:0] data
);
    wire [31:0] sh = rdata >> {addr_lsb, 3'b000};
    always @(*) begin
        case (funct3)
            3'b000: data = {{24{sh[7]}},  sh[7:0]};    // lb
            3'b001: data = {{16{sh[15]}}, sh[15:0]};   // lh
            3'b010: data = sh;                         // lw
            3'b100: data = {24'b0, sh[7:0]};           // lbu
            3'b101: data = {16'b0, sh[15:0]};          // lhu
            default: data = sh;
        endcase
    end
endmodule
