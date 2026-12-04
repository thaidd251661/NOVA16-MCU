`timescale 1ns/1ps
// TV1 | NOVA16 v1.0 | 16-bit output register
`default_nettype none
module gpio(input wire clk, rst, we, input wire [15:0] wd,
            output reg [15:0] gpio_out);
    always @(posedge clk) begin
        if (rst) gpio_out <= 16'h0000;
        else if (we) gpio_out <= wd;
    end
endmodule
`default_nettype wire
