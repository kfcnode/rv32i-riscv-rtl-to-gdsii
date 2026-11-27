// Behavioral data memory (SIMULATION ONLY - not for PD)
module dmem #(parameter WORDS = 1024) (
    input         clk,
    input  [31:0] addr,
    input  [31:0] wdata,
    input  [3:0]  wstrb,
    input         re,
    output [31:0] rdata
);
    reg [31:0] mem [0:WORDS-1];
    integer i;
    initial for (i = 0; i < WORDS; i = i + 1) mem[i] = 32'b0;
    wire [31:0] widx = addr[31:2] % WORDS;
    assign rdata = mem[widx];
    always @(posedge clk) begin
        if (wstrb[0]) mem[widx][7:0]   <= wdata[7:0];
        if (wstrb[1]) mem[widx][15:8]  <= wdata[15:8];
        if (wstrb[2]) mem[widx][23:16] <= wdata[23:16];
        if (wstrb[3]) mem[widx][31:24] <= wdata[31:24];
    end
endmodule
