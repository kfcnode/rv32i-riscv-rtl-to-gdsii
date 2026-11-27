// Behavioral instruction memory (SIMULATION ONLY - not for PD)
module imem #(parameter WORDS = 1024, parameter INIT_FILE = "program.hex") (
    input  [31:0] addr,
    output [31:0] rdata
);
    reg [31:0] mem [0:WORDS-1];
    integer i;
    initial begin
        for (i = 0; i < WORDS; i = i + 1) mem[i] = 32'h00000013; // nop
        $readmemh(INIT_FILE, mem);
    end
    assign rdata = mem[addr[31:2] % WORDS];
endmodule
