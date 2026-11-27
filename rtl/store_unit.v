// Store block: replicate data + byte strobes (aligned accesses)
module store_unit (
    input  [31:0] wdata_in,
    input  [1:0]  addr_lsb,
    input  [2:0]  funct3,
    input         we,
    output reg [31:0] wdata,
    output reg [3:0]  wstrb
);
    always @(*) begin
        wdata = wdata_in;
        wstrb = 4'b0000;
        if (we) begin
            case (funct3[1:0])
                2'b00: begin wdata = {4{wdata_in[7:0]}};  wstrb = 4'b0001 << addr_lsb;        end // sb
                2'b01: begin wdata = {2{wdata_in[15:0]}}; wstrb = addr_lsb[1] ? 4'b1100 : 4'b0011; end // sh
                default: begin wdata = wdata_in;          wstrb = 4'b1111;                    end // sw
            endcase
        end
    end
endmodule
