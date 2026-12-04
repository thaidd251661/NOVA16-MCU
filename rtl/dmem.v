`timescale 1ns/1ps
// TV1 | NOVA16 v1.0 | asynchronous read, synchronous write
`default_nettype none
module dmem #(parameter INIT_FILE = "")
    (input wire clk, we, input wire [7:0] addr,
     input wire [15:0] wd, output wire [15:0] rd);
    reg [15:0] mem [0:255];
    integer i;
    initial begin
        // Power-up / simulation initialization; NOT a CPU reset operation.
        for (i=0; i<256; i=i+1) mem[i] = 16'h0000;
        if (INIT_FILE != "") $readmemh(INIT_FILE, mem);
    end
    always @(posedge clk) if (we) mem[addr] <= wd;
    assign rd = mem[addr];
endmodule
`default_nettype wire
