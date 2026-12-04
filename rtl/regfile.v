`timescale 1ns/1ps
// TV1 | NOVA16 v1.0 | Verilog-2001
`default_nettype none
module regfile(input wire clk, rst, we,
    input wire [2:0] ra1, ra2, wa, input wire [15:0] wd,
    output wire [15:0] rd1, rd2);
    reg [15:0] regs [0:7];
    integer i;
    always @(posedge clk) begin
        if (rst) begin
            for (i=0; i<8; i=i+1) regs[i] <= 16'h0000;
        end else if (we && wa != 3'd0) regs[wa] <= wd;
    end
    // WB-to-ID bypass: an ID read sees a same-cycle WB value.
    assign rd1 = (ra1 == 3'd0) ? 16'h0000 :
                 (!rst && we && wa == ra1) ? wd : regs[ra1];
    assign rd2 = (ra2 == 3'd0) ? 16'h0000 :
                 (!rst && we && wa == ra2) ? wd : regs[ra2];
endmodule
`default_nettype wire
