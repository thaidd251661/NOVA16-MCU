`timescale 1ns/1ps
// TV1 | NOVA16 v1.0 | asynchronous read, word-addressed ROM
`default_nettype none
module imem #(parameter INIT_FILE = "")
    (input wire [7:0] addr, output wire [15:0] instr);
    reg [15:0] mem [0:255];
    integer i;
    initial begin
        // Unprogrammed words halt; deterministic default for simulation.
        for (i=0; i<256; i=i+1) mem[i] = 16'hF000;
        if (INIT_FILE != "") $readmemh(INIT_FILE, mem);
    end
    assign instr = mem[addr];
endmodule
`default_nettype wire
